using adviitRuntimeScripting;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;
using ComplexScriptingSystem;
using SigmaERP.classes;
using SigmaERP.hrms.BLL;

namespace SigmaERP.attendance
{
    public partial class daily_movement : System.Web.UI.Page
    {
        DataTable dt;
        string CompanyId = "";

        // English columns (single day). Date range adds StayTime,EmpId for the range report.
        private const string EnglishColumns = "Format(ATTDate,'dd-MM-yyyy') as ATTDate,SubString(EmpCardNo,10,15)+' ('+EmpProximityNo+')' as EmpCardNo,EmpName,DsgName,InHour,InMin,OutHour,OutMin,InSec,OutSec,CompanyName,DptName,SftName,PSftName as MobileNo,Address,case when ODID >0 then ATTStatus+'(OD)' else ATTStatus end as ATTStatus,CompanyId,DptId,SftId,GId,GName";
        private const string BanglaColumns = "Format(ATTDate,'dd-MM-yyyy') as ATTDate,SubString(EmpCardNo,10,15) as EmpCardNo,EmpNameBn EmpName,DsgNameBn DsgName,InHour,InMin,OutHour,OutMin,InSec,OutSec,CompanyNameBangla CompanyName,DptNameBn DptName,SftNameBangla SftName,AddressBangla Address,ATTStatus,CompanyId,DptId,SftId,GId,GName";
        private const string OrderBy = " order by convert(int,DptCode),convert(int,GId), convert(int,SftId),CustomOrdering,ATTDate";

        //view=265;
        protected void Page_Load(object sender, EventArgs e)
        {
            sqlDB.connectionString = Glory.getConnectionString();
            sqlDB.connectDB();
            lblMessage.InnerText = "";
            if (!IsPostBack)
            {
                int[] pagePermission = { 265 };
                int[] userPagePermition = AccessControl.hasPermission(pagePermission);
                if (!userPagePermition.Any())
                    Response.Redirect(Routing.defualtUrl);
                classes.commonTask.LoadEmpTypeWithAll(rblEmpType);
                txtDate.Text = DateTime.Now.ToString("dd-MM-yyyy");
                setPrivilege();
                if (!classes.commonTask.HasBranch())
                    ddlCompany.Enabled = false;
                ddlCompany.SelectedValue = ViewState["__CompanyId__"].ToString();
            }
        }

        private void setPrivilege()
        {
            try
            {
                HttpCookie getCookies = Request.Cookies["userInfo"];
                ViewState["__UserType__"] = getCookies["__getUserType__"].ToString();
                ViewState["__CompanyId__"] = getCookies["__CompanyId__"].ToString();

                classes.commonTask.LoadBranch(ddlCompany, ViewState["__CompanyId__"].ToString());
                classes.commonTask.LoadActiveShiftsForCompany(ViewState["__CompanyId__"].ToString(), ddlShift);
                classes.commonTask.LoadActiveShiftsForCompany(ViewState["__CompanyId__"].ToString(), ddlPermanentShift);
                classes.commonTask.LoadDepartment(ViewState["__CompanyId__"].ToString(), lstAll);
                classes.commonTask.loadUnit(ddlUnit, ViewState["__CompanyId__"].ToString());
                if (ddlUnit.Items.Count < 3)
                    trUnit.Visible = false;
            }
            catch { }
        }

        // ---------------------------------------------------------------- preview

        protected void btnPreview_Click(object sender, EventArgs e)
        {
            CompanyId = (ddlCompany.SelectedValue == "0000" || ddlCompany.SelectedValue == "") ? ViewState["__CompanyId__"].ToString() : ddlCompany.SelectedValue;

            string cardNo = txtCardNo.Text.Trim();
            if (cardNo.Length > 0 && !AccessControl.hasEmpcardPermission(cardNo, CompanyId))
            {
                ShowWarning(AccessControl.isEmpCardExists(cardNo, CompanyId)
                    ? "warning-> You have no permission on this Employee"
                    : "warning->No Attendance Record Found");
                txtCardNo.Focus();
                return;
            }

            if (cardNo.Length == 0 && lstSelected.Items.Count == 0)
            {
                ShowWarning("warning-> Please Select Any Department!");
                lstSelected.Focus();
                return;
            }

            DateTime fromDate, toDate;
            if (!TryParseDate(txtDate.Text, out fromDate))
            {
                ShowWarning("warning-> Please Select Valid From Date (dd-MM-yyyy)!");
                txtDate.Focus();
                return;
            }
            if (string.IsNullOrWhiteSpace(txtTodate.Text))
                toDate = fromDate;
            else if (!TryParseDate(txtTodate.Text, out toDate))
            {
                ShowWarning("warning-> Please Select Valid To Date (dd-MM-yyyy)!");
                txtTodate.Focus();
                return;
            }
            if (toDate < fromDate)
            {
                ShowWarning("warning-> To Date can not be less than From Date!");
                txtTodate.Focus();
                return;
            }

            bool isRange = toDate > fromDate;
            bool outTimeMissing = cbOutTimeMissingReport.Checked;
            bool bangla = rblLanguage.SelectedValue == "BN";

            string dateCondition = isRange
                ? "ATTDate>='" + fromDate.ToString("yyyy-MM-dd") + "' and ATTDate<='" + toDate.ToString("yyyy-MM-dd") + "'"
                : "ATTDate='" + fromDate.ToString("yyyy-MM-dd") + "'";

            string statusCondition = GetStatusCondition(outTimeMissing, isRange, fromDate);
            string columns = bangla ? BanglaColumns : EnglishColumns;
            if (isRange && !bangla) columns += ",StayTime,EmpId";

            string query = "Select " + columns + " From v_tblAttendanceRecord where " + dateCondition +
                           " and ActiveSalary='True' and IsActive=1 and CompanyId in ('" + CompanyId + "')" +
                           (outTimeMissing ? " and InHour<>'00' and OutHour='00'" : "") +
                           GetEmployeeCondition() + statusCondition + GetUnitCondition() + OrderBy;

            sqlDB.fillDataTable(query, dt = new DataTable());
            if (dt.Rows.Count == 0)
            {
                ShowWarning("warning->No Attendance Record Found");
                return;
            }

            string title = outTimeMissing ? " Daily Out Time Missing Report" : " Daily Attendance Report";
            string fromText = fromDate.ToString("dd-MM-yyyy");
            string rangeText = (fromText + " to " + toDate.ToString("dd-MM-yyyy")).Replace('-', '/');
            string url;

            if (bangla)
            {
                Session["__DailyMovementBangla__"] = dt;
                url = isRange
                    ? "DailyMovementBanglaRange-" + rangeText + "-" + rblPrintType.SelectedValue
                    : "DailyMovementBangla-" + fromText + "-" + rblPrintType.SelectedValue;
            }
            else if (isRange)
            {
                Session["__DailyMovementDateRange__"] = dt;
                url = "DailyMovementDateRange-" + rangeText + "-" + rblPrintType.SelectedValue + "-" + title;
            }
            else
            {
                Session["__DailyMovement__"] = dt;
                url = "DailyMovement-" + fromText + "-" + rblPrintType.SelectedValue + "-" + title;
            }

            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "goToNewTabandWindow('/All Report/Report.aspx?for=" + url + "');", true);  //Open New Tab for Sever side code
        }

