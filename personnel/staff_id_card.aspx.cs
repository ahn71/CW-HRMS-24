using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using adviitRuntimeScripting;
using System.Data;
using System.Data.SqlClient;
using SigmaERP.classes;
using ComplexScriptingSystem;
using SigmaERP.hrms.BLL;

namespace SigmaERP.personnel
{
    public partial class staff_id_card : System.Web.UI.Page
    {
        //permission=277
        DataTable dt;
        string CompanyID = "";
        protected void Page_Load(object sender, EventArgs e)
        {
            int[] pagePermission = { 277 };
            sqlDB.connectionString = Glory.getConnectionString();
            sqlDB.connectDB();
            if (!IsPostBack)
            {
                int[] userPagePermition = AccessControl.hasPermission(pagePermission);
                if (!userPagePermition.Any())
                    Response.Redirect(Routing.defualtUrl);

                setPrivilege();               
                LoadEmpTypeWithAll();
                ddlBranch.SelectedValue = ViewState["__CompanyId__"].ToString();
                LoadUnits();
                trddldepname.Visible = false;
                trddlempcardno.Visible = false;
                LoadAllStaff();
                if (!classes.commonTask.HasBranch())
                 ddlBranch.Enabled = false;
                
            }
        }
        private void setPrivilege()
        {
            try
            {
                HttpCookie getCookies = Request.Cookies["userInfo"];
                string getUserId = getCookies["__getUserId__"].ToString();
                ViewState["__CompanyId__"] = getCookies["__CompanyId__"].ToString();
                ViewState["__UserType__"] = getCookies["__getUserType__"].ToString();
                classes.commonTask.LoadBranch(ddlBranch, ViewState["__CompanyId__"].ToString());
                //string[] AccessPermission = new string[0];                
                //System.Web.UI.HtmlControls.HtmlTable a = tblGenerateType;
                //AccessPermission = checkUserPrivilege.checkUserPrivilegeForReport(ViewState["__CompanyId__"].ToString(), getUserId, ComplexLetters.getEntangledLetters(ViewState["__UserType__"].ToString()), "staff_id_card.aspx", ddlBranch, WarningMessage, tblGenerateType, btnpreview);
                //ViewState["__ReadAction__"] = AccessPermission[0];

               

            }
            catch { }

        }
        private void LoadAllStaff()
        {
            try
            {
                CompanyID = (ddlBranch.SelectedValue == "0000") ? ViewState["__CompanyId__"].ToString() : ddlBranch.SelectedValue;
                string condition = AccessControl.loadEmpCardNumber(CompanyID);
                dt = new DataTable();
                sqlDB.fillDataTable("Select MAX(SN) as SN,EmpId,EmpId,EmpCardNo+'('+EmpProximityNo+')' +' [ '+EmpName+' ]' as EmpCardNo  From v_EmployeeDetails where CompanyId='" + CompanyID + "'" + EmpTypeFilter() + " and EmpStatus in ('1','8')" +
                                    " and  ActiveSalary='True' and "+ condition + UnitFilter() + " Group by EmpId,EmpCardNo,EmpName,DptCode,CustomOrdering,EmpProximityNo order by DptCode,CustomOrdering", dt);
                lstAll.DataSource = dt;
                lstAll.DataTextField = "EmpCardNo";
                lstAll.DataValueField = "SN";
                lstAll.DataBind();
            }
            catch { }
        }

        protected void rdbAll_CheckedChanged(object sender, EventArgs e)
        {
            try
            {
                rdbDeptWise.Checked = false;
                rdbIndividual.Checked = false;
                trddldepname.Visible = false;
                trddlempcardno.Visible = false;
                workerlist.Visible = true;                
                lstSelected.Items.Clear();
                LoadAllStaff();
            }
            catch { }
        }

        protected void rdbDeptWise_CheckedChanged(object sender, EventArgs e)
        {
            try
            {
                rdbAll.Checked = false;
                rdbIndividual.Checked = false;
                trddldepname.Visible = true;
                trddlempcardno.Visible = false;
                workerlist.Visible = true;
                lstAll.Items.Clear();
                lstSelected.Items.Clear();
                CompanyID = (ddlBranch.SelectedValue == "0000") ? ViewState["__CompanyId__"].ToString() : ddlBranch.SelectedValue;
                 classes.commonTask.loadDepartmentListByCompany(ddlDepName, CompanyID);
                
                ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
            }
            catch { }
        }

