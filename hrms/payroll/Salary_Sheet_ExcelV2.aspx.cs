using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace SigmaERP.hrms.payroll
{
    public partial class Salary_Sheet_ExcelV2 : System.Web.UI.Page
    {
        DataTable dt = new DataTable();
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string employeeType = Server.UrlDecode(Request.QueryString["EmployeeType"]);
                ViewState["__employeeType__"] = employeeType;
                BindData();

            }
        }

        protected void btnExport_Click(object sender, EventArgs e)
        {
            DataTable dt = Session["__SalarySheet__"] as DataTable;

            if (dt == null || dt.Rows.Count == 0)
                return;

            // same layout as the screen (BindData)
            DataTable reportDt = BuildReportTable(dt);
            ExportGridToExcel(CurrentGrid(), reportDt);
        }

        // grid shown on screen for the employee type (same choice as BindData)
        private GridView CurrentGrid()
        {
            string employeeType = Convert.ToString(ViewState["__employeeType__"]);
            if (employeeType == "3")
                return gvAgentSalaryList;
            if (employeeType == "5" || employeeType == "6")
            {
                gvPermamentSalarySheet.Columns[19].Visible = employeeType != "6"; // hidden for Management
                return gvPermamentSalarySheet;
            }
            return gvBackendSalaryList;
        }

        // Excel = exactly the visible columns of the grid: same order, same header text, same format
        private void ExportGridToExcel(GridView grid, DataTable dt)
        {
            var fields = new List<BoundField>();
            foreach (DataControlField field in grid.Columns)
            {
                BoundField bf = field as BoundField;
                if (bf != null && bf.Visible && dt.Columns.Contains(bf.DataField))
                    fields.Add(bf);
            }

            const string headStyle = "background-color:#D9EAF7;font-weight:bold;";
            const string totalStyle = "font-weight:bold;background-color:#FFF2CC;";
            StringBuilder sb = new StringBuilder();
            sb.Append("<table border='1'><tr>");
            sb.Append("<th style='" + headStyle + "'>SL</th>");
            foreach (BoundField bf in fields)
                sb.Append("<th style='" + headStyle + "'>" + HttpUtility.HtmlEncode(bf.HeaderText.Trim()) + "</th>");
            sb.Append("</tr>");

            int sl = 1;
            foreach (DataRow row in dt.Rows)
            {
                sb.Append("<tr><td>" + sl++ + "</td>");
                foreach (BoundField bf in fields)
                {
                    object value = row[bf.DataField];
                    string text = "";
                    if (value != null && value != DBNull.Value)
                        text = string.IsNullOrEmpty(bf.DataFormatString) ? value.ToString() : string.Format(bf.DataFormatString, value);
                    sb.Append("<td>" + HttpUtility.HtmlEncode(text) + "</td>");
                }
                sb.Append("</tr>");
            }

            // total row: numeric columns are summed, first text column gets TOTAL
            sb.Append("<tr><td style='" + totalStyle + "'></td>");
            bool totalLabelDone = false;
            foreach (BoundField bf in fields)
            {
                DataColumn column = dt.Columns[bf.DataField];
                string text = "";
                if (IsNumericType(column.DataType))
                {
                    decimal total = 0;
                    foreach (DataRow row in dt.Rows)
                    {
                        decimal value;
                        if (row[column] != DBNull.Value && decimal.TryParse(row[column].ToString(), out value))
                            total += value;
                    }
                    text = string.IsNullOrEmpty(bf.DataFormatString) ? total.ToString("0.##") : string.Format(bf.DataFormatString, total);
                }
                else if (!totalLabelDone)
                {
                    text = "TOTAL";
                    totalLabelDone = true;
                }
                sb.Append("<td style='" + totalStyle + "'>" + HttpUtility.HtmlEncode(text) + "</td>");
            }
            sb.Append("</tr></table>");

            Response.Clear();
            Response.Buffer = true;
            Response.ClearContent();
            Response.ClearHeaders();
            Response.AddHeader("Content-Disposition", "attachment;filename=SalarySheet_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".xls");
            Response.ContentType = "application/vnd.ms-excel";
            Response.ContentEncoding = System.Text.Encoding.UTF8;
            Response.Write(sb.ToString());
            Response.Flush();
            Response.End();
        }

        // 3 = Contractual (agent), 5/6 = Permanent/Management, others = Backend
        private DataTable BuildReportTable(DataTable sourceDt)
        {
            string employeeType = Convert.ToString(ViewState["__employeeType__"]);
            if (employeeType == "3")
                return AgentFillSalaryReportTable(sourceDt);
            if (employeeType == "5" || employeeType == "6")
                return FillPermamentSalaryReportTable(sourceDt);
            return FillBackendSalaryReportTable(sourceDt);
        }

        // column value as decimal; 0 when the column is missing (e.g. separation sheet) or null
        private decimal Col(DataRow dr, string column)
        {
            if (!dr.Table.Columns.Contains(column) || dr[column] == DBNull.Value)
                return 0m;
            decimal value;
            return decimal.TryParse(dr[column].ToString(), out value) ? value : 0m;
        }

        // ID column shows the proximity number (salary sheet query selects EmpProximityNo as Sl);
        // falls back to card no when proximity is missing
        private string EmpIdValue(DataRow dr)
        {
            foreach (string column in new[] { "Sl", "EmpProximityNo" })
            {
                if (dr.Table.Columns.Contains(column) && dr[column] != DBNull.Value && dr[column].ToString().Trim() != "")
                    return dr[column].ToString().Trim();
            }
            return dr.Table.Columns.Contains("EmpCardNo") ? dr["EmpCardNo"].ToString() : "";
        }

        // gross of the processed period: prorated for a partial period (selected To Date before
        // month end, or joined inside the period); EmpPresentSalary is always the full monthly gross
        private decimal PeriodGross(DataRow dr)
        {
            if (dr.Table.Columns.Contains("EmpNetGross") && dr["EmpNetGross"] != DBNull.Value)
                return Col(dr, "EmpNetGross");
            return Col(dr, "EmpPresentSalary");
        }

        protected void gvBackendSalaryList_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            BindPage(gvBackendSalaryList, e.NewPageIndex);
        }
        protected void gvAgentSalaryList_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            BindPage(gvAgentSalaryList, e.NewPageIndex);
        }

        protected void gvPermamentSalarySheet_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            BindPage(gvPermamentSalarySheet, e.NewPageIndex);
        }

        protected void ddlPageSize_SelectedIndexChanged(object sender, EventArgs e)
        {
            // New page size: start again from the first page.
            GridView grid = GetActiveGrid();
            if (grid != null) BindPage(grid, 0);
        }

        private GridView GetActiveGrid()
        {
            string employeeType = Convert.ToString(ViewState["__employeeType__"]);
            if (employeeType == "3") return gvAgentSalaryList;
            if (employeeType == "5" || employeeType == "6") return gvPermamentSalarySheet;
            return gvBackendSalaryList;
        }

        // Re-binds the already built report table (kept in ViewState by BindData) at the requested page.
        private void BindPage(GridView grid, int pageIndex)
        {
            DataTable reportDt = ViewState["SalaryData"] as DataTable;
            if (reportDt == null)
            {
                BindData();
                reportDt = ViewState["SalaryData"] as DataTable;
                if (reportDt == null) return;
            }

            grid.PageSize = Convert.ToInt32(ddlPageSize.SelectedValue);
            int pageCount = (int)Math.Ceiling(reportDt.Rows.Count / (double)grid.PageSize);
            grid.PageIndex = Math.Max(0, Math.Min(pageIndex, pageCount - 1));
            grid.DataSource = reportDt;
            grid.DataBind();
            grid.Visible = true;
        }


        private void BindData()
        {
            dt = new DataTable();
            dt = Session["__SalarySheet__"] as DataTable;
            if (dt == null)
                return; // session expired: open the sheet again from Salary Sheet page


            if (ViewState["__employeeType__"].ToString() == "3")   //agend
            {
                DataTable reportDt = AgentFillSalaryReportTable(dt);
                ViewState["SalaryData"] = reportDt;
                gvAgentSalaryList.PageSize = Convert.ToInt32(ddlPageSize.SelectedValue);
                gvAgentSalaryList.DataSource = reportDt;
                gvAgentSalaryList.DataBind();
                gvAgentSalaryList.Visible = true;
            }
            else if (ViewState["__employeeType__"].ToString() == "5" || ViewState["__employeeType__"].ToString() == "6")
            {
                DataTable reportDt = FillPermamentSalaryReportTable(dt);
                ViewState["SalaryData"] = reportDt;
                gvPermamentSalarySheet.PageSize = Convert.ToInt32(ddlPageSize.SelectedValue);
                if(ViewState["__employeeType__"].ToString() == "5")
                {
                    gvPermamentSalarySheet.DataSource = reportDt;
                    gvPermamentSalarySheet.DataBind();
                    gvPermamentSalarySheet.Visible = true;
                }
                else
                {
                    gvPermamentSalarySheet.DataSource = reportDt;
                    gvPermamentSalarySheet.DataBind();
                    gvPermamentSalarySheet.Visible = true;
                    gvPermamentSalarySheet.Columns[19].Visible = false;
                }
                
            }
            else
            {
                DataTable reportDt = FillBackendSalaryReportTable(dt);
                ViewState["SalaryData"] = reportDt;
                gvBackendSalaryList.PageSize = Convert.ToInt32(ddlPageSize.SelectedValue);
                gvBackendSalaryList.DataSource = reportDt;
                gvBackendSalaryList.DataBind();
                gvBackendSalaryList.Visible = true;
            }


        }


        private DataTable CreateBackendSalaryReportTable()
        {
            DataTable dt = new DataTable();

            dt.Columns.Add("ID");
            dt.Columns.Add("Name");
            dt.Columns.Add("Department");
            dt.Columns.Add("Designation");
            dt.Columns.Add("Gross Salary", typeof(decimal));
            dt.Columns.Add("Absent Count", typeof(decimal));
            dt.Columns.Add("OT Extra Duty Count", typeof(decimal));
            dt.Columns.Add("NTR/ Duty Adjust", typeof(decimal));
            dt.Columns.Add("Deduction (Min)", typeof(decimal));
            dt.Columns.Add("OT Days", typeof(decimal));
            dt.Columns.Add("Deduction/ Loan", typeof(decimal));
            dt.Columns.Add("KPI Achieved", typeof(decimal));
            dt.Columns.Add("Daily Income", typeof(decimal));
            dt.Columns.Add("Per Min Income", typeof(decimal));
            dt.Columns.Add("Total OT Extra Duty Count Amount", typeof(decimal));
            dt.Columns.Add("Absent Deduction", typeof(decimal));
            dt.Columns.Add("Total Deduction Min Amount", typeof(decimal));
            dt.Columns.Add("Mobile Bill Deduction", typeof(decimal));
            dt.Columns.Add("Final Payable Amount", typeof(decimal));
            dt.Columns.Add("Total Working Hour", typeof(decimal));
            dt.Columns.Add("Return Parcel  Deduction", typeof(decimal));

            return dt;
        }




        private DataTable CreateAgendSalaryReportTable()
        {
            try
            {
                DataTable dt = new DataTable();

                dt.Columns.Add("ID");
                dt.Columns.Add("Name");
                dt.Columns.Add("Department");
                dt.Columns.Add("Designation");
                dt.Columns.Add("KPI Achieve Days", typeof(decimal));
                dt.Columns.Add("Absent Count", typeof(decimal));

                dt.Columns.Add("Extra Duty Miniute", typeof(decimal));
                dt.Columns.Add("Total Working Hour", typeof(decimal));
                dt.Columns.Add("OT Extra Duty Count", typeof(decimal));
                dt.Columns.Add("OT Extra Duty Count Miniute", typeof(decimal));

                dt.Columns.Add("Gross Salary", typeof(decimal));
                dt.Columns.Add("Attendance Bonus", typeof(decimal));
                dt.Columns.Add("Total Working Hour Salary", typeof(decimal));
                dt.Columns.Add("Total Extra Duty Minute Amount", typeof(decimal));
                dt.Columns.Add("Total OT Extra Duty Count Amount", typeof(decimal));
                dt.Columns.Add("Total OT KPI Amount", typeof(decimal));
                dt.Columns.Add("Total KPI Amount", typeof(decimal));
                dt.Columns.Add("Absent Deduction", typeof(decimal));
                //dt.Columns.Add("Late Minute", typeof(decimal));     // agent er jonno late lagbe na
                //dt.Columns.Add("Late Deduction", typeof(decimal));
                dt.Columns.Add("Return Parcel", typeof(decimal));
                dt.Columns.Add("Final Payable Amount", typeof(decimal));

                return dt;
            }
            catch (Exception ex)
            {

                throw;
            }

        }


        private DataTable CreatePermamentSalaryReportTable()
        {
            DataTable dt = new DataTable();

            dt.Columns.Add("ID");
            dt.Columns.Add("Name");
            dt.Columns.Add("Department");
            dt.Columns.Add("Status");

            dt.Columns.Add("Gross Salary", typeof(decimal));
            dt.Columns.Add("NTR", typeof(decimal));
            dt.Columns.Add("Absent Count", typeof(decimal));
            dt.Columns.Add("OT Extra Duty Count", typeof(decimal));
            dt.Columns.Add("Deduction (Min)", typeof(decimal));
            dt.Columns.Add("Extra (Min)", typeof(decimal));
            dt.Columns.Add("OT Days", typeof(decimal));
            dt.Columns.Add("Hold Salary need to adjust", typeof(decimal));
            dt.Columns.Add("KPI Achieved", typeof(decimal));
            dt.Columns.Add("Daily Income", typeof(decimal));
            dt.Columns.Add("Per Min Income", typeof(decimal));
            dt.Columns.Add("Total OT Extra Duty Count amount", typeof(decimal));
            dt.Columns.Add("Total OT Extra min Duty", typeof(decimal));
            dt.Columns.Add("Absent deduction", typeof(decimal));
            dt.Columns.Add("Total Deduction Min amount", typeof(decimal));
            dt.Columns.Add("Return Parcel Deduction", typeof(decimal));
            dt.Columns.Add("Final Payable Amount", typeof(decimal));

            return dt;
        }


        // Parses the "Additional" JSON column; returns an empty (case-insensitive) dictionary for null/empty/invalid JSON
        private Dictionary<string, object> ParseAdditional(object additional)
        {
            var result = new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase);
            if (additional == null || additional == DBNull.Value)
                return result;

            string json = additional.ToString();
            if (string.IsNullOrWhiteSpace(json))
                return result;

            try
            {
                var parsed = JsonConvert.DeserializeObject<Dictionary<string, object>>(json);
                if (parsed != null)
                {
                    foreach (var kv in parsed)
                        result[kv.Key] = kv.Value;
                }
            }
            catch (JsonException)
            {
                // invalid JSON -> treat as no additional data
            }

            return result;
        }

        // Returns the value for the key as decimal; 0 if the key is missing, null or not a number
        private decimal GetAttendanceDecimal(Dictionary<string, object> attendance, string key)
        {
            object value;
            if (attendance == null || !attendance.TryGetValue(key, out value) || value == null)
                return 0m;

            decimal result;
            return decimal.TryParse(value.ToString(), System.Globalization.NumberStyles.Any,
                System.Globalization.CultureInfo.InvariantCulture, out result) ? result : 0m;
        }

        private DataTable FillBackendSalaryReportTable(DataTable sourceDt)
        {
            DataTable dt = CreateBackendSalaryReportTable();

            foreach (DataRow dr in sourceDt.Rows)
            {
                var attendance = ParseAdditional(dr.Table.Columns.Contains("Additional") ? dr["Additional"] : null);

                decimal grossSalary = Col(dr, "EmpPresentSalary");   // full monthly gross, used for rates
                decimal periodGross = PeriodGross(dr);               // gross of the processed period
                decimal daysInMonth = Col(dr, "DaysInMonth");

                decimal dailyIncome = daysInMonth == 0 ? 0 : grossSalary / daysInMonth;
                decimal perMinIncome = dailyIncome / 540; // 8 Hour = 480 Min

                decimal deductionMinute = GetAttendanceDecimal(attendance, "LateMinutes");
                decimal KPIAmount = GetAttendanceDecimal(attendance, "KPIAMount");
                decimal mobileBillDeduction = GetAttendanceDecimal(attendance, "MobileBillDeduct");

                // OT (weekend/holiday duty) is paid at double rate: (gross / 26) * 2 per duty day
                decimal otDays = GetAttendanceDecimal(attendance, "HolidayDutyDays") + GetAttendanceDecimal(attendance, "WeekendDutyDays");
                decimal totalExtraOtCount = Math.Round((grossSalary / 26m) * 2m * otDays, 2);
                decimal totalLateDeductionPerMinit = Math.Round(Math.Round(perMinIncome, 2) * deductionMinute, 2);
                decimal absentDeduction = Math.Round(dailyIncome * (Col(dr, "AbsentDay") + Col(dr, "ShortLeave")), 2);

                decimal finalPaySalary = Math.Round(periodGross - Col(dr, "AdvanceDeduction") + KPIAmount + totalExtraOtCount - absentDeduction - totalLateDeductionPerMinit - mobileBillDeduction, 2);

                dt.Rows.Add(
                    EmpIdValue(dr),                  // ID
                    dr["EmpName"],                   // Name
                    dr["DptName"],                   // Department
                    dr["DsgName"],                   // Designation
                    periodGross,                     // Gross Salary (of the processed period)
                    dr["AbsentDay"],// Absent Count
                    GetAttendanceDecimal(attendance, "WeekendDutyDays"),// OT Extra Duty Count
                    dr["ShortLeave"],                               // NTR / Duty Adjust //lwp
                    deductionMinute,               // Deduction Min
                    GetAttendanceDecimal(attendance, "HolidayDutyDays"),      // OT Days
                    dr["AdvanceDeduction"],          // Deduction / Loan
                    KPIAmount,// KPI Achieved
                    Math.Round(dailyIncome, 2),      // Daily Income
                    Math.Round(perMinIncome, 2),     // Per Min Income
                    totalExtraOtCount,             // OT Amount
                    absentDeduction,           // Absent Deduction
                    totalLateDeductionPerMinit, //latededuction
                    mobileBillDeduction,            // Mobile Bill Deduction
                    finalPaySalary                 // Final Payable Amount
                );
            }

            return dt;
        }

        private DataTable AgentFillSalaryReportTable(DataTable sourceDt)
        {
            DataTable dt = CreateAgendSalaryReportTable();

            const decimal HourlyRate = 46m;
            decimal perMinuteIncome = HourlyRate / 60m;

            foreach (DataRow dr in sourceDt.Rows)
            {
                var attendance = ParseAdditional(dr.Table.Columns.Contains("Additional") ? dr["Additional"] : null);


                decimal totalWorkingHour = GetAttendanceDecimal(attendance, "TotalWorkingHour");
                decimal grantOTMinutes = GetAttendanceDecimal(attendance, "GrantOTMinutes");

                decimal weekendDutyMinutes = GetAttendanceDecimal(attendance, "WeekendDutyMinutes");
                decimal holidayDutyMinutes = GetAttendanceDecimal(attendance, "HolidayDutyMinutes");

                // Agent: late deduction lagbe na
                //decimal lateMinutes = GetAttendanceDecimal(attendance, "LateMinutes");
                decimal kpiScore = GetAttendanceDecimal(attendance, "KPIScore");
                decimal returnParcelDeduction = GetAttendanceDecimal(attendance, "ReturnPercelDedc");

     


                // Total OT Minutes
                decimal otMinutes = weekendDutyMinutes + holidayDutyMinutes;

                // Convert OT Minutes to Hours
                decimal otHours = otMinutes / 60m;

                // Salary for Total Working Hours
                decimal workingHourSalary = totalWorkingHour * HourlyRate;

                // Salary for Extra Duty (Without OT)
                decimal extraDutyAmount = Math.Round(grantOTMinutes * perMinuteIncome);

                // Salary for OT Extra Duty
                decimal otExtraDutyAmount =Math.Round(otMinutes * perMinuteIncome);

                // Late Deduction Amount (agent er jonno lagbe na)
                //decimal lateDeductionAmount = Math.Round(lateMinutes * perMinuteIncome, 2);

                // KPI Working Hours
                decimal totalKpiHours = totalWorkingHour + (grantOTMinutes / 60m);

                // KPI Amount
                decimal kpiAmount = totalKpiHours * kpiScore;

                // OT KPI Hours
                decimal otKpiHours = otMinutes / 60m;

                // OT KPI Amount
                decimal otKpiAmount = otKpiHours * kpiScore;

                // Total Deduction
                decimal totalDeduction = Col(dr, "AbsentDeduction"); // + lateDeductionAmount;

                // Final Payable Salary
                decimal finalPaySalary = Math.Round(Col(dr, "AttendanceBonus") + workingHourSalary + extraDutyAmount
                    + otExtraDutyAmount + kpiAmount + otKpiAmount - totalDeduction - returnParcelDeduction, 2);
                dt.Rows.Add(
                    EmpIdValue(dr),            // Employee ID
                    dr["EmpName"],              // Employee Name
                    dr["DptName"],              // Department / LOB
                    0,                          // Status

                    kpiScore,                   // KPI Achieved
                    dr["AbsentDay"],            // Absent Days

                    grantOTMinutes,             // Extra Duty Minutes (Without OT)
                    totalWorkingHour,           // Total Working Hours

                    otHours,                    // OT Extra Duty Hours
                    otMinutes,                  // OT Extra Duty Minutes

                    HourlyRate,                 // Per Hour Income

                    dr["AttendanceBonus"],      // Attendance Bonus

                    workingHourSalary,          // Working Hour Salary
                    extraDutyAmount,            // Extra Duty Amount
                    otExtraDutyAmount,          // OT Extra Duty Amount

                    otKpiAmount,                // OT KPI Amount
                    kpiAmount,                  // KPI Amount

                    Col(dr, "AbsentDeduction"),             // Absent Deduction
                    //lateMinutes,                // Late Minute
                    //lateDeductionAmount,        // Late Deduction
                    returnParcelDeduction,      // Return Parcel Deduction

                    finalPaySalary              // Final Payable Salary
                );
            }

            return dt;
        }


        private DataTable FillPermamentSalaryReportTable(DataTable sourceDt)
        {
            DataTable dt = CreatePermamentSalaryReportTable();
            bool isManagement = Convert.ToString(ViewState["__employeeType__"]) == "6";

            foreach (DataRow dr in sourceDt.Rows)
            {
                var attendance = ParseAdditional(dr.Table.Columns.Contains("Additional") ? dr["Additional"] : null);

                decimal grossSalary = Col(dr, "EmpPresentSalary");   // full monthly gross, used for rates
                decimal periodGross = PeriodGross(dr);               // gross of the processed period

                decimal dailyIncome =Math.Round (grossSalary / 30);
                decimal perMinIncome = Math.Round(dailyIncome / 9 / 60m, 1);

                decimal deductionMinute = GetAttendanceDecimal(attendance, "LateMinutes");
                decimal totalLateDeductionPerMinit = Math.Round(perMinIncome, 2) * deductionMinute;
                decimal KPIAmount = GetAttendanceDecimal(attendance, "KPIAMount");
                decimal mobileBillDeduction = GetAttendanceDecimal(attendance, "MobileBillDeduct");
                decimal holdSalaryNeedToAdjust = 0m;
                decimal returnParcelDeduction = GetAttendanceDecimal(attendance, "ReturnPercelDedc");
                decimal extraDutyMinute = GetAttendanceDecimal(attendance, "GrantOTMinutes");  //db  theke asbe 
                decimal extraDutyMinuteAmount = perMinIncome * extraDutyMinute * 0.65m * 1.5m;
                decimal totalOtExtraDutyAmount =Math.Round(dailyIncome * ((GetAttendanceDecimal(attendance, "WeekendDutyDays")) + GetAttendanceDecimal(attendance, "HolidayDutyDays")),2);


                decimal absentDeduction =Math.Round( dailyIncome * (Col(dr, "AbsentDay") + Col(dr, "ShortLeave")),2);

                // Management (6): late deduction is not applied (its column is hidden as well)
                decimal totalDeductionMinAmount = isManagement ? 0m : perMinIncome * GetAttendanceDecimal(attendance, "LateMinutes");

                decimal finalPaySalary =Math.Round( periodGross + KPIAmount + totalOtExtraDutyAmount + extraDutyMinuteAmount - absentDeduction - totalDeductionMinAmount - returnParcelDeduction,2);
                

                dt.Rows.Add(
                    EmpIdValue(dr),                                                  // ID
                    dr["EmpName"],                                                    // Name
                    dr["DptName"],                                                    // Department
                    "Active",                                                         // Status
                    periodGross,                                                      // Gross Salary (of the processed period)
                    dr["ShortLeave"],                                                                // lwp NTR
                    dr["AbsentDay"],                                                  // Absent Count
                    GetAttendanceDecimal(attendance, "WeekendDutyDays"),                // OT Extra Duty Count
                    GetAttendanceDecimal(attendance, "LateMinutes"),                     // Deduction (Min)
                    extraDutyMinute,                                                  // Extra (Min)

                    GetAttendanceDecimal(attendance, "HolidayDutyDays"),                 // OT Days
                    holdSalaryNeedToAdjust,                                           // Hold Salary need to adjust
                    KPIAmount,                                                        // KPI Achieved
                    dailyIncome,                                                      // Daily Income
                    perMinIncome,                                                     // Per Min Income
                    Math.Round(totalOtExtraDutyAmount,2),                                           // Total OT Extra Duty Count amount
                    extraDutyMinuteAmount,                                            // Total OT Extra min Duty
                    Math.Round(absentDeduction,2),                                            // Absent deduction
                    totalLateDeductionPerMinit,                                          // Total Deduction Min amount
                    returnParcelDeduction,                                            // Return Parcel Deduction
                    finalPaySalary                                                    // Final Payable Amount
              );
            }

            return dt;
        }



        private bool IsNumericType(Type type)
        {
            type = Nullable.GetUnderlyingType(type) ?? type;

            return type == typeof(byte)
                || type == typeof(short)
                || type == typeof(int)
                || type == typeof(long)
                || type == typeof(float)
                || type == typeof(double)
                || type == typeof(decimal)
                || type == typeof(uint)
                || type == typeof(ushort)
                || type == typeof(ulong);
        }
    }
}