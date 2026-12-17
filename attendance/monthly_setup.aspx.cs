using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

//using BG.Common;

using System.Data;
using adviitRuntimeScripting;
using ComplexScriptingSystem;
using System.Data.SqlClient;
using System.Drawing;
using SigmaERP.classes;
using SigmaERP.hrms.BLL;

namespace SigmaERP.attendance
{
    public partial class monthly_setup : System.Web.UI.Page
    {
        string strSQL = "";

        SqlCommand cmd;

        //View=255,Add=256, Delete=257,Edit=258

        //Dataacees Level= OnlyMe=1 All=3 Own=2 custom=4


        protected void Page_Load(object sender, EventArgs e)
        {
            sqlDB.connectionString = Glory.getConnectionString();
            sqlDB.connectDB();

            string perMissionList = "";
            int[] pagePermission = { 255, 256, 257, 258 };

            if (!IsPostBack)
            {
                ViewState["__ReadAction__"] = "0";
                ViewState["__WriteAction__"] = "0";
                ViewState["__UpdateAction__"] = "0";
                ViewState["__DeletAction__"] = "0";
                int[] userPagePermition = AccessControl.hasPermission(pagePermission);
                loadEmpTypeList();
                if (!userPagePermition.Any())
                    Response.Redirect(Routing.defualtUrl);

                //checkPermissiomn(userPagePermition);
                ViewState["__preRIndex__"] = "No";
                ViewState["__IsCalculated__"] = "No";
               
                setPrivilege(userPagePermition);
                LoadGrid();
                if (!classes.commonTask.HasBranch())
                ddlCompanyList.Enabled = false;
                ddlCompanyList.SelectedValue = ViewState["__CompanyId__"].ToString();
            }
        }

        static DataTable  dtSetprivilege;
        private void setPrivilege(int [] accessPermission)
        {
            try
            {
               
                HttpCookie getCookies = Request.Cookies["userInfo"];
                string getUserId = getCookies["__getUserId__"].ToString();

                ViewState["__getUserId__"] = getUserId;
                ViewState["__CompanyId__"] = getCookies["__CompanyId__"].ToString();
                ViewState["__UserType__"] = getCookies["__getUserType__"].ToString();
         
               // string[] AccessPermission = new string[0];
              //  AccessPermission = checkUserPrivilege.checkUserPrivilegeForSettigs(ViewState["__CompanyId__"].ToString(), getUserId, ComplexLetters.getEntangledLetters(ViewState["__UserType__"].ToString()), "monthly_setup.aspx", ddlCompanyList, gvMonthSetup, btnSave);
                classes.commonTask.LoadBranch(ddlCompanyList, ViewState["__CompanyId__"].ToString());

                if(accessPermission.Contains(255))
                    ViewState["__ReadAction__"] ="1";
                if(accessPermission.Contains(256))
                    ViewState["__WriteAction__"] = "1";
                if (accessPermission.Contains(257))
                    ViewState["__UpdateAction__"] = "1";
                if(accessPermission.Contains(258))
                    ViewState["__DeletAction__"] = "1";
                cheCkInitialPermission();



            }
            catch { Response.Redirect("~/hrms/UI/auth/login.aspx"); }

        }

        private void loadEmpTypeList()
        {
            try
            {
                DataTable dt = new DataTable();
                sqlDB.fillDataTable("select EmpTypeId,EmpType from HRD_EmployeeType", dt);
                cblEmpType.DataSource = dt;
                cblEmpType.DataValueField = "EmpTypeId";
                cblEmpType.DataTextField = "EmpType";
                cblEmpType.DataBind();
            }
            catch { }
        }

        // selected employee types; if none selected keep old behaviour (EmptypeId = 0)
        private List<string> getSelectedEmpTypes()
        {
            List<string> list = cblEmpType.Items.Cast<ListItem>().Where(i => i.Selected).Select(i => i.Value).ToList();
            if (list.Count == 0) list.Add("0");
            return list;
        }

