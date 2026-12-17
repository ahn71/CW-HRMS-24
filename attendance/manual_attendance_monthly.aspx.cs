using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Web;
using System.Web.UI.WebControls;
using adviitRuntimeScripting;
using ComplexScriptingSystem;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using SigmaERP.classes;
using SigmaERP.hrms.BLL;

namespace SigmaERP.attendance
{
    // Monthly bulk manual attendance for ONE employee.
    // A grid shows every day of the month; the user puts In/Out per date.
    // Saving calls the new API endpoint attendance/manual-process-bulk, which runs the same
    // per-day manual processing as the single page (attendance.aspx), so:
    //   - an empty day becomes Weekend / Holiday / Leave / Absent by roster & setup
    //   - a punch on a Weekend / Holiday is counted as OT
    public partial class manual_attendance_monthly : System.Web.UI.Page
    {
        private const string BulkEndpoint = "/api/Attendance/attendance/manual-process-bulk";

        protected void Page_Load(object sender, EventArgs e)
        {
            sqlDB.connectionString = Glory.getConnectionString();
            sqlDB.connectDB();

            lblMessage.InnerText = "";
            if (!IsPostBack)
            {
                int[] pagePermission = { 261 }; // same permission as "Manually Single Attendance"
                int[] userPagePermition = AccessControl.hasPermission(pagePermission);
                if (!userPagePermition.Any())
                {
                    Response.Redirect(Routing.defualtUrl);
                    return;
                }

                HttpCookie getCookies = Request.Cookies["userInfo"];
                ViewState["__getUserId__"] = getCookies["__getUserId__"].ToString();
                ViewState["__CompanyId__"] = getCookies["__CompanyId__"].ToString();

                classes.commonTask.LoadBranch(ddlCompanyList, ViewState["__CompanyId__"].ToString());
                if (!classes.commonTask.HasBranch())
                    ddlCompanyList.Enabled = false;
                ddlCompanyList.SelectedValue = ViewState["__CompanyId__"].ToString();

                txtMonth.Text = DateTime.Now.ToString("MM-yyyy");
                BindEmployees(ddlCompanyList.SelectedValue);
            }
        }

        // Company changed -> reload the employee list for that company and clear any loaded grid.
        protected void ddlCompanyList_SelectedIndexChanged(object sender, EventArgs e)
        {
            ResetLoadedState();
            BindEmployees(ddlCompanyList.SelectedValue);
        }

        // Fills the searchable employee dropdown with only the employees the logged-in
        // user is allowed to see (data access level). Text = "Name ( ProximityNo )",
        // value = EmpProximityNo (falls back to EmpCardNo when proximity is blank).
        private void BindEmployees(string companyId)
        {
            ddlEmployee.Items.Clear();
            try
            {
                string access = AccessControl.getEmpAccessCondition("EmpId"); // "" for All, else " and EmpId in (...)"
                string query =
                    "select ISNULL(NULLIF(EmpProximityNo,''), EmpCardNo) as EmpKey, " +
                    "       EmpName + ' ( ' + ISNULL(NULLIF(EmpProximityNo,''), EmpCardNo) + ' )' as DisplayText " +
                    "from v_Personnel_EmpCurrentStatus " +
                    "where CompanyId='" + companyId.Replace("'", "''") + "' and IsActive='1' and EmpStatus in ('1','8') " +
                    access +
                    " order by EmpName";

                DataTable dt = new DataTable();
                sqlDB.fillDataTable(query, dt);
                ddlEmployee.DataTextField = "DisplayText";
                ddlEmployee.DataValueField = "EmpKey";
                ddlEmployee.DataSource = dt;
                ddlEmployee.DataBind();
            }
            catch { }
            ddlEmployee.Items.Insert(0, new ListItem("", ""));
        }

