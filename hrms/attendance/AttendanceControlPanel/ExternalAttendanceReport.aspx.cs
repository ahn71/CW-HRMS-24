using adviitRuntimeScripting;
using SigmaERP.classes;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using C = SigmaERP.hrms.attendance.AttendanceControlPanel.ExternalAttendanceCommon;

namespace SigmaERP.hrms.attendance.AttendanceControlPanel
{
    // Attendance -> External Attendance Report (?type=approved | ?type=rejected)
    // External punches approved / rejected on External Attendance Approval, one row per employee, day and decision,
    // with who decided and when.
    public partial class ExternalAttendanceReport : Page
    {
        protected string ReportType = "approved";
        protected string CompanyName = "";
        protected bool CanSeeApproval;

        protected void Page_Load(object sender, EventArgs e)
        {
            sqlDB.connectionString = Glory.getConnectionString();
            sqlDB.connectDB();

            HttpCookie getCookies = Request.Cookies["userInfo"];
            if (getCookies == null)
            {
                Response.Redirect(Routing.defualtUrl);
                return;
            }

            ReportType = string.Equals(Request.QueryString["type"], "rejected", StringComparison.OrdinalIgnoreCase) ? "rejected" : "approved";
            CompanyName = getCookies["__CompanyName__"] ?? "";
            CanSeeApproval = PermissionManager.IsUrlAllowed("attendance/" + C.ApprovalModuleUrl);

            if (!IsPostBack)
            {
                classes.commonTask.loadDepartmentListByCompanyWithAll(ddlDepartment, getCookies["__CompanyId__"].ToString());
                txtFromDate.Text = new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1).ToString("yyyy-MM-dd");
                txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            }
        }

        // type: approved | rejected. dateBy: punch (punch date) | action (approve / reject date).
        // pageSize 0 = every row (Excel / Print), at most 20000.
        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetReport(string type, string dateBy, string dptId, string fromDate, string toDate, string search, int page, int pageSize)
        {
            if (C.UserCookie == null) return new { success = false, message = "Session expired. Please login again." };

            DateTime from, to; string error;
            if (!C.TryParseRange(fromDate, toDate, out from, out to, out error)) return new { success = false, message = error };

            short status = string.Equals(type, "rejected", StringComparison.OrdinalIgnoreCase) ? C.StatusRejected : C.StatusApproved;
            string dateCol = string.Equals(dateBy, "action", StringComparison.OrdinalIgnoreCase) ? "a.ApprovedAt" : "a.PunchTime";
            bool all = pageSize == 0;
            if (all) { page = 1; pageSize = 20000; }
            if (page < 1) page = 1;
            if (pageSize < 1 || pageSize > 20000) pageSize = 50;
            bool byDpt = !string.IsNullOrEmpty(dptId) && dptId != "0";
            bool bySearch = !string.IsNullOrWhiteSpace(search);

            // punches of this report (same filter for the summary rows and for their punch details)
            string baseWhere = @"from tblAttExternalPunchRecords a
                inner join Personnel_EmpCurrentStatus cs on a.EmpId = cs.EmpId and cs.IsActive = 1
                where a.status = @Status and a.PunchSource = 'App' and a.ApprovedBy is not null and cs.CompanyId = @CompanyId
                    and " + dateCol + " >= @FromDate and " + dateCol + " < @ToDate" + C.AccessCondition()
                + (byDpt ? " and cs.DptId = @DptId" : "");

            string query = @";with g as (
                    select a.EmpId, cast(a.PunchTime as date) as PunchDate, a.ApprovedBy, a.ApprovedAt, count(*) as PunchCount
                    " + baseWhere + @"
                    group by a.EmpId, cast(a.PunchTime as date), a.ApprovedBy, a.ApprovedAt
                ),
                f as (
                    select g.*, ei.EmpName, ei.EmpProximityNo, ei.EmpCardNo, dpt.DptName, dsg.DsgName,
                        isnull(nullif(ltrim(rtrim(isnull(u.FirstName, '') + ' ' + isnull(u.LastName, ''))), ''), u.UserName) as ActionByName,
                        u.UserName as ActionByUser
                    from g
                    inner join Personnel_EmployeeInfo ei on g.EmpId = ei.EmpId
                    inner join Personnel_EmpCurrentStatus cs on g.EmpId = cs.EmpId and cs.IsActive = 1
                    left join HRD_Department dpt on cs.DptId = dpt.DptId
                    left join HRD_Designation dsg on cs.DsgId = dsg.DsgId
                    left join users u on g.ApprovedBy = u.UserId
                    where 1 = 1" + (bySearch ? @" and (ei.EmpName like @Search or ei.EmpProximityNo like @Search or ei.EmpCardNo like @Search
                        or dpt.DptName like @Search or dsg.DsgName like @Search or u.UserName like @Search
                        or u.FirstName like @Search or u.LastName like @Search)" : "") + @"
                )
                select f.*, count(*) over() as TotalRows, sum(f.PunchCount) over() as TotalPunches,
                    (select count(distinct EmpId) from f) as TotalEmployees,
                    (select count(distinct ApprovedBy) from f) as TotalApprovers
                from f
                order by f.ApprovedAt desc, f.PunchDate desc, f.EmpName
                offset @Skip rows fetch next @Take rows only";