        private string getEmpTypeName(string empTypeId)
        {
            ListItem li = cblEmpType.Items.FindByValue(empTypeId);
            return li != null ? li.Text : "No Type";
        }

        private string getMonthId(string monthName, string companyId, string empTypeId)
        {
            DataTable dt = new DataTable();
            sqlDB.fillDataTable("select MonthId from tblMonthSetup where MonthName='" + monthName + "' And CompanyId='" + companyId + "' And ISNULL(EmptypeId,0)=" + int.Parse(empTypeId), dt);
            return dt.Rows.Count > 0 ? dt.Rows[0]["MonthId"].ToString() : "";
        }

        // EmpTypeGroup column keeps the employee types saved together as JSON, e.g. [1,3]
        private static string toEmpTypeJson(List<string> empTypes)
        {
            return "[" + string.Join(",", empTypes.Select(t => int.Parse(t).ToString())) + "]";
        }

        private static List<string> fromEmpTypeJson(string json)
        {
            if (string.IsNullOrWhiteSpace(json)) return new List<string>();
            return json.Trim().TrimStart('[').TrimEnd(']')
                       .Split(',')
                       .Select(x => x.Trim().Trim('"'))
                       .Where(x => x != "")
                       .ToList();
        }

        private void saveMonthSetup()
        {
            try
            {
                string[] fd = txtFromDate.Text.Trim().Split('-');
                string[] td = txtToDate.Text.Trim().Split('-');
                string[] epd = txtExpectedPaymetnDate.Text.Trim().Split('-');
                byte isActive = (ddlMonthStatus.SelectedItem.Text.ToString().Equals("Active")) ? (byte)1 : (byte)0;
                string CompanyId = (ddlCompanyList.SelectedValue.ToString().Equals("0000")) ? ViewState["__CompanyId__"].ToString() : ddlCompanyList.SelectedValue.ToString();
                string monthName = txtMonthName.Text.Trim();
                List<string> empTypes = getSelectedEmpTypes();

                // stop if any selected type already has this month setup
                List<string> already = empTypes.Where(t => getMonthId(monthName, CompanyId, t) != "").Select(getEmpTypeName).ToList();
                if (already.Any())
                {
                    lblMessage.InnerText = "error->" + monthName + " month already setuped for: " + string.Join(", ", already);
                    return;
                }

                string groupJson = toEmpTypeJson(empTypes);
                string[] getColumns = { "MonthName", "FromDate", "ToDate", "TotalDays", "TotalWeekend", "TotalHoliday", "TotalWorkingDays", "ExpectedPaymentDate", "MonthStatus", "CompanyId", "UserId", "EmptypeId", "EmpTypeGroup" };
                foreach (string empTypeId in empTypes)
                {
                    string[] getValues = { monthName, fd[2]+"-"+fd[1]+"-"+fd[0],
                                           td[2]+"-"+td[1]+"-"+td[0], txtTotalNOofDay.Text.Trim(),
                                           txtTotalWeekend.Text.Trim(), txtTotalHoliday.Text.Trim(), txtTotalWorkingDays.Text.Trim(),
                                           epd[2]+"-"+epd[1]+"-"+epd[0], isActive.ToString(),
                                           CompanyId,ViewState["__getUserId__"].ToString(), empTypeId, groupJson};
                    if (SQLOperation.forSaveValue("tblMonthSetup", getColumns, getValues, sqlDB.connection) == true)
                        saveAttendance_WeekendInfo(getMonthId(monthName, CompanyId, empTypeId), CompanyId);
                }
                lblMessage.InnerText = "success->Successfully month setup saved";
                LoadGrid(); Clear();
            }
            catch (SqlException sex)
            {
                lblMessage.InnerText = "error->"+txtMonthName.Text+" month alredy setuped ";
            }
            catch (Exception ex)
            {
                lblMessage.InnerText = "error->" + ex.Message;

            }
        }