        protected void btnLoad_Click(object sender, EventArgs e)
        {
            try
            {
                ResetLoadedState();

                string cardNo = ddlEmployee.SelectedValue.Trim();
                string companyId = ddlCompanyList.SelectedValue;

                if (cardNo == "")
                {
                    lblMessage.InnerText = "warning-> Please select an employee !";
                    return;
                }

                DateTime month;
                if (!DateTime.TryParseExact("01-" + txtMonth.Text.Trim(), "dd-MM-yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out month))
                {
                    lblMessage.InnerText = "error->Please select month (MM-yyyy)";
                    txtMonth.Focus();
                    return;
                }

                if (!AccessControl.hasEmpcardPermission(cardNo, companyId))
                {
                    lblMessage.InnerText = "warning-> You have no access for this EmpCard !";
                    return;
                }

                // [0]=EmpId ... [7]=EmpJoiningDate(dd-MM-yyyy) [9]=WeekendType
                string[] empInfo = classes.mManually_Attendance_Count.Get_Needed_EmployeeeInfo(companyId, cardNo);
                if (empInfo == null)
                {
                    lblMessage.InnerText = "error->Please type valid employee card no";
                    return;
                }

                DateTime joinDate = DateTime.ParseExact(empInfo[7], "dd-MM-yyyy", CultureInfo.InvariantCulture);
                if (joinDate > month.AddMonths(1).AddDays(-1))
                {
                    lblMessage.InnerText = "error->Employee joined on " + empInfo[7] + ", after this month.";
                    return;
                }
                if (month > DateTime.Today)
                {
                    lblMessage.InnerText = "error->Future month is not allowed.";
                    return;
                }

                // Save works on what was loaded, even if the filters are changed afterwards.
                ViewState["__BulkEmpId__"] = empInfo[0];
                ViewState["__BulkCardNo__"] = cardNo;
                ViewState["__BulkCompanyId__"] = companyId;
                ViewState["__BulkMonth__"] = month.ToString("yyyy-MM-dd");
                ViewState["__BulkJoinDate__"] = joinDate.ToString("yyyy-MM-dd");
                ViewState["__BulkWeekendType__"] = empInfo[9];
                ViewState["__BulkDutyType__"] = empInfo[4];  // Regular / Roster
                ViewState["__BulkSftId__"] = empInfo[5];      // current-status shift (used for Regular)

                LoadEmployeeInfo(empInfo[0]);
                divEmpInfo.InnerHtml = BuildEmployeeStrip(cardNo, empInfo[7], month);
                BindDays();
            }
            catch (Exception ex)
            {
                lblMessage.InnerText = "error->" + ex.Message;
            }
        }

        private void ResetLoadedState()
        {
            ViewState["__BulkEmpId__"] = null;
            divEmpInfo.InnerHtml = "";
            divGridArea.Visible = false;
            divEmpty.Visible = true;
            btnSave.Visible = false;
            gvDays.DataSource = null;
            gvDays.DataBind();
        }

        // Keeps Name / Designation / EmpType in ViewState for the top employee strip.
        private void LoadEmployeeInfo(string empId)
        {
            ViewState["__BulkEmpName__"] = "";
            ViewState["__BulkDsgName__"] = "";
            ViewState["__BulkEmpType__"] = "";
            try
            {
                DataTable dt = new DataTable();
                sqlDB.fillDataTable("select top 1 EmpName, DsgName, EmpType from v_Personnel_EmpCurrentStatus where EmpId='" + empId + "'", dt);
                if (dt.Rows.Count > 0)
                {
                    ViewState["__BulkEmpName__"] = dt.Rows[0]["EmpName"].ToString();
                    ViewState["__BulkDsgName__"] = dt.Rows[0]["DsgName"].ToString();
                    ViewState["__BulkEmpType__"] = dt.Rows[0]["EmpType"].ToString();
                }
            }
            catch { }
        }

        private string BuildEmployeeStrip(string cardNo, string joiningDate, DateTime month)
        {
            string name = (ViewState["__BulkEmpName__"] ?? "").ToString().Trim();
            string dsg = (ViewState["__BulkDsgName__"] ?? "").ToString().Trim();
            string empType = (ViewState["__BulkEmpType__"] ?? "").ToString().Trim();

            string initials = string.Concat(name.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)
                                                .Take(2).Select(w => char.ToUpper(w[0])));
            if (initials == "") initials = "#";

            Func<string, string> enc = HttpUtility.HtmlEncode;
            var sb = new StringBuilder();
            sb.Append("<div class=\"mam-emp-avatar\">").Append(enc(initials)).Append("</div>");
            sb.Append("<div>");
            sb.Append("<div class=\"mam-emp-name\">").Append(enc(name == "" ? cardNo : name)).Append("</div>");
            sb.Append("<div class=\"mam-emp-meta\">");
            sb.Append("<span class=\"mam-chip\"><i class=\"fas fa-id-card\"></i> <b>").Append(enc(cardNo)).Append("</b></span>");
            if (dsg != "") sb.Append("<span class=\"mam-chip\"><i class=\"fas fa-briefcase\"></i> ").Append(enc(dsg)).Append("</span>");
            if (empType != "") sb.Append("<span class=\"mam-chip\"><i class=\"fas fa-user-tag\"></i> ").Append(enc(empType)).Append("</span>");
            sb.Append("<span class=\"mam-chip\"><i class=\"fas fa-sign-in-alt\"></i> Joining <b>").Append(enc(joiningDate)).Append("</b></span>");
            sb.Append("<span class=\"mam-chip\"><i class=\"far fa-calendar\"></i> <b>").Append(enc(month.ToString("MMMM yyyy"))).Append("</b></span>");
            sb.Append("</div></div>");
            return sb.ToString();
        }

        // Builds one row per day of the loaded month, pre-filled with any existing attendance.
        private void BindDays()
        {
            string empId = ViewState["__BulkEmpId__"].ToString();
            string companyId = ViewState["__BulkCompanyId__"].ToString();
            DateTime from = DateTime.Parse(ViewState["__BulkMonth__"].ToString());
            DateTime to = from.AddMonths(1).AddDays(-1);
            DateTime joinDate = DateTime.Parse(ViewState["__BulkJoinDate__"].ToString());
            string weekendType = (ViewState["__BulkWeekendType__"] ?? "").ToString();
            string dutyType = (ViewState["__BulkDutyType__"] ?? "").ToString();
            string sftId = (ViewState["__BulkSftId__"] ?? "").ToString();
            string f = from.ToString("yyyy-MM-dd"), t = to.ToString("yyyy-MM-dd");

            // existing processed attendance of this month
            DataTable dtRec = new DataTable();
            sqlDB.fillDataTable("select convert(varchar(10),ATTDate,120) as AttDate, InHour, InMin, OutHour, OutMin, ATTStatus, StateStatus " +
                                "from v_tblAttendanceRecord where EmpId='" + empId + "' and ATTDate >= '" + f + "' and ATTDate <= '" + t + "'", dtRec);
            var records = new Dictionary<string, DataRow>();
            foreach (DataRow r in dtRec.Rows)
                records[r["AttDate"].ToString()] = r;

            // hints only, for days that are not processed yet (the API decides the final status)
            HashSet<string> weekendDates = LoadDateSet("select convert(varchar(10),WeekendDate,120) as D from Attendance_WeekendInfo where CompanyId='" + companyId + "' and WeekendDate >= '" + f + "' and WeekendDate <= '" + t + "'");
            HashSet<string> holidayDates = LoadDateSet("select convert(varchar(10),HDate,120) as D from tblHolydayWork where CompanyId='" + companyId + "' and HDate >= '" + f + "' and HDate <= '" + t + "'");
            if (weekendType.Equals("Roster", StringComparison.OrdinalIgnoreCase))
                weekendDates.UnionWith(LoadDateSet("select convert(varchar(10),[Date],120) as D from tblEmpWiseWeekendinfo where EmpID='" + empId + "' and [Date] >= '" + f + "' and [Date] <= '" + t + "'"));

            // shift start-end per day, from the roster (same value every day for a Regular employee)
            var shiftByDate = LoadShiftByDate(empId, companyId, dutyType, sftId, f, t);

            DataTable dtDays = new DataTable();
            dtDays.Columns.Add("AttDate", typeof(string));
            dtDays.Columns.Add("DateText", typeof(string));
            dtDays.Columns.Add("DayName", typeof(string));
            dtDays.Columns.Add("StatusText", typeof(string));
            dtDays.Columns.Add("DayType", typeof(string));   // WH / LV / "" (used for colour + JS fill)
            dtDays.Columns.Add("InTime", typeof(string));
            dtDays.Columns.Add("OutTime", typeof(string));
            dtDays.Columns.Add("HasRecord", typeof(string));
            dtDays.Columns.Add("Editable", typeof(bool));
            dtDays.Columns.Add("LockReason", typeof(string));
            dtDays.Columns.Add("ShiftText", typeof(string));   // roster shift start-end for the day
            dtDays.Columns.Add("BadgeClass", typeof(string)); // css class of the status badge

            for (DateTime d = from; d <= to; d = d.AddDays(1))
            {
                string key = d.ToString("yyyy-MM-dd");
                string statusText = "Not processed";
                string dayType = "";
                string inTime = "", outTime = "";
                string badgeClass = "";
                bool hasRecord = false;

                DataRow rec;
                if (records.TryGetValue(key, out rec))
                {
                    hasRecord = true;
                    string st = rec["ATTStatus"].ToString().Trim();
                    string state = rec["StateStatus"].ToString().Trim();
                    statusText = state != "" ? state : st;
                    switch (st.ToUpper())
                    {
                        case "W":
                        case "H": dayType = "WH"; badgeClass = "b-wh"; break;
                        case "LV": dayType = "LV"; badgeClass = "b-lv"; break;
                        case "P": badgeClass = "b-p"; break;
                        case "L": badgeClass = "b-l"; break;
                        case "A": badgeClass = "b-a"; break;
                    }
                    inTime = ToTimeText(rec["InHour"].ToString(), rec["InMin"].ToString());
                    outTime = ToTimeText(rec["OutHour"].ToString(), rec["OutMin"].ToString());
                    if (inTime == "" || outTime == "") { inTime = ""; outTime = ""; }
                }
                else if (holidayDates.Contains(key))
                {
                    statusText = "Holiday (expected)";
                    dayType = "WH";
                    badgeClass = "b-exp";
                }
                else if (weekendDates.Contains(key))
                {
                    statusText = "Weekend (expected)";
                    dayType = "WH";
                    badgeClass = "b-exp";
                }

                string lockReason = "";
                if (d < joinDate) lockReason = "Before joining date";
                else if (d > DateTime.Today) lockReason = "Future date";
                // a locked day keeps its Weekend / Holiday status; only a plain day shows the lock reason
                if (lockReason != "" && !hasRecord && dayType == "") statusText = lockReason;

                string shiftText;
                shiftByDate.TryGetValue(key, out shiftText);

                dtDays.Rows.Add(key, d.ToString("dd-MM-yyyy"), d.ToString("dddd"), statusText, dayType,
                                inTime, outTime, hasRecord ? "1" : "0", lockReason == "", lockReason,
                                shiftText ?? "", badgeClass);
            }

            gvDays.DataSource = dtDays;
            gvDays.DataBind();
            divGridArea.Visible = true;
            divEmpty.Visible = false;
            btnSave.Visible = true;
        }

        // date (yyyy-MM-dd) -> "HH:mm - HH:mm" shift window.
        // Regular: the current-status shift, same for every day.
        // Roster : the shift assigned for each date in AttendanceEmployeeShiftRoster.
        private Dictionary<string, string> LoadShiftByDate(string empId, string companyId, string dutyType, string sftId, string f, string t)
        {
            var map = new Dictionary<string, string>();
            try
            {
                if (dutyType.Equals("Roster", StringComparison.OrdinalIgnoreCase))
                {
                    DataTable dt = new DataTable();
                    sqlDB.fillDataTable(
                        "select convert(varchar(10),r.RosterDate,120) as D, s.SftStartTime, s.SftEndTime " +
                        "from AttendanceEmployeeShiftRoster r join HRD_Shift s on s.SftId=r.SftId " +
                        "where r.EmpId='" + empId + "' and r.RosterDate >= '" + f + "' and r.RosterDate <= '" + t + "'", dt);
                    foreach (DataRow r in dt.Rows)
                        map[r["D"].ToString()] = ShiftWindow(r["SftStartTime"], r["SftEndTime"]);
                }
                else
                {
                    DataTable dt = new DataTable();
                    sqlDB.fillDataTable("select top 1 SftStartTime, SftEndTime from HRD_Shift where SftId='" + sftId + "'", dt);
                    if (dt.Rows.Count > 0)
                    {
                        string win = ShiftWindow(dt.Rows[0]["SftStartTime"], dt.Rows[0]["SftEndTime"]);
                        for (DateTime d = DateTime.Parse(f); d <= DateTime.Parse(t); d = d.AddDays(1))
                            map[d.ToString("yyyy-MM-dd")] = win;
                    }
                }
            }
            catch { }
            return map;
        }

        private static string ShiftWindow(object start, object end)
        {
            return HmFromTime(start) + " - " + HmFromTime(end);
        }

        // time/timespan value -> "HH:mm"
        private static string HmFromTime(object val)
        {
            if (val == null || val == DBNull.Value) return "--";
            TimeSpan ts;
            if (val is TimeSpan) ts = (TimeSpan)val;
            else if (!TimeSpan.TryParse(val.ToString(), out ts)) return "--";
            return ((int)ts.TotalHours).ToString("00") + ":" + ts.Minutes.ToString("00");
        }

        private HashSet<string> LoadDateSet(string sql)
        {
            var set = new HashSet<string>();
            try
            {
                DataTable dt = new DataTable();
                sqlDB.fillDataTable(sql, dt);
                foreach (DataRow r in dt.Rows)
                    set.Add(r["D"].ToString());
            }
            catch { }
            return set;
        }

        private static string ToTimeText(string hour, string min)
        {
            int h, m;
            if (!int.TryParse(hour, out h) || !int.TryParse(min, out m)) return "";
            if (h == 0 && m == 0) return "";
            if (h < 0 || h > 23 || m < 0 || m > 59) return "";
            return h.ToString("00") + ":" + m.ToString("00");
        }

        protected void gvDays_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            DataRowView drv = (DataRowView)e.Row.DataItem;
            string dayType = drv["DayType"].ToString();
            bool editable = (bool)drv["Editable"];

            e.Row.Attributes["data-daytype"] = dayType;

            // colours come from the page css (row-wh / row-lv / row-locked / row-today)
            var css = new List<string>();
            if (dayType == "WH") css.Add("row-wh");
            else if (dayType == "LV") css.Add("row-lv");
            if (drv["AttDate"].ToString() == DateTime.Today.ToString("yyyy-MM-dd")) css.Add("row-today");

            TextBox txtIn = (TextBox)e.Row.FindControl("txtInTime");
            TextBox txtOut = (TextBox)e.Row.FindControl("txtOutTime");
            // original value, so the page can highlight changed cells (kept across postbacks)
            txtIn.Attributes["data-orig"] = drv["InTime"].ToString();
            txtOut.Attributes["data-orig"] = drv["OutTime"].ToString();

            if (!editable)
            {
                txtIn.Enabled = false;
                txtOut.Enabled = false;
                css.Add("row-locked");
                e.Row.ToolTip = drv["LockReason"].ToString();
            }
            e.Row.CssClass = string.Join(" ", css);
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            try
            {
                if (ViewState["__BulkEmpId__"] == null)
                {
                    lblMessage.InnerText = "warning-> Please load the month first";
                    return;
                }

                string empId = ViewState["__BulkEmpId__"].ToString();
                string cardNo = ViewState["__BulkCardNo__"].ToString();
                string companyId = ViewState["__BulkCompanyId__"].ToString();

                if (!AccessControl.hasEmpcardPermission(cardNo, companyId))
                {
                    lblMessage.InnerText = "warning-> You have no access for this EmpCard !";
                    return;
                }

                var days = new List<object>();
                foreach (GridViewRow row in gvDays.Rows)
                {
                    if (row.RowType != DataControlRowType.DataRow) continue;
                    if (!(bool)gvDays.DataKeys[row.RowIndex]["Editable"]) continue;

                    string attDate = gvDays.DataKeys[row.RowIndex]["AttDate"].ToString();
                    string dateText = DateTime.Parse(attDate).ToString("dd-MM-yyyy");
                    string inText = ((TextBox)row.FindControl("txtInTime")).Text.Trim();
                    string outText = ((TextBox)row.FindControl("txtOutTime")).Text.Trim();
                    string origIn = ((HiddenField)row.FindControl("hfOrigIn")).Value;
                    string origOut = ((HiddenField)row.FindControl("hfOrigOut")).Value;
                    bool hasRecord = ((HiddenField)row.FindControl("hfHasRecord")).Value == "1";

                    if ((inText == "") != (outText == ""))
                    {
                        lblMessage.InnerText = "error->" + dateText + ": give both In and Out time, or leave both empty.";
                        return;
                    }

                    string inPunch = null, outPunch = null;
                    if (inText != "")
                    {
                        inPunch = NormalizeTime(inText);
                        outPunch = NormalizeTime(outText);
                        if (inPunch == null || outPunch == null)
                        {
                            lblMessage.InnerText = "error->" + dateText + ": invalid time.";
                            return;
                        }
                        if (inPunch == outPunch)
                        {
                            lblMessage.InnerText = "error->" + dateText + ": In and Out time can not be same.";
                            return;
                        }
                    }

                    // Untouched day that is already processed: keep it as it is
                    // (machine data of that day is not converted to manual).
                    bool changed = inText != origIn || outText != origOut;
                    if (!changed && hasRecord) continue;

                    days.Add(new { AttDate = attDate, Inpunch = inPunch, Outpunch = outPunch });
                }

                if (days.Count == 0)
                {
                    lblMessage.InnerText = "warning-> Nothing to save. No day is changed.";
                    return;
                }

                string json = JsonConvert.SerializeObject(new { EmpId = empId, CompanyId = companyId, Days = days });
                string response = PostBulkManualAttendance(json);

                int statusCode = 0;
                string apiMessage = "";
                try
                {
                    JObject jo = JObject.Parse(response);
                    statusCode = (int?)(jo["statusCode"] ?? jo["StatusCode"]) ?? 0;
                    apiMessage = (string)(jo["message"] ?? jo["Message"]) ?? "";
                }
                catch { }

                if (statusCode == 200)
                {
                    BindDays(); // reload so the just-saved In/Out and status come back up
                    lblMessage.InnerText = "success-> Successfully saved " + days.Count + " day(s) of manual attendance";
                }
                else if (statusCode == 207)
                {
                    // partial: some days saved, some failed. Reload shows what persisted,
                    // and the API message names the failing dates.
                    BindDays();
                    lblMessage.InnerText = "warning-> " + (apiMessage != "" ? apiMessage : "Some days could not be saved.");
                }
                else if (statusCode == 403)
                {
                    lblMessage.InnerText = "warning-> You have no access for this EmpCard !";
                }
                else
                {
                    lblMessage.InnerText = "error->" + (apiMessage != "" ? apiMessage : "Attendance API failed. " + Truncate(response, 200));
                }
            }
            catch (Exception ex)
            {
                lblMessage.InnerText = "error->" + ex.Message;
            }
        }