        protected void rdbIndividual_CheckedChanged(object sender, EventArgs e)
        {
            try
            {
                rdbAll.Checked = false;
                rdbDeptWise.Checked = false;
                trddldepname.Visible = false;
                trddlempcardno.Visible = true;
                workerlist.Visible = false;
                LoadStaffCardNo(ddlEmpCardNo);
                lstAll.Items.Clear();
                lstSelected.Items.Clear();
                ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
            }
            catch { }
        }
        private void LoadStaffCardNo(DropDownList dl)
        {
            CompanyID = (ddlBranch.SelectedValue == "0000") ? ViewState["__CompanyId__"].ToString() : ddlBranch.SelectedValue;
            dt = new DataTable();
            sqlDB.fillDataTable("Select MAX(SN) as SN,EmpId, EmpId,EmpCardNo+'('+EmpProximityNo+')' +' [ '+EmpName+' ]' as EmpCardNo  From v_EmployeeDetails where CompanyId='" + CompanyID + "'" + EmpTypeFilter() + " and EmpStatus in ('1','8') and  ActiveSalary='True'" + UnitFilter() + " Group by EmpId,EmpCardNo,EmpName,DptCode,CustomOrdering,EmpProximityNo order by DptCode,CustomOrdering", dt);
            dl.DataSource = dt;
            dl.DataTextField = "EmpCardNo";
            dl.DataValueField = "SN";
            dl.DataBind();
        }

        protected void ddlDepName_SelectedIndexChanged(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
            LoadDiptwiseCardNo();
            lstSelected.Items.Clear();
        }
        private void LoadDiptwiseCardNo()
        {
            
            CompanyID = (ddlBranch.SelectedValue == "0000") ? ViewState["__CompanyId__"].ToString() : ddlBranch.SelectedValue;
            dt = new DataTable();
            sqlDB.fillDataTable("Select MAX(SN) as SN,EmpId,EmpCardNo+' [ '+EmpName+' ]' as EmpCardNo  From v_EmployeeDetails where CompanyId='" + CompanyID + "' and DptId= '"+ddlDepName.SelectedValue+"'" + EmpTypeFilter() + " and EmpStatus in ('1','8')" +
                                    " and  ActiveSalary='True'" + UnitFilter() + " Group by EmpId,EmpCardNo,EmpName,CustomOrdering order by CustomOrdering", dt); lstAll.DataSource = dt;
            lstAll.DataTextField = "EmpCardNo";
            lstAll.DataValueField = "SN";
            lstAll.DataBind();
        }

        protected void btnpreview_Click(object sender, EventArgs e)
        {
            IDCardForRSS();
        }
        private void IDCardForRSS()
        {
            string report = "";
            if (rblEmpType.SelectedValue == "1")
            {
                report = "WorkerIDCardRSS";
            }
            else if (rblEmpType.SelectedValue == "2")
            {
                report = "StaffIDCardRSS";
            }
            else if (rblEmpType.SelectedValue == "3")
            {
                report = "StaffOfficerIDCard";
            }
            if (rdbAll.Checked == true || rdbDeptWise.Checked == true)
            {
                if (rdbDeptWise.Checked == true && ddlDepName.SelectedItem.Text.Trim() == "")
                {
                    lblMessage.InnerText = "warning-> Please select any Department";
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
                    return;
                }
                if (lstSelected.Items.Count < 1)
                {
                    lblMessage.InnerText = "warning-> Please select any Card No";
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
                    return;
                }
                string setPredicate = "";
                for (int b = 0; b < lstSelected.Items.Count; b++)
                {
                    if (b == 0 && b == lstSelected.Items.Count - 1)
                    {
                        setPredicate = "in('" + lstSelected.Items[b].Value + "')";
                    }
                    else if (b == 0 && b != lstSelected.Items.Count - 1)
                    {
                        setPredicate += "in ('" + lstSelected.Items[b].Value + "'";
                    }
                    else if (b != 0 && b == lstSelected.Items.Count - 1)
                    {
                        setPredicate += ",'" + lstSelected.Items[b].Value + "')";
                    }
                    else setPredicate += ",'" + lstSelected.Items[b].Value + "'";
                }
                DataTable dt = new DataTable();
                string query = "SELECT v.CompanyId, v.EmpProximityNo as EmpCardNo, convert(varchar(10), v.EmpJoiningDate,105) as EmpJoiningDate, v.AddressBangla, v.EmpNameBn, v.DptNameBn, v.DsgNameBn, v.NationIDCardNo, v.EmergencyPhoneNo, v.EmpPicture, v.BloodGroup, v.PerDstBangla, v.PerThNameBn, v.PerVillageBangla, v.PerPOBangla, v.SignatureImage, v.EmpName, v.DsgName, v.DptName, v.Telephone, v.CompanyNameBangla, v.MobileNo, v.PresentAd, v.PermanentAd, isnull(u.UnitName,'') as UnitName FROM v_EmployeeProfile v left join Personnel_EmpCurrentStatus ecs on ecs.SN=v.SN left join HRDUnits u on u.UnitId=ecs.UnitId where v.SN " + setPredicate + " and v.ActiveSalary='True' order by v.DptCode, v.CustomOrdering";

                sqlDB.fillDataTable(query, dt);
                Session["__WorkerID__"] = dt;
                if (dt.Rows.Count > 0)
                {
                    Session["__ReportView__"] = rblreportview.SelectedValue;
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "goToNewTabandWindow('/personnel/employe_Idcard.aspx?for=" + report + "');", true);  //Open New Tab for Sever side code
                }
            }