        private void updateMonthSetup()
        {
            try
            {
                string[] fd = txtFromDate.Text.Trim().Split('-');
                string[] td = txtToDate.Text.Trim().Split('-');
                string[] epd = txtExpectedPaymetnDate.Text.Trim().Split('-');
                byte isActive = (ddlMonthStatus.SelectedItem.Text.ToString().Equals("Active")) ? (byte)1 : (byte)0;
                string CompanyId = (ddlCompanyList.SelectedValue.ToString().Equals("0000")) ? ViewState["__CompanyId__"].ToString() : ddlCompanyList.SelectedValue.ToString();
                string monthName = ViewState["__editMonthName__"].ToString();
                string editCompanyId = ViewState["__editCompanyId__"].ToString();
                string sourceMonthId = ViewState["__hid__"].ToString();
                bool isCalculated = ViewState["__IsCalculated__"].ToString().Equals("Yes");
                List<string> empTypes = getSelectedEmpTypes();
                List<string> oldGroup = fromEmpTypeJson(ViewState["__editGroup__"].ToString());

                // rows of the edited group only (types that were saved together with the edited row)
                DataTable dtGroup = new DataTable();
                sqlDB.fillDataTable("select MonthID, ISNULL(EmptypeId,0) as EmptypeId from tblMonthSetup where MonthName='" + monthName + "' And CompanyId='" + editCompanyId + "'", dtGroup);
                Dictionary<string, string> existing = new Dictionary<string, string>();
                List<string> otherGroupTypes = new List<string>();
                foreach (DataRow r in dtGroup.Rows)
                {
                    string t = r["EmptypeId"].ToString();
                    if (oldGroup.Contains(t)) existing[t] = r["MonthID"].ToString();
                    else otherGroupTypes.Add(t);
                }

                // a newly checked type may already have this month in another setup
                List<string> conflict = empTypes.Where(t => !existing.ContainsKey(t) && otherGroupTypes.Contains(t)).Select(getEmpTypeName).ToList();
                if (conflict.Any())
                {
                    lblMessage.InnerText = "error->" + monthName + " month already setuped for: " + string.Join(", ", conflict);
                    return;
                }

                string groupJson = toEmpTypeJson(empTypes);
                string[] updColumns = { "FromDate", "ToDate", "TotalDays", "TotalWeekend", "TotalHoliday", "TotalWorkingDays", "ExpectedPaymentDate", "MonthStatus", "CompanyId","UserId", "EmptypeId", "EmpTypeGroup" };
                string[] insColumns = { "MonthName", "FromDate", "ToDate", "TotalDays", "TotalWeekend", "TotalHoliday", "TotalWorkingDays", "ExpectedPaymentDate", "MonthStatus", "CompanyId", "UserId", "EmptypeId", "EmpTypeGroup" };

                foreach (string empTypeId in empTypes)
                {
                    string[] values = { fd[2]+"-"+fd[1]+"-"+fd[0],
                                        td[2]+"-"+td[1]+"-"+td[0], txtTotalNOofDay.Text.Trim(),
                                        txtTotalWeekend.Text.Trim(), txtTotalHoliday.Text.Trim(), txtTotalWorkingDays.Text.Trim(),
                                        epd[2]+"-"+epd[1]+"-"+epd[0], isActive.ToString(),
                                        CompanyId,ViewState["__getUserId__"].ToString(), empTypeId, groupJson };

                    if (existing.ContainsKey(empTypeId))
                    {
                        string monthId = existing[empTypeId];
                        if (SQLOperation.forUpdateValue("tblMonthSetup", updColumns, values, "MonthId", monthId, sqlDB.connection) == true)
                        {
                            // without recalculation the weekend grid is empty, so keep existing weekend info
                            if (isCalculated) saveAttendance_WeekendInfo(monthId, CompanyId);
                        }
                    }
                    else
                    {
                        // newly checked employee type -> new row
                        string[] insValues = new[] { monthName }.Concat(values).ToArray();
                        if (SQLOperation.forSaveValue("tblMonthSetup", insColumns, insValues, sqlDB.connection) == true)
                        {
                            string newMonthId = getMonthId(monthName, CompanyId, empTypeId);
                            if (isCalculated) saveAttendance_WeekendInfo(newMonthId, CompanyId);
                            else copyWeekendInfo(sourceMonthId, newMonthId);
                        }
                    }
                }

                // unchecked employee types -> remove their row and weekend info
                foreach (var kv in existing.Where(k => !empTypes.Contains(k.Key)))
                {
                    SQLOperation.forDeleteRecordByIdentifier("Attendance_WeekendInfo", "MonthID", kv.Value, sqlDB.connection);
                    new SqlCommand("delete from tblMonthSetup where MonthID=" + int.Parse(kv.Value), sqlDB.connection).ExecuteNonQuery();
                }

                lblMessage.InnerText = "success->Successfully month setup updated";
                LoadGrid(); Clear();
            }
            catch (Exception ex)
            {
                lblMessage.InnerText = "error->" + ex.Message;
            }
        }

