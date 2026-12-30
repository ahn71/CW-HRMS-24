using Newtonsoft.Json.Linq;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Text.RegularExpressions;

namespace SigmaERP.hrms.Leave
{
    public class LeavePolicySlab
    {
        public string startDate { get; set; }   // MM-dd
        public string endDate { get; set; }     // MM-dd
        public string days { get; set; }
    }

    // A message that can be shown to the user as it is.
    public class LeaveSetupException : Exception
    {
        public LeaveSetupException(string message) : base(message) { }
    }

    // Data access of leaveTypeEntry.aspx.
    //   Leave_LeaveType           : master list of leave types (no primary key; a row is found by LeaveNameID + [Order])
    //   LeavePoliciesJoiningYears : leave days by joining date. LeaveTypeId = tblLeaveConfig.LeaveId and Policy is
    //                               { "<tblLeaveConfig.ShortName>": [ { id, startDate, endDate, days } ] }
    //                               which the API reads in LeaveRepository.getLeaveDaysJoiningYear.
    public class LeaveTypePolicyStore
    {
        private readonly string _connectionString;

        public LeaveTypePolicyStore(string connectionString)
        {
            _connectionString = connectionString;
        }

        #region Leave type

        public DataTable GetTypes()
        {
            return Fill(@"select t.LeaveName, t.LeaveNameID, t.LeaveShortName, t.[Order], isnull(t.IsActive, 0) as IsActive,
                    case when exists (select 1 from tblLeaveConfig c where c.ShortName = t.LeaveNameID) then 1 else 0 end as InUse
                from Leave_LeaveType t order by t.[Order], t.LeaveName");
        }

        public void AddType(string name, string code, string shortName, int order, bool isActive)
        {
            CheckType(ref name, ref code, ref shortName, order);
            InTransaction((con, tran) =>
            {
                if (Count(con, tran, "select count(*) from Leave_LeaveType with (updlock, holdlock) where LeaveNameID = @Code", P("@Code", code)) > 0)
                    throw new LeaveSetupException("Leave code '" + code + "' already exists.");

                Execute(con, tran, @"insert into Leave_LeaveType (LeaveName, LeaveNameID, LeaveShortName, [Order], IsActive)
                    values (@Name, @Code, @Short, @Order, @Active)",
                    P("@Name", name), P("@Code", code), P("@Short", shortName), P("@Order", order), P("@Active", isActive));
            });
        }

        public void UpdateType(string oldCode, int oldOrder, string name, string code, string shortName, int order, bool isActive)
        {
            CheckType(ref name, ref code, ref shortName, order);
            bool codeChanged = !string.Equals(oldCode, code, StringComparison.OrdinalIgnoreCase);
            InTransaction((con, tran) =>
            {
                if (codeChanged)
                {
                    if (IsTypeInUse(con, tran, oldCode))
                        throw new LeaveSetupException("Leave code can not be changed, it is used in Leave Configuration.");
                    if (Count(con, tran, "select count(*) from Leave_LeaveType with (updlock, holdlock) where LeaveNameID = @Code", P("@Code", code)) > 0)
                        throw new LeaveSetupException("Leave code '" + code + "' already exists.");
                }
                else if (order != oldOrder && Count(con, tran,
                    "select count(*) from Leave_LeaveType with (updlock, holdlock) where LeaveNameID = @Code and [Order] = @Order",
                    P("@Code", code), P("@Order", order)) > 0)
                    throw new LeaveSetupException("Leave code '" + code + "' already has a row with order " + order + ".");

                int rows = Execute(con, tran, @"update Leave_LeaveType set LeaveName = @Name, LeaveNameID = @Code, LeaveShortName = @Short,
                        [Order] = @Order, IsActive = @Active
                    where LeaveNameID = @OldCode and [Order] = @OldOrder",
                    P("@Name", name), P("@Code", code), P("@Short", shortName), P("@Order", order), P("@Active", isActive),
                    P("@OldCode", oldCode ?? ""), P("@OldOrder", oldOrder));
                CheckOneRow(rows);
            });
        }

        public void DeleteType(string code, int order)
        {
            InTransaction((con, tran) =>
            {
                if (IsTypeInUse(con, tran, code))
                    throw new LeaveSetupException("This leave type is used in Leave Configuration, so it can not be deleted. Make it inactive instead.");
                CheckOneRow(Execute(con, tran, "delete from Leave_LeaveType where LeaveNameID = @Code and [Order] = @Order",
                    P("@Code", code ?? ""), P("@Order", order)));
            });
        }

        private static void CheckType(ref string name, ref string code, ref string shortName, int order)
        {
            name = (name ?? "").Trim();
            code = (code ?? "").Trim().ToLowerInvariant();
            shortName = (shortName ?? "").Trim();
            if (name == "" || name.Length > 50) throw new LeaveSetupException("Leave name is required (maximum 50 characters).");
            // varchar column: other characters would be stored as '?'
            if (name.Any(c => c < 32 || c > 126)) throw new LeaveSetupException("Leave name must be in English.");
            if (!Regex.IsMatch(code, @"\A[a-z0-9/]{1,7}\z")) throw new LeaveSetupException("Leave code is required: maximum 7 letters, digits or '/', e.g. c/l.");
            if (!Regex.IsMatch(shortName, @"\A[A-Za-z0-9]{1,3}\z")) throw new LeaveSetupException("Short name is required: maximum 3 letters or digits, e.g. CL.");
            if (order < 1) throw new LeaveSetupException("Order must be 1 or more.");
        }

        private static bool IsTypeInUse(SqlConnection con, SqlTransaction tran, string code)
        {
            return Count(con, tran, "select count(*) from tblLeaveConfig where ShortName = @Code", P("@Code", code ?? "")) > 0;
        }

        #endregion

        #region Leave policy

        // leave types configured for the company (Leave > Configuration)
        public DataTable GetConfiguredLeaves(string companyId)
        {
            return Fill(@"select LeaveId, LeaveName, ShortName, LeaveDays from tblLeaveConfig
                where CompanyId = @CompanyId order by LeaveId", P("@CompanyId", companyId));
        }

        public DataTable GetPolicies(string companyId)
        {
            return Fill(@"select p.Id, p.LeaveTypeId, p.Policy, c.LeaveName, c.ShortName
                from LeavePoliciesJoiningYears p
                left join tblLeaveConfig c on c.LeaveId = p.LeaveTypeId and c.CompanyId = p.CompanyId
                where p.CompanyId = @CompanyId order by p.Id", P("@CompanyId", companyId));
        }

        // id = 0 adds, otherwise the slabs of that policy are replaced
        public void SavePolicy(string companyId, int id, int leaveTypeId, List<LeavePolicySlab> slabs)
        {
            JArray rows = CheckSlabs(slabs);
            InTransaction((con, tran) =>
            {
                if (id > 0)
                {
                    object current = Scalar(con, tran, "select LeaveTypeId from LeavePoliciesJoiningYears where Id = @Id and CompanyId = @CompanyId",
                        P("@Id", id), P("@CompanyId", companyId));
                    if (current == null || current == DBNull.Value) throw new LeaveSetupException("Policy not found. Please reload the page.");
                    leaveTypeId = Convert.ToInt32(current);
                }

                string shortName = Scalar(con, tran, "select ShortName from tblLeaveConfig where LeaveId = @LeaveId and CompanyId = @CompanyId",
                    P("@LeaveId", leaveTypeId), P("@CompanyId", companyId)) as string;
                if (string.IsNullOrWhiteSpace(shortName))
                    throw new LeaveSetupException("Please select a leave type that exists in Leave Configuration.");

                string json = new JObject(new JProperty(shortName, rows)).ToString();
                if (id > 0)
                {
                    CheckOneRow(Execute(con, tran, "update LeavePoliciesJoiningYears set Policy = @Policy where Id = @Id and CompanyId = @CompanyId",
                        P("@Policy", json), P("@Id", id), P("@CompanyId", companyId)));
                    return;
                }

                // the API reads only the first policy of a leave type
                if (Count(con, tran, @"select count(*) from LeavePoliciesJoiningYears with (updlock, holdlock)
                        where CompanyId = @CompanyId and LeaveTypeId = @LeaveId", P("@CompanyId", companyId), P("@LeaveId", leaveTypeId)) > 0)
                    throw new LeaveSetupException("This leave type already has a policy. Please edit that one.");
                Execute(con, tran, "insert into LeavePoliciesJoiningYears (CompanyId, LeaveTypeId, Policy) values (@CompanyId, @LeaveId, @Policy)",
                    P("@CompanyId", companyId), P("@LeaveId", leaveTypeId), P("@Policy", json));
            });
        }

        public void DeletePolicy(string companyId, int id)
        {
            InTransaction((con, tran) => CheckOneRow(Execute(con, tran,
                "delete from LeavePoliciesJoiningYears where Id = @Id and CompanyId = @CompanyId", P("@Id", id), P("@CompanyId", companyId))));
        }

        // Slabs as saved, not validated: old rows can hold dates like 06-31, which the user has to see to correct.
        public static List<LeavePolicySlab> ParsePolicy(string policy)
        {
            var list = new List<LeavePolicySlab>();
            if (string.IsNullOrWhiteSpace(policy)) return list;
            try
            {
                JProperty first = JObject.Parse(policy).Properties().FirstOrDefault();
                JArray rows = first == null ? null : first.Value as JArray;
                if (rows == null) return list;
                foreach (JObject r in rows.OfType<JObject>())
                    list.Add(new LeavePolicySlab
                    {
                        startDate = Convert.ToString(r["startDate"]),
                        endDate = Convert.ToString(r["endDate"]),
                        days = Convert.ToString(r["days"])
                    });
            }
            catch (Newtonsoft.Json.JsonException) { }
            return list;
        }

        private static JArray CheckSlabs(List<LeavePolicySlab> slabs)
        {
            if (slabs == null || slabs.Count == 0) throw new LeaveSetupException("Please add at least one date range.");

            var parsed = slabs.Select((s, i) =>
            {
                DateTime from, to; int days;
                if (s == null || !TryMonthDay(s.startDate, out from) || !TryMonthDay(s.endDate, out to))
                    throw new LeaveSetupException("Row " + (i + 1) + ": please give a valid start and end date. (29 Feb is not allowed, use 28 Feb.)");
                if (from > to) throw new LeaveSetupException("Row " + (i + 1) + ": start date can not be after end date.");
                if (!int.TryParse(s.days, NumberStyles.None, CultureInfo.InvariantCulture, out days) || days > 365)
                    throw new LeaveSetupException("Row " + (i + 1) + ": days must be a whole number from 0 to 365.");
                return new { from, to, days };
            }).OrderBy(x => x.from).ToList();

            for (int i = 1; i < parsed.Count; i++)
                if (parsed[i].from <= parsed[i - 1].to)
                    throw new LeaveSetupException("Date ranges overlap: " + Text(parsed[i - 1].from) + " - " + Text(parsed[i - 1].to)
                        + " and " + Text(parsed[i].from) + " - " + Text(parsed[i].to) + ".");

            return new JArray(parsed.Select((x, i) => new JObject(
                new JProperty("id", i + 1),
                new JProperty("startDate", x.from.ToString("MM-dd", CultureInfo.InvariantCulture)),
                new JProperty("endDate", x.to.ToString("MM-dd", CultureInfo.InvariantCulture)),
                new JProperty("days", x.days))));
        }

        // The API puts the joining year before MM-dd, so a date must exist in every year: checked with a non leap year.
        private static bool TryMonthDay(string s, out DateTime date)
        {
            return DateTime.TryParseExact("2001-" + (s ?? "").Trim(), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out date);
        }

        private static string Text(DateTime d)
        {
            return d.ToString("dd MMM", CultureInfo.InvariantCulture);
        }

        #endregion

        #region Helpers

        private static SqlParameter P(string name, object value)
        {
            return new SqlParameter(name, value);
        }

        private static void CheckOneRow(int rows)
        {
            if (rows == 0) throw new LeaveSetupException("Record not found. Please reload the page.");
            if (rows > 1) throw new LeaveSetupException("More than one record matches, nothing was changed.");
        }

        private DataTable Fill(string query, params SqlParameter[] parameters)
        {
            DataTable dt = new DataTable();
            using (SqlConnection con = new SqlConnection(_connectionString))
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.AddRange(parameters);
                new SqlDataAdapter(cmd).Fill(dt);
            }
            return dt;
        }

        // any exception rolls everything back
        private void InTransaction(Action<SqlConnection, SqlTransaction> work)
        {
            using (SqlConnection con = new SqlConnection(_connectionString))
            {
                con.Open();
                using (SqlTransaction tran = con.BeginTransaction())
                {
                    work(con, tran);
                    tran.Commit();
                }
            }
        }

        private static int Execute(SqlConnection con, SqlTransaction tran, string query, params SqlParameter[] parameters)
        {
            using (SqlCommand cmd = new SqlCommand(query, con, tran))
            {
                cmd.Parameters.AddRange(parameters);
                return cmd.ExecuteNonQuery();
            }
        }

        private static object Scalar(SqlConnection con, SqlTransaction tran, string query, params SqlParameter[] parameters)
        {
            using (SqlCommand cmd = new SqlCommand(query, con, tran))
            {
                cmd.Parameters.AddRange(parameters);
                return cmd.ExecuteScalar();
            }
        }

        private static int Count(SqlConnection con, SqlTransaction tran, string query, params SqlParameter[] parameters)
        {
            return Convert.ToInt32(Scalar(con, tran, query, parameters));
        }

        #endregion
    }
}
