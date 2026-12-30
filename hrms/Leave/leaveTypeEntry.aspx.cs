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

namespace SigmaERP.hrms.Leave
{
    // Leave -> Leave Type & Policy : CRUD of Leave_LeaveType and LeavePoliciesJoiningYears
    public partial class leaveTypeEntry : Page
    {
        private const string ModuleUrl = "leave-type-entry";

        protected bool CanAdd;
        protected bool CanUpdate;
        protected bool CanDelete;

        protected void Page_Load(object sender, EventArgs e)
        {
            HashSet<string> mine = MyPermissions();
            if (CompanyId == "" || !mine.Contains("View"))
            {
                Response.Redirect(Routing.defualtUrl);
                return;
            }
            CanAdd = mine.Contains("Add");
            CanUpdate = mine.Contains("Update");
            CanDelete = mine.Contains("Delete");
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetAll()
        {
            object types = null, leaves = null, policies = null;
            string error = Run("View", store =>
            {
                types = store.GetTypes().Rows.Cast<DataRow>().Select(r => new
                {
                    name = r["LeaveName"].ToString(),
                    code = r["LeaveNameID"].ToString(),
                    shortName = r["LeaveShortName"].ToString(),
                    order = Convert.ToInt32(r["Order"]),
                    isActive = Convert.ToBoolean(r["IsActive"]),
                    inUse = Convert.ToInt32(r["InUse"]) == 1
                }).ToList();
                leaves = store.GetConfiguredLeaves(CompanyId).Rows.Cast<DataRow>().Select(r => new
                {
                    id = Convert.ToInt32(r["LeaveId"]),
                    name = r["LeaveName"].ToString(),
                    code = r["ShortName"].ToString(),
                    days = r["LeaveDays"].ToString()
                }).ToList();
                policies = store.GetPolicies(CompanyId).Rows.Cast<DataRow>().Select(r => new
                {
                    id = Convert.ToInt32(r["Id"]),
                    leaveTypeId = r["LeaveTypeId"] == DBNull.Value ? 0 : Convert.ToInt32(r["LeaveTypeId"]),
                    name = r["LeaveName"].ToString(),
                    code = r["ShortName"].ToString(),
                    slabs = LeaveTypePolicyStore.ParsePolicy(r["Policy"].ToString())
                }).ToList();
            });
            return new { success = error == null, message = error, types, leaves, policies };
        }

        // oldCode empty = new leave type
        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object SaveType(string oldCode, int oldOrder, string name, string code, string shortName, int order, bool isActive)
        {
            bool isNew = string.IsNullOrEmpty(oldCode);
            return Result(Run(isNew ? "Add" : "Update", store =>
            {
                if (isNew) store.AddType(name, code, shortName, order, isActive);
                else store.UpdateType(oldCode, oldOrder, name, code, shortName, order, isActive);
            }), isNew ? "Leave type saved." : "Leave type updated.");
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object DeleteType(string code, int order)
        {
            return Result(Run("Delete", store => store.DeleteType(code, order)), "Leave type deleted.");
        }

        // id 0 = new policy
        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object SavePolicy(int id, int leaveTypeId, List<LeavePolicySlab> slabs)
        {
            return Result(Run(id > 0 ? "Update" : "Add", store => store.SavePolicy(CompanyId, id, leaveTypeId, slabs)),
                id > 0 ? "Leave policy updated." : "Leave policy saved.");
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object DeletePolicy(int id)
        {
            return Result(Run("Delete", store => store.DeletePolicy(CompanyId, id)), "Leave policy deleted.");
        }

        private static object Result(string error, string okMessage)
        {
            return new { success = error == null, message = error ?? okMessage };
        }

        // Checks the permission, runs the work, returns the error message (null = ok)
        private static string Run(string permission, Action<LeaveTypePolicyStore> work)
        {
            if (CompanyId == "" || HttpContext.Current.Session["__ActualPermission__"] == null)
                return "Session expired. Please login again.";
            try
            {
                if (!MyPermissions().Contains(permission)) return "You do not have the '" + permission + "' permission.";
                work(new LeaveTypePolicyStore(Glory.getConnectionString()));
                return null;
            }
            catch (LeaveSetupException ex)
            {
                return ex.Message;
            }
            catch (SqlException)
            {
                return "Database error, nothing was saved. Please try again.";
            }
        }

        private static string CompanyId
        {
            get
            {
                HttpCookie c = HttpContext.Current.Request.Cookies["userInfo"];
                return c == null ? "" : c["__CompanyId__"] ?? "";
            }
        }

        // Permission names (View / Add / Update / Delete) of this page given to the logged-in user.
        // Permission ids come from IDENTITY, so they are looked up by name instead of being hard-coded.
        private static HashSet<string> MyPermissions()
        {
            var names = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            string session = Convert.ToString(HttpContext.Current.Session["__ActualPermission__"]);
            var mine = new HashSet<string>(session.Trim('[', ']', ' ').Split(',').Select(x => x.Trim()));

            using (SqlConnection con = new SqlConnection(Glory.getConnectionString()))
            using (SqlCommand cmd = new SqlCommand(@"select p.UserPermId, p.PermissionName
                from userPermission p
                inner join userModules m on p.ModuleID = m.ModuleID
                inner join userModules pm on m.ParentID = pm.ModuleID and pm.Url = N'leave-root'
                where m.Url = @Url and isnull(p.IsActive, 1) = 1", con))
            {
                cmd.Parameters.AddWithValue("@Url", ModuleUrl);
                con.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                    while (r.Read())
                        if (mine.Contains(r[0].ToString())) names.Add(r[1].ToString().Trim());
            }
            return names;
        }
    }
}