        private void copyWeekendInfo(string fromMonthId, string toMonthId)
        {
            if (fromMonthId == "" || toMonthId == "") return;
            string sql = "insert into Attendance_WeekendInfo (Weekend, WeekendDate, Reason, CompanyId, MonthId) " +
                         "select Weekend, WeekendDate, Reason, CompanyId, " + int.Parse(toMonthId) + " from Attendance_WeekendInfo where MonthId=" + int.Parse(fromMonthId);
            new SqlCommand(sql, sqlDB.connection).ExecuteNonQuery();
        }

        private void saveAttendance_WeekendInfo(string monthId, string CompanyId)
        {
            if (monthId == "") return;
            try
            {
                SQLOperation.forDeleteRecordByIdentifier("Attendance_WeekendInfo", "MonthID", monthId, sqlDB.connection);
            }
            catch { }

            for (byte b = 0; b < gvWeekendDate.Rows.Count; b++)
            {
                CheckBox chk = new CheckBox();
                chk = (CheckBox)gvWeekendDate.Rows[b].FindControl("SelectCheckBox");
                try
                {
                    if (chk.Checked)
                    {
                        string[] wd = gvWeekendDate.Rows[b].Cells[0].Text.ToString().Split('-');
                        string[] getColumns = { "Weekend", "WeekendDate", "Reason", "CompanyId", "MonthId" };
                        string[] getValues = {gvWeekendDate.Rows[b].Cells[1].Text.Trim().ToString(),
                                              wd[2]+"-"+wd[1]+"-"+wd[0],"Weekly Holiday",
                                              CompanyId,monthId};

                        SQLOperation.forSaveValue("Attendance_WeekendInfo", getColumns, getValues, sqlDB.connection);
                        
                    }
                }
                catch (Exception ex)
                {
                    //  MessageBox.Show(ex.Message);
                }
            }
        }

       

        
        void Clear()
        {
            try
            {
                lblMessage.InnerText = "";
                txtMonthName.Enabled = true;
                txtMonthName.Text = "";
                txtFromDate.Text = "";
                txtToDate.Text = "";
                txtTotalNOofDay.Text = "";
                txtTotalWeekend.Text = "";
                txtTotalHoliday.Text = "";
                txtTotalWorkingDays.Text = "";
                txtExpectedPaymetnDate.Text = "";

                if (ViewState["__WriteAction__"].Equals("0"))
                {
                    btnSave.Enabled = false;
                    btnSave.CssClass = "";
                }
                else
                {
                    btnSave.Enabled = true;
                    btnSave.CssClass = "Mbutton";
                }
                ddlMonthStatus.SelectedIndex = -1;
                cblEmpType.ClearSelection();
                btnSave.Text = "Save";
                ViewState["__IsCalculated__"] = "No";
                //ddlCompanyList.SelectedIndex = 0;
                gvMonthSetup.Rows[int.Parse(ViewState["__preRIndex__"].ToString())].BackColor = System.Drawing.ColorTranslator.FromHtml("#FFFFFF");
            }
            catch { }
        }

