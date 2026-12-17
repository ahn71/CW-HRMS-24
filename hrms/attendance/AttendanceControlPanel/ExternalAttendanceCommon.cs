using SigmaERP.classes;
using SigmaERP.hrms.BLL;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web;

namespace SigmaERP.hrms.attendance.AttendanceControlPanel
{
    // Shared by External Attendance Approval and External Attendance Report.
    // tblAttExternalPunchRecords.status : 0 pending, 1 approved, 2 rejected, 3 deleted.
    // Only status 1 (or NULL, rows older than the column) is counted by attendance processing.
    public static class ExternalAttendanceCommon
    {
        public const short StatusPending = 0;
        public const short StatusApproved = 1;
        public const short StatusRejected = 2;

        public const string ApprovalModuleUrl = "external-attendance-approval";
        public const string ReportModuleUrl = "external-attendance-report";

        public static HttpCookie UserCookie
        {
            get { return HttpContext.Current.Request.Cookies["userInfo"]; }
        }

        public static string CompanyId
        {
            get
            {
                HttpCookie c = UserCookie;
                return c == null || c["__CompanyId__"] == null ? "" : c["__CompanyId__"];
            }
        }

        public static int UserId
        {
            get
            {
                int id;
                HttpCookie c = UserCookie;
                if (c != null && int.TryParse(c["__getUserId__"], out id) && id > 0) return id;
                var s = HttpContext.Current.Session;
                if (s != null && s["__GetUID__"] != null && int.TryParse(s["__GetUID__"].ToString(), out id)) return id;
                return 0;
            }
        }

        // Is permission <permissionName> of module <moduleUrl> (under Attendance) given to the logged-in user?
        // Permission ids come from IDENTITY, so they are looked up by name instead of being hard-coded.
        public static bool HasPermission(string moduleUrl, string permissionName)
        {
            var session = HttpContext.Current.Session;
            if (session == null || session["__ActualPermission__"] == null) return false;

            HashSet<int> mine = new HashSet<int>();
            foreach (string part in session["__ActualPermission__"].ToString().Trim('[', ']', ' ').Split(','))
            {
                int id;
                if (int.TryParse(part.Trim(), out id)) mine.Add(id);
            }
            if (mine.Count == 0) return false;

            const string query = @"select p.UserPermId
                from userPermission p
                inner join userModules m on p.ModuleID = m.ModuleID
                inner join userModules pm on m.ParentID = pm.ModuleID and pm.Url = N'attendance'
                where m.Url = @Url and p.PermissionName = @Name and isnull(p.IsActive, 1) = 1";
            try
            {
                using (SqlConnection con = new SqlConnection(Glory.getConnectionString()))
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.AddWithValue("@Url", moduleUrl);
                    cmd.Parameters.AddWithValue("@Name", permissionName);
                    con.Open();
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                            if (mine.Contains(Convert.ToInt32(r[0]))) return true;
                    }
                }
            }
            catch { }
            return false;
        }

        public static bool TryParseRange(string fromDate, string toDate, out DateTime from, out DateTime to, out string error)
        {
            error = null;
            to = DateTime.MinValue;
            if (!DateTime.TryParseExact(fromDate, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out from)
                || !DateTime.TryParseExact(toDate, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out to))
                error = "Please select a valid From Date and To Date.";
            else if (from > to)
                error = "From Date can not be greater than To Date.";
            else if ((to - from).TotalDays > 366)
                error = "Please select a date range of one year or less.";
            return error == null;
        }

        // "12,15,x,15" -> [12,15]
        public static List<int> ParseIds(string ids)
        {
            var list = new List<int>();
            if (string.IsNullOrWhiteSpace(ids)) return list;
            foreach (string part in ids.Split(','))
            {
                int id;
                if (int.TryParse(part.Trim(), out id) && id > 0 && !list.Contains(id)) list.Add(id);
            }
            return list;
        }

        public static DataTable Fill(string query, Action<SqlParameterCollection> addParams)
        {
            DataTable dt = new DataTable();
            using (SqlConnection con = new SqlConnection(Glory.getConnectionString()))
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.CommandTimeout = 120;
                addParams(cmd.Parameters);
                new SqlDataAdapter(cmd).Fill(dt);
            }
            return dt;
        }

        // the user's data access level ("" when All), written against Personnel_EmpCurrentStatus cs
        public static string AccessCondition()
        {
            return AccessControl.getEmpAccessCondition("cs.EmpId");
        }

        // App punches carry "Area: Head Office (12 m from center, radius 100 m)" in AdditionalInfo
        public static string AreaName(string additionalInfo)
        {
            string s = (additionalInfo ?? "").Trim();
            if (s.StartsWith("Area:", StringComparison.OrdinalIgnoreCase))
            {
                s = s.Substring(5).Trim();
                int p = s.IndexOf(" (", StringComparison.Ordinal);
                if (p > 0) s = s.Substring(0, p).Trim();
            }
            return s;
        }

        public static object Location(DataRow r)
        {
            if (r == null) return null;
            string lat = Str(r, "latitude"), lng = Str(r, "longlitude"), info = Str(r, "AdditionalInfo");
            if (lat == "" && lng == "" && info == "") return null;
            return new { area = AreaName(info), info = info, lat = lat, lng = lng };
        }

        public static string Str(DataRow r, string col)
        {
            return r.Table.Columns.Contains(col) && r[col] != DBNull.Value ? r[col].ToString().Trim() : "";
        }

        public static string Time(object v)
        {
            return v == null || v == DBNull.Value ? "" : Convert.ToDateTime(v).ToString("hh:mm:ss tt", CultureInfo.InvariantCulture);
        }

        public static string Date(object v)
        {
            return v == null || v == DBNull.Value ? "" : Convert.ToDateTime(v).ToString("dd-MMM-yyyy", CultureInfo.InvariantCulture);
        }

        public static string DateTimeText(object v)
        {
            return v == null || v == DBNull.Value ? "" : Convert.ToDateTime(v).ToString("dd-MMM-yyyy hh:mm tt", CultureInfo.InvariantCulture);
        }

        // In = earliest punch that is not marked OUT; Out = latest punch marked OUT
        // (a day with punches but none marked OUT and more than one punch: the last one is taken as Out)
        public static void InOut(List<DataRow> punches, out DataRow inRow, out DataRow outRow)
        {
            var ordered = punches.OrderBy(p => Convert.ToDateTime(p["PunchTime"])).ToList();
            inRow = ordered.FirstOrDefault(p => !IsOut(p));
            outRow = ordered.LastOrDefault(IsOut);
            if (outRow == null && inRow != null && ordered.Count > 1 && !ordered.Any(p => Str(p, "State") == "IN"))
            {
                outRow = ordered.Last();
                if (outRow == inRow) outRow = null;
            }
        }

        private static bool IsOut(DataRow p)
        {
            return string.Equals(Str(p, "State"), "OUT", StringComparison.OrdinalIgnoreCase);
        }
    }
}
