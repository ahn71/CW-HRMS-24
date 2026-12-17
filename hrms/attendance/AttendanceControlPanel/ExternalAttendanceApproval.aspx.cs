using adviitRuntimeScripting;
using SigmaERP.classes;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using C = SigmaERP.hrms.attendance.AttendanceControlPanel.ExternalAttendanceCommon;

namespace SigmaERP.hrms.attendance.AttendanceControlPanel
{
    // Attendance -> External Attendance Approval
    // Lists pending (status 0) punches of tblAttExternalPunchRecords, one row per employee per day.
    // Approve sets status 1 (counted by attendance processing), Reject sets status 2;
    // both record ApprovedBy / ApprovedAt.
    public partial class ExternalAttendanceApproval : Page
    {
        protected bool CanApprove;
        protected bool CanReject;
        protected bool CanSeeReport;

        // company sent to the attendance process API (as Attendance Process 2.0 does), cookie as fallback
        protected string ApiCompanyId
        {
            get
            {
                string s = Convert.ToString(Session["__GetCompanyId__"]);
                return string.IsNullOrWhiteSpace(s) ? C.CompanyId : s;
            }
        }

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

            CanApprove = C.HasPermission(C.ApprovalModuleUrl, "Approve");
            CanReject = C.HasPermission(C.ApprovalModuleUrl, "Reject");
            CanSeeReport = PermissionManager.IsUrlAllowed("attendance/" + C.ReportModuleUrl);

            if (!IsPostBack)
            {
                classes.commonTask.loadDepartmentListByCompanyWithAll(ddlDepartment, getCookies["__CompanyId__"].ToString());
                txtFromDate.Text = DateTime.Today.AddDays(-30).ToString("yyyy-MM-dd");
                txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            }
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetPending(string dptId, string fromDate, string toDate, string search, int page, int pageSize)
        {
            if (C.UserCookie == null) return new { success = false, message = "Session expired. Please login again." };

            DateTime from, to; string error;
            if (!C.TryParseRange(fromDate, toDate, out from, out to, out error)) return new { success = false, message = error };
            if (page < 1) page = 1;
            if (pageSize < 1 || pageSize > 500) pageSize = 50;
            bool byDpt = !string.IsNullOrEmpty(dptId) && dptId != "0";
            bool bySearch = !string.IsNullOrWhiteSpace(search);

            string filtered = @"select a.EmpId, cast(a.PunchTime as date) as PunchDate, count(*) as PunchCount, min(a.PunchTime) as FirstPunch
                from tblAttExternalPunchRecords a
                inner join Personnel_EmpCurrentStatus cs on a.EmpId = cs.EmpId and cs.IsActive = 1
                where a.status = 0 and a.PunchSource = 'App' and cs.CompanyId = @CompanyId
                    and a.PunchTime >= @FromDate and a.PunchTime < @ToDate" + C.AccessCondition()
                + (byDpt ? " and cs.DptId = @DptId" : "") + @"
                group by a.EmpId, cast(a.PunchTime as date)";

            string query = @";with g as (" + filtered + @"),
                f as (
                    select g.*, ei.EmpName, ei.EmpProximityNo, ei.EmpCardNo, dpt.DptName, dsg.DsgName
                    from g
                    inner join Personnel_EmployeeInfo ei on g.EmpId = ei.EmpId
                    inner join Personnel_EmpCurrentStatus cs on g.EmpId = cs.EmpId and cs.IsActive = 1
                    left join HRD_Department dpt on cs.DptId = dpt.DptId
                    left join HRD_Designation dsg on cs.DsgId = dsg.DsgId
                    where 1 = 1" + (bySearch ? @" and (ei.EmpName like @Search or ei.EmpProximityNo like @Search or ei.EmpCardNo like @Search
                        or dpt.DptName like @Search or dsg.DsgName like @Search)" : "") + @"
                )
                select f.*, count(*) over() as TotalRows, sum(f.PunchCount) over() as TotalPunches,
                    (select count(distinct EmpId) from f) as TotalEmployees
                from f
                order by f.PunchDate desc, f.FirstPunch desc
                offset @Skip rows fetch next @Take rows only";

            DataTable groups, punches = null, today;
            try
            {
                groups = C.Fill(query, p =>
                {
                    p.AddWithValue("@CompanyId", C.CompanyId);
                    p.AddWithValue("@FromDate", from);
                    p.AddWithValue("@ToDate", to.AddDays(1));
                    if (byDpt) p.AddWithValue("@DptId", dptId);
                    if (bySearch) p.AddWithValue("@Search", "%" + search.Trim() + "%");
                    p.AddWithValue("@Skip", (page - 1) * pageSize);
                    p.AddWithValue("@Take", pageSize);
                });

                // every pending punch of the employees / days on this page
                if (groups.Rows.Count > 0)
                {
                    var empIds = groups.Rows.Cast<DataRow>().Select(r => r["EmpId"].ToString()).Distinct().ToList();
                    DateTime minDay = groups.Rows.Cast<DataRow>().Min(r => Convert.ToDateTime(r["PunchDate"]));
                    DateTime maxDay = groups.Rows.Cast<DataRow>().Max(r => Convert.ToDateTime(r["PunchDate"]));
                    string inList = string.Join(",", empIds.Select((x, i) => "@E" + i));
                    punches = C.Fill(@"select a.ID, a.EmpId, a.PunchTime, upper(ltrim(rtrim(isnull(a.State, '')))) as State,
                            a.PunchSource, a.latitude, a.longlitude, a.AdditionalInfo, a.Note
                        from tblAttExternalPunchRecords a
                        where a.status = 0 and a.PunchSource = 'App' and a.EmpId in (" + inList + @")
                            and a.PunchTime >= @DayFrom and a.PunchTime < @DayTo
                        order by a.PunchTime", p =>
                    {
                        for (int i = 0; i < empIds.Count; i++) p.AddWithValue("@E" + i, empIds[i]);
                        p.AddWithValue("@DayFrom", minDay);
                        p.AddWithValue("@DayTo", maxDay.AddDays(1));
                    });
                }

                // today's decisions (any approver) inside the user's data access
                today = C.Fill(@"select sum(case when a.status = 1 then 1 else 0 end) as Approved,
                        sum(case when a.status = 2 then 1 else 0 end) as Rejected
                    from tblAttExternalPunchRecords a
                    inner join Personnel_EmpCurrentStatus cs on a.EmpId = cs.EmpId and cs.IsActive = 1
                    where a.status in (1, 2) and a.PunchSource = 'App' and a.ApprovedBy is not null and cs.CompanyId = @CompanyId
                        and a.ApprovedAt >= @Today and a.ApprovedAt < @Tomorrow" + C.AccessCondition(), p =>
                {
                    p.AddWithValue("@CompanyId", C.CompanyId);
                    p.AddWithValue("@Today", DateTime.Today);
                    p.AddWithValue("@Tomorrow", DateTime.Today.AddDays(1));
                });
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }

            var byKey = new Dictionary<string, List<DataRow>>();
            if (punches != null)
                foreach (DataRow r in punches.Rows)
                {
                    string key = r["EmpId"] + "|" + Convert.ToDateTime(r["PunchTime"]).Date.ToString("yyyyMMdd");
                    List<DataRow> list;
                    if (!byKey.TryGetValue(key, out list)) byKey[key] = list = new List<DataRow>();
                    list.Add(r);
                }

            var rows = new List<object>();
            foreach (DataRow g in groups.Rows)
            {
                DateTime day = Convert.ToDateTime(g["PunchDate"]);
                List<DataRow> list;
                if (!byKey.TryGetValue(g["EmpId"] + "|" + day.ToString("yyyyMMdd"), out list)) list = new List<DataRow>();
                DataRow inRow, outRow;
                C.InOut(list, out inRow, out outRow);

                rows.Add(new
                {
                    empId = g["EmpId"].ToString(),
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
                    ids = string.Join(",", list.Select(r => r["ID"].ToString())),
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
            DataRow t = today.Rows.Count > 0 ? today.Rows[0] : null;
            return new
            {
                success = true,
                page = page,
                pageSize = pageSize,
                total = first == null ? 0 : Convert.ToInt32(first["TotalRows"]),
                totalPunches = first == null ? 0 : Convert.ToInt32(first["TotalPunches"]),
                totalEmployees = first == null ? 0 : Convert.ToInt32(first["TotalEmployees"]),
                approvedToday = t == null || t["Approved"] == DBNull.Value ? 0 : Convert.ToInt32(t["Approved"]),
                rejectedToday = t == null || t["Rejected"] == DBNull.Value ? 0 : Convert.ToInt32(t["Rejected"]),
                rows = rows
            };
        }

        // action: 1 approve, 2 reject. ids: punch IDs (comma separated) shown on the page.
        // Only punches that are still pending, of the user's company and data access, are changed.
        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object Decide(string ids, int action)
        {
            if (C.UserCookie == null) return new { success = false, message = "Session expired. Please login again." };
            if (action != C.StatusApproved && action != C.StatusRejected) return new { success = false, message = "Invalid action." };

            bool approve = action == C.StatusApproved;
            if (!C.HasPermission(C.ApprovalModuleUrl, approve ? "Approve" : "Reject"))
                return new { success = false, message = "You don't have permission to " + (approve ? "approve" : "reject") + " external attendance." };

            int userId = C.UserId;
            if (userId <= 0) return new { success = false, message = "Session expired. Please login again." };

            List<int> idList = C.ParseIds(ids);
            if (idList.Count == 0) return new { success = false, message = "Please select at least one record." };
            if (idList.Count > 5000) return new { success = false, message = "Please select 5000 punches or fewer at a time." };

            // status changes in tblAttExternalPunchRecords; the employees / days that changed are returned
            // so the page can run attendance processing for them (approve only)
            string query = @"declare @Changed table (ID int primary key);
                update a set a.status = @Status, a.ApprovedBy = @UserId, a.ApprovedAt = getdate()
                output inserted.ID into @Changed
                from tblAttExternalPunchRecords a
                inner join Personnel_EmpCurrentStatus cs on a.EmpId = cs.EmpId and cs.IsActive = 1
                where a.status = 0 and a.PunchSource = 'App' and cs.CompanyId = @CompanyId
                    and a.ID in (" + string.Join(",", idList) + ")" + C.AccessCondition() + @";
                select count(*) as Changed from @Changed;
                select distinct x.EmpId, cast(x.PunchTime as date) as PunchDate
                from tblAttExternalPunchRecords x inner join @Changed c on x.ID = c.ID
                where x.PunchTime is not null;";
            DataSet ds = new DataSet();
            try
            {
                using (SqlConnection con = new SqlConnection(Glory.getConnectionString()))
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.CommandTimeout = 120;
                    cmd.Parameters.AddWithValue("@Status", (short)action);
                    cmd.Parameters.AddWithValue("@UserId", userId);
                    cmd.Parameters.AddWithValue("@CompanyId", C.CompanyId);
                    new SqlDataAdapter(cmd).Fill(ds);
                }
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }

            int changed = ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0 ? Convert.ToInt32(ds.Tables[0].Rows[0][0]) : 0;
            if (changed == 0)
                return new { success = false, message = "Nothing changed: these punches were already approved / rejected by someone else." };

            // one entry per day: { date: "yyyy-MM-dd", empIds: [...] }, oldest day first
            var process = new List<object>();
            if (approve && ds.Tables.Count > 1)
                foreach (var day in ds.Tables[1].Rows.Cast<DataRow>()
                             .GroupBy(r => Convert.ToDateTime(r["PunchDate"]).Date)
                             .OrderBy(g => g.Key))
                    process.Add(new
                    {
                        date = day.Key.ToString("yyyy-MM-dd"),
                        empIds = day.Select(r => r["EmpId"].ToString()).Distinct().ToList()
                    });

            return new
            {
                success = true,
                changed = changed,
                process = process,
                message = changed + " punch" + (changed == 1 ? "" : "es") + (approve ? " approved." : " rejected.")
            };
        }
    }
}