        void LoadGrid()
        {
            string CompanyId = (ddlCompanyList.SelectedValue.ToString().Equals("0000")) ? ViewState["__CompanyId__"].ToString() : ddlCompanyList.SelectedValue.ToString();
            string strSQL = @"select ms.MonthID, ms.MonthName, et.EmpType, convert(varchar(11), ms.[FromDate],106) as FromDate,convert(varchar(11), ms.[ToDate],106) as ToDate,ms.[TotalDays],
                                ms.[TotalWeekend],ms.[TotalHoliday],ms.[TotalWorkingDays], convert(varchar(11), ms.[ExpectedPaymentDate],106)
                                as[ExpectedPaymentDate] from [dbo].[tblMonthSetup] ms
                                left join HRD_EmployeeType et on et.EmpTypeId = ms.EmptypeId
                                where ms.CompanyId='" + CompanyId + "' order by ms.MonthID desc";
            DataTable DTLocal = new DataTable();

            sqlDB.fillDataTable(strSQL, DTLocal);

            gvMonthSetup.DataSource = DTLocal;
            gvMonthSetup.DataBind();
        }

        void Delete(int id)
        {
            string strSql = "delete from [dbo].[tblMonthSetup] where [MonthID]=" + id + "";
            cmd = new SqlCommand(strSql,sqlDB.connection);
            cmd.ExecuteNonQuery();
            hdMonthSetup.Value = "";
            btnSave.Text = "Save";


        }

        private void SetValueToControl(string hid)
        {
            try
            {
                string strSQL = @"select MonthID, MonthName, FromDate, ToDate, TotalDays, TotalWeekend, 
                                TotalHoliday, TotalWorkingDays, ExpectedPaymentDate, 
                                MonthStatus,CompanyId,EmptypeId,EmpTypeGroup from dbo.tblMonthSetup where MonthID='" + hid + "'";
                DataTable DTLocal = new DataTable();
               // ConManager.DBConnection("local");
               // ConManager.OpenDataTableThroughAdapter(strSQL, out DTLocal, true);
                sqlDB.fillDataTable(strSQL,DTLocal);
                hdMonthSetup.Value = DTLocal.Rows[0]["MonthID"].ToString();

                txtMonthName.Text = DTLocal.Rows[0]["MonthName"].ToString();
                txtFromDate.Text = Convert.ToDateTime(DTLocal.Rows[0]["FromDate"]).ToString("dd-MM-yyyy");
                txtToDate.Text = Convert.ToDateTime(DTLocal.Rows[0]["ToDate"]).ToString("dd-MM-yyyy");
                txtTotalNOofDay.Text = DTLocal.Rows[0]["TotalDays"].ToString();
                txtTotalWeekend.Text = DTLocal.Rows[0]["TotalWeekend"].ToString();
                txtTotalHoliday.Text = DTLocal.Rows[0]["TotalHoliday"].ToString();
                txtTotalWorkingDays.Text = DTLocal.Rows[0]["TotalWorkingDays"].ToString();
                txtExpectedPaymetnDate.Text = Convert.ToDateTime(DTLocal.Rows[0]["ExpectedPaymentDate"]).ToString("dd-MM-yyyy");
                ddlMonthStatus.SelectedValue=(bool.Parse(DTLocal.Rows[0]["MonthStatus"].ToString()).Equals(true))?"1":"2";
                ddlMonthStatus.SelectedValue = DTLocal.Rows[0]["MonthStatus"].ToString();
               
                btnSave.Text = "Update";
                if (ViewState["__UpdateAction__"].Equals("0"))
                {
                    btnSave.Enabled = false;
                    btnSave.CssClass = "";
                }
                else
                {
                    btnSave.Enabled = true;
                    btnSave.CssClass = "Mbutton";
                }
                ddlCompanyList.SelectedValue = DTLocal.Rows[0]["CompanyId"].ToString();
                // check only the employee types saved together with this row (EmpTypeGroup JSON);
                // old rows without a group show just their own type
                ViewState["__editMonthName__"] = DTLocal.Rows[0]["MonthName"].ToString();
                ViewState["__editCompanyId__"] = DTLocal.Rows[0]["CompanyId"].ToString();
                string ownType = DTLocal.Rows[0]["EmptypeId"].ToString() == "" ? "0" : DTLocal.Rows[0]["EmptypeId"].ToString();
                string groupJsonDb = DTLocal.Rows[0]["EmpTypeGroup"].ToString();
                List<string> group = new List<string> { ownType };
                if (groupJsonDb != "")
                {
                    // rows that still exist in the same group (a row may have been deleted from the grid)
                    DataTable dtGroup = new DataTable();
                    sqlDB.fillDataTable("select ISNULL(EmptypeId,0) as EmptypeId from tblMonthSetup where MonthName='" + ViewState["__editMonthName__"] + "' And CompanyId='" + ViewState["__editCompanyId__"] + "' And EmpTypeGroup='" + groupJsonDb.Replace("'", "''") + "'", dtGroup);
                    List<string> jsonTypes = fromEmpTypeJson(groupJsonDb);
                    foreach (DataRow r in dtGroup.Rows)
                    {
                        string t = r["EmptypeId"].ToString();
                        if (jsonTypes.Contains(t) && !group.Contains(t)) group.Add(t);
                    }
                }
                ViewState["__editGroup__"] = toEmpTypeJson(group);

                cblEmpType.ClearSelection();
                foreach (string t in group)
                {
                    ListItem li = cblEmpType.Items.FindByValue(t);
                    if (li != null) li.Selected = true;
                }

                //Convert.ToDateTime(DTLocal.Rows[0]["HDate"]).ToString("dd-MMM-yyyy");
            }
            catch (Exception ex)
            {
                throw ex;
            }
            finally
            {
                //DTLocal = null;
            }
        }
        