            else if (rdbIndividual.Checked == true)
            {
                if (ddlEmpCardNo.SelectedIndex == -1)
                {
                    lblMessage.InnerText = "warning->Any Staff Are Not Available!";
                    ddlEmpCardNo.Focus();
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
                    return;
                }
                if (ddlEmpCardNo.SelectedItem.Text.Trim() == "")
                {
                    lblMessage.InnerText = "warning->Please Select Any Employee!";
                    ddlEmpCardNo.Focus();
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
                    return;
                }
                DataTable dt = new DataTable();
                sqlDB.fillDataTable("SELECT v.CompanyId, v.EmpProximityNo as EmpCardNo, convert(varchar(10), v.EmpJoiningDate,105) as EmpJoiningDate, v.AddressBangla, v.EmpNameBn, v.DptNameBn, v.DsgNameBn, v.NationIDCardNo, v.EmergencyPhoneNo, v.EmpPicture, v.BloodGroup, v.PerDstBangla, v.PerThNameBn, v.PerVillageBangla, v.PerPOBangla, v.SignatureImage, v.EmpName, v.DsgName, v.DptName, v.Telephone, v.CompanyNameBangla, v.MobileNo, v.PresentAd, v.PermanentAd, isnull(u.UnitName,'') as UnitName FROM v_EmployeeProfile v left join Personnel_EmpCurrentStatus ecs on ecs.SN=v.SN left join HRDUnits u on u.UnitId=ecs.UnitId where v.SN=" + ddlEmpCardNo.SelectedValue + " and v.ActiveSalary='True'", dt);
                Session["__WorkerID__"] = dt;
                if (dt.Rows.Count > 0)
                {
                    Session["__ReportView__"] = rblreportview.SelectedValue;
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "goToNewTabandWindow('/personnel/employe_Idcard.aspx?for=" + report + "');", true);  //Open New Tab for Sever side code
                }
            }
        }
        private void OldIdcardFrontBack()
        {

            string report = "";
            if (rblEmpType.SelectedValue == "1")
            {
                report = "WorkerIDCard";
            }
            else if (rblEmpType.SelectedValue == "2")
            {
                report = "StaffIDCard";
            }
            else if (rblEmpType.SelectedValue == "3")
            {
                report = "StaffOfficerIDCard";
            }
            if (rdbAll.Checked == true || rdbDeptWise.Checked == true)
            {
                if (rdbDeptWise.Checked == true && ddlDepName.SelectedItem.Text.Trim() == "")
                {
                    lblMessage.InnerText = "warning-> Please select any Department";
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
                    return;
                }
                if (lstSelected.Items.Count < 1)
                {
                    lblMessage.InnerText = "warning-> Please select any Card No";
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
                    return;
                }
                string setPredicate = "";
                for (int b = 0; b < lstSelected.Items.Count; b++)
                {
                    if (b == 0 && b == lstSelected.Items.Count - 1)
                    {
                        setPredicate = "in('" + lstSelected.Items[b].Value + "')";
                    }
                    else if (b == 0 && b != lstSelected.Items.Count - 1)
                    {
                        setPredicate += "in ('" + lstSelected.Items[b].Value + "'";
                    }
                    else if (b != 0 && b == lstSelected.Items.Count - 1)
                    {
                        setPredicate += ",'" + lstSelected.Items[b].Value + "')";
                    }
                    else setPredicate += ",'" + lstSelected.Items[b].Value + "'";
                }
                DataTable dt = new DataTable();
                sqlDB.fillDataTable("Select EmpTypeId,CompanyName,Address,EmpCardNO,EmpName,DptName,DsgName,SftNameBangla,Format(EmpJoiningDate,'dd-MMM-yyyy') as EmpJoiningDate,BloodGroup,FORMAT(ExpireDate,'dd-MMM-yyyy') as ExpireDate,SignatureImage,FatherNameBn,PerVillageBangla,PerPOBangla,ThaNameBangla,DstBangla,MobileNo,EmpPicture,CompanyLogo From v_EmployeeDetails where SN " + setPredicate + " and ActiveSalary='True'  order by DptCode,CustomOrdering", dt);
                Session["__WorkerID__"] = dt;
                if (dt.Rows.Count > 0)
                {
                    Session["__ReportView__"] = rblreportview.SelectedValue;
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "goToNewTabandWindow('/All Report/Report.aspx?for=" + report + "');", true);  //Open New Tab for Sever side code
                }
            }

            else if (rdbIndividual.Checked == true)
            {
                if (ddlEmpCardNo.SelectedIndex == -1)
                {
                    lblMessage.InnerText = "warning->Any Staff Are Not Available!";
                    ddlEmpCardNo.Focus();
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
                    return;
                }
                if (ddlEmpCardNo.SelectedItem.Text.Trim() == "")
                {
                    lblMessage.InnerText = "warning->Please Select Any Employee!";
                    ddlEmpCardNo.Focus();
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
                    return;
                }
                DataTable dt = new DataTable();
                sqlDB.fillDataTable("Select EmpTypeId,CompanyName,Address,EmpCardNO,EmpName,DptName,DsgName,SftNameBangla,Format(EmpJoiningDate,'dd-MMM-yyyy') as EmpJoiningDate,BloodGroup,FORMAT(ExpireDate,'dd-MMM-yyyy') as ExpireDate,SignatureImage,FatherNameBn,PerVillageBangla,PerPOBangla,ThaNameBangla,DstBangla,MobileNo,EmpPicture,CompanyLogo " +
                " From v_EmployeeDetails where SN=" + ddlEmpCardNo.SelectedValue + " and ActiveSalary='True' group by EmpNameBn,CompanyNameBangla,AddressBangla,EmpPicture, EmpCardNo,DsgNameBn,DptNameBn,EmpJoiningDate,EmpTypeId,CompanyName,Address,EmpName,DptName,DsgName,SftNameBangla,BloodGroup,ExpireDate,SignatureImage,FatherNameBn,PerVillageBangla,PerPOBangla,ThaNameBangla,DstBangla,MobileNo,CompanyLogo", dt);
                Session["__WorkerID__"] = dt;
                if (dt.Rows.Count > 0)
                {
                    Session["__ReportView__"] = rblreportview.SelectedValue;
                    ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "goToNewTabandWindow('/All Report/Report.aspx?for=" + report + "-" + ddlEmpCardNo.SelectedValue + "');", true);  //Open New Tab for Sever side code
                }
            }
        }

        protected void btnAddItem_Click(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
            AddRemoveItem(lstAll,lstSelected);
        }
        private void AddRemoveItem(ListBox aSource, ListBox aTarget)
        {

            ListItemCollection licCollection;

            try
            {

                licCollection = new ListItemCollection();
                for (int intCount = 0; intCount < aSource.Items.Count; intCount++)
                {
                    if (aSource.Items[intCount].Selected == true)
                        licCollection.Add(aSource.Items[intCount]);
                }

                for (int intCount = 0; intCount < licCollection.Count; intCount++)
                {
                    aSource.Items.Remove(licCollection[intCount]);
                    aTarget.Items.Add(licCollection[intCount]);
                }

            }
            catch (Exception expException)
            {
                Response.Write(expException.Message);
            }
            finally
            {
                licCollection = null;
            }

        }
       
        protected void btnAddAllItem_Click(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
            AddRemoveAll(lstAll,lstSelected);
        }
        private void AddRemoveAll(ListBox aSource, ListBox aTarget)
        {

            try
            {

                foreach (ListItem item in aSource.Items)
                {
                    aTarget.Items.Add(item);
                }
                aSource.Items.Clear();

            }
            catch (Exception expException)
            {
                Response.Write(expException.Message);
            }

        }

        protected void btnRemoveItem_Click(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
            AddRemoveItem(lstSelected,lstAll);
        }

        protected void btnRemoveAllItem_Click(object sender, EventArgs e)
        {
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
            AddRemoveAll(lstSelected,lstAll);
        }

        // ------------------------------------------------------------------
        // Unit filter
        // ------------------------------------------------------------------
        private void LoadUnits()
        {
            try
            {
                string companyId = (ddlBranch.SelectedValue == "0000" || ddlBranch.SelectedValue == "") ? ViewState["__CompanyId__"].ToString() : ddlBranch.SelectedValue;
                DataTable dtUnit = new DataTable();
                sqlDB.fillDataTable("Select UnitId, UnitName From HRDUnits where CompanyId='" + companyId.Replace("'", "''") + "' and IsActive=1 order by UnitName", dtUnit);
                ddlUnit.Items.Clear();
                ddlUnit.Items.Add(new ListItem("All Unit", "0"));
                foreach (DataRow r in dtUnit.Rows)
                    ddlUnit.Items.Add(new ListItem(r["UnitName"].ToString(), r["UnitId"].ToString()));
            }
            catch { }
        }

        /// <summary>Employee type radio list with an "All" option that is always shown and selected by default.</summary>
        private void LoadEmpTypeWithAll()
        {
            DataTable dtType = new DataTable();
            sqlDB.fillDataTable("SELECT EmpType, EmpTypeId FROM HRD_EmployeeType order by EmpTypeId", dtType);
            rblEmpType.Items.Clear();
            rblEmpType.Items.Add(new ListItem("All", "0"));
            foreach (DataRow r in dtType.Rows)
                rblEmpType.Items.Add(new ListItem(r["EmpType"].ToString(), r["EmpTypeId"].ToString()));
            rblEmpType.Items[0].Selected = true;
        }

        /// <summary>SQL condition for the selected employee type ("" when All).</summary>
        private string EmpTypeFilter()
        {
            int empTypeId;
            if (!int.TryParse(rblEmpType.SelectedValue, out empTypeId) || empTypeId == 0)
                return "";
            return " and EmpTypeId=" + empTypeId;
        }

        /// <summary>SQL condition for the selected unit ("" when All Unit).</summary>
        private string UnitFilter()
        {
            int unitId;
            if (ddlUnit.Items.Count == 0 || !int.TryParse(ddlUnit.SelectedValue, out unitId) || unitId == 0)
                return "";
            return " and UnitId=" + unitId;
        }

        protected void ddlUnit_SelectedIndexChanged(object sender, EventArgs e)
        {
            lstSelected.Items.Clear();
            if (rdbAll.Checked == true)
                LoadAllStaff();
            else if (rdbDeptWise.Checked == true)
            {
                if (ddlDepName.SelectedItem != null && ddlDepName.SelectedItem.Text.Trim() != "")
                    LoadDiptwiseCardNo();
                else
                    lstAll.Items.Clear();
            }
            else if (rdbIndividual.Checked == true)
                LoadStaffCardNo(ddlEmpCardNo);
            ScriptManager.RegisterStartupScript(this.Page, Page.GetType(), "call me", "loadcardNo();", true);
        }

        protected void ddlBranch_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadUnits();
            lstSelected.Items.Clear();
            if (rdbAll.Checked == true)
                LoadAllStaff();
            else if (rdbDeptWise.Checked == true)   
            {
                lstAll.Items.Clear();
                lstSelected.Items.Clear();
                CompanyID = (ddlBranch.SelectedValue == "0000") ? ViewState["__CompanyId__"].ToString() : ddlBranch.SelectedValue;
                 classes.commonTask.loadDepartmentListByCompany(ddlDepName, CompanyID);  
            }                                      
            else if (rdbIndividual.Checked == true)
                LoadStaffCardNo(ddlEmpCardNo);
            
               
        }

        protected void rblEmpType_SelectedIndexChanged(object sender, EventArgs e)
        {
            rdbDeptWise.Checked = false;
            rdbIndividual.Checked = false;
            trddldepname.Visible = false;
            trddlempcardno.Visible = false;
            workerlist.Visible = true;
            lstSelected.Items.Clear();
            LoadAllStaff();
        }
    }
}