        // "9:05" / "09:05" / "09:05:00" -> "09:05:00"; null if invalid
        private static string NormalizeTime(string text)
        {
            TimeSpan ts;
            if (!TimeSpan.TryParse(text, CultureInfo.InvariantCulture, out ts)) return null;
            if (ts < TimeSpan.Zero || ts.TotalHours >= 24) return null;
            return ts.ToString(@"hh\:mm\:ss");
        }

        private static string Truncate(string s, int max)
        {
            if (string.IsNullOrEmpty(s)) return "";
            return s.Length <= max ? s : s.Substring(0, max) + "...";
        }

        private string PostBulkManualAttendance(string json)
        {
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            string requestUrl = ConfigurationManager.AppSettings["rootURLForAPI"] + BulkEndpoint;

            HttpWebRequest request = (HttpWebRequest)WebRequest.Create(requestUrl);
            request.Method = "POST";
            request.ContentType = "application/json";
            request.Timeout = 10 * 60 * 1000;          // a full month runs ~31 day-processes
            request.ReadWriteTimeout = 10 * 60 * 1000;

            // same token lookup as attendance.aspx PostManualAttendance
            string token = (Session["__UserToken__"] ?? Session["___token___"])?.ToString();
            if (!string.IsNullOrEmpty(token))
                request.Headers.Add("Authorization", "Bearer " + token);

            byte[] body = Encoding.UTF8.GetBytes(json);
            request.ContentLength = body.Length;
            using (Stream s = request.GetRequestStream())
                s.Write(body, 0, body.Length);

            try
            {
                using (HttpWebResponse resp = (HttpWebResponse)request.GetResponse())
                using (StreamReader reader = new StreamReader(resp.GetResponseStream()))
                    return reader.ReadToEnd();
            }
            catch (WebException ex)
            {
                if (ex.Response == null) throw;
                using (Stream stream = ex.Response.GetResponseStream())
                using (StreamReader reader = new StreamReader(stream ?? Stream.Null))
                {
                    string error = reader.ReadToEnd();
                    if (string.IsNullOrWhiteSpace(error))
                        error = "{\"statusCode\":" + (int)((HttpWebResponse)ex.Response).StatusCode + "}";
                    return error;
                }
            }
        }
    }
}