        protected void gvMonthSetup_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
              
                if (e.CommandName == "Edit")
                {
                   
                    //ScriptManager.RegisterStartupScript(this, this.GetType(), "CallBoxExpland", "BoxExpland();", true);

                    if (!ViewState["__preRIndex__"].ToString().Equals("No")) gvMonthSetup.Rows[int.Parse(ViewState["__preRIndex__"].ToString())].BackColor = System.Drawing.ColorTranslator.FromHtml("#FFFFFF");

                    int rIndex = int.Parse((e.CommandArgument).ToString());
                    gvMonthSetup.Rows[rIndex].BackColor = System.Drawing.Color.Yellow;
                    ViewState["__preRIndex__"] = rIndex.ToString();
                    // gvMonthSetup.Rows[rIndex].BackColor = System.Drawing.ColorTranslator.FromHtml("#3B5998");

                    if (ViewState["__UpdateAction__"].Equals("0"))
                    {
                        btnSave.Enabled = false;
                        btnSave.CssClass = "";
                    }
                    else
                    {
                        btnSave.Enabled = true;
                        btnSave.CssClass = "Mbutton";
                    }

                   ViewState["__IsCalculated__"] = "No";
                   ViewState["__hid__"] = gvMonthSetup.DataKeys[rIndex].Value.ToString();
                   SetValueToControl(ViewState["__hid__"].ToString());

                    txtMonthName.Enabled = false;

                  

                }
                else if (e.CommandName == "Delete")
                {
                    int id = int.Parse(e.CommandArgument.ToString());                   
                    Delete(id);
                    LoadGrid();
                    Clear();
                }
            }
            catch (Exception ex)
            {
                //lblMessage.Text = ex.ToString();
            }
        }

        protected void gvMonthSetup_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {

        }

        protected void gvMonthSetup_RowEditing(object sender, GridViewEditEventArgs e)
        {

        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            Clear();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!InputValidationBasket()) return;
            if (btnSave.Text.Equals("Save"))
            {
                saveMonthSetup();
               
            }
            else
            {
                updateMonthSetup();
                
            }

            
        }

        protected void gvMonthSetup_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            LoadGrid();
            gvMonthSetup.PageIndex = e.NewPageIndex;
            gvMonthSetup.DataBind();
        }

        private bool InputValidationBasket()
        {
            try
            {   
                if (txtMonthName.Text.Trim().Length < 7)
                {
                    lblMessage.InnerText = "warning->Please select month.";
                    txtMonthName.Focus(); return false;
                }
                //if (ddlEmpType.SelectedValue == "0")
                //{
                //    lblMessage.InnerText = "warning->Please select employee type.";
                //    ddlEmpType.Focus(); return false;
                //}

                if (txtFromDate.Text.Trim().Length < 10)
                {
                    lblMessage.InnerText = "warning->Please from month.";
                    txtFromDate.Focus(); return false;
                }
                if (txtToDate.Text.Trim().Length < 10)
                {
                    lblMessage.InnerText = "warning->Please select to date.";
                    txtToDate.Focus(); return false;
                }
                if (byte.Parse(txtTotalNOofDay.Text.Trim()) < 28)
                {
                    lblMessage.InnerText = "warning->Please type total no of days.";
                    txtTotalNOofDay.Focus(); return false;
                }
                if (txtTotalWeekend.Text.Trim()=="") 
                {
                    lblMessage.InnerText = "warning->Please type the total weekend no.";
                    txtTotalWeekend.Focus(); return false;
                }
                if (txtTotalWorkingDays.Text.Trim()=="")
                {
                    lblMessage.InnerText = "warning->Please type total working days.";
                    txtTotalWorkingDays.Focus(); return false;
                }
                if (txtExpectedPaymetnDate.Text.Trim().Length < 10)
                {
                    lblMessage.InnerText = "warning->Please select Expected Paymetn Date.";
                    txtExpectedPaymetnDate.Focus(); return false;
                }

                if (ddlMonthStatus.SelectedValue.ToString().Equals("0"))
                {
                    lblMessage.InnerText = "warning->Please select month satus.";
                    ddlMonthStatus.Focus(); return false;

                }
                // calculation is mandatory only for new setup; on update it is optional
                if (btnSave.Text.Equals("Save") && ViewState["__IsCalculated__"].ToString().Equals("No"))
                {
                    lblMessage.InnerText = "warning->Please click calculation button."; return false;
                }
                return true;
            }
            catch(Exception ex) { return false; }
        }

        private void MonthSetupCalculation()
        {
            try
            {


                string CompanyId = (ddlCompanyList.SelectedValue.ToString().Equals("0000")) ? ViewState["__CompanyId__"].ToString() : ddlCompanyList.SelectedValue.ToString();

                DataTable dt = new DataTable();
                sqlDB.fillDataTable("select Weekend from HRD_CompanyInfo where CompanyId='" + CompanyId + "'", dt);

                string Weekend = dt.Rows[0]["Weekend"].ToString();
                ViewState["__Weekend__"] = Weekend;
                string[] FromDate = txtFromDate.Text.Split('-');
                string[] ToDate = txtToDate.Text.Split('-');
                DateTime begin = new DateTime(int.Parse(FromDate[2]), int.Parse(FromDate[1]), int.Parse(FromDate[0]));
                DateTime end = new DateTime(int.Parse(ToDate[2]), int.Parse(ToDate[1]), int.Parse(ToDate[0]));

                dt = new DataTable();
                dt = new DataTable();
                dt.Columns.Add("WDate", typeof(string));
                dt.Columns.Add("WDay", typeof(string));
                byte totalDays = 0;
                while (begin <= end)
                {
                    //if (begin.DayOfWeek.ToString() == Weekend)
                    //{
                    //    dt.Rows.Add(begin.ToString("dd-MM-yyyy"));
                    //}
                    //begin = begin.AddDays(1); totalDays++;

                    dt.Rows.Add(begin.ToString("dd-MM-yyyy"), begin.ToString("dddd"));
                    begin = begin.AddDays(1); totalDays++;
                }

                gvWeekendDate.DataSource = dt;
                gvWeekendDate.DataBind();

                txtTotalNOofDay.Text = totalDays.ToString();

                sqlDB.fillDataTable("select * from v_tblHolydayWork where CompanyId='"+CompanyId+"' and  MonthYear ='" + txtMonthName.Text.Substring(3, 4) + "-" + txtMonthName.Text.Substring(0, 2) + "'", dt = new DataTable());

                txtTotalHoliday.Text = dt.Rows.Count.ToString();

                txtTotalWeekend.Text = gvWeekendDate.Rows.Count.ToString();

                txtTotalWorkingDays.Text = (int.Parse(txtTotalNOofDay.Text) - int.Parse(txtTotalHoliday.Text) - int.Parse(txtTotalWeekend.Text)).ToString();
            }
            catch { }
        }

        protected void btnCalculation_Click(object sender, EventArgs e)
        {
            lblMessage.InnerText = "";
            MonthSetupCalculation();
            ModalPopupExtender1.Show();
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            try
            {

                ViewState["__IsCalculated__"] = "Yes";
                byte CheckedCount = 0;
                for (byte b = 0; b < gvWeekendDate.Rows.Count;b++ )
                {
                    CheckBox chk = new CheckBox();
                    chk = (CheckBox)gvWeekendDate.Rows[b].FindControl("SelectCheckBox");

                    if (chk.Checked)
                    {
                        CheckedCount++;
                    }
                

                }

                txtTotalWeekend.Text = CheckedCount.ToString();

                txtTotalWorkingDays.Text = (int.Parse(txtTotalNOofDay.Text) - int.Parse(txtTotalHoliday.Text) - int.Parse(txtTotalWeekend.Text)).ToString();

                ModalPopupExtender1.Hide();
                
            }
            catch { }
        }

        protected void gvMonthSetup_RowDataBound(object sender, GridViewRowEventArgs e)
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


            try
            {
                if (ViewState["__DeletAction__"].ToString().Equals("0"))
                {
                    Button lnkDelete = (Button)e.Row.FindControl("lnkDelete");
                    lnkDelete.Enabled = false;
                    lnkDelete.OnClientClick = "return false";
                    lnkDelete.ForeColor = Color.Silver;
                }

            }
            catch { }
            try
            {
                if (ViewState["__UpdateAction__"].ToString().Equals("0"))
                {
                    Button lnkDelete = (Button)e.Row.FindControl("lnkEdit");
                    lnkDelete.Enabled = false;
                    lnkDelete.ForeColor = Color.Silver;
                }

            }
            catch { }
        }

        protected void dlDivision_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadGrid();
        }

        protected void ddlCompanyList_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
           //     classes.commonTask.loadDivision(dlDivision, ddlCompanyList.SelectedValue.ToString(), "Admin");
                LoadGrid();
            }
            catch { }
        }


        public void checkPermissiomn(int[] permissionList)
        {

            //View=191,Add=192, Delete=194,Edit=193
            int[] permissionLists = permissionList;
            if (permissionLists.Contains(191))
                ViewState["__ReadAction__"] = "1";
            if(permissionList.Contains(192))
                ViewState["__AddAction__"] = 1;
            if(permissionList.Contains(192))
                ViewState["__EditAction__"] = 1;
            if(permissionList.Contains(194))
                ViewState["__DeleteAction__"] = 1;

        }

        public void cheCkInitialPermission()
        {
            if (ViewState["__WriteAction__"].Equals("0"))
            {
                btnSave.Enabled = false;
                btnClear.Enabled = false;
                Button3.Enabled = false;
                btnSave.CssClass = "";
                btnClear.CssClass = "";
                Button3.CssClass = "";
            }
            else
            {
                btnSave.Enabled = true;
                btnClear.Enabled = true;
                Button3.Enabled = true;
                btnSave.CssClass = "Mbutton";
                btnClear.CssClass = "Mbutton";
                Button3.CssClass = "Mbutton";
            }
        }

       
    }
}