            Action<System.Data.SqlClient.SqlParameterCollection> common = p =>
            {
                p.AddWithValue("@Status", status);
                p.AddWithValue("@CompanyId", C.CompanyId);
                p.AddWithValue("@FromDate", from);
                p.AddWithValue("@ToDate", to.AddDays(1));
                if (byDpt) p.AddWithValue("@DptId", dptId);
            };

            DataTable groups, punches = null;
            try
            {
                groups = C.Fill(query, p =>
                {
                    common(p);
                    if (bySearch) p.AddWithValue("@Search", "%" + search.Trim() + "%");
                    p.AddWithValue("@Skip", (page - 1) * pageSize);
                    p.AddWithValue("@Take", pageSize);
                });

                if (groups.Rows.Count > 0)
                {
                    // on a normal page only the employees shown; for Excel / Print everything in the filter
                    var empIds = groups.Rows.Cast<DataRow>().Select(r => r["EmpId"].ToString()).Distinct().ToList();
                    bool limitEmps = !all && empIds.Count <= 1000;
                    string empFilter = limitEmps ? " and a.EmpId in (" + string.Join(",", empIds.Select((x, i) => "@E" + i)) + ")" : "";
                    punches = C.Fill(@"select a.ID, a.EmpId, a.PunchTime, a.ApprovedBy, a.ApprovedAt,
                            upper(ltrim(rtrim(isnull(a.State, '')))) as State, a.PunchSource, a.latitude, a.longlitude, a.AdditionalInfo, a.Note
                        " + baseWhere + empFilter + " order by a.PunchTime", p =>
                    {
                        common(p);
                        if (limitEmps) for (int i = 0; i < empIds.Count; i++) p.AddWithValue("@E" + i, empIds[i]);
                    });
                }
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }

            var byKey = new Dictionary<string, List<DataRow>>();
            if (punches != null)
                foreach (DataRow r in punches.Rows)
                {
                    string key = Key(r["EmpId"], Convert.ToDateTime(r["PunchTime"]).Date, r["ApprovedBy"], r["ApprovedAt"]);
                    List<DataRow> list;
                    if (!byKey.TryGetValue(key, out list)) byKey[key] = list = new List<DataRow>();
                    list.Add(r);
                }

            var rows = new List<object>();
            foreach (DataRow g in groups.Rows)
            {
                DateTime day = Convert.ToDateTime(g["PunchDate"]);
                List<DataRow> list;
                if (!byKey.TryGetValue(Key(g["EmpId"], day, g["ApprovedBy"], g["ApprovedAt"]), out list)) list = new List<DataRow>();
                DataRow inRow, outRow;
                C.InOut(list, out inRow, out outRow);

                rows.Add(new
                {
                    empName = C.Str(g, "EmpName"),
                    proximityNo = C.Str(g, "EmpProximityNo"),
                    cardNo = C.Str(g, "EmpCardNo"),
                    dptName = C.Str(g, "DptName"),
                    dsgName = C.Str(g, "DsgName"),
                    punchDate = C.Date(day),
                    inTime = inRow == null ? "" : C.Time(inRow["PunchTime"]),
                    outTime = outRow == null ? "" : C.Time(outRow["PunchTime"]),
                    inLocation = C.Location(inRow),
                    outLocation = C.Location(outRow),
                    punchCount = Convert.ToInt32(g["PunchCount"]),
                    actionBy = C.Str(g, "ActionByName"),
                    actionByUser = C.Str(g, "ActionByUser"),
                    actionAt = C.DateTimeText(g["ApprovedAt"]),
                    punches = list.Select(r => new
                    {
                        time = C.Time(r["PunchTime"]),
                        state = C.Str(r, "State"),
                        source = C.Str(r, "PunchSource"),
                        note = C.Str(r, "Note"),
                        location = C.Location(r)
                    }).ToList()
                });
            }

            DataRow first = groups.Rows.Count > 0 ? groups.Rows[0] : null;
            return new
            {
                success = true,
                page = page,
                pageSize = pageSize,
                total = first == null ? 0 : Convert.ToInt32(first["TotalRows"]),
                totalPunches = first == null ? 0 : Convert.ToInt32(first["TotalPunches"]),
                totalEmployees = first == null ? 0 : Convert.ToInt32(first["TotalEmployees"]),
                totalApprovers = first == null ? 0 : Convert.ToInt32(first["TotalApprovers"]),
                rows = rows
            };
        }

        private static string Key(object empId, DateTime day, object by, object at)
        {
            string atText = at == null || at == DBNull.Value ? "" : Convert.ToDateTime(at).ToString("yyyyMMddHHmmssfffffff");
            return empId + "|" + day.ToString("yyyyMMdd") + "|" + by + "|" + atText;
        }
    }
}
