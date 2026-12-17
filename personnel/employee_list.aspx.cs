using adviitRuntimeScripting;
using ComplexScriptingSystem;
using OfficeOpenXml;
using OfficeOpenXml.Style;
using SigmaERP.classes;
using SigmaERP.hrms.BLL;
using SigmaERP.hrms.DTO;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace SigmaERP.personnel
{
    public partial class employee_list1 : System.Web.UI.Page
    {
        private const string ImportPreviewViewStateKey = "__EmployeeImportPreview__";
        private const string ImportCompaniesViewStateKey = "__EmployeeImportCompanies__";
        private const string ImportDepartmentsViewStateKey = "__EmployeeImportDepartments__";
        private const string ImportDesignationsViewStateKey = "__EmployeeImportDesignations__";
        private const string ImportGroupsViewStateKey = "__EmployeeImportGroups__";
        private const string ImportShiftsViewStateKey = "__EmployeeImportShifts__";
        private const string ImportEmployeeTypesViewStateKey = "__EmployeeImportEmployeeTypes__";
        private const string ImportEmployeeStatusViewStateKey = "__EmployeeImportEmployeeStatus__";
        private const string ImportUnitsViewStateKey = "ImportUnitsViewStateKey";

        private class EmployeeImportItem
        {
            public string CompanyId { get; set; }
            public string EmpTypeId { get; set; }
            public string DptId { get; set; }
            public string DsgId { get; set; }
            public string GId { get; set; }
            public string SftId { get; set; }
            public string EmpstatusId { get; set; }
            public string UnitId { get; set; }

            public DataRow Row { get; set; }
        }

        //View=269 , Edit=271 , Transfer=272 , Delete=273


  
        protected void Page_Load(object sender, EventArgs e)
        {
            sqlDB.connectionString = Glory.getConnectionString();
            sqlDB.connectDB();
            lblMessage.InnerText = "";

         

            int[] pagePermission = { 269, 271, 272, 273 };
            if (!IsPostBack)
            {
                ViewState["__ReadAction__"] = "0";
                ViewState["__WriteAction__"] = "0";
                ViewState["__UpdateAction__"] = "0";
                ViewState["__DeletAction__"] = "0";

                int[] userPagePermition = AccessControl.hasPermission(pagePermission);
                if (!userPagePermition.Any())
                    Response.Redirect(Routing.defualtUrl);
                HttpCookie getCookies = Request.Cookies["userInfo"];
                ViewState["__CompanyId__"] = getCookies["__CompanyId__"].ToString();

                string CompanyId = ViewState["__CompanyId__"].ToString();
                classes.commonTask.LoadBranch(ddlCompanyList, ViewState["__CompanyId__"].ToString());
                classes.commonTask.LoadUnit(ViewState["__CompanyId__"].ToString(), ddlUnit);
                ViewState["__LineORGroupDependency__"] = classes.commonTask.GroupORLineDependency();
                loadYear();
                setPrivilege(userPagePermition);

                classes.commonTask.LoadShift(ddlShift, ViewState["__CompanyId__"].ToString());
               // SearchingInEmployeeList();
                if (ViewState["__LineORGroupDependency__"].ToString().Equals("False"))
                    classes.commonTask.LoadGrouping(ddlGrouping, ViewState["__CompanyId__"].ToString());

                ViewState[EmployeeListSourceKey] = "default";
                LoadAllEmployeeList(GetDefaultEmployeeListQuery());
                if (!classes.commonTask.HasBranch())
                    ddlCompanyList.Enabled = false;
                ddlCompanyList.SelectedValue = ViewState["__CompanyId__"].ToString();
                if (Session["IsRedirect"] != null)
                {
                    if (Session["pageNumber"] != null)
                    {
                        gvForApprovedList.PageIndex = (int)Session["pageNumber"];
                        gvForApprovedList.DataBind();
                    }                    
                }
                Session["IsRedirect"] = null;
                Session["pageNumber"] = gvForApprovedList.PageIndex;
            }
        }
        private void loadYear()
        {
            try
            {
                DataTable dt = new DataTable();
                sqlDB.fillDataTable("select distinct FORMAT(EmpJoiningDate,'yyyy')as year from v_EmployeeDetails order by year DESC", dt = new DataTable());
                ddlChoseYear.DataTextField = "year";
                ddlChoseYear.DataValueField = "year";
                ddlChoseYear.DataSource = dt;
                ddlChoseYear.DataBind();
                // ddlChoseYear.SelectedIndex = 0;
                ddlChoseYear.Items.Insert(0, new ListItem(string.Empty, ""));
            }
            catch { }
        }
        private void setPrivilege(int [] permissions)
        {
            try
            {
                HttpCookie getCookies = Request.Cookies["userInfo"];
                string getUserId = getCookies["__getUserId__"].ToString();
                ViewState["__UserType__"] = getCookies["__getUserType__"].ToString();
                ViewState["__CompanyId__"] = getCookies["__CompanyId__"].ToString();
                ViewState["__dptID__"] = getCookies["__DptId__"].ToString();
                ViewState["__empId__"] = getCookies["__getEmpId__"].ToString();


                //string[] AccessPermission = new string[0];
                //AccessPermission = checkUserPrivilege.checkUserPrivilegeForList(ViewState["__CompanyId__"].ToString(), getUserId, ComplexLetters.getEntangledLetters(ViewState["__UserType__"].ToString()), "Employee.aspx", ddlCompanyList, gvForApprovedList, btnSearch);

                if (permissions.Contains(269))
                    ViewState["__ReadAction__"] = "1";
                if (permissions.Contains(271))
                    ViewState["__UpdateAction__"] = "1";
                if (permissions.Contains(272))
                    ViewState["__WriteAction__"] = "1";  //transfer
                if (permissions.Contains(273))
                    ViewState["__DeletAction__"] = "1";

                //loadDepartMents();
                classes.commonTask.loadDepartmentListByCompany(ddlDepartmentList, ViewState["__CompanyId__"].ToString());





            }
            catch { }
        }

        private void LoadAllEmployeeList(string cmd)
        {
            try
            {
                DataTable dt = new DataTable();
                sqlDB.fillDataTable(cmd, dt);
                Session[EmployeeListCacheKey] = dt;
                dt = ApplySearchAnyFilter(dt);

                gvForApprovedList.DataSource = dt;
                gvForApprovedList.DataBind();
                pTotalEmployee.InnerText = "Total Running -> " + dt.Rows.Count.ToString();

            }
            catch (Exception ex)
            {
            }
        }
        /*Nayem.......
       .............For Searching............*/
        private void SearchingInEmployeeList()
        {
            try
            {
                if (ddlCompanyList.SelectedItem.Text.Trim() == "")
                {
                    ddlCompanyList.SelectedValue = ViewState["__CompanyId__"].ToString();
                }
                if (txtCardNo.Text.Trim() != "")
                {
                    if (txtCardNo.Text.Length < 4)
                    { lblMessage.InnerText = "warning-> Please Type Employee Card No Minimum 4 Character!"; return; }
                }
            
                if (txtFromDate.Text.Trim().Length != 0 || txtToDate.Text.Trim().Length != 0)
                {
                    string[] dates = txtFromDate.Text.Trim().Split('-');
                    ViewState["__FDate__"] = dates[2] + "-" + dates[1] + "-" + dates[0];
                    dates = txtToDate.Text.Trim().Split('-');
                    ViewState["__TDate__"] = dates[2] + "-" + dates[1] + "-" + dates[0];
                    ddlChoseYear.SelectedIndex = 0;
                }
                if (txtCardNo.Text.Trim() == "" && ddlCompanyList.Text.Trim() != "" && ddlShift.SelectedIndex < 1 && (ddlDepartmentList.SelectedIndex == -1 || ddlDepartmentList.SelectedIndex == 0) && ((txtToDate.Text.Trim() != "" && txtFromDate.Text.Trim() != "") || ddlChoseYear.SelectedItem.Text.Trim() != ""))
                {
                    lblMessage.InnerText = "warning-> Please, Select a Department.";
                    return;
                }

                string condtidion = AccessControl.getDataAccessCondition(ddlCompanyList.SelectedValue,"0");
                
                

                string query = "Select EmpDutyType,CompanyId, EmpId,EmpCardNo,ISNULL(EmpProximityNo,'') as EmpProximityNo,EmpName,convert(varchar(11),EmpJoiningDate,105) as EmpJoiningDate,UnitName,DptName,DsgName,SftName, convert(varchar(11),EmpShiftStartDate,105) as EmpShiftStartDate,EmpStatusName,EmpType,ISNULL(WeekendType,'Regular') as WeekendType,ISNULL(PunchSource,'') as PunchSource From v_EmployeeDetails where ";
                string queryCondition = "";
                DataTable dt = new DataTable();
                // 0.Search by Compnay
                if (ddlCompanyList.SelectedItem.Text.Trim() != "" && (ddlDepartmentList.SelectedIndex == -1 || ddlDepartmentList.SelectedIndex == 0) && (ddlShift.SelectedIndex == -1 || ddlShift.SelectedIndex == 0) && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && txtCardNo.Text.Trim().Length == 0)
                {
                    queryCondition="EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and " + condtidion + " order by DptCode, CustomOrdering";
                }

                if (ddlCompanyList.SelectedItem.Text.Trim() != "" && (ddlDepartmentList.SelectedIndex == -1 || ddlDepartmentList.SelectedIndex == 0) && (ddlShift.SelectedIndex == -1 || ddlShift.SelectedIndex == 0) && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && txtCardNo.Text.Trim().Length == 0)
                {
                    queryCondition = "EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and " + condtidion + " order by DptCode, CustomOrdering";
                }


                //1. Search by Company, CardNo.
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && (ddlDepartmentList.SelectedIndex == -1 || ddlDepartmentList.SelectedIndex == 0) && (ddlShift.SelectedIndex == -1 || ddlShift.SelectedIndex == 0) && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && txtCardNo.Text.Trim().Length > 0 && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and " + condtidion + " and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') order by DptCode, CustomOrdering";
                }
                    
                //2. Search by Company,Department,Card No
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && (ddlShift.SelectedIndex == -1 || ddlShift.SelectedIndex == 0) && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && txtCardNo.Text.Trim().Length > 0 && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') order by DptCode, CustomOrdering";
                }
                   
                // 3. Search by Company,Department,Shift  
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && txtCardNo.Text.Trim().Length == 0 && ddlChoseYear.SelectedItem.Text.Trim() == "" && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' order by DptCode, CustomOrdering";
                }
                   
                // 4. Search by Company,Department,Shift,CardNo 
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && txtCardNo.Text.Trim().Length > 0 && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() != "") && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') order by DptCode, CustomOrdering";
                }
                   
                //5. Search by Company,Department,Shift,CardNo,From Date,To Date
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && txtCardNo.Text.Trim().Length > 0 && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "')and EmpJoiningDate>='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "' order by DptCode, CustomOrdering";
                }
             
                //6. Search by Company,Department,Shift,CardNo,Year
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && ddlChoseYear.SelectedItem.Text.Trim() != "" && txtCardNo.Text.Trim().Length > 0 && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = "EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') and FORMAT(EmpJoiningDate,'yyyy')='" + ddlChoseYear.SelectedValue + "' order by DptCode, CustomOrdering";
                }
                 
                //7. Search by Company,Department,Shift,Year
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && ddlChoseYear.SelectedItem.Text.Trim() != "" && txtCardNo.Text.Trim().Length == 0 && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and FORMAT(EmpJoiningDate,'yyyy')='" + ddlChoseYear.SelectedValue + "' order by DptCode, CustomOrdering";
                }
                 
                //8. Search by Company,Department,Shift,From date,To Date
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and EmpJoiningDate>='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "' order by DptCode, CustomOrdering";
                }
                 
                //9. Search by Company, Department
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedItem.Text.Trim() == "" && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && txtCardNo.Text.Trim().Length == 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() == "") && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "' order by DptCode, CustomOrdering";
                }
                 
                //10. Search by Company, CardNo,From date,To date
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && (ddlDepartmentList.SelectedIndex == -1 || ddlDepartmentList.SelectedIndex == 0) && (ddlShift.SelectedIndex == -1 || ddlShift.SelectedIndex == 0) && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && txtCardNo.Text.Trim().Length > 0 && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and " + condtidion + " and EmpJoiningDate >='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "' and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') order by DptCode, CustomOrdering";
                }
                  
                //11. Search by Company,Department,Year
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && (ddlShift.SelectedIndex == -1 || ddlShift.SelectedIndex == 0) && ddlChoseYear.SelectedItem.Text.Trim() != "" && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and  FORMAT(EmpJoiningDate,'yyyy')='" + ddlChoseYear.SelectedValue + "' order by DptCode, CustomOrdering";
                }
                
                //12.  Search by Company, Shift
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && ddlDepartmentList.SelectedItem.Text.Trim() == "" && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && txtCardNo.Text.Trim().Length == 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() != "") && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and " + condtidion + " and SftId='" + ddlShift.SelectedValue + "' order by DptCode, CustomOrdering";
                }
                   
                //13.  Search by Company, Shift,Card No
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && ddlDepartmentList.SelectedItem.Text.Trim() == "" && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && txtCardNo.Text.Trim().Length > 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() != "") && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and " + condtidion + " and SftId='" + ddlShift.SelectedValue + "' and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') order by DptCode, CustomOrdering";
                }
                  
                //14. Search by Company, Department, FromDate,ToDate
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedItem.Text.Trim() == "" && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && txtCardNo.Text.Trim().Length == 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() != "") && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "' and EmpJoiningDate >='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "' order by DptCode, CustomOrdering";
                }
                  
                //15. Search by Company, Department, FromDate,ToDate,Card no.
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedItem.Text.Trim() == "" && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && txtCardNo.Text.Trim().Length > 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() != "") && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "' and EmpJoiningDate >='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "'and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') order by DptCode, CustomOrdering";
                }
                  
                //16. Seardh by Company,FromDate,ToDate
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() == "" && ddlShift.SelectedItem.Text.Trim() == "" && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && txtCardNo.Text.Trim().Length == 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() != "") && (ddlGrouping.SelectedIndex == -1 || ddlGrouping.SelectedItem.Text.Trim() == ""))
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and " + condtidion + " and EmpJoiningDate >='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "' order by DptCode, CustomOrdering";

                }

                //------------------------------------------            
                // 4. Search by Company,Department,Shift,Grouping 
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && txtCardNo.Text.Trim().Length == 0 && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() == "") && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "' and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " order by DptCode,CustomOrdering";
                }
                

                          // 4. Search by Company,Department,Shift,Grouping ,CardNo
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && txtCardNo.Text.Trim().Length > 0 && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() != "") && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') order by DptCode,CustomOrdering";
                }
                   


                 //5. Search by Company,Department,Shift,CardNo,From Date,To Date,Grouping
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && txtCardNo.Text.Trim().Length > 0 && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "')and EmpJoiningDate>='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "' order by DptCode,CustomOrdering";
                }
                 
                //6. Search by Company,Department,Shift,CardNo,Year,Grouping
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && ddlChoseYear.SelectedItem.Text.Trim() != "" && txtCardNo.Text.Trim().Length > 0 && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') and FORMAT(EmpJoiningDate,'yyyy')='" + ddlChoseYear.SelectedValue + "' order by DptCode,CustomOrdering";
                }
             
                //7. Search by Company,Department,Shift,Year,Grouping
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && ddlChoseYear.SelectedItem.Text.Trim() != "" && txtCardNo.Text.Trim().Length == 0 && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and FORMAT(EmpJoiningDate,'yyyy')='" + ddlChoseYear.SelectedValue + "' order by DptCode, CustomOrdering";
                }
                   
                //8. Search by Company,Department,Shift,From date,To Date,Grouping
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedIndex>0 && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "'and SftId='" + ddlShift.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and EmpJoiningDate>='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "' order by DptCode,CustomOrdering";
                }
                  


                   // 4. Search by Company,Department,Grouping 
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedItem.Text.Trim() == "" && txtCardNo.Text.Trim().Length == 0 && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() == "") && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " order by DptCode,CustomOrdering";
                }
                   

                          // 4. Search by Company,Department,Grouping ,CardNo
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedItem.Text.Trim() == "" && txtCardNo.Text.Trim().Length > 0 && txtFromDate.Text.Trim().Length == 0 && txtToDate.Text.Trim().Length == 0 && (ddlChoseYear.SelectedIndex == 0 || ddlChoseYear.SelectedItem.Text.Trim() != "") && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') order by DptCode,CustomOrdering";
                }
                   


                 //5. Search by Company,Department,CardNo,From Date,To Date,Grouping
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedItem.Text.Trim() == "" && txtCardNo.Text.Trim().Length > 0 && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "')and EmpJoiningDate>='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "' order by DptCode,CustomOrdering";
                }
                 
                //6. Search by Company,Department,CardNo,Year,Grouping
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedItem.Text.Trim() == "" && ddlChoseYear.SelectedItem.Text.Trim() != "" && txtCardNo.Text.Trim().Length > 0 && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and (EmpCardNo like'%" + txtCardNo.Text.Trim() + "' or EmpProximityNo='" + txtCardNo.Text.Trim() + "') and FORMAT(EmpJoiningDate,'yyyy')='" + ddlChoseYear.SelectedValue + "' order by DptCode,CustomOrdering";
                }
                    
                //7. Search by Company,Department,Year,Grouping
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedItem.Text.Trim() == "" && ddlChoseYear.SelectedItem.Text.Trim() != "" && txtCardNo.Text.Trim().Length == 0 && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and FORMAT(EmpJoiningDate,'yyyy')='" + ddlChoseYear.SelectedValue + "' order by DptCode, CustomOrdering";
                }
               
                //8. Search by Company,Department,From date,To Date,Grouping
                else if (ddlCompanyList.SelectedItem.Text.Trim() != "" && ddlDepartmentList.SelectedItem.Text.Trim() != "" && ddlShift.SelectedItem.Text.Trim() == "" && txtFromDate.Text.Trim().Length > 0 && txtToDate.Text.Trim().Length > 0 && ddlGrouping.SelectedItem.Text.Trim() != "")
                {
                    queryCondition = " EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True'  and CompanyId='" + ddlCompanyList.SelectedValue + "'and DptId='" + ddlDepartmentList.SelectedValue + "' and GId=" + ddlGrouping.SelectedValue + " and EmpJoiningDate>='" + ViewState["__FDate__"].ToString() + "' and EmpJoiningDate<='" + ViewState["__TDate__"].ToString() + "' order by DptCode,CustomOrdering";
                }
                if (ddlUnit.SelectedIndex > 0)
                {
                    queryCondition = " UnitId="+ddlUnit.SelectedValue+" and " + queryCondition;
                }
                // data access applies to every search branch, including the department-only ones above
                query += "1=1" + AccessControl.getEmpAccessCondition() + " and " + queryCondition;
                sqlDB.fillDataTable(query,dt=new DataTable());
                Session[EmployeeListCacheKey] = dt;
                ViewState[EmployeeListSourceKey] = "search";
                DataTable allRows = dt;
                dt = ApplySearchAnyFilter(dt);
                pTotalEmployee.InnerText = txtSearchAny.Text.Trim().Length > 0
                    ? "Found -> " + dt.Rows.Count + " of " + allRows.Rows.Count
                    : "Total Running -> " + allRows.Rows.Count;

                //-----------------------------------------
                if (dt.Rows.Count == 0)
                {
                    lblMessage.InnerText = "warning->Data not found";
                    gvForApprovedList.DataSource = null;
                    gvForApprovedList.DataBind();
                    return;
                }
                gvForApprovedList.DataSource = dt;
                gvForApprovedList.DataBind();

            }
            catch { }
        }
        // Last list loaded by the filters (unfiltered by "Search Any Name"), so typing can filter it without re-querying.
        private const string EmployeeListCacheSessionKey = "__EmployeeListAllRows__";
        // Which query produced the cached list: "default" (first load), "refresh" or "search". Used to rebuild it if the session cache is lost.
        private const string EmployeeListSourceKey = "__EmployeeListSource__";

        // One cache per opened page (id kept in ViewState), so two browser tabs with different filters never mix their data.
        private string EmployeeListCacheKey
        {
            get
            {
                string id = ViewState["__EmployeeListCacheId__"] as string;
                if (string.IsNullOrEmpty(id))
                {
                    id = Guid.NewGuid().ToString("N");
                    ViewState["__EmployeeListCacheId__"] = id;
                }
                return EmployeeListCacheSessionKey + id;
            }
        }

        private string GetDefaultEmployeeListQuery()
        {
            string condition = AccessControl.getDataAccessCondition(ViewState["__CompanyId__"].ToString(), "0");
            return "Select EmpDutyType,CompanyId,EmpId, EmpCardNo,ISNULL(EmpProximityNo,'') as EmpProximityNo,EmpName,convert(varchar(11),EmpJoiningDate,105) as EmpJoiningDate,UnitName,DptName,DsgName,SftName, convert(varchar(11),EmpShiftStartDate,105) as EmpShiftStartDate,EmpStatusName,EmpType,ISNULL(WeekendType,'Regular') as WeekendType,ISNULL(PunchSource,'') as PunchSource From v_EmployeeDetails where EmpStatus in ('1','8') and IsActive='1' and " + condition + " order by DptCode, CustomOrdering";
        }

        private string GetRefreshEmployeeListQuery()
        {
            return "Select EmpDutyType,CompanyId,EmpId, EmpCardNo,ISNULL(EmpProximityNo,'') as EmpProximityNo,EmpName,convert(varchar(11),EmpJoiningDate,105) as EmpJoiningDate,UnitName,DptName,DsgName,SftName, convert(varchar(11),EmpShiftStartDate,105) as EmpShiftStartDate,EmpStatusName,EmpType,ISNULL(WeekendType,'Regular') as WeekendType,ISNULL(PunchSource,'') as PunchSource From v_EmployeeDetails where EmpStatus in ('1','8') and IsActive='1' and ActiveSalary='True' and CompanyId='" + ViewState["__CompanyId__"].ToString() + "' order by EmpCardNo";
        }

        // Full list currently loaded in the grid (all pages, before "Search any name").
        // Rebuilt with the same query if the session cache has expired.
        private DataTable GetLoadedEmployeeList()
        {
            DataTable allRows = Session[EmployeeListCacheKey] as DataTable;
            if (allRows != null) return allRows;

            string source = ViewState[EmployeeListSourceKey] as string;
            if (source == "refresh")
                LoadAllEmployeeList(GetRefreshEmployeeListQuery());
            else if (source == "search")
                SearchingInEmployeeList();
            else
                LoadAllEmployeeList(GetDefaultEmployeeListQuery());

            return Session[EmployeeListCacheKey] as DataTable;
        }

        protected void btnSearchAny_Click(object sender, EventArgs e)
        {
            gvForApprovedList.PageIndex = 0;
            Session["pageNumber"] = 0;
            if (!BindEmployeeListFromCache())
                SearchingInEmployeeList();
        }

        private bool BindEmployeeListFromCache()
        {
            DataTable allRows = Session[EmployeeListCacheKey] as DataTable;
            if (allRows == null) return false;

            DataTable dt = ApplySearchAnyFilter(allRows);
            gvForApprovedList.DataSource = dt;
            gvForApprovedList.DataBind();
            pTotalEmployee.InnerText = txtSearchAny.Text.Trim().Length > 0
                ? "Found -> " + dt.Rows.Count + " of " + allRows.Rows.Count
                : "Total Running -> " + allRows.Rows.Count;
            if (dt.Rows.Count == 0) lblMessage.InnerText = "warning->No employee matches \"" + txtSearchAny.Text.Trim() + "\"";
            return true;
        }

        // "Search Any Name": keep rows where any column contains the typed text (case-insensitive).
        private DataTable ApplySearchAnyFilter(DataTable dt)
        {
            string term = txtSearchAny.Text.Trim();
            if (term.Length == 0 || dt == null || dt.Rows.Count == 0) return dt;

            DataTable filtered = dt.Clone();
            foreach (DataRow row in dt.Rows)
            {
                foreach (DataColumn column in dt.Columns)
                {
                    // Internal ids are not shown in the grid, so they should not produce matches.
                    if (column.ColumnName == "EmpId" || column.ColumnName == "CompanyId") continue;
                    if (row[column].ToString().IndexOf(term, StringComparison.OrdinalIgnoreCase) >= 0)
                    {
                        filtered.ImportRow(row);
                        break;
                    }
                }
            }
            return filtered;
        }

        private void allClear()
        {
            lblMessage.InnerText = "";
            txtSearchAny.Text = "";
            ddlChoseYear.SelectedIndex = 0;
            ddlCompanyList.SelectedIndex = 0;
            ddlDepartmentList.SelectedIndex = -1;
            ddlShift.SelectedIndex = -1;
            txtToDate.Text = "";
            txtFromDate.Text = "";
            txtCardNo.Text = "";
        }
        protected void gvForApprovedList_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                
                int rIndex = Convert.ToInt32(e.CommandArgument.ToString());
                string getId = gvForApprovedList.DataKeys[rIndex].Values[0].ToString();
                string CompanyId = gvForApprovedList.DataKeys[rIndex].Values[1].ToString();

                if (e.CommandName == "Edit")
                {
                    Response.Redirect("~/hrms/employees/add?EmpId=" + getId + "&CompanyId=" + CompanyId + "&Edit=True &Transfer=False");
                }
                if (e.CommandName == "Transfer")
                {
                    Response.Redirect("~/hrms/employees/add?EmpId=" + getId + "&CompanyId=" + CompanyId + "&Edit=False &Transfer=True");
                }
                if (e.CommandName == "Profile")
                {


                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "goToNewTabandWindow('/personnel/employee_profileview.aspx?Id=" + getId + "');", true);

                }
                else if (e.CommandName == "Remove")
                {
                    DataTable dt;
                    //string EmpCardno = gvEmployeeList.Rows[Convert.ToInt32(e.CommandArgument)].Cells[2].Text.ToString();
                    //sqlDB.fillDataTable("Select EmpCardNo From Personnel_EmpCurrentStatus where EmpId='" + getId + "'", dt = new DataTable());
                    ////string EmpCardno = dt.Rows[0].ItemArray[0].ToString();
                    if (DeleteEmployee(getId))
                    {
                        gvForApprovedList.Rows[rIndex].Visible = false;
                        RemoveEmployeeFromCache(getId);
                    }
                }
            }
            catch { }
        }
        private bool DeleteEmployee(string EmpId)
        {
            try
            {
                SqlCommand deletecmd = new SqlCommand("Delete From Personnel_EmployeeInfo where EmpId='" + EmpId + "'", sqlDB.connection);
                int result = (int)deletecmd.ExecuteNonQuery();
               if (result > 0)
                {
                    lblMessage.InnerText = "success-> Successfully Deleted.";
                    return true;
                }
            }
            catch { }
            return false;
        }

        // Keep the cached list in step with the database so a deleted employee is not exported.
        private void RemoveEmployeeFromCache(string empId)
        {
            DataTable allRows = Session[EmployeeListCacheKey] as DataTable;
            if (allRows == null) return;
            for (int i = allRows.Rows.Count - 1; i >= 0; i--)
            {
                if (allRows.Rows[i]["EmpId"].ToString() == empId)
                    allRows.Rows.RemoveAt(i);
            }
        }

        // Grid columns exported to Excel: header text -> data column (same order as the grid).
        private static readonly string[,] EmployeeExportColumns =
        {
            { "Card No", "EmpCardNo" },
            { "Reg. No", "EmpProximityNo" },
            { "Name", "EmpName" },
            { "Join Date", "EmpJoiningDate" },
            { "Unit", "UnitName" },
            { "Department", "DptName" },
            { "Designation", "DsgName" },
            { "Shift", "SftName" },
            { "Type", "EmpType" },
            { "Duty Type", "EmpDutyType" },
            { "Punch Source", "PunchSource" },
            { "Weekend Type", "WeekendType" }
        };

        // Exports every row of the current list (all pages, not only the page on screen).
        // No filter -> the full list; with filters / "Search any name" -> exactly the filtered rows.
        protected void btnExportExcel_Click(object sender, EventArgs e)
        {
            DataTable allRows;
            try
            {
                allRows = GetLoadedEmployeeList();
            }
            catch (Exception ex)
            {
                lblMessage.InnerText = "error->" + ex.Message;
                return;
            }
            if (allRows == null)
            {
                lblMessage.InnerText = "warning-> Employee list is not loaded. Please search again, then export.";
                return;
            }

            DataTable dt = ApplySearchAnyFilter(allRows);
            if (dt == null || dt.Rows.Count == 0)
            {
                lblMessage.InnerText = "warning-> No employee found to export.";
                return;
            }

            byte[] file;
            try
            {
                file = BuildEmployeeListExcel(dt);
            }
            catch (Exception ex)
            {
                lblMessage.InnerText = "error->" + ex.Message;
                return;
            }

            string fileName = "EmployeeList_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".xlsx";
            Response.Clear();
            Response.ClearHeaders();
            Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
            Response.AddHeader("content-disposition", "attachment;filename=" + fileName);
            Response.AddHeader("content-length", file.Length.ToString());
            Response.BinaryWrite(file);
            Response.Flush();
            Response.SuppressContent = true; // keep the page HTML out of the downloaded file
            HttpContext.Current.ApplicationInstance.CompleteRequest();
        }

        private byte[] BuildEmployeeListExcel(DataTable dt)
        {
            ExcelPackage.LicenseContext = LicenseContext.NonCommercial;
            int dataColumns = EmployeeExportColumns.GetLength(0);
            int columnCount = dataColumns + 1; // +1 for SL

            using (ExcelPackage package = new ExcelPackage())
            {
                ExcelWorksheet ws = package.Workbook.Worksheets.Add("Employee List");

                ws.Cells[1, 1].Value = "SL";
                for (int c = 0; c < dataColumns; c++)
                    ws.Cells[1, c + 2].Value = EmployeeExportColumns[c, 0];

                ExcelRange header = ws.Cells[1, 1, 1, columnCount];
                header.Style.Font.Bold = true;
                header.Style.Font.Color.SetColor(Color.White);
                header.Style.Fill.PatternType = ExcelFillStyle.Solid;
                header.Style.Fill.BackgroundColor.SetColor(ColorTranslator.FromHtml("#750000"));
                header.Style.HorizontalAlignment = ExcelHorizontalAlignment.Center;

                int r = 2;
                foreach (DataRow row in dt.Rows)
                {
                    ws.Cells[r, 1].Value = r - 1;
                    for (int c = 0; c < dataColumns; c++)
                    {
                        string column = EmployeeExportColumns[c, 1];
                        // Written as text exactly as the grid shows it (keeps card no leading zeros and dd-MM-yyyy dates).
                        ws.Cells[r, c + 2].Value = dt.Columns.Contains(column) && row[column] != DBNull.Value
                            ? row[column].ToString()
                            : "";
                    }
                    r++;
                }

                int lastRow = r - 1;
                ws.Cells[2, 2, lastRow, columnCount].Style.Numberformat.Format = "@";
                ExcelRange table = ws.Cells[1, 1, lastRow, columnCount];
                table.Style.Border.Top.Style = ExcelBorderStyle.Thin;
                table.Style.Border.Bottom.Style = ExcelBorderStyle.Thin;
                table.Style.Border.Left.Style = ExcelBorderStyle.Thin;
                table.Style.Border.Right.Style = ExcelBorderStyle.Thin;
                table.AutoFilter = true;
                ws.View.FreezePanes(2, 1);
                table.AutoFitColumns();

                return package.GetAsByteArray();
            }
        }

        protected void ddlCompanyList_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (ddlCompanyList.SelectedValue == "0000")
            {
                ddlCompanyList.SelectedValue = ViewState["__CompanyId__"].ToString();
            }
           // classes.commonTask.LoadShift(ddlShift, ddlCompanyList.SelectedValue.ToString());
            classes.commonTask.loadDepartmentListByCompany(ddlDepartmentList, ddlCompanyList.SelectedValue.ToString());
          //  SearchingInEmployeeList();
        }

        protected void ddlDepartmentList_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (ViewState["__LineORGroupDependency__"].ToString().Equals("True"))
            {
               string CompanyId = (ddlCompanyList.SelectedValue.ToString().Equals("0000")) ? ViewState["__CompanyId__"].ToString() : ddlCompanyList.SelectedValue;
                classes.commonTask.LoadGrouping(ddlGrouping, CompanyId, ddlDepartmentList.SelectedValue);
            }
            classes.commonTask.LoadInitialShiftByDepartment(ddlShift, ddlCompanyList.SelectedValue, ddlDepartmentList.SelectedValue);
            SearchingInEmployeeList();
        }

        protected void ddlShift_SelectedIndexChanged(object sender, EventArgs e)
        {
            SearchingInEmployeeList();
        }

        protected void ddlChoseYear_SelectedIndexChanged(object sender, EventArgs e)
        {
            txtCardNo.Text = "";
            txtFromDate.Text = "";
            txtToDate.Text = "";
            SearchingInEmployeeList();
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            SearchingInEmployeeList();
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            allClear();
            // The search box was cleared, so show the whole loaded list again (grid = export).
            gvForApprovedList.PageIndex = 0;
            Session["pageNumber"] = 0;
            BindEmployeeListFromCache();
        }

        protected void btnRefresh_Click(object sender, EventArgs e)
        {
            txtSearchAny.Text = "";
            gvForApprovedList.PageIndex = 0;
            Session["pageNumber"] = 0;
            ViewState[EmployeeListSourceKey] = "refresh";
            LoadAllEmployeeList(GetRefreshEmployeeListQuery());
            loadYear();
            allClear();
        }

        protected void gvForApprovedList_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            // Page through the rows already loaded, so every page belongs to the same list (the one the
            // export uses) instead of re-running the filters with whatever is typed in them now.
            gvForApprovedList.PageIndex = e.NewPageIndex;
            Session["pageNumber"] = e.NewPageIndex;
            if (BindEmployeeListFromCache()) return;
            try
            {
                SearchingInEmployeeList();
            }
            catch { }
            gvForApprovedList.PageIndex = e.NewPageIndex;
            Session["pageNumber"] = e.NewPageIndex;
            gvForApprovedList.DataBind();
        }

        protected void gvForApprovedList_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    e.Row.Attributes["onmouseover"] = "javascript:SetMouseOver(this)";
                    e.Row.Attributes["onmouseout"] = "javascript:SetMouseOut(this)";
                }
            }
            catch { }
        
                Button btn ;
                try
                {
                    if (ViewState["__DeletAction__"].ToString().Equals("0"))
                    {
                        btn = new Button();
                        btn = (Button)e.Row.FindControl("btnView");
                        btn.Enabled = false;
                        btn.OnClientClick = "return false";
                        btn.ForeColor = Color.Silver;
                    }

                }
                catch { }
                try
                {
                    if (ViewState["__UpdateAction__"].ToString().Equals("0"))
                    {
                        btn = new Button();
                        btn = (Button)e.Row.FindControl("btnEdit");
                        btn.Enabled = false;
                        btn.ForeColor = Color.Silver;
                    }

                }
                catch { }
                try
                {
                    if (ViewState["__UpdateAction__"].ToString().Equals("0"))
                    {
                        btn = new Button();
                        btn = (Button)e.Row.FindControl("btnTransfer");
                        btn.Enabled = false;
                        btn.ForeColor = Color.Silver;
                    }

                }
                catch { }
            
        }

        protected void ddlGrouping_SelectedIndexChanged(object sender, EventArgs e)
        {
            SearchingInEmployeeList();
        }

        [WebMethod]       
        public static  object LoadEmpInfo()
        {
            //employee_list1 emplst = new employee_list1();
            //emplst.SearchingInEmployeeList();
            return 1;
        }

        protected void ddlUnit_SelectedIndexChanged(object sender, EventArgs e)
        {
            SearchingInEmployeeList();
        }

        protected void btnPreviewUpload_Click(object sender, EventArgs e)
        {
            try
            {
                if (!fuEmployeeExcel.HasFile)
                {
                    lblMessage.InnerText = "warning-> Please choose an Excel file.";
                    return;
                }

                string extension = Path.GetExtension(fuEmployeeExcel.FileName).ToLower();
                if (extension != ".xlsx" && extension != ".xls")
                {
                    lblMessage.InnerText = "warning-> Please upload a valid Excel file.";
                    return;
                }

                lblUploadFileName.Text = fuEmployeeExcel.FileName;
                DataTable excelData = ReadEmployeeImportExcel();
                DataTable previewData = BuildEmployeeImportPreview(excelData);
                ViewState[ImportPreviewViewStateKey] = previewData;
                BindEmployeeImportPreview();
                ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "showEmployeeImportModal", "showEmployeeImportModal();", true);
            }
            catch (Exception ex)
            {
                lblMessage.InnerText = "error->" + ex.Message;
            }
        }

        protected void gvEmployeeImportPreview_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "RemoveImportRow") return;

            DataTable previewData = ViewState[ImportPreviewViewStateKey] as DataTable;
            if (previewData == null) return;

            SyncEmployeeImportPreviewFromGrid(previewData, false);

            string importRowId = e.CommandArgument.ToString();
            foreach (DataRow row in previewData.Rows)
            {
                if (row["ImportRowId"].ToString() == importRowId)
                {
                    previewData.Rows.Remove(row);
                    break;
                }
            }

            ViewState[ImportPreviewViewStateKey] = previewData;
            BindEmployeeImportPreview();
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "showEmployeeImportModal", "showEmployeeImportModal();", true);
        }

        protected void gvEmployeeImportPreview_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            DataRowView row = (DataRowView)e.Row.DataItem;
            DropDownList ddlCompany = (DropDownList)e.Row.FindControl("ddlImportCompany");
            DropDownList ddlEmpType = (DropDownList)e.Row.FindControl("ddlImportEmpType");
            DropDownList ddlDepartment = (DropDownList)e.Row.FindControl("ddlImportDepartment");
            DropDownList ddlDesignation = (DropDownList)e.Row.FindControl("ddlImportDesignation");
            DropDownList ddlGroup = (DropDownList)e.Row.FindControl("ddlImportGroup");
            DropDownList ddlShift = (DropDownList)e.Row.FindControl("ddlImportShift");
            DropDownList ddlEmpstatus = (DropDownList)e.Row.FindControl("ddlEmpstatus");
            DropDownList ddlUnitRow = (DropDownList)e.Row.FindControl("ddlImportUnit");

            BindImportDropdown(ddlCompany, ViewState[ImportCompaniesViewStateKey] as DataTable, "CompanyName", "CompanyId", row["CompanyId"].ToString());
            BindImportDropdown(ddlEmpType, ViewState[ImportEmployeeTypesViewStateKey] as DataTable, "EmpType", "EmpTypeId", row["EmpTypeId"].ToString());
            BindImportDropdown(ddlDepartment, ViewState[ImportDepartmentsViewStateKey] as DataTable, "DptName", "DptId", row["DptId"].ToString());
            BindImportDropdown(ddlDesignation, ViewState[ImportDesignationsViewStateKey] as DataTable, "DsgName", "DsgId", row["DsgId"].ToString());
            BindImportDropdown(ddlGroup, ViewState[ImportGroupsViewStateKey] as DataTable, "GName", "GId", row["GId"].ToString());
            BindImportDropdown(ddlShift, ViewState[ImportShiftsViewStateKey] as DataTable, "SftName", "SftId", row["SftId"].ToString());
            BindImportDropdown(ddlEmpstatus, ViewState[ImportEmployeeStatusViewStateKey] as DataTable, "EmpStatusName", "EmpStatus", row["EmpStatusId"].ToString());
            BindImportDropdown(ddlUnitRow, ViewState[ImportUnitsViewStateKey] as DataTable, "UnitName", "UnitId", row["UnitId"].ToString());

            MarkImportErrorCellIfBlank(e.Row, ddlCompany, 2);
            MarkImportErrorCellIfBlank(e.Row, ddlEmpType, 3);
            MarkImportErrorCellIfBlank(e.Row, ddlDepartment, 8);
            MarkImportErrorCellIfBlank(e.Row, ddlDesignation, 9);
            MarkImportErrorCellIfBlank(e.Row, ddlGroup, 10);
            MarkImportErrorCellIfBlank(e.Row, ddlShift, 11);
            MarkImportErrorCellIfBlank(e.Row, ddlEmpstatus, 14);
            MarkImportErrorCellIfBlank(e.Row, ddlUnitRow, 16);        }

        private List<EmployeeImportErrorItem> importErrors = new List<EmployeeImportErrorItem>();
       

        protected void btnSubmitEmployeeImport_Click(object sender, EventArgs e)
        {
            try
            {
                DataTable previewData = ViewState[ImportPreviewViewStateKey] as DataTable;
                if (previewData == null || previewData.Rows.Count == 0)
                {
                    lblMessage.InnerText = "warning-> No employee data found for submit.";
                    return;
                }

                List<EmployeeImportItem> importItems = CollectEmployeeImportItemsFromGrid(previewData);

                if (HasEmployeeImportErrors(previewData))
                {
                    lblImportSummary.Text = "Please select all required dropdown values before submit.";
                    BindEmployeeImportPreview();
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "showEmployeeImportModal", "showEmployeeImportModal();", true);
                    return;
                }

                int success = 0;
                int count = Math.Min(importItems.Count, previewData.Rows.Count);
                for (int i = 0; i < count; i++)
                {
                    try
                    {
                        if (ImportPreviewEmployee(importItems[i], previewData.Rows[i]))
                            success++;
                    }
                    catch (Exception ex)
                    {
                        importErrors.Add(BuildErrorItemFromExcelRow(previewData.Rows[i], ex.Message));
                    }
                }

                if (importErrors.Count > 0)
                {
                    ExportErrorsToExcel(importErrors);
                }

                ViewState[ImportPreviewViewStateKey] = null;
                gvEmployeeImportPreview.DataSource = null;
                gvEmployeeImportPreview.DataBind();
                lblMessage.InnerText = "success-> " + success + " employee(s) imported successfully.";
                btnRefresh_Click(sender, e);
                ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "hideEmployeeImportModal", "hideEmployeeImportModal();", true);
            }
            catch (Exception ex)
            {
                lblMessage.InnerText = "error->" + ex.Message;
                ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "showEmployeeImportModal", "showEmployeeImportModal();", true);
            }
        }

        private DataTable ReadEmployeeImportExcel()
        {
            ExcelPackage.LicenseContext = LicenseContext.NonCommercial;
            DataTable dt = new DataTable();

            using (ExcelPackage package = new ExcelPackage(fuEmployeeExcel.PostedFile.InputStream))
            {
                ExcelWorksheet worksheet = package.Workbook.Worksheets.FirstOrDefault();
                if (worksheet == null || worksheet.Dimension == null) return dt;

                Dictionary<int, string> headers = new Dictionary<int, string>();
                for (int col = 1; col <= worksheet.Dimension.Columns; col++)
                {
                    string columnName = GetImportColumnName(worksheet.Cells[1, col].Text);
                    if (columnName.Length == 0) columnName = "Column" + col;
                    if (!dt.Columns.Contains(columnName)) dt.Columns.Add(columnName);
                    headers[col] = columnName;
                }

                for (int row = 2; row <= worksheet.Dimension.Rows; row++)
                {
                    DataRow dr = dt.NewRow();
                    bool hasValue = false;
                    for (int col = 1; col <= worksheet.Dimension.Columns; col++)
                    {
                        string value = worksheet.Cells[row, col].Text.Trim();
                        if (value.Length > 0) hasValue = true;
                        dr[headers[col]] = value;
                    }
                    if (hasValue) dt.Rows.Add(dr);
                }
            }

            return dt;
        }

        private DataTable BuildEmployeeImportPreview(DataTable excelData)
        {
            DataTable preview = CreateEmployeeImportPreviewTable();
            DataTable companyTable = LoadLookupTable("select CompanyName,CompanyId,ShortName from HRD_CompanyInfo order by CompanyName");
            DataTable departmentTable = LoadLookupTable("select DptName,DptId,CompanyId from HRD_Department where DptStatus=1 order by DptName");
            DataTable employeeTypeTable = LoadLookupTable("select EmpType,EmpTypeId from HRD_EmployeeType order by EmpType");
            DataTable designationTable = LoadLookupTable("select DsgName,DsgId,DptId from HRD_Designation where DsgStatus=1 order by DsgName");
            DataTable groupTable = LoadLookupTable("select GName,GId,DptId,CompanyId from HRD_Group where IsActive=1 order by GName");
            DataTable shiftTable = LoadLookupTable("select SftName,SftId,DptId,CompanyId from HRD_Shift where IsActive=1 order by SftName");
            DataTable empStatusTable = LoadLookupTable("select EmpStatus,EmpStatusName from HRD_EmpStatus order by EmpStatus");
            DataTable unitTable = LoadLookupTable("select UnitName,UnitId from HRDUnits order by UnitName");

            ViewState[ImportCompaniesViewStateKey] = companyTable;
            ViewState[ImportDepartmentsViewStateKey] = departmentTable;
            ViewState[ImportEmployeeTypesViewStateKey] = employeeTypeTable;
            ViewState[ImportDesignationsViewStateKey] = designationTable;
            ViewState[ImportGroupsViewStateKey] = groupTable;
            ViewState[ImportShiftsViewStateKey] = shiftTable;
            ViewState[ImportEmployeeStatusViewStateKey] = empStatusTable;
            ViewState[ImportUnitsViewStateKey] = unitTable;

            Dictionary<string, string> companies = BuildLookupDictionary(companyTable, "CompanyName", "CompanyId", null);
            Dictionary<string, string> departments = BuildLookupDictionary(departmentTable, "DptName", "DptId", "CompanyId");
            Dictionary<string, string> employeeTypes = BuildLookupDictionary(employeeTypeTable, "EmpType", "EmpTypeId", null);
            Dictionary<string, string> designations = BuildLookupDictionary(designationTable, "DsgName", "DsgId", "DptId");
            Dictionary<string, string> groups = BuildLookupDictionary(groupTable, "GName", "GId", "DptId");
            Dictionary<string, string> groupIds = BuildLookupDictionary(groupTable, "GId", "GId", "DptId");
            Dictionary<string, string> shifts = BuildLookupDictionary(shiftTable, "SftName", "SftId", "DptId");
            Dictionary<string, string> tblStatus = BuildLookupDictionary(empStatusTable, "EmpStatusName", "EmpStatus", null);
            Dictionary<string, string> units = BuildLookupDictionary(unitTable, "UnitName", "UnitId", null);


            int importRowId = 1;
            foreach (DataRow excelRow in excelData.Rows)
            {
                string dptname = excelRow["Department"].ToString();
                DataRow row = preview.NewRow();
                row["ImportRowId"] = importRowId;
                row["ExcelRowNo"] = importRowId + 1;
                importRowId++;
                row["CompanyName"] = GetExcelValue(excelRow, "CompanyName");
                row["EmpType"] = GetExcelValue(excelRow, "EmpType");
                row["SalaryType"] = GetExcelValue(excelRow, "SalaryType");
                row["Salary"] = GetExcelValue(excelRow, "Salary");
                row["FullName"] = GetExcelValue(excelRow, "FullName");
                row["NameBangla"] = GetExcelValue(excelRow, "NameBangla");
                row["Department"] = GetExcelValue(excelRow, "Department");
                row["Designation"] = GetExcelValue(excelRow, "Designation");
                row["Group"] = GetExcelValue(excelRow, "Group");
                row["Shift"] = GetExcelValue(excelRow, "Shift");
                string excelCardNo = GetExcelValue(excelRow, "EmpCardNo");
                row["EmpCardNo"] = "Auto Generate";
                row["RegID"] = excelCardNo.Length > 0 ? excelCardNo : GetExcelValue(excelRow, "RegID");
                row["EmpStatus"] = GetExcelValue(excelRow, "EmpStatus");
                row["Type"] = GetExcelValue(excelRow, "Type");
                row["DutyType"] = GetExcelValue(excelRow, "DutyType");
                row["PunchSource"] = GetExcelValue(excelRow, "PunchSource");
                row["AccountType"] = GetExcelValue(excelRow, "AccountType");
                row["AccountNumber"] = GetExcelValue(excelRow, "AccountNumber");
                row["WeekendType"] = GetExcelValue(excelRow, "WeekendType");
                row["WeekendDayName"] = GetExcelValue(excelRow, "WeekendDayName");
                row["JoiningDate"] = GetExcelValue(excelRow, "JoiningDate");
                row["CompanyName"] = GetExcelValue(excelRow, "CompanyName");
                row["UnitName"] = GetExcelValue(excelRow, "UnitName");
                string jjjj = row["DutyType"].ToString();
                List<string> errorFields = new List<string>();
                List<string> errors = new List<string>();
                string companyId = ViewState["__CompanyId__"].ToString();
                string dptId = FindChildLookupId(departments, companyId, row["Department"].ToString());
                string empTypeId = FindLookupId(employeeTypes, row["EmpType"].ToString());
                string dsgId = FindChildLookupId(designations, dptId, row["Designation"].ToString());
                string groupId = FindChildLookupId(groups, dptId, row["Group"].ToString());
                if (groupId.Length == 0)
                {
                    // Accept Group ID too when the Excel sheet contains an ID instead of the group name.
                    groupId = FindChildLookupId(groupIds, dptId, row["Group"].ToString());
                }
                string shiftId = FindChildLookupId(shifts, dptId, row["Shift"].ToString());
                string empStatusId = FindImportEmpStatusId(empStatusTable, tblStatus, row["EmpStatus"].ToString());
                string unitId = FindLookupId(units, row["UnitName"].ToString());
                AddImportError(errorFields, errors, "CompanyName", companyId, row["CompanyName"].ToString());
                AddImportError(errorFields, errors, "Department", dptId, row["Department"].ToString());
                AddImportError(errorFields, errors, "Designation", dsgId, row["Designation"].ToString());
                AddImportError(errorFields, errors, "Group", groupId, row["Group"].ToString());
                AddImportError(errorFields, errors, "Shift", shiftId, row["Shift"].ToString());
                AddImportError(errorFields, errors, "EmpType", empTypeId, row["EmpType"].ToString());
                AddImportError(errorFields, errors, "EmpStatus", empStatusId, row["EmpStatus"].ToString());
                AddImportError(errorFields, errors, "UnitName", unitId, row["UnitName"].ToString());

                row["CompanyId"] = companyId;
                row["DptId"] = dptId;
                row["DsgId"] = dsgId;
                row["GId"] = groupId;
                row["SftId"] = shiftId;
                row["EmpTypeId"] = empTypeId;
                row["SalaryTypeId"] = GetSalaryTypeId(row["SalaryType"].ToString());
                row["EmpStatusId"] = empStatusId;
                row["DutyType"] = row["DutyType"].ToString();
                row["WeekendType"] = row["WeekendType"].ToString();
                row["UnitId"] = unitId;
                row["ErrorFields"] = string.Join(",", errorFields);
                row["ErrorMessage"] = string.Join("; ", errors);
                string jjjjs = row["DutyType"].ToString();
                preview.Rows.Add(row);
            }

            return preview;
        }

        private DataTable CreateEmployeeImportPreviewTable()
        {
            DataTable dt = new DataTable();
            string[] columns = { "ImportRowId", "ExcelRowNo", "CompanyName", "EmpType", "SalaryType", "Salary", "FullName", "NameBangla", "Department", "Designation", "Group", "Shift", "EmpCardNo", "RegID", "EmpStatus", "Type", "DutyType", "PunchSource", "WeekendType", "WeekendDayName", "JoiningDate", "CompanyId", "DptId", "DsgId", "GId", "SftId", "EmpTypeId", "SalaryTypeId", "EmpStatusId", "DutyTypeId", "WeekendTypeId", "ErrorFields", "ErrorMessage","UnitName", "UnitId", "AccountType", "AccountNumber" };
            foreach (string column in columns) dt.Columns.Add(column);
            return dt;
        }

        private DataTable LoadLookupTable(string query)
        {
            using (SqlCommand cmd = new SqlCommand(query, sqlDB.connection))
            {
                using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);
                    return dt;
                }
            }
        }

        private Dictionary<string, string> BuildLookupDictionary(DataTable table, string textColumn, string valueColumn, string parentColumn)
        {
            Dictionary<string, string> data = new Dictionary<string, string>();
            foreach (DataRow row in table.Rows)
            {
                string key = NormalizeImportKey(row[textColumn].ToString());
                if (parentColumn != null) key = NormalizeImportParentKey(row[parentColumn].ToString()) + "|" + key;
                if (!data.ContainsKey(key)) data.Add(key, row[valueColumn].ToString());
            }
            return data;
        }

        private string FindLookupId(Dictionary<string, string> lookup, string name)
        {
            string key = NormalizeImportKey(name);
            return lookup.ContainsKey(key) ? lookup[key] : "";
        }

        private string FindImportEmpStatusId(DataTable empStatusTable, Dictionary<string, string> lookup, string empStatus)
        {
            string id = FindLookupId(lookup, empStatus);
            if (id.Length > 0) return id;

            string key = NormalizeImportKey(empStatus);
            foreach (DataRow row in empStatusTable.Rows)
            {
                string value = row["EmpStatus"].ToString();
                if (value == empStatus || NormalizeImportKey(value) == key) return value;
            }

            string fallbackId = GetEmpStatusId(empStatus);
            foreach (DataRow row in empStatusTable.Rows)
            {
                if (row["EmpStatus"].ToString() == fallbackId) return fallbackId;
            }

            return "";
        }

        private string FindChildLookupId(Dictionary<string, string> lookup, string parentId, string name)
        {
            if (parentId.Length == 0) return "";
            string key = NormalizeImportParentKey(parentId) + "|" + NormalizeImportKey(name);
            if (lookup.ContainsKey(key)) return lookup[key];

            string commonKey = "0|" + NormalizeImportKey(name);
            return lookup.ContainsKey(commonKey) ? lookup[commonKey] : "";
        }

        private void BindEmployeeImportPreview()
        {
            DataTable previewData = ViewState[ImportPreviewViewStateKey] as DataTable;
            gvEmployeeImportPreview.DataSource = previewData;
            gvEmployeeImportPreview.DataBind();
            btnSubmitEmployeeImport.Enabled = previewData != null && previewData.Rows.Count > 0;
            lblImportSummary.Text = previewData == null ? "" : "Rows: " + previewData.Rows.Count + " | Problem rows: " + CountEmployeeImportErrors(previewData);
        }

        private bool HasEmployeeImportErrors(DataTable previewData)
        {
            return CountEmployeeImportErrors(previewData) > 0;
        }

        private int CountEmployeeImportErrors(DataTable previewData)
        {
            int count = 0;
            foreach (DataRow row in previewData.Rows)
            {
                string lengthd = row["ErrorFields"].ToString();
                if (row["ErrorFields"].ToString().Length > 0) count++;
            }
            return count;
        }

        private List<EmployeeImportItem> CollectEmployeeImportItemsFromGrid(DataTable previewData)
        {
            List<EmployeeImportItem> items = new List<EmployeeImportItem>();
            SyncEmployeeImportPreviewFromGrid(previewData, true, items);
            ViewState[ImportPreviewViewStateKey] = previewData;
            return items;
        }

        private void SyncEmployeeImportPreviewFromGrid(DataTable previewData, bool validate, List<EmployeeImportItem> items = null)
        {
            foreach (GridViewRow gridRow in gvEmployeeImportPreview.Rows)
            {
                string importRowId = gvEmployeeImportPreview.DataKeys[gridRow.RowIndex].Value.ToString();
                DataRow row = previewData.Select("ImportRowId='" + importRowId.Replace("'", "''") + "'").FirstOrDefault();
                if (row == null) continue;

                DropDownList ddlCompany = (DropDownList)gridRow.FindControl("ddlImportCompany");
                DropDownList ddlEmpType = (DropDownList)gridRow.FindControl("ddlImportEmpType");
                DropDownList ddlDepartment = (DropDownList)gridRow.FindControl("ddlImportDepartment");
                DropDownList ddlDesignation = (DropDownList)gridRow.FindControl("ddlImportDesignation");
                DropDownList ddlGroup = (DropDownList)gridRow.FindControl("ddlImportGroup");
                DropDownList ddlShift = (DropDownList)gridRow.FindControl("ddlImportShift");
                DropDownList ddlEmpstatus = (DropDownList)gridRow.FindControl("ddlEmpstatus");
                DropDownList ddlUnitRow = (DropDownList)gridRow.FindControl("ddlImportUnit");

                List<string> errorFields = new List<string>();
                List<string> errors = new List<string>();
                if (validate)
                {
                    //ValidateSelectedDropdown(errorFields, errors, "CompanyName", ddlCompany);
                    ValidateSelectedDropdown(errorFields, errors, "EmpType", ddlEmpType);
                    ValidateSelectedDropdown(errorFields, errors, "Department", ddlDepartment);
                    ValidateSelectedDropdown(errorFields, errors, "Designation", ddlDesignation);
                    ValidateSelectedDropdown(errorFields, errors, "Group", ddlGroup);
                    ValidateSelectedDropdown(errorFields, errors, "Shift", ddlShift);
                    ValidateSelectedDropdown(errorFields, errors, "EmpStatus", ddlEmpstatus);
                    ValidateSelectedDropdown(errorFields, errors, "UnitName", ddlUnitRow);
                }
                row["UnitId"] = ddlUnitRow.SelectedValue;
                row["CompanyId"] = ddlCompany.SelectedValue;
                row["EmpTypeId"] = ddlEmpType.SelectedValue;
                row["DptId"] = ddlDepartment.SelectedValue;
                row["DsgId"] = ddlDesignation.SelectedValue;
                row["GId"] = ddlGroup.SelectedValue;
                row["SftId"] = ddlShift.SelectedValue;
                row["EmpStatusId"] = ddlEmpstatus.SelectedValue;
                row["ErrorFields"] = string.Join(",", errorFields);
                row["ErrorMessage"] = string.Join("; ", errors);

                if (items != null)
                {
                    items.Add(new EmployeeImportItem
                    {
                        CompanyId = ddlCompany.SelectedValue,
                        EmpTypeId = ddlEmpType.SelectedValue,
                        DptId = ddlDepartment.SelectedValue,
                        DsgId = ddlDesignation.SelectedValue,
                        GId = ddlGroup.SelectedValue,
                        SftId = ddlShift.SelectedValue,
                        EmpstatusId = ddlEmpstatus.SelectedValue,
                        UnitId = ddlUnitRow.SelectedValue,
                        Row = row
                    });
                }
            }
        }

        private void ValidateSelectedDropdown(List<string> errorFields, List<string> errors, string fieldName, DropDownList ddl)
        {
            if (ddl != null && ddl.SelectedValue.Length > 0) return;
            errorFields.Add(fieldName);
            errors.Add(fieldName + " required");
        }

        private void BindImportDropdown(DropDownList ddl, DataTable source, string textField, string valueField, string selectedValue)
        {
            if (ddl == null || source == null) return;

            ddl.DataTextField = textField;
            ddl.DataValueField = valueField;
            ddl.DataSource = source;
            ddl.DataBind();
            ddl.Items.Insert(0, new ListItem("", ""));

            if (selectedValue.Length > 0 && ddl.Items.FindByValue(selectedValue) != null)
            {
                ddl.SelectedValue = selectedValue;
            }

            ddl.Attributes["onchange"] = "clearEmployeeImportCellError(this)";
        }

        private bool ImportPreviewEmployee(EmployeeImportItem item,DataRow excelRow)
        {
            try
            {
                DataRow row = item.Row;
                System.Data.SqlTypes.SqlDateTime nullDate = System.Data.SqlTypes.SqlDateTime.Null;
                string empId = LoadEmployeeImportEmpId();
                string joiningDate = GetImportDate(row["JoiningDate"].ToString());
                string empCardNo = GenerateEmployeeImportCardNo(ViewState["__CompanyId__"].ToString());
                row["EmpCardNo"] = empCardNo;
                bool isRegExist = IsEmpProximityNoExists(row["RegID"].ToString(), ViewState["__CompanyId__"].ToString());
                if (!isRegExist)
                    row["RegID"] = row["RegID"].ToString().Length > 0 ? row["RegID"].ToString() : row["EmpCardNo"].ToString();
                else
                {
                    throw new Exception("RegID (EmpProximityNo) already exists: " + row["RegID"].ToString());
                }
                string weekednType = row["WeekendType"].ToString();
                string dutyType = row["DutyType"].ToString();


                using (SqlCommand cmd = new SqlCommand("saveEmployeeInfo", sqlDB.connection))
                {


                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@EmpId", empId);
                    cmd.Parameters.AddWithValue("@CompanyId", ViewState["__CompanyId__"].ToString());
                    cmd.Parameters.AddWithValue("@EmpTypeId", Convert.ToInt32(item.EmpTypeId));
                    cmd.Parameters.AddWithValue("@EmpName", row["FullName"].ToString());
                    cmd.Parameters.AddWithValue("@NickName", row["FullName"].ToString());
                    cmd.Parameters.AddWithValue("@EmpNameBn", row["NameBangla"].ToString());
                    cmd.Parameters.AddWithValue("@EmpCardNo", empCardNo);
                    cmd.Parameters.AddWithValue("@EmpProximityNo", row["RegID"].ToString());
                    cmd.Parameters.AddWithValue("@PunchType", 0);
                    cmd.Parameters.AddWithValue("@RealProximityNo", row["RegID"].ToString());
                    cmd.Parameters.AddWithValue("@EmpStatus", row["EmpStatusId"].ToString());
                    cmd.Parameters.AddWithValue("@SftId", item.SftId);
                    cmd.Parameters.AddWithValue("@EmpJoiningDate", joiningDate);
                    cmd.Parameters.AddWithValue("@ShiftTransferDate", joiningDate);
                    cmd.Parameters.AddWithValue("@EarnedLeave", 0);
                    cmd.Parameters.AddWithValue("@EarnedLeaveEffectedFrom", nullDate);
                    cmd.Parameters.AddWithValue("@EmpPicture", "");
                    cmd.Parameters.AddWithValue("@SignatureImage", "");
                    cmd.Parameters.AddWithValue("@Type", row["Type"].ToString());
                    cmd.Parameters.AddWithValue("@ExpireDate", nullDate);
                    cmd.Parameters.AddWithValue("@PreCompanyId", item.CompanyId);
                    cmd.Parameters.AddWithValue("@PreEmpTypeId", Convert.ToInt32(item.EmpTypeId));
                    cmd.Parameters.AddWithValue("@PreDptId", item.DptId);
                    cmd.Parameters.AddWithValue("@DptId", item.DptId);
                    cmd.Parameters.AddWithValue("@PreDsgId", item.DsgId);
                    cmd.Parameters.AddWithValue("@DsgId", item.DsgId);
                    cmd.Parameters.AddWithValue("@PreGId", item.GId);
                    cmd.Parameters.AddWithValue("@GId", item.GId);
                    cmd.Parameters.AddWithValue("@PreEmpStatus", row["EmpStatusId"].ToString());
                    cmd.Parameters.AddWithValue("@DateofUpdate", DateTime.Now.ToString("yyyy-MM-dd"));
                    cmd.Parameters.AddWithValue("@TypeOfChange", "s");
                    cmd.Parameters.AddWithValue("@EffectiveMonth", "");
                    cmd.Parameters.AddWithValue("@OrderRefNo", "");
                    cmd.Parameters.AddWithValue("@OrderRefDate", nullDate);
                    cmd.Parameters.AddWithValue("@Remarks", "");
                    cmd.Parameters.AddWithValue("@ActiveSalary", 1);
                    cmd.Parameters.AddWithValue("@EarnLeaveDate", joiningDate);
                    cmd.Parameters.AddWithValue("@IsActive", 1);
                    cmd.Parameters.AddWithValue("@CustomOrdering", 0);
                    cmd.Parameters.AddWithValue("@TIN", "");
                    cmd.Parameters.AddWithValue("@PreSalaryType", row["SalaryTypeId"].ToString());
                    cmd.Parameters.AddWithValue("@SalaryType", row["SalaryTypeId"].ToString());
                    cmd.Parameters.AddWithValue("@PreEmpDutyType", row["DutyType"].ToString());
                    cmd.Parameters.AddWithValue("@EmpDutyType", row["DutyType"].ToString());
                    cmd.Parameters.AddWithValue("@AuthorizedPerson", true);
                    cmd.Parameters.AddWithValue("@WeekendType", row["WeekendType"].ToString());
                    cmd.Parameters.AddWithValue("@Weekend", row["WeekendDayName"].ToString());
                    cmd.Parameters.AddWithValue("@UnitId", item.UnitId.Length > 0 ? item.UnitId : "0");
                    cmd.Parameters.AddWithValue("@CreatedBy", item.UnitId.Length > 0 ? item.UnitId : "0");

                    object result = cmd.ExecuteScalar();
                    bool isSaved = result != null && Convert.ToInt32(result) > 0;
                    if (isSaved)
                    {
                        UpdateEmployeeImportSalary(empId, empCardNo, row["Salary"].ToString());
                        UpdateEmployeeImportPunchSource(empId, row["PunchSource"].ToString());
                        UpdateEmployeeImportAccount(empId, empCardNo, row["AccountType"].ToString(), row["AccountNumber"].ToString());
                    }
                    return isSaved;
                }
            }
            catch (Exception ex)
            {

                throw;
            }
            
            
        }

        private void UpdateEmployeeImportSalary(string empId, string empCardNo, string salaryText)
        {
            decimal salary;
            if (!decimal.TryParse((salaryText ?? "").Replace(",", ""), NumberStyles.Any, CultureInfo.InvariantCulture, out salary))
            {
                salary = 0;
            }

            using (SqlCommand cmd = new SqlCommand(
                "UPDATE Personnel_EmployeeInfo SET EmpJoinigSalary=@Salary WHERE EmpId=@EmpId; " +
                "UPDATE Personnel_EmpCurrentStatus SET EmpPresentSalary=@Salary WHERE EmpId=@EmpId AND EmpCardNo=@EmpCardNo AND ActiveSalary=1;",
                sqlDB.connection))
            {
                cmd.Parameters.AddWithValue("@Salary", salary);
                cmd.Parameters.AddWithValue("@EmpId", empId);
                cmd.Parameters.AddWithValue("@EmpCardNo", empCardNo);
                cmd.ExecuteNonQuery();
            }
        }

        private void UpdateEmployeeImportPunchSource(string empId, string punchSource)
        {
            using (SqlCommand cmd = new SqlCommand(
                "UPDATE Personnel_EmployeeInfo SET PunchSource=@PunchSource WHERE EmpId=@EmpId",
                sqlDB.connection))
            {
                cmd.Parameters.AddWithValue("@EmpId", empId);
                cmd.Parameters.AddWithValue("@PunchSource", string.IsNullOrWhiteSpace(punchSource)
                    ? (object)DBNull.Value
                    : punchSource.Trim());
                cmd.ExecuteNonQuery();
            }
        }

        private void UpdateEmployeeImportAccount(string empId, string empCardNo, string accountType, string accountNumber)
        {
            using (SqlCommand cmd = new SqlCommand(
                "UPDATE Personnel_EmpCurrentStatus SET BankAcountType=@AccountType, EmpAccountNo=@EmpAccountNo WHERE EmpId=@EmpId AND EmpCardNo=@EmpCardNo AND ActiveSalary=1",
                sqlDB.connection))
            {
                cmd.Parameters.AddWithValue("@EmpId", empId);
                cmd.Parameters.AddWithValue("@EmpCardNo", empCardNo);
                cmd.Parameters.AddWithValue("@AccountType", string.IsNullOrWhiteSpace(accountType)
                    ? (object)DBNull.Value
                    : accountType.Trim());
                cmd.Parameters.AddWithValue("@EmpAccountNo", (accountNumber ?? "").Trim());
                cmd.ExecuteNonQuery();
            }
        }

        private string GenerateEmployeeImportCardNo(string companyId)
        {
            companyId = (companyId ?? "").Trim();
            if (companyId.Length == 0) return "";

            DataTable company = new DataTable();
            sqlDB.fillDataTable("Select StartCardNo,ShortName,FlatCode,CardNoDigits From HRD_CompanyInfo where CompanyId='" + companyId + "'", company);
            if (company.Rows.Count == 0) return "";

            string shortName = company.Rows[0]["ShortName"].ToString();
            string flatCode = company.Rows[0]["FlatCode"].ToString();
            string startCardNo = company.Rows[0]["StartCardNo"].ToString();
            int cardNoDigits = 0;
            int.TryParse(company.Rows[0]["CardNoDigits"].ToString(), out cardNoDigits);

            DataTable dt = new DataTable();
            int startIndex = 8 + flatCode.Length;
            string cmd = "select max(convert(int,substring(EmpCardNo," + startIndex + ",15) ))as MaxCardNo,substring(EmpCardNo," + startIndex + ",15) as EmpCardNo from v_Personnel_EmpCurrentStatus  " +
                "where CompanyId='" + companyId + "'  group by substring(EmpCardNo," + startIndex + ",15) having max(convert(int,substring(EmpCardNo," + startIndex + ",15) ))=(select max(convert(int,substring(EmpCardNo," + startIndex + ",15) )) from v_Personnel_EmpCurrentStatus  " +
                "where CompanyId='" + companyId + "')";
            sqlDB.fillDataTable(cmd, dt);

            string newCardNo = startCardNo;
            if (dt.Rows.Count > 0 && dt.Rows[0]["MaxCardNo"].ToString().Length > 0)
            {
                string maxCardNo = dt.Rows[0]["EmpCardNo"].ToString();
                if (maxCardNo.Length > cardNoDigits) cardNoDigits = maxCardNo.Length;
                newCardNo = (int.Parse(maxCardNo) + 1).ToString();
            }

            if (cardNoDigits > 0) newCardNo = newCardNo.PadLeft(cardNoDigits, '0');
            return shortName + DateTime.Now.Year + flatCode + newCardNo;
        }


        private bool IsEmpProximityNoExists(string regId, string companyId)
        {
            if (string.IsNullOrWhiteSpace(regId))
                return false;

            using (SqlCommand cmd = new SqlCommand(
                "SELECT COUNT(1) FROM Personnel_EmployeeInfo WHERE EmpProximityNo = @EmpProximityNo AND CompanyId = @CompanyId",
                sqlDB.connection))
            {
                cmd.Parameters.AddWithValue("@EmpProximityNo", regId);
                cmd.Parameters.AddWithValue("@CompanyId", companyId);

                int count = Convert.ToInt32(cmd.ExecuteScalar());
                return count > 0;
            }
        }

        private string LoadEmployeeImportEmpId()
        {
            DataTable dt = new DataTable();
            sqlDB.fillDataTable("Select Max(SL) as SL From Personnel_EmployeeInfo", dt);
            if (dt.Rows[0]["SL"].ToString() == "") return "00000001";

            DataTable dtEMPID = new DataTable();
            sqlDB.fillDataTable("Select EmpId From Personnel_EmployeeInfo where SL=" + dt.Rows[0]["SL"].ToString(), dtEMPID);
            int nextId = int.Parse(dtEMPID.Rows[0]["EmpId"].ToString()) + 1;
            return nextId.ToString().PadLeft(8, '0');
        }

        private string GetCurrentCompanyId()
        {
            if (ddlCompanyList.SelectedValue.Length > 0 && ddlCompanyList.SelectedValue != "0000") return ddlCompanyList.SelectedValue;
            return ViewState["__CompanyId__"].ToString();
        }

        private string GetExcelValue(DataRow row, string columnName)
        {
            string normalizedColumn = GetImportColumnName(columnName);
            return row.Table.Columns.Contains(normalizedColumn) ? row[normalizedColumn].ToString().Trim() : "";
        }

        private string GetImportColumnName(string columnName)
        {
            string key = NormalizeImportKey(columnName);
            if (key == "department" || key == "departmentname" || key == "departmentt" || key == "departmen.t") return "Department";
            if (key == "companyname" || key == "company") return "CompanyName";
            if (key == "designation" || key == "designationname" || key == "dsgname") return "Designation";
            if (key == "group" || key == "groupname" || key == "groupid" || key == "gid") return "Group";
            if (key == "shift") return "Shift";
            if (key == "emptype") return "EmpType";
            if (key == "salarytype") return "SalaryType";
            if (key == "salary" || key == "grosssalary" || key == "presentsalary" || key == "emppresentsalary") return "Salary";
            if (key == "fullname" || key == "name") return "FullName";
            if (key == "namebangla" || key == "banglaname") return "NameBangla";
            if (key == "empcardno") return "EmpCardNo";
            if (key == "regid" || key == "registrationid") return "RegID";
            if (key == "empstatus") return "EmpStatus";
            if (key == "type") return "Type";
            if (key == "dutytype") return "DutyType";
            if (key == "punchsource") return "PunchSource";
            if (key == "accounttype" || key == "paymenttype" || key == "salarycount") return "AccountType";
            if (key == "accountnumber" || key == "accountno" || key == "accno" || key == "empaccountno") return "AccountNumber";
            if (key == "weekendtype") return "WeekendType";
            if (key == "weekenddayname" || key == "weekendday" || key == "weekend") return "WeekendDayName";
            if (key == "joiningdate") return "JoiningDate";
            if (key == "unitname" || key == "unit") return "UnitName";
            return key;
        }

        private string NormalizeImportKey(string value)
        {
            // Treat names such as "HR & Admin" and "HR and Admin" as the same value.
            string normalizedValue = (value ?? "").Trim().ToLower().Replace("&", "and");
            return new string(normalizedValue.Where(char.IsLetterOrDigit).ToArray());
        }

        private string NormalizeImportParentKey(string value)
        {
            string key = NormalizeImportKey(value);
            if (key.Length > 0 && key.All(char.IsDigit))
            {
                key = key.TrimStart('0');
                return key.Length == 0 ? "0" : key;
            }

            return key;
        }

        private void AddImportError(List<string> errorFields, List<string> errors, string fieldName, string id, string value)
        {
            if (id.Length > 0) return;
            errorFields.Add(fieldName);
            errors.Add(fieldName + " not found: " + value);
        }

        private void MarkImportErrorCellIfBlank(GridViewRow row, DropDownList ddl, int cellIndex)
        {
            if (ddl == null || ddl.SelectedValue.Length == 0) row.Cells[cellIndex].CssClass = "import-error-cell";
        }

        private string GetSalaryTypeId(string salaryType)
        {
            string value = salaryType.Trim().ToLower();
            if (value == "scale" || value == "0") return "0";
            if (value == "gross" || value == "1") return "1";
            return "2";
        }

        private string GetEmpStatusId(string empStatus)
        {
            string value = empStatus.Trim().ToLower();
            if (value == "" || value == "active" || value == "running") return "1";
            if (value == "inactive") return "0";
            return empStatus;
        }

        private string GetDutyTypeId(string dutyType)
        {
            string value = dutyType.Trim().ToLower();
            return value == "roster" || value == "1" ? "1" : "0";
        }

        private string GetWeekendTypeId(string weekendType)
        {
            string value = weekendType.Trim().ToLower();
            return value == "special" || value == "1" ? "1" : "0";
        }

        private string GetImportDate(string dateText)
        {
            DateTime date;
            string[] formats = { "dd-MM-yyyy", "d-M-yyyy", "dd/MM/yyyy", "d/M/yyyy", "yyyy-MM-dd", "M/d/yyyy", "MM/dd/yyyy" };
            if (DateTime.TryParseExact(dateText, formats, CultureInfo.InvariantCulture, DateTimeStyles.None, out date) || DateTime.TryParse(dateText, out date))
            {
                return date.ToString("yyyy-MM-dd");
            }
            return DateTime.Now.ToString("yyyy-MM-dd");
        }



        private void ExportErrorsToExcel(List<EmployeeImportErrorItem> errors)
        {
            using (ExcelPackage package = new ExcelPackage())
            {
                ExcelWorksheet ws = package.Workbook.Worksheets.Add("Import Errors");

                string[] headers = {
            "EmpType", "SalaryType", "Salary", "FullName", "NameBangla", "Department",
            "Designation", "Group", "Shift", "EmpCardNo", "Reg.ID", "EmpStatus",
            "Type", "DutyType", "PunchSource", "AccountType", "AccountNumber", "WeekendType", "Weekend Day Name", "JoiningDate", "CompanyName", "UnitName", "ErrorReason"
        };

                for (int i = 0; i < headers.Length; i++)
                {
                    ws.Cells[1, i + 1].Value = headers[i];
                    ws.Cells[1, i + 1].Style.Font.Bold = true;
                    ws.Cells[1, i + 1].Style.Fill.PatternType = ExcelFillStyle.Solid;
                    ws.Cells[1, i + 1].Style.Fill.BackgroundColor.SetColor(Color.LightGray);
                }

                int r = 2;
                foreach (var e in errors)
                {
                    ws.Cells[r, 1].Value = e.EmpType;
                    ws.Cells[r, 2].Value = e.SalaryType;
                    ws.Cells[r, 3].Value = e.Salary;
                    ws.Cells[r, 4].Value = e.FullName;
                    ws.Cells[r, 5].Value = e.NameBangla;
                    ws.Cells[r, 6].Value = e.Department;
                    ws.Cells[r, 7].Value = e.Designation;
                    ws.Cells[r, 8].Value = e.Group;
                    ws.Cells[r, 9].Value = e.Shift;
                    ws.Cells[r, 10].Value = e.EmpCardNo;
                    ws.Cells[r, 11].Value = e.RegID;
                    ws.Cells[r, 12].Value = e.EmpStatus;
                    ws.Cells[r, 13].Value = e.Type;
                    ws.Cells[r, 14].Value = e.DutyType;
                    ws.Cells[r, 15].Value = e.PunchSource;
                    ws.Cells[r, 16].Value = e.AccountType;
                    ws.Cells[r, 17].Value = e.AccountNumber;
                    ws.Cells[r, 18].Value = e.WeekendType;
                    ws.Cells[r, 19].Value = e.WeekendDayName;
                    ws.Cells[r, 20].Value = e.JoiningDate;
                    ws.Cells[r, 21].Value = e.CompanyName;
                    ws.Cells[r, 22].Value = e.UnitName;
                    ws.Cells[r, 23].Value = e.ErrorReason;
                    r++;
                }

                ws.Cells[ws.Dimension.Address].AutoFitColumns();

                string fileName = "ImportErrors_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".xlsx";

                Response.Clear();
                Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                Response.AddHeader("content-disposition", "attachment;filename=" + fileName);
                Response.BinaryWrite(package.GetAsByteArray());
                Response.Flush();
                HttpContext.Current.ApplicationInstance.CompleteRequest();
            }
        }


        private EmployeeImportErrorItem BuildErrorItemFromExcelRow(DataRow excelRow, string reason)
        {
            return new EmployeeImportErrorItem
            {
                EmpType = excelRow["EmpType"].ToString(),
                SalaryType = excelRow["SalaryType"].ToString(),
                Salary = excelRow["Salary"].ToString(),
                FullName = excelRow["FullName"].ToString(),
                NameBangla = excelRow["NameBangla"].ToString(),
                Department = excelRow["Department"].ToString(),
                Designation = excelRow["Designation"].ToString(),
                Group = excelRow["Group"].ToString(),
                Shift = excelRow["Shift"].ToString(),
                EmpCardNo = excelRow["EmpCardNo"].ToString(),
                RegID = excelRow["RegID"].ToString(),
                EmpStatus = excelRow["EmpStatus"].ToString(),
                Type = excelRow["Type"].ToString(),
                DutyType = excelRow["DutyType"].ToString(),
                PunchSource = excelRow["PunchSource"].ToString(),
                AccountType = excelRow["AccountType"].ToString(),
                AccountNumber = excelRow["AccountNumber"].ToString(),
                WeekendType = excelRow["WeekendType"].ToString(),
                WeekendDayName = excelRow["WeekendDayName"].ToString(),
                JoiningDate = excelRow["JoiningDate"].ToString(),
                CompanyName = excelRow["CompanyName"].ToString(),
                UnitName = excelRow["UnitName"].ToString(),
                ErrorReason = reason
            };
        }



        //private void loadDepartMents()
        //{
        //    if (Session["__dataAceesLevel__"].ToString() == "4")
        //    {
        //        classes.commonTask.loadDepartmentListByCompany(ddlDepartmentList, ViewState["__CompanyId__"].ToString(), Session["__dataAccesPemission__"].ToString());

        //    }
        //    else if (Session["__dataAceesLevel__"].ToString() == "3")
        //    {

        //        classes.commonTask.loadDepartmentListByCompany(ddlDepartmentList, ViewState["__CompanyId__"].ToString(), "");
        //    }
        //    else if (Session["__dataAceesLevel__"].ToString() == "2")
        //    {
        //        classes.commonTask.loadDepartmentListByCompany(ddlDepartmentList, ViewState["__CompanyId__"].ToString(), ViewState["__dptID__"].ToString());

        //    }
        //    //classes.commonTask.loadDepartmentListByCompany(ddlDepartmentList, ViewState["__CompanyId__"].ToString());
        //}
    }
}