        // ---------------------------------------------------------------- filters

        /// <summary>Status radio (All, P, L, A, Lv, Not Payable, W&H) to SQL.</summary>
        private string GetStatusCondition(bool outTimeMissing, bool isRange, DateTime date)
        {
            string status = rblAttStatus.SelectedValue;

            // Out time missing on a single weekend/holiday: people who came are stored as W/H, so "P" means "came in".
            if (outTimeMissing && !isRange && status == "P" && classes.commonTask.IsWeekendORHoliday(date.ToString("yyyy-MM-dd")))
                return " and InHour<>'00' ";

            switch (status)
            {
                case "All": return "";
                case "WH": return " and ATTStatus in ('H','W') ";
                case "not_payable": return " and ATTStatus not in ('Lv','H','W') and PaybleDays=0 ";
                case "P":
                case "L":
                case "A":
                case "Lv": return " and ATTStatus='" + status + "' ";
                default: return "";
            }
        }

        /// <summary>Card no wins over department/shift/employee type, same as before.</summary>
        private string GetEmployeeCondition()
        {
            string cardNo = txtCardNo.Text.Trim().Replace("'", "''");
            if (cardNo.Length > 0)
                return " and (EmpCardNo like '%" + cardNo + "' or EmpProximityNo='" + cardNo + "') ";

            string condition = " and DptId " + classes.commonTask.getDepartmentList(lstSelected) + " ";
            if (rblEmpType.SelectedValue != "All" && rblEmpType.SelectedValue != "")
                condition += " and EmpTypeId=" + rblEmpType.SelectedValue + " ";
            if (ddlShift.SelectedValue != "0" && ddlShift.SelectedValue != "")
                condition += " and SftId='" + ddlShift.SelectedValue + "' ";
            if (ddlPermanentShift.SelectedValue != "0" && ddlPermanentShift.SelectedValue != "")
                condition += " and PSftId='" + ddlPermanentShift.SelectedValue + "' ";
            return condition;
        }

        private string GetUnitCondition()
        {
            string condition = "";
            if (ddlUnit.SelectedValue != "0" && ddlUnit.SelectedValue != "")
                condition = " and UnitId=" + ddlUnit.SelectedValue;
            return condition + AccessControl.getEmpAccessCondition() + " ";
        }

        private static bool TryParseDate(string text, out DateTime date)
        {
            return DateTime.TryParseExact((text ?? "").Trim(), "dd-MM-yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out date);
        }

        private void ShowWarning(string message)
        {
            lblMessage.InnerText = message;
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "load();", true);
        }

        // ---------------------------------------------------------------- department picker

        protected void btnAddItem_Click(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "load();", true);
            classes.commonTask.AddRemoveItem(lstAll, lstSelected);
        }

        protected void btnAddAllItem_Click(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "load();", true);
            classes.commonTask.AddRemoveAll(lstAll, lstSelected);
        }

        protected void btnRemoveItem_Click(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "load();", true);
            classes.commonTask.AddRemoveItem(lstSelected, lstAll);
        }

        protected void btnRemoveAllItem_Click(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "load();", true);
            classes.commonTask.AddRemoveAll(lstSelected, lstAll);
        }

        protected void ddlCompany_SelectedIndexChanged(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "load();", true);

            CompanyId = (ddlCompany.SelectedValue == "0000") ? ViewState["__CompanyId__"].ToString() : ddlCompany.SelectedValue;
            // SftId is filtered, so load shifts with SftId as value (same loader as page load)
            classes.commonTask.LoadActiveShiftsForCompany(CompanyId, ddlShift);
            classes.commonTask.LoadActiveShiftsForCompany(CompanyId, ddlPermanentShift);
            classes.commonTask.LoadDepartment(CompanyId, lstAll);
            lstSelected.Items.Clear();
        }

        protected void ddlUnit_SelectedIndexChanged(object sender, EventArgs e)
        {

        }
    }
}
