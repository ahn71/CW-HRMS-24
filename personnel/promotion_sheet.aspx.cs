using adviitRuntimeScripting;
using ComplexScriptingSystem;
using SigmaERP.classes;
using SigmaERP.hrms.BLL;
using System;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace SigmaERP.personnel
{
    public partial class promotion_sheet : System.Web.UI.Page
    {
        //Permissiion=342
        protected void Page_Load(object sender, EventArgs e)
        {
            int[] pagePermission = { 342 };
            sqlDB.connectionString = Glory.getConnectionString();
            sqlDB.connectDB();
            if (!IsPostBack)
            {
                int[] userPagePermition = AccessControl.hasPermission(pagePermission);
                if (!userPagePermition.Any())
                    Response.Redirect(Routing.defualtUrl);

                HttpCookie getCookies = Request.Cookies["userInfo"];
                if (getCookies == null)
                    return;   // the master page sends the user to login

                ViewState["__CompanyId__"] = getCookies["__CompanyId__"].ToString();
                commonTask.LoadBranch(ddlCompany, ViewState["__CompanyId__"].ToString());
                if (!commonTask.HasBranch())
                    ddlCompany.Enabled = false;
                ddlCompany.SelectedValue = ViewState["__CompanyId__"].ToString();

                commonTask.loadEmpTye(rbEmpList);
                rbEmpList.Items.Insert(0, new ListItem("All", "0"));
                rbEmpList.SelectedIndex = 0;

                LoadMonths();
            }
        }

        private string SelectedCompanyId()
        {
            return ddlCompany.SelectedValue == "0000" ? ViewState["__CompanyId__"].ToString() : ddlCompany.SelectedValue;
        }

        private void LoadMonths()
        {
            commonTask.LoadMonthForPromotion(ddlMonthName, SelectedCompanyId());
            if (ddlMonthName.Items.Count > 0)
                ddlMonthName.Items[0].Text = "---Select---";
        }

        protected void ddlCompany_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadMonths();
        }

        protected void btnpreview_Click(object sender, EventArgs e)
        {
            DateTime month;
            if (!DateTime.TryParseExact(ddlMonthName.SelectedValue, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out month))
            {
                RunScript("showWarning('Please select a month.');");
                return;
            }

            try
            {
                string condition = AccessControl.getDataAccessCondition(SelectedCompanyId(), "0");
                if (rbEmpList.SelectedValue != "0")
                    condition += " and EmpTypeId=" + int.Parse(rbEmpList.SelectedValue);

                DataTable dtRunning = new DataTable();
                sqlDB.fillDataTable("Select EmpName,PreGrdName,PreDsgName,PreDptName,GrdName,DsgName,DptName,SubString(EmpCardNo,8,15) as EmpCardNo,FORMAT(EmpJoiningDate,'dd-MM-yyyy') as EmpJoiningDate,PreEmpSalary,PreIncrementAmount, FORMAT(UpdatedDate,'dd-MM-yyyy') as EffectiveMonth, IncrementAmount,EmpPresentSalary,CompanyName,SftName,Address From v_Promotion_Increment  where UpdateType in('3','4') and "
                    + commonTask.NotCancelledIncrement
                    + " and UpdatedDate>='" + month.ToString("yyyy-MM-dd") + "' and UpdatedDate<'" + month.AddMonths(1).ToString("yyyy-MM-dd") + "' and " + condition + " order by SN", dtRunning);

                if (dtRunning.Rows.Count == 0)
                {
                    RunScript("showWarning('No data available.');");
                    return;
                }

                Session["__PromotionSheet__"] = dtRunning;
                string monthName = month.ToString("MMM yyyy", CultureInfo.InvariantCulture).ToUpper();
                RunScript("goToNewTabandWindow('/All Report/Report.aspx?for=PromotionSheet-" + monthName + "');");  //Open New Tab for Sever side code
            }
            catch (Exception ex)
            {
                RunScript("showWarning('" + HttpUtility.JavaScriptStringEncode(ex.Message) + "');");
            }
        }

        private void RunScript(string script)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", script, true);
        }
    }
}
