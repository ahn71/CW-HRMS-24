using Newtonsoft.Json.Linq;
using SigmaERP.Models;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;

namespace SigmaERP.classes
{
    public class SalaryProcessing
    {
        string query = "";
        DataTable dt;
        DataTable extraAttSummarydt = new DataTable();
        SalaryRecord salaryRecord;
        // employees saved by the last processing call
        public int ProcessedCount { get; private set; }
        // non blocking notes of the last processing call (e.g. missing month setup / attendance)
        public List<string> Warnings { get; } = new List<string>();
        public string GetEmpIdString(DataTable dtEmployees)
        {
            if (dtEmployees == null || dtEmployees.Rows.Count == 0)
                return string.Empty;

            // Collect EmpId values
            List<string> empList = new List<string>();

            foreach (DataRow row in dtEmployees.Rows)
            {
                string empId = row["EmpId"].ToString();
                if (!string.IsNullOrEmpty(empId))
                {
                    empList.Add("'" + empId + "'");
                }
            }

            // Join with comma
            return string.Join(",", empList);
        }

        // EmpTypeIds: comma separated employee type ids to process; empty means all employee types
        public string  salaryProcessing(string IsSeperationGeneration, string UserId, string CompanyId,string EmpId,string SelectedDate,bool hasPF, bool hasSpesialGross, string PersentOfGross,bool hasAdvanceDeduction,bool hasStampDeduction,bool hasLateDeduction,string ExceptedEmpCardNo,string generateFor,string EmpTypeIds = "")
        {
            //Note: ProcessNo is 1 for Separation Employees and 0 for Regular Employees
            try
            {
                dt = new DataTable();
                ProcessedCount = 0;
                Warnings.Clear();

                string errorData = "";
                string EmpIdS = "";
                string[] getDays = SelectedDate.Split('-');
                DateTime selectedDate = new DateTime(int.Parse(getDays[2]), int.Parse(getDays[1]), int.Parse(getDays[0]));
                EmpTypeIds = cleanIdList(EmpTypeIds);

                DataTable dtMonthInfo;
                DateTime ToDate;
                if (IsSeperationGeneration == "0")
                {
                    // Regular: selected date is the ToDate, the month setup that covers it gives the FromDate
                    dtMonthInfo = getMonthInfoByDate(CompanyId, selectedDate);
                    if (dtMonthInfo == null || dtMonthInfo.Rows.Count == 0)
                        return "Month setup not found for " + selectedDate.ToString("dd-MM-yyyy") + ". Please create the month setup first.";
                    ToDate = selectedDate;
                }
                else
                {
                    // Separation: month selected from dropdown, ToDate is each employee's effective date
                    dtMonthInfo = getMonthInfo(CompanyId, selectedDate.ToString("MM-yyyy"));
                    if (dtMonthInfo == null || dtMonthInfo.Rows.Count == 0)
                        return "Month setup not found for the selected month.";
                    ToDate = dtMonthInfo.AsEnumerable().Max(r => DateTime.Parse(r["ToDate"].ToString()));
                }

                // month info by employee type (row without EmpTypeId is the old common setup)
                var monthInfoByEmpType = new Dictionary<string, DataRow>();
                DataRow defaultMonthInfo = null;
                foreach (DataRow r in dtMonthInfo.Rows)
                {
                    string key = r["EmpTypeId"].ToString();
                    if (key == "" || key == "0")
                    {
                        if (defaultMonthInfo == null)
                            defaultMonthInfo = r;
                    }
                    else if (!monthInfoByEmpType.ContainsKey(key))
                        monthInfoByEmpType.Add(key, r);
                }
                Func<string, DataRow> resolveMonthInfo = empType =>
                {
                    DataRow mi;
                    return monthInfoByEmpType.TryGetValue(empType, out mi) ? mi : defaultMonthInfo;
                };


               var payRollPolicy=getPayrollPolicy(CompanyId, generateFor);
                  // getting selected employees
                  DataTable dtEmployees = new DataTable();
                if (IsSeperationGeneration == "0")// regular employee
                {
                    dtEmployees = getEmployees(CompanyId, EmpId, ToDate.ToString("yyyy-MM-dd"), EmpTypeIds);
                }
                else
                {
                    dtEmployees = getSeparationEmployees(CompanyId, EmpId, ToDate.ToString("yyyy-MM"), EmpTypeIds);
                    EmpIdS = GetEmpIdString(dtEmployees);
                }

                if (dtEmployees != null && dtEmployees.Rows.Count > 0)
                {

                    /// deleteing existing salary
                    if (IsSeperationGeneration == "1")
                    {
                        if (generateFor == "regular")
                            salarySheetClearForSeparation(ToDate, CompanyId, EmpIdS);
                        else
                            salarySheetClearForSeparation_complaince(ToDate, CompanyId, EmpIdS);

                    }

                    else
                    {
                        // one regular sheet per employee per salary month: the salary is always calculated
                        // from month setup start to the selected date, so any earlier sheet of the same
                        // salary month (any ToDate) is replaced. Grouped by salary month because each
                        // employee type can have its own month setup.
                        var typesBySalaryMonth = new Dictionary<DateTime, List<string>>();
                        foreach (string empType in getEmpTypeIdsToProcess(EmpTypeIds))
                        {
                            DataRow mi = resolveMonthInfo(empType);
                            if (mi == null) continue;
                            DateTime salaryMonth = getSalaryMonth(mi);
                            if (!typesBySalaryMonth.ContainsKey(salaryMonth))
                                typesBySalaryMonth.Add(salaryMonth, new List<string>());
                            typesBySalaryMonth[salaryMonth].Add(empType);
                        }
                        foreach (var item in typesBySalaryMonth)
                            salarySheetClearBySalaryMonth(item.Key, CompanyId, EmpId, string.Join(",", item.Value), generateFor);
                    }

                    // month wise data loaded once per employee type with its own date range
                    var empTypeMonthData = new Dictionary<string, EmpTypeMonthData>();
                    var missingSetupTypes = new HashSet<string>();
                    int missingAttendanceEmp = 0;
                    //get stamp Amount

                    //int count = 0;
                    //int countPost = 0;
                    //int countSuccess= 0;
                    foreach (DataRow employee in dtEmployees.Rows)
                {
                        string paymentMethod = employee["PaymentMethod"].ToString() == null ? "0" : employee["PaymentMethod"].ToString();
                        double stampDeduct = (hasStampDeduction) ? getStampDeduction(payRollPolicy["StampDeduction"].ToString(), paymentMethod) : 0;
                        // excepted employee ignore here 
                        if (ExceptedEmpCardNo!= "")
                        {
                            string EmpCardNo = employee["EmpCardNo"].ToString().Substring(employee["EmpCardNo"].ToString().Length - 6);

                            if (ExceptedEmpCardNo.Contains(EmpCardNo))
                                continue;
                        }

                        // getting month info and month wise data of employee type
                        string empTypeId = employee["EmpTypeId"].ToString();
                        EmpTypeMonthData typeData;
                        if (!empTypeMonthData.TryGetValue(empTypeId, out typeData))
                        {
                            DataRow monthInfo = resolveMonthInfo(empTypeId);
                            typeData = (monthInfo == null) ? null : loadEmpTypeMonthData(monthInfo, IsSeperationGeneration, CompanyId, EmpId, selectedDate);
                            empTypeMonthData.Add(empTypeId, typeData);
                        }
                        if (typeData == null)
                        {
                            // whole type skipped, reported once by type name in Warnings
                            missingSetupTypes.Add(employee["EmpType"].ToString());
                            continue;
                        }
                        int TotalDays = typeData.TotalDays;
                        int Activeday = typeData.Activeday;
                        DateTime empFromDate = typeData.FromDate;
                        DateTime empToDate = typeData.ToDate;
                        extraAttSummarydt = typeData.AttSummary;
                        var KPICache = typeData.KPICache;
                        var allAdvanceDeductions = typeData.AdvanceDeductions;
                        var allPunishmentDeductions = typeData.PunishmentDeductions;
                        DataTable holidayList = typeData.HolidayList;
                        var grantOtCache = typeData.GrantOtCache;

                        // employee joined after this type's month end
                        if (IsSeperationGeneration == "0" && DateTime.Parse(employee["EmpJoiningDate"].ToString()) > empToDate)
                            continue;

                        //count++;
                    DateTime _FromDateForAll = empFromDate;
                    DateTime _ToDateForAll = empToDate;
                    DateTime _FromDate = empFromDate;
                    DateTime _ToDate = empToDate;
                    string _EmpSeparationId = "0";
                    if (IsSeperationGeneration == "1")// separation employee 
                    {
                        _EmpSeparationId =employee["EmpSeparationId"].ToString();
                        _ToDate = DateTime.Parse(employee["EffectiveDate"].ToString());
                    }
                        

                   // check new joining employees 
                    DateTime empJoiningDate = DateTime.Parse(employee["EmpJoiningDate"].ToString());
                    if (_FromDate < empJoiningDate)
                        _FromDate = empJoiningDate;

                    // separation: additional info (working hour, weekend/holiday duty, late, OT, grant OT)
                    // of the employee's own period up to the effective date, same fields as regular
                    if (IsSeperationGeneration == "1")
                    {
                        extraAttSummarydt = getAllAdditionalSummary(_FromDate.ToString("yyyy-MM-dd"), _ToDate.ToString("yyyy-MM-dd"), employee["EmpId"].ToString());
                        grantOtCache = GetGrantOTCache(CompanyId, _FromDate.ToString("yyyy-MM-dd"), _ToDate.ToString("yyyy-MM-dd"), employee["EmpId"].ToString());
                    }
                    //initial
                    try {
                            salaryRecord = new SalaryRecord
                            {
                                UserId = int.Parse(UserId),
                                EmpId = employee["EmpId"].ToString(),
                                EmpCardNo = employee["EmpCardNo"].ToString(),
                                EmpTypeId = int.Parse(employee["EmpTypeId"].ToString()),
                                EmpStatus = int.Parse(employee["EmpStatus"].ToString()),
                                CompanyId = employee["CompanyId"].ToString(),
                                DptId = employee["DptId"].ToString(),
                                DsgId = employee["DsgId"].ToString(),
                                GrdName = employee["GrdName"].ToString(),
                                SftId = employee["SftId"].ToString(),
                                EmpPresentSalary = double.Parse(employee["EmpPresentSalary"].ToString()),
                                EmpNetGross = 0,
                                BasicSalary = double.Parse(employee["BasicSalary"].ToString()),
                                HouseRent = double.Parse(employee["HouseRent"].ToString()),
                                MedicalAllownce = double.Parse(employee["MedicalAllownce"].ToString()),
                                ConvenceAllownce = double.Parse(employee["ConvenceAllownce"].ToString()),
                                FoodAllownce = double.Parse(employee["FoodAllownce"].ToString()),
                                TechnicalAllowance = double.Parse(employee["TechnicalAllownce"].ToString()),
                                OthersAllownce = double.Parse(employee["OthersAllownce"].ToString()),
                                AttendanceBonus = double.Parse(employee["AttendanceBonus"].ToString()),
                                DaysInMonth = TotalDays,
                                Activeday = Activeday,
                                WeekendHoliday = 0,
                                FestivalHoliday = 0,
                                AbsentDay = 0,
                                PresentDay = 0,
                                LateDays = 0,
                                PayableDays = 0,
                                CasualLeave = 0,
                                SickLeave = 0,
                                AnnualLeave = 0,
                                OthersLeave = 0,
                                LWP = 0,
                                AdvanceDeduction = 0,
                                AbsentDeduction = 0,
                                LateFine = 0,
                                ProvidentFund = 0,
                                ProfitTax = 0,
                                Payable = 0,
                                TiffinDays = 0,
                                TiffinTaka = 0,
                                TiffinBillAmount = 0,
                                HolidayWorkingDays = 0,
                                HolidayTaka = 0,
                                HoliDayBillAmount = 0,
                                NightbilAmount = 0,
                                NightBillDays = 0,
                                OTRate = 0,
                                OverTime = "00:00:00",
                                OverTimeAmount = 0,
                                TotalOverTime = "00:00:00",
                                TotalOTAmount = 0,
                                Stampdeduct = stampDeduct,
                                NetPayable = 0,
                                TotalSalary = 0,
                                YearMonth = typeData.SalaryMonth,
                                FromDate = _FromDate,
                                ToDate = _ToDate,
                                FromDateForAll = _FromDateForAll,
                                ToDateForAll = _ToDateForAll,
                                IsSeperationGeneration = IsSeperationGeneration,
                                EmpSeparationId = _EmpSeparationId,
                                GenerateDate = DateTime.Now,
                                Additional = null


                          };
                    }
                    catch (Exception ex)
                        {
                            errorData += "," + employee["EmpId"].ToString();
                            continue;
                        }
                    //getting Attendance Status (Leave,Absent,Present,Late)
                    if(generateFor == "regular")
                            salaryRecord = getAttendanceStatus(salaryRecord);
                    else
                            salaryRecord = getAttendanceStatus_Complaince(salaryRecord);

                        // days of the period without any attendance record are neither present nor absent,
                        // so they are paid; report them so attendance can be processed first
                        if (getMissingAttendanceDays(salaryRecord) > 0)
                            missingAttendanceEmp++;



                        // check git
                        //check Attendance bonus
                        salaryRecord = checkAttendanceBonus(salaryRecord, employee["EmpDutyType"].ToString(), payRollPolicy["AttendanceBonus"].ToString());
                    //Night Bill 
                    salaryRecord.NightbilAmount = CalculatedNightBill(employee["EmpTypeId"].ToString(), payRollPolicy["NightAllowance"].ToString(), Convert.ToInt32(salaryRecord.NightBillDays));

                        //get Others Pay
                        salaryRecord.OthersPay = getOthersPay(salaryRecord.EmpId);

                        //holiday allowence start
                        var holidayAlloence = CalculateHolidayAllowance(salaryRecord.EmpId, employee["EmpTypeId"].ToString(), employee["DsgId"].ToString(), decimal.Parse(employee["EmpPresentSalary"].ToString()), TotalDays, empFromDate, empToDate, holidayList);
                        salaryRecord.HoliDayBillAmount = Convert.ToDouble(holidayAlloence.Amount);
                        salaryRecord.HolidayWorkingDays = holidayAlloence.Count;


                        //holiday allowence end 

                        //get Others Deduction
                        //salaryRecord.OthersPay = getOthersDeduction(salaryRecord.EmpId, salaryRecord.ToDate.ToString("MM-yyyy"));

                        //get PF Deduction 
                        if (hasPF)
                        salaryRecord.ProvidentFund = getPF(employee,empToDate);
                        //get Advance Deduction

                        //get Advance Deduction
                    if (hasAdvanceDeduction)
                    {
                        //salaryRecord.AdvanceDeduction = getAdvanceDeduction(salaryRecord.EmpId, salaryRecord.FromDate);
                        if (allAdvanceDeductions.TryGetValue(salaryRecord.EmpId, out DataRow advanceDeduction))
                        {
                            salaryRecord.AdvanceDeduction = double.Parse(advanceDeduction["Amount"].ToString());
                        }
                    }
                        //get Tax Deduction
                    salaryRecord.ProfitTax = getTaxOfMonth(salaryRecord.EmpId, salaryRecord.YearMonth.ToString("yyyy-MM-dd"), Round(double.Parse(employee["TaxAmount"].ToString())));
                    // get Late Deduction
                   
                    if (hasLateDeduction && payRollPolicy.TryGetValue("LateDeduction", out var lateDeduction))
                    {
                        salaryRecord.LateFine = getLateFine(lateDeduction.ToString());
                    }

                        //get Punishment Deduction
                        //salaryRecord.OthersDeduction = getPunishmentDeduction(salaryRecord.EmpId, salaryRecord.FromDate);

                        //    if (allPunishmentDeductions.TryGetValue(salaryRecord.EmpId, out DataRow punishmentDeduction))
                        //{
                        //    salaryRecord.OthersDeduction = double.Parse(punishmentDeduction["PAmount"].ToString());
                        //}

                        var punishment = getPunishementJosn(allPunishmentDeductions, salaryRecord.EmpId);
                        salaryRecord.OthersDeduction = punishment.totalDeduction;

                        //OverTime 
                    if (employee["EmpTypeId"].ToString() == "1")// for worker 
                    {
                        salaryRecord = getOverTime(salaryRecord, employee);
                    }
                        //Payable days calculations 
                        if (generateFor == "regular")
                            salaryRecord = getPayableDaysCalculation(salaryRecord, hasSpesialGross, PersentOfGross);
                        else
                            salaryRecord = getPayableDaysCalculation_Complaince(salaryRecord, hasSpesialGross, PersentOfGross);




                        //Payable amount calculation

                        //if(generateFor == "regular")
                            salaryRecord = getNetPayableCalculation(salaryRecord, hasAdvanceDeduction, payRollPolicy["AbsentDeduction"].ToString());



                        string additionJson = GetAdditionalSummaryJosn(extraAttSummarydt,employee["EmpId"].ToString(), punishment.mobileDaduction, punishment.retrunPercellDeduct,KPICache,grantOtCache);


                        salaryRecord.Additional = additionJson;

                        if (employee["DsgId"].ToString()== "0005" && generateFor== "compliance")

                        {
                            salaryRecord.NightbilAmount = 0;
                            salaryRecord.NightBillDays = 0;
                            
                        }
                        else
                        {
                            salaryRecord.NightbilAmount = CalculatedNightBill(employee["EmpTypeId"].ToString(), payRollPolicy["NightAllowance"].ToString(), Convert.ToInt32(salaryRecord.NightBillDays));
                        }
                        if (generateFor == "compliance")
                        {
                            if (saveSalaryComplaince(salaryRecord))
                            {
                                ProcessedCount++;
                            }
                            else
                            {
                                errorData += "," + salaryRecord.EmpId;
                            }
                        }
                            
                        else
                        {
                            if (saveSalary(salaryRecord))
                            {
                                ProcessedCount++;

                                // PF, tax and loan are kept against the salary month (not the ToDate's month,
                                // which differs when the month setup crosses months e.g. 26th to 25th)
                                string salaryMonthKey = salaryRecord.YearMonth.ToString("yyyy-MM-dd");
                                if (salaryRecord.ProvidentFund > 0)
                                    savePFRecord(salaryRecord.EmpId, salaryMonthKey, salaryRecord.ProvidentFund);
                                updateTaxRecord(salaryRecord.EmpId, salaryMonthKey, salaryRecord.ProfitTax);
                                if (salaryRecord.AdvanceDeduction > 0)
                                    updateLoanStatus(salaryRecord.EmpId, salaryMonthKey);
                            }
                            else
                            {
                                errorData += "," + salaryRecord.EmpId;
                            }
                        }
                  
                

                       // countPost++;
                }

                    if (missingSetupTypes.Count > 0)
                        Warnings.Add("Month setup not found for employee type: " + string.Join(", ", missingSetupTypes) + (IsSeperationGeneration == "0" ? " (covering " + selectedDate.ToString("dd-MM-yyyy") + ")" : ""));
                    if (missingAttendanceEmp > 0)
                        Warnings.Add(missingAttendanceEmp + " employee(s) have days without attendance record in the salary period (not counted as absent). Please check attendance processing.");

            }


                return errorData;
            }
            catch (Exception ex)
            {
                return ex.Message;
            }
        }

        public string FinalSattlementProcessing(string IsSeperationGeneration, string UserId, string CompanyId, string EmpId, string SelectedDate, bool hasPF, bool hasSpesialGross, string PersentOfGross, bool hasAdvanceDeduction, bool hasStampDeductionAll, bool hasStampDeductionOnlyCash, string ExceptedEmpCardNo, int noticeDay,string generateFor)
        {
            //Note: ProcessNo is 1 for Separation Employees and 0 for Regular Employees
            try
            {
                string errorData = "";
                string[] getDays = SelectedDate.Split('-');
                DateTime FromDate = DateTime.Parse(getDays[2] + "-" + getDays[1] + "-01");
                DateTime ToDate = DateTime.Parse(getDays[2] + "-" + getDays[1] + "-" + getDays[0]);

                var payRollPolicy = getPayrollPolicy(CompanyId,"regular");
                // getting selected employees  for separation
                DataTable dtEmployees = getSeparationEmployees(CompanyId, EmpId, ToDate.ToString("yyyy-MM"));
                DataTable dtearnLeavePolicy = getEarnLeaveSettings();

                if (dtEmployees != null && dtEmployees.Rows.Count > 0)
                {

                    /// deleteing existing FinalSattlementsalary 
                    ClearFinalSattlementSheet(ToDate, CompanyId, EmpId);
                    //get stamp Amount
                    //double stampDeduct = getStampDeduction();
                    
                    foreach (DataRow employee in dtEmployees.Rows)
                    {

                        string paymentMethod = employee["PaymentMethod"].ToString() == null ? "0" : employee["PaymentMethod"].ToString();

                        double _stampDeduct = (hasStampDeductionAll) ? getStampDeduction(payRollPolicy["StampDeduction"].ToString(), paymentMethod) : 0;

                        //// set stamp deduction 
                        // SalaryCount 'False' means 'Cash Salary'.
                       
                        //if (hasStampDeductionAll)
                        //    _stampDeduct = stampDeduct;

                        // excepted employee ignore here 
                        if (ExceptedEmpCardNo != "")
                        {
                            string EmpCardNo = employee["EmpCardNo"].ToString().Substring(employee["EmpCardNo"].ToString().Length - 6);

                            if (ExceptedEmpCardNo.Contains(EmpCardNo))
                                continue;
                        }
                        // Deduction days for Notice pay
                        noticeDay = int.Parse(employee["DeductionDaysNoticePay"].ToString());

                        InsertPayrollFinalSettlement(employee["EmpId"].ToString(), employee["EmpTypeId"].ToString(), employee["EmpName"].ToString(), Convert.ToInt32(employee["DsgId"]), Convert.ToInt32(employee["DptId"]), employee["EmpCardNo"].ToString(), employee["EmpSeparationId"].ToString(), Convert.ToDateTime(employee["EmpJoiningDate"]), Convert.ToDateTime(employee["EffectiveDate"]), Convert.ToInt32(employee["SalaryCount"]), Convert.ToSingle(employee["BasicSalary"]), Convert.ToSingle(employee["HouseRent"]), Convert.ToSingle(employee["MedicalAllownce"]), Convert.ToSingle(employee["FoodAllownce"]), Convert.ToSingle(employee["ConvenceAllownce"]), Convert.ToSingle(employee["EmpPresentSalary"]), employee["CompanyId"].ToString(), SelectedDate, _stampDeduct, noticeDay, dtearnLeavePolicy);
                        ProcessedCount++;
                    }

                }
                return errorData;
            }
            catch (Exception ex)
            {
                return ex.Message;
            }
        }



        private DataTable getEarnLeaveSettings()
        {
            try
            {
                string query = @"select PaymentOn,WithdrawablePer from Earnleave_Setting";
                DataTable dt = new DataTable();
                dt = CRUD.ExecuteReturnDataTable(query);
                return dt;
            }
            catch { return null; }
        }

        private DateTime setFromDate(string CompanyId,DateTime FromDate, DateTime ToDate)
        {
            dt = new DataTable();
            dt =CRUD.ExecuteReturnDataTable( "select Distinct convert(varchar(10), ToDate,120) as ToDate from Payroll_MonthlySalarySheet where IsSeperationGeneration=0  and CompanyId='" + CompanyId + "' and YearMonth='" + ToDate.ToString("yyyy-MM") + "-01' and ToDate<'" + ToDate.ToString("yyyy-MM-dd") + "'");           
            if (dt != null && dt.Rows.Count > 0)
            {
                return DateTime.Parse(dt.Rows[0]["ToDate"].ToString()).AddDays(1);
            }
            return FromDate;
        }
        // keeps only numeric ids of a comma separated list (it goes straight into an IN (...) clause)
        private string cleanIdList(string ids)
        {
            if (string.IsNullOrWhiteSpace(ids))
                return "";
            var list = ids.Split(',').Select(s => s.Trim()).Where(s => s.Length > 0 && s.All(char.IsDigit)).Distinct();
            return string.Join(",", list);
        }

        // employee types taking part in this processing: the selected ones, or all
        private List<string> getEmpTypeIdsToProcess(string EmpTypeIds)
        {
            if (EmpTypeIds != "")
                return EmpTypeIds.Split(',').ToList();
            return CRUD.ExecuteReturnDataTable("select EmpTypeId from HRD_EmployeeType").AsEnumerable().Select(r => r["EmpTypeId"].ToString()).ToList();
        }

        // first day of the salary month of a month setup row (MonthName is MM-yyyy)
        private DateTime getSalaryMonth(DataRow monthInfo)
        {
            DateTime salaryMonth;
            if (monthInfo.Table.Columns.Contains("MonthName") &&
                DateTime.TryParseExact(monthInfo["MonthName"].ToString().Trim(), "MM-yyyy", System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out salaryMonth))
                return salaryMonth;
            DateTime toDate = DateTime.Parse(monthInfo["ToDate"].ToString());
            return new DateTime(toDate.Year, toDate.Month, 1);
        }

        private DataTable getEmployees(string CompanyId,string EmpId, string SelectDate, string EmpTypeIds = "")
        {

            EmpId = (EmpId == "0" )?"": " and cs.EmpId='" + EmpId + "'";
            if (EmpTypeIds != "")
                EmpId += " and cs.EmpTypeId in (" + EmpTypeIds + ")";

             return CRUD.ExecuteReturnDataTable("Select cs.CompanyId,cs.DptId,cs.DsgId,grd.GrdName,cs.EmpId,cs.EmpCardNo,ei.EmpName,et.EmpType, cs.EmpTypeId,cs.EmpStatus,cs.ActiveSalary,cs.IsActive,cs.CompanyId,cs.SftId,cs.OverTime,cs.EmpDutyType, cs.PfMember, CONVERT(VARCHAR(10), cs.PfDate, 120) AS PfDate, ISNULL(cs.PFAmount, 0) AS PFAmount, ISNULL(cs.IncomeTax, 0) AS TaxAmount, cs.BasicSalary,ISNULL(cs.MedicalAllownce,0) as MedicalAllownce,ISNULL(cs.FoodAllownce,0) as FoodAllownce,ISNULL(cs.ConvenceAllownce,0) as ConvenceAllownce, ISNULL(cs.HouseRent,0) as HouseRent,ISNULL(cs.TechnicalAllownce,0) as TechnicalAllownce,ISNULL(cs.OthersAllownce,0) as OthersAllownce ,ISNULL(cs.EmpPresentSalary,0) as EmpPresentSalary,ISNULL(cs.AttendanceBonus,0) as AttendanceBonus ,ISNULL(cs.LunchCount,0),ISNULL(cs.LunchAllownce,0),CONVERT(VARCHAR(10), ei.EmpJoiningDate, 120) AS EmpJoiningDate,cs.PaymentMethod from dbo.Personnel_EmployeeInfo ei inner join dbo.Personnel_EmpCurrentStatus cs on ei.EmpId = cs.EmpId and cs.isActive=1 INNER JOIN dbo.HRD_EmployeeType et ON cs.EmpTypeId = et.EmpTypeId  LEFT JOIN dbo.HRDGrade grd ON cs.GrdId = grd.GradeID  Where  cs.EmpStatus in ('1','8') AND cs.ActiveSalary='true' AND cs.CompanyId='" + CompanyId + "' and ei.EmpJoiningDate<='" + SelectDate + "' "+EmpId);
        }
        private DataTable getSeparationEmployees(string CompanyId,string EmpId, string YearMonth, string EmpTypeIds = "")
        {

            EmpId = (EmpId == "0" )?"": " and s.EmpId='" + EmpId + "'";
            if (!string.IsNullOrEmpty(EmpTypeIds))
                EmpId += " and cs.EmpTypeId in (" + EmpTypeIds + ")";


            //string query = "select s.EmpSeparationId,cs.CompanyId,  CONVERT(varchar(7), s.EffectiveDate, 126) as YearMonth ,CONVERT(varchar(7), s.EffectiveDate, 126) as YearMonth,cs.DptId,cs.DsgId,grd.GrdName,cs.EmpId,cs.EmpCardNo,ei.EmpName,et.EmpType, cs.EmpTypeId,cs.EmpStatus,cs.ActiveSalary,cs.IsActive,cs.CompanyId,cs.SftId,cs.OverTime,cs.EmpDutyType, cs.PfMember, CONVERT(VARCHAR(10), cs.PfDate, 120) AS PfDate, ISNULL(cs.PFAmount, 0) AS PFAmount, ISNULL(cs.IncomeTax, 0) AS TaxAmount, cs.BasicSalary,ISNULL(cs.MedicalAllownce,0) as MedicalAllownce,ISNULL(cs.FoodAllownce,0) as FoodAllownce,ISNULL(cs.ConvenceAllownce,0) as ConvenceAllownce, ISNULL(cs.HouseRent,0) as HouseRent,ISNULL(cs.TechnicalAllownce,0) as TechnicalAllownce,ISNULL(cs.OthersAllownce,0) as OthersAllownce,ISNULL(cs.EmpPresentSalary,0) as EmpPresentSalary,ISNULL(cs.AttendanceBonus,0) as AttendanceBonus,cs.LunchCount,ISNULL(cs.LunchAllownce,0) as LunchAllownce,CONVERT(VARCHAR(10), ei.EmpJoiningDate, 120) AS EmpJoiningDate,  convert(varchar(10), s.EffectiveDate,120) as EffectiveDate,cs.PaymentMethod from  Personnel_EmpSeparation s inner join dbo.Personnel_EmployeeInfo ei on  s.EmpId=ei.EmpId inner join dbo.Personnel_EmpCurrentStatus cs on ei.EmpId = cs.EmpId and cs.isActive=1 INNER JOIN dbo.HRD_EmployeeType et ON cs.EmpTypeId = et.EmpTypeId LEFT JOIN dbo.HRDGrade grd ON cs.GrdId = grd.GradeID  where cs.CompanyId = '" + CompanyId + "' AND  CONVERT(varchar(7), s.EffectiveDate, 126) = '" + YearMonth + "' AND s.IsActive = 'True' AND IsLastSeparation=1 "+ EmpId +"" ;

            //string query = "select cs.SalaryCount, s.EmpSeparationId,cs.CompanyId,  CONVERT(varchar(7), s.EffectiveDate, 126) as YearMonth ,CONVERT(varchar(7), s.EffectiveDate, 126) as YearMonth,cs.DptId,cs.DsgId,grd.GrdName,cs.EmpId,cs.EmpCardNo,ei.EmpName,et.EmpType, cs.EmpTypeId,cs.EmpStatus,cs.ActiveSalary,cs.IsActive,cs.CompanyId,cs.SftId,cs.OverTime,cs.EmpDutyType, cs.PfMember, CONVERT(VARCHAR(10), cs.PfDate, 120) AS PfDate, ISNULL(cs.PFAmount, 0) AS PFAmount, ISNULL(cs.IncomeTax, 0) AS TaxAmount, cs.BasicSalary,ISNULL(cs.MedicalAllownce,0) as MedicalAllownce,ISNULL(cs.FoodAllownce,0) as FoodAllownce,ISNULL(cs.ConvenceAllownce,0) as ConvenceAllownce, ISNULL(cs.HouseRent,0) as HouseRent,ISNULL(cs.TechnicalAllownce,0) as TechnicalAllownce,ISNULL(cs.OthersAllownce,0) as OthersAllownce,ISNULL(cs.EmpPresentSalary,0) as EmpPresentSalary,ISNULL(cs.AttendanceBonus,0) as AttendanceBonus,cs.LunchCount,ISNULL(cs.LunchAllownce,0) as LunchAllownce,CONVERT(VARCHAR(10), ei.EmpJoiningDate, 120) AS EmpJoiningDate,  convert(varchar(10), s.EffectiveDate,120) as EffectiveDate,cs.PaymentMethod,isnull(s.DeductionDaysNoticePay,0) as DeductionDaysNoticePay from  Personnel_EmpSeparation s inner join dbo.Personnel_EmployeeInfo ei on  s.EmpId=ei.EmpId inner join dbo.Personnel_EmpCurrentStatus cs on ei.EmpId = cs.EmpId and cs.isActive=1 INNER JOIN dbo.HRD_EmployeeType et ON cs.EmpTypeId = et.EmpTypeId LEFT JOIN dbo.HRDGrade grd ON cs.GrdId = grd.GradeID  where cs.CompanyId = '" + CompanyId + "' AND  CONVERT(varchar(7), s.EffectiveDate, 126) = '" + YearMonth + "' AND s.IsActive = 'True' AND IsLastSeparation=1 " + EmpId + "";

            string query = "select cs.SalaryCount, s.EmpSeparationId,cs.CompanyId,  CONVERT(varchar(7), s.EffectiveDate, 126) as YearMonth ,CONVERT(varchar(7), s.EffectiveDate, 126) as YearMonth,cs.DptId,cs.DsgId,grd.GrdName,cs.EmpId,cs.EmpCardNo,ei.EmpName,et.EmpType, cs.EmpTypeId,cs.EmpStatus,cs.ActiveSalary,cs.IsActive,cs.CompanyId,cs.SftId,cs.OverTime,cs.EmpDutyType, cs.PfMember, CONVERT(VARCHAR(10), cs.PfDate, 120) AS PfDate, ISNULL(cs.PFAmount, 0) AS PFAmount, ISNULL(cs.IncomeTax, 0) AS TaxAmount, cs.BasicSalary,ISNULL(cs.MedicalAllownce,0) as MedicalAllownce,ISNULL(cs.FoodAllownce,0) as FoodAllownce,ISNULL(cs.ConvenceAllownce,0) as ConvenceAllownce, ISNULL(cs.HouseRent,0) as HouseRent,ISNULL(cs.TechnicalAllownce,0) as TechnicalAllownce,ISNULL(cs.OthersAllownce,0) as OthersAllownce,ISNULL(cs.EmpPresentSalary,0) as EmpPresentSalary,ISNULL(cs.AttendanceBonus,0) as AttendanceBonus,cs.LunchCount,ISNULL(cs.LunchAllownce,0) as LunchAllownce,CONVERT(VARCHAR(10), ei.EmpJoiningDate, 120) AS EmpJoiningDate,  convert(varchar(10), s.EffectiveDate,120) as EffectiveDate,cs.PaymentMethod,isnull(s.DeductionDaysNoticePay,0) as DeductionDaysNoticePay from  Personnel_EmpSeparation s inner join dbo.Personnel_EmployeeInfo ei on  s.EmpId=ei.EmpId inner join dbo.Personnel_EmpCurrentStatus cs on ei.EmpId = cs.EmpId and cs.isActive=1 INNER JOIN dbo.HRD_EmployeeType et ON cs.EmpTypeId = et.EmpTypeId LEFT JOIN dbo.HRDGrade grd ON cs.GrdId = grd.GradeID  where cs.CompanyId = '" + CompanyId + "' AND  CONVERT(varchar(7), s.EffectiveDate, 126) = '" + YearMonth + "' AND s.IsActive = 'True' AND IsLastSeparation=1" + EmpId;


            return CRUD.ExecuteReturnDataTable(query);
        }
        // month info and month wise data of one employee type
        private class EmpTypeMonthData
        {
            public int TotalDays;
            public int Activeday;
            public DateTime FromDate;
            public DateTime ToDate;
            public DateTime SalaryMonth;
            public DataTable AttSummary;
            public Dictionary<string, (decimal KPIScore, decimal KPIBonusAmount)> KPICache;
            public Dictionary<string, DataRow> AdvanceDeductions;
            public Dictionary<string, List<DataRow>> PunishmentDeductions;
            public DataTable HolidayList;
            public Dictionary<string, int> GrantOtCache;
        }

        private EmpTypeMonthData loadEmpTypeMonthData(DataRow monthInfo, string IsSeperationGeneration, string CompanyId, string EmpId, DateTime selectedDate)
        {
            // FromDate is always the month setup start date
            DateTime FromDate = DateTime.Parse(monthInfo["FromDate"].ToString());
            DateTime ToDate = DateTime.Parse(monthInfo["ToDate"].ToString());
            // regular salary runs up to the selected date (it lies inside this month setup)
            if (IsSeperationGeneration == "0")
                ToDate = selectedDate.Date;
            DateTime SalaryMonth = getSalaryMonth(monthInfo);

            return new EmpTypeMonthData
            {
                TotalDays = int.Parse(monthInfo["TotalDays"].ToString()),
                Activeday = int.Parse(monthInfo["TotalWorkingDays"].ToString()),
                FromDate = FromDate,
                ToDate = ToDate,
                SalaryMonth = SalaryMonth,
                AttSummary = getAllAdditionalSummary(FromDate.ToString("yyyy-MM-dd"), ToDate.ToString("yyyy-MM-dd")),
                // KPI, advance and punishment are saved against the salary month
                KPICache = GetKPICache(SalaryMonth.ToString("yyyy-MM-dd")),
                AdvanceDeductions = getAllAdvanceDeduction(SalaryMonth, EmpId),
                PunishmentDeductions = getAllPunishment(EmpId, SalaryMonth),
                HolidayList = getHollidayList(FromDate, ToDate, CompanyId),
                GrantOtCache = GetGrantOTCache(CompanyId, FromDate.ToString("yyyy-MM-dd"), ToDate.ToString("yyyy-MM-dd"))
            };
        }

        private DataTable getMonthInfo(string  CompanyId,string Month)
        {
            return CRUD.ExecuteReturnDataTable("select MonthName,TotalDays,TotalWeekend ,FromDate,ToDate,TotalHoliday,TotalWorkingDays,EmpTypeId from tblMonthSetup where CompanyId='" + CompanyId + "' and MonthName='" + Month + "'");

        }

        // month setup rows (one per employee type) whose period contains the selected date;
        // works for setups crossing months (e.g. 26th to 25th). Latest setup first if periods overlap.
        private DataTable getMonthInfoByDate(string CompanyId, DateTime selectedDate)
        {
            string d = selectedDate.ToString("yyyy-MM-dd");
            return CRUD.ExecuteReturnDataTable("select MonthName,TotalDays,TotalWeekend ,FromDate,ToDate,TotalHoliday,TotalWorkingDays,EmpTypeId from tblMonthSetup where CompanyId='" + CompanyId + "' and FromDate<='" + d + "' and ToDate>='" + d + "' order by FromDate desc");
        }

        // days of the employee's salary period that have no attendance record at all
        private int getMissingAttendanceDays(SalaryRecord salaryRecord)
        {
            try
            {
                int periodDays = (salaryRecord.ToDate.Date - salaryRecord.FromDate.Date).Days + 1;
                if (periodDays <= 0)
                    return 0;
                DataTable dtCount = CRUD.ExecuteReturnDataTable("select count(distinct convert(date,ATTDate)) as AttDays from tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' and ATTDate>='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' and ATTDate<='" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "'");
                int attDays = (dtCount != null && dtCount.Rows.Count > 0) ? int.Parse(dtCount.Rows[0]["AttDays"].ToString()) : 0;
                return Math.Max(0, periodDays - attDays);
            }
            catch { return 0; }
        }
        private SalaryRecord getAttendanceStatus_Old(SalaryRecord salaryRecord)
        {
            //Leave 
            dt = new DataTable();
            dt=CRUD.ExecuteReturnDataTable("select EmpId,Sum(case when StateStatus='Casual Leave' then 1 else 0 end) as 'CL',Sum(case when StateStatus = 'Sick Leave' then 1 else 0 end) as 'SL',Sum(case when StateStatus = 'Annual Leave' then 1 else 0 end) as 'EL', Sum(case when StateStatus = 'Maternity Leave' then 1 else 0 end) as 'ML'," +
                " Sum(case when StateStatus = 'Leave Without Pay (LWP)' then 1 else 0 end) as 'LWP', count(EmpId) as Lv from v_tblAttendanceRecord where ATTStatus='lv'  AND EmpId='" + salaryRecord.EmpId + "' And AttDate >='" + salaryRecord.FromDate + "' AND AttDate <= '" + salaryRecord.ToDate + "' group by EmpId");
            if (dt!=null && dt.Rows.Count > 0)
            {             
                salaryRecord.CasualLeave = int.Parse(dt.Rows[0]["CL"].ToString());
                salaryRecord.SickLeave = int.Parse(dt.Rows[0]["SL"].ToString());
                salaryRecord.AnnualLeave = int.Parse(dt.Rows[0]["EL"].ToString());                
                salaryRecord.LWP = int.Parse(dt.Rows[0]["LWP"].ToString());
                salaryRecord.ML = int.Parse(dt.Rows[0]["ML"].ToString());
                salaryRecord.TotalLeave = int.Parse(dt.Rows[0]["Lv"].ToString());
                salaryRecord.OthersLeave = salaryRecord.TotalLeave - (salaryRecord.CasualLeave+salaryRecord.SickLeave+salaryRecord.AnnualLeave+salaryRecord.LWP+salaryRecord.ML);
               
            }
            //Present(Payable) 
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select distinct SftId, EmpId,Convert(varchar(11),ATTDate,111) as ATTDate,InHour,InMin,InSec,OutHour,OutMin,OutSec,ATTStatus from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND ATTStatus In ('P','L')  AND AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' AND PaybleDays='1' ");
            if (dt != null && dt.Rows.Count > 0)
                salaryRecord.PresentDay = dt.Rows.Count;
            //Late(Payable) 
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select distinct convert(varchar(11),AttDate,111) as AttDate, EmpId from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND ATTStatus='L' AND AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' AND PaybleDays='1' ");
            if (dt != null && dt.Rows.Count > 0)
                salaryRecord.LateDays = dt.Rows.Count;

            //Absent(not Payable) 
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select distinct convert(varchar(11),AttDate,111) as AttDate,EmpId from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND (ATTStatus='A' or StateStatus='Leave Without Pay (LWP)') AND AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' Union select distinct convert(varchar(11),AttDate,111) as AttDate,EmpId from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND ATTStatus In ('P','L')  AND AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM") + '-' + "01" + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' AND PaybleDays='0' ");
            if (dt != null && dt.Rows.Count > 0)
                salaryRecord.AbsentDay = dt.Rows.Count;

            return salaryRecord;

        }


        private SalaryRecord getAttendanceStatus_Complaince(SalaryRecord salaryRecord)
        {
            //Attendance Summary 
            dt = new DataTable();

            string query = @"WITH h AS
                    (
                    SELECT CompanyId, HDate, 'H' AS AttStatus, 'Holiday' AS StateStatus
                    FROM dbo.tblHolydayWork
                    )
                    select EmpId, sum(NightAllowCount) as NightAllowCount,sum(case  when h.HDate is null and v.ATTStatus In('P', 'L') AND PaybleDays = '1' and Isnull(isweekend, 0) = 0    then 1 else 0 end) as P,
                    sum(case when h.HDate is null and  v.ATTStatus In('L') AND PaybleDays = '1' then 1 else 0 end) as L, Sum(Case when(h.HDate is null and v.ATTStatus = 'A' and Isnull(isweekend, 0) = 0) or  v.StateStatus = 'Leave Without Pay (LWP)' or(v.ATTStatus In('P', 'L') AND PaybleDays = '0')  then 1 else 0 end) as A,Sum(case when v.StateStatus = 'Casual Leave' then 1 else 0 end) as 'CL',Sum(case when v.StateStatus = 'Sick Leave' then 1 else 0 end) as 'SL',Sum(case when v.StateStatus = 'Annual Leave' then 1 else 0 end) as 'EL', Sum(case when v.StateStatus = 'Maternity Leave' then 1 else 0 end) as 'ML', Sum(case when v.StateStatus = 'Leave Without Pay (LWP)' then 1 else 0 end) as 'LWP',sum(case when v.ATTStatus = 'Lv'then 1 else 0 end) as Lv from v_tblAttendanceRecord v left outer join h on v.ATTDate=h.HDate  where  EmpId='" + salaryRecord.EmpId + "' And AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' group by EmpId";

            dt = CRUD.ExecuteReturnDataTable(query);
            if (dt != null && dt.Rows.Count > 0)
            {
                salaryRecord.PresentDay = int.Parse(dt.Rows[0]["P"].ToString());
                salaryRecord.LateDays = int.Parse(dt.Rows[0]["L"].ToString());
                salaryRecord.AbsentDay = int.Parse(dt.Rows[0]["A"].ToString());
                salaryRecord.CasualLeave = int.Parse(dt.Rows[0]["CL"].ToString());
                salaryRecord.SickLeave = int.Parse(dt.Rows[0]["SL"].ToString());
                salaryRecord.AnnualLeave = int.Parse(dt.Rows[0]["EL"].ToString());
                salaryRecord.LWP = int.Parse(dt.Rows[0]["LWP"].ToString());
                salaryRecord.ML = int.Parse(dt.Rows[0]["ML"].ToString());
                salaryRecord.TotalLeave = int.Parse(dt.Rows[0]["Lv"].ToString());
                salaryRecord.OthersLeave = salaryRecord.TotalLeave - (salaryRecord.CasualLeave + salaryRecord.SickLeave + salaryRecord.AnnualLeave + salaryRecord.LWP + salaryRecord.ML);
                salaryRecord.NightBillDays = int.Parse(dt.Rows[0]["NightAllowCount"].ToString());

            }
            return salaryRecord;
        }

        private SalaryRecord getAttendanceStatus(SalaryRecord salaryRecord)
        {
            //Attendance Summary 
            dt = new DataTable();

            string query = "select EmpId,sum(NightAllowCount) as NightAllowCount,sum(case when ATTStatus In ('P','L') AND PaybleDays='1' then 1 else 0 end  ) as P,sum(case when ATTStatus In ('L') AND PaybleDays='1' then 1 else 0 end  ) as L, Sum(Case when ATTStatus='A' or  StateStatus='Leave Without Pay (LWP)' or (ATTStatus In ('P','L') AND PaybleDays='0' ) then 1 else 0 end ) as A,Sum(case when StateStatus='Casual Leave' then 1 else 0 end) as 'CL',Sum(case when StateStatus = 'Sick Leave' then 1 else 0 end) as 'SL',Sum(case when StateStatus = 'Annual Leave' then 1 else 0 end) as 'EL', Sum(case when StateStatus = 'Maternity Leave' then 1 else 0 end) as 'ML', Sum(case when StateStatus = 'Leave Without Pay (LWP)' then 1 else 0 end) as 'LWP',sum(case when ATTStatus ='Lv'then 1 else 0 end  )  as Lv from v_tblAttendanceRecord where  EmpId='" + salaryRecord.EmpId + "' And AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' group by EmpId";

            dt = CRUD.ExecuteReturnDataTable(query);
            if (dt != null && dt.Rows.Count > 0)
            {
                salaryRecord.PresentDay = int.Parse(dt.Rows[0]["P"].ToString());
                salaryRecord.LateDays = int.Parse(dt.Rows[0]["L"].ToString());
                salaryRecord.AbsentDay = int.Parse(dt.Rows[0]["A"].ToString());
                salaryRecord.CasualLeave = int.Parse(dt.Rows[0]["CL"].ToString());
                salaryRecord.SickLeave = int.Parse(dt.Rows[0]["SL"].ToString());
                salaryRecord.AnnualLeave = int.Parse(dt.Rows[0]["EL"].ToString());
                salaryRecord.LWP = int.Parse(dt.Rows[0]["LWP"].ToString());
                salaryRecord.ML = int.Parse(dt.Rows[0]["ML"].ToString());
                salaryRecord.TotalLeave = int.Parse(dt.Rows[0]["Lv"].ToString());
                salaryRecord.OthersLeave = salaryRecord.TotalLeave - (salaryRecord.CasualLeave + salaryRecord.SickLeave + salaryRecord.AnnualLeave + salaryRecord.LWP + salaryRecord.ML);
                salaryRecord.NightBillDays = int.Parse(dt.Rows[0]["NightAllowCount"].ToString());

            }
            return salaryRecord;
        }

        private SalaryRecord getPayableDaysCalculation(SalaryRecord salaryRecord,bool hasSpesialGross,string PersentOfGross)
        {
            //WeekendHoliday
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select distinct format(ATTDate,'yyyy-MM-dd') as WeekendDate from v_tblAttendanceRecord where ATTDate>='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' and  ATTDate<='" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' and EmpId='" + salaryRecord.EmpId + "' and ATTStatus='W' ");
            salaryRecord.WeekendHoliday = dt.Rows.Count;

            //FestivalHoliday
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select distinct format(ATTDate,'yyyy-MM-dd') as WeekendDate from v_tblAttendanceRecord where ATTDate>='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' and  ATTDate<='" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' and EmpId='" + salaryRecord.EmpId + "' and ATTStatus='H' ");           
            salaryRecord.FestivalHoliday = dt.Rows.Count;

            double PresentSalary = salaryRecord.EmpPresentSalary;
            // days actually covered; the salary period can cross months (e.g. 26th to 25th)
            int TotalDays = (salaryRecord.ToDate.Date - salaryRecord.FromDate.Date).Days + 1;
            if (TotalDays < salaryRecord.DaysInMonth)
            {

                salaryRecord.Activeday = TotalDays - salaryRecord.WeekendHoliday - salaryRecord.FestivalHoliday;

                //-----------Get NetGross--------------------                
                PresentSalary = Round((salaryRecord.EmpPresentSalary / salaryRecord.DaysInMonth) * TotalDays);
                
                //-----------End Get NetGross----------------
            }  // else part is commented. becouse Active days for all regular employee is same, comes from Month setup.
            //else
            //{
            //    salaryRecord.Activeday = salaryRecord.DaysInMonth - salaryRecord.WeekendHoliday - salaryRecord.FestivalHoliday;
            //}
            if (hasSpesialGross)
            {              
                double percent = double.Parse(PersentOfGross);
                PresentSalary = PresentSalary * (percent / 100);
            }

            salaryRecord.EmpNetGross = PresentSalary;
            salaryRecord.PayableDays = salaryRecord.CasualLeave + salaryRecord.AnnualLeave + salaryRecord.SickLeave + salaryRecord.PresentDay + salaryRecord.WeekendHoliday + salaryRecord.FestivalHoliday;

            return salaryRecord;
        }


        private SalaryRecord getPayableDaysCalculation_Complaince(SalaryRecord salaryRecord, bool hasSpesialGross, string PersentOfGross)
        {
            //WeekendHoliday
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select distinct format(ATTDate,'yyyy-MM-dd') as WeekendDate from v_tblAttendanceRecord where ATTDate>='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' and  ATTDate<='" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' and EmpId='" + salaryRecord.EmpId + "' and (ATTStatus='W' or isWeekend=1)");
            salaryRecord.WeekendHoliday = dt.Rows.Count;

            

            //FestivalHoliday
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable(@"WITH h AS(SELECT CompanyId, HDate, 'H' AS AttStatus, 'Holiday' AS StateStatus
             FROM dbo.tblHolydayWork)
            select distinct format(ATTDate, 'yyyy-MM-dd') as WeekendDate from v_tblAttendanceRecord v left outer join h on v.ATTDate = h.HDate where ATTDate>='" + salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' and  ATTDate<='" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' and EmpId='" + salaryRecord.EmpId + "' and(h.HDate is not null or v.ATTStatus='H' )");
            salaryRecord.FestivalHoliday = dt.Rows.Count;

            

            double PresentSalary = salaryRecord.EmpPresentSalary;
            // days actually covered; the salary period can cross months (e.g. 26th to 25th)
            int TotalDays = (salaryRecord.ToDate.Date - salaryRecord.FromDate.Date).Days + 1;
            if (TotalDays < salaryRecord.DaysInMonth)
            {

                salaryRecord.Activeday = TotalDays - salaryRecord.WeekendHoliday - salaryRecord.FestivalHoliday;

                //-----------Get NetGross--------------------                
                PresentSalary = Round((salaryRecord.EmpPresentSalary / salaryRecord.DaysInMonth) * TotalDays);

                //-----------End Get NetGross----------------
            }  // else part is commented. becouse Active days for all regular employee is same, comes from Month setup.
            //else
            //{
            //    salaryRecord.Activeday = salaryRecord.DaysInMonth - salaryRecord.WeekendHoliday - salaryRecord.FestivalHoliday;
            //}
            if (hasSpesialGross)
            {
                double percent = double.Parse(PersentOfGross);
                PresentSalary = PresentSalary * (percent / 100);
            }

            salaryRecord.EmpNetGross = PresentSalary;
            salaryRecord.PayableDays = salaryRecord.CasualLeave + salaryRecord.AnnualLeave + salaryRecord.SickLeave + salaryRecord.PresentDay + salaryRecord.WeekendHoliday + salaryRecord.FestivalHoliday;

            return salaryRecord;
        }

        private Double Round(Double Amount)
        {
            double frac = Amount % 1;
            if (frac >= 0.5)
                Amount = Math.Ceiling(Amount);
            else
                Amount = Math.Floor(Amount);
            return Amount;
        }
        private Double getLateFine_old()
        {
            //Late Deduction
            if (salaryRecord.LateDays > 2)
            {
                int LateFineDays = salaryRecord.LateDays / 3;
                // salaryRecord.LateFine = Round(salaryRecord.BasicSalary / 30 * LateFineDays) ;
               return  Round(salaryRecord.EmpPresentSalary / 30 * LateFineDays); //static for Mollah Fashion
            }
            return 0;

        }


        private Double getLateFine(string lateDeduction)
        {
           
            JObject jObj = JObject.Parse(lateDeduction);

            int lateDaysPerDeduct = (int)jObj["lateDaysPerDeduct"];
            int deductDays = (int)jObj["deductDays"];
            string deductFrom = jObj["deductFrom"].ToString();
            if (salaryRecord.LateDays >= lateDaysPerDeduct)
            {
                int totalDeductDays = (salaryRecord.LateDays / lateDaysPerDeduct) * deductDays;

                double baseSalary = 0;
                if (deductFrom == "Basic")
                    baseSalary = salaryRecord.BasicSalary;
                else if (deductFrom == "Gross")
                    baseSalary = salaryRecord.EmpPresentSalary;

                return Round(baseSalary / 30 * totalDeductDays);
            }

            return 0;

        }








        private SalaryRecord getNetPayableCalculation(SalaryRecord salaryRecord,bool ckbAdvanceDeduction,string AbsentDeduction)
        {
            if (salaryRecord.AbsentDay > 0)
                salaryRecord.AbsentDeduction = getAbsentDeduction(salaryRecord, AbsentDeduction, salaryRecord.AbsentDay);
            //string deductFrom = getAbsentDeduction(AbsentDeduction, salaryRecord.AbsentDay);
            //double amount = 0;
            //if (deductFrom == "Basic")
            //{
            //    amount = Round(salaryRecord.BasicSalary / 30 * salaryRecord.AbsentDay);
            //}
            //else
            //{
            //    amount = Round(salaryRecord.EmpPresentSalary / salaryRecord.DaysInMonth * salaryRecord.AbsentDay);
            //}



            // Absent Deduction
            //salaryRecord.AbsentDeduction =Round(salaryRecord.BasicSalary / 30 * salaryRecord.AbsentDay); //Always 30 days in month count for Absent Diduction at RSS
            //if (salaryRecord.AbsentDay > 0)
            //    salaryRecord.AbsentDeduction =Round(salaryRecord.EmpPresentSalary / 30 * salaryRecord.AbsentDay); //static for Mollah Fashion

            double totalDeductions = salaryRecord.LateFine + salaryRecord.AbsentDeduction + salaryRecord.AdvanceDeduction + salaryRecord.ProvidentFund + salaryRecord.ProfitTax + salaryRecord.OthersDeduction;
            //Payable
            salaryRecord.Payable = Round(salaryRecord.EmpNetGross- totalDeductions);
            // Attendance Bonus

            //NetPayable (with normal OT)
            salaryRecord.NetPayable = salaryRecord.Payable + salaryRecord.AttendanceBonus + salaryRecord.OverTimeAmount+ salaryRecord.OthersPay +salaryRecord.NightbilAmount;
            //NetPayable (with actual OT)
            salaryRecord.TotalSalary = salaryRecord.Payable + salaryRecord.AttendanceBonus + salaryRecord.TotalOTAmount+ salaryRecord.OthersPay+ salaryRecord.NightbilAmount;
            if (salaryRecord.NetPayable > 0)
            {
                salaryRecord.NetPayable -= salaryRecord.Stampdeduct;
                salaryRecord.TotalSalary -= salaryRecord.Stampdeduct;
            }
            else
                salaryRecord.Stampdeduct = 0;

            return salaryRecord;
        }

        private SalaryRecord checkAttendanceBonus_old(SalaryRecord salaryRecord,string EmpDutyType)
        {

            if (salaryRecord.AbsentDay > 0 || salaryRecord.LateDays > 0 || salaryRecord.TotalLeave > 0)
                salaryRecord.AttendanceBonus = 0;
            else
            {
                //check absent 
                dt = new DataTable();
                dt = CRUD.ExecuteReturnDataTable("select distinct convert(varchar(11),AttDate,111) as AttDate,EmpId from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND (ATTStatus='A' or StateStatus='Leave Without Pay (LWP)')  AND AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM") + '-' + "01" + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd")+ "' Union select distinct convert(varchar(11),AttDate,111) as AttDate,EmpId from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND ATTStatus In ('P','L')  AND AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM") + '-' + "01" + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' AND PaybleDays='0' ");
                if (dt != null && dt.Rows.Count > 0)
                    salaryRecord.AttendanceBonus = 0;
                else
                {
                    //check leave 
                    dt = new DataTable();
                    dt = CRUD.ExecuteReturnDataTable("select distinct convert(varchar(11),AttDate,111) as AttDate,EmpId,StateStatus from v_tblAttendanceRecord where ATTStatus='lv'  AND EmpId='" + salaryRecord.EmpId + "' And AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM") + '-' + "01" + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "'");
                    if (dt != null && dt.Rows.Count > 0)
                        salaryRecord.AttendanceBonus = 0;
                    else
                    {
                        //check late 
                        dt = new DataTable();
                        dt = CRUD.ExecuteReturnDataTable("select distinct convert(varchar(11),AttDate,111) as AttDate, EmpId from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND ATTStatus='L' AND AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM") + "-01' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' AND PaybleDays='1' ");
                        if (dt != null && dt.Rows.Count > 0)
                            salaryRecord.AttendanceBonus = 0;
                        else
                        {
                            
                            //check late 
                            dt = new DataTable();
                            dt = CRUD.ExecuteReturnDataTable("select distinct format(ATTDate,'yyyy-MM-dd') as WeekendDate from v_tblAttendanceRecord where  ATTDate>='" + salaryRecord.FromDate.ToString("yyyy-MM") + "-" + "01" + "' and  ATTDate<='" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' and EmpId='" + salaryRecord.EmpId + "' and ATTStatus in('W','H') ");
                            int totalDays = dt.Rows.Count;
                            dt = new DataTable();
                            dt = CRUD.ExecuteReturnDataTable("select distinct SftId, EmpId,Convert(varchar(11),ATTDate,111) as ATTDate,InHour,InMin,InSec,OutHour,OutMin,OutSec,ATTStatus from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND ATTStatus In ('P','L')  AND AttDate >='" + salaryRecord.FromDate.ToString("yyyy-MM") + '-' + "01" + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "' AND PaybleDays='1' ");
                            totalDays+= dt.Rows.Count;
                            if(totalDays!=salaryRecord.DaysInMonth)
                                salaryRecord.AttendanceBonus = 0;
                            else 
                            {                                
                                    for (int p = 0; p < dt.Rows.Count; p++)
                                    {
                                        DataTable dtTimeTable = new DataTable();
                                        DateTime Date = DateTime.Parse(dt.Rows[p]["ATTDate"].ToString());

                                        string _LoginTime = dt.Rows[p]["InHour"].ToString() + ":" + dt.Rows[p]["InMin"].ToString() + ":" + dt.Rows[p]["InSec"].ToString();
                                        if (EmpDutyType.Equals("Regular"))
                                        {
                                            dtTimeTable = new DataTable();
                                            dtTimeTable = CRUD.ExecuteReturnDataTable("select SftStartTime from HRD_SpecialTimetable where StartDate<= '" + Date.ToString("yyyy-MM-dd") + "' and  EndDate>= '" + Date.ToString("yyyy-MM-dd") + "'");

                                        }
                                        if (dtTimeTable == null || dtTimeTable.Rows.Count == 0)
                                        {
                                            dtTimeTable = new DataTable();
                                            dtTimeTable = CRUD.ExecuteReturnDataTable("select SftStartTime from HRD_Shift where SftId=" + dt.Rows[p]["SftId"].ToString());
                                        }
                                        if (dtTimeTable != null && dtTimeTable.Rows.Count > 0)
                                        {
                                            DateTime SftStartTime = DateTime.Parse(Date.ToString("yyyy-MM-dd") + " " + dtTimeTable.Rows[0]["SftStartTime"].ToString());
                                            DateTime LoginTime = DateTime.Parse(Date.ToString("yyyy-MM-dd") + " " + _LoginTime);
                                            if (SftStartTime < LoginTime)
                                            {
                                                salaryRecord.AttendanceBonus = 0;
                                                break;
                                            }
                                        }

                                    }
                            }
                           
                        }

                    }
                }

        
            }
            return salaryRecord;

        }



        private SalaryRecord _checkAttendanceBonus(SalaryRecord salaryRecord, string EmpDutyType,string AttendanceBonus)
        {

              
              

            if (!HasCompleteDutyDays())
                return salaryRecord;
            if (salaryRecord.AbsentDay == salaryRecord.LWP)
            {
                JavaScriptSerializer serializer = new JavaScriptSerializer();
                Dictionary<string, object> data = (Dictionary<string, object>)serializer.DeserializeObject(AttendanceBonus);
                object[] rules = (object[])data["rules"];
                foreach (object ruleObj in rules)
                {
                    Dictionary<string, object> rule = (Dictionary<string, object>)ruleObj;
                    bool isValid = true;

                    if (rule.ContainsKey("emptype"))
                    {
                        int emptype = Convert.ToInt32(rule["emptype"]);
                        if (salaryRecord.EmpTypeId != emptype)
                            continue;
                    }
                    if (rule.ContainsKey("maxLeave"))
                    {
                        int maxLeave = Convert.ToInt32(rule["maxLeave"]);
                        if (salaryRecord.TotalLeave > maxLeave)
                            continue;
                    }
                    if (rule.ContainsKey("maxLate"))
                    {
                        int maxLate = Convert.ToInt32(rule["maxLate"]);
                        if (maxLate != 0 && salaryRecord.LateDays > maxLate)
                            continue;
                    }
                    if (isValid)
                    {
                        double bonus = Convert.ToDouble(rule["bonusAmount"]);
                        salaryRecord.AttendanceBonus = bonus;
                        break;
                    }
                }
                return salaryRecord;
            }
            else if (salaryRecord.AbsentDay > 0)
            { 
                return salaryRecord;
            }
            return salaryRecord;
        }



        private SalaryRecord checkAttendanceBonus(SalaryRecord salaryRecord,string EmpDutyType, string AttendanceBonus)
        {
            try
            {
                if (salaryRecord == null)
                    return salaryRecord;

                // Default: কোনো bonus না পেলে 0
                salaryRecord.AttendanceBonus = 0;

                if (!HasCompleteDutyDays())
                    return salaryRecord;

                if (salaryRecord.AbsentDay != salaryRecord.LWP)
                    return salaryRecord;

                if (string.IsNullOrWhiteSpace(AttendanceBonus))
                    return salaryRecord;

                JavaScriptSerializer serializer = new JavaScriptSerializer();

                var data = serializer.DeserializeObject(AttendanceBonus)
                           as Dictionary<string, object>;

                if (data == null || !data.ContainsKey("rules"))
                    return salaryRecord;

                var rules = data["rules"] as object[];

                if (rules == null || rules.Length == 0)
                    return salaryRecord;

                foreach (var ruleObj in rules)
                {
                    try
                    {
                        var rule = ruleObj as Dictionary<string, object>;

                        if (rule == null)
                            continue;

                        bool criteriaMatched = false;

                        if (rule.ContainsKey("designationIds"))
                        {
                            criteriaMatched = IsIdMatched(
                                rule["designationIds"],
                                salaryRecord.DsgId);
                        }
                        else if (rule.ContainsKey("departmentIds"))
                        {
                            criteriaMatched = IsIdMatched(
                                rule["departmentIds"],
                                salaryRecord.DptId);
                        }
                        else if (rule.ContainsKey("employeeTypeIds"))
                        {
                            criteriaMatched = IsIdMatched(
                                rule["employeeTypeIds"],
                                salaryRecord.EmpTypeId);
                        }
                        else if (!rule.ContainsKey("bonusRules") && rule.ContainsKey("bonusAmount"))
                        {
                            // flat policy format {"rules":[{"maxLeave":1,"maxLate":0,"bonusAmount":500},...]}
                            // applies to every employee; the rule is its own bonus rule
                            criteriaMatched = true;
                            rule = new Dictionary<string, object>(rule);
                            rule["bonusRules"] = new object[] { ruleObj };
                        }

                        // Criteria match না করলে next rule
                        if (!criteriaMatched)
                            continue;


                        if (!rule.ContainsKey("bonusRules") ||rule["bonusRules"] == null)
                            continue;

                        var bonusRules = rule["bonusRules"] as object[];

                        if (bonusRules == null || bonusRules.Length == 0)
                            continue;

                        foreach (var bonusRuleObj in bonusRules)
                        {
                            try
                            {
                                var bonusRule =
                                    bonusRuleObj as Dictionary<string, object>;

                                if (bonusRule == null)
                                    continue;

                                int maxLeave = 0;
                                int maxLate = 0;
                                double bonusAmount = 0;


                                // maxLeave
                                if (bonusRule.ContainsKey("maxLeave") &&
                                    bonusRule["maxLeave"] != null)
                                {
                                    int.TryParse(
                                        bonusRule["maxLeave"].ToString(),
                                        out maxLeave);
                                }


                                // maxLate
                                if (bonusRule.ContainsKey("maxLate") &&
                                    bonusRule["maxLate"] != null)
                                {
                                    int.TryParse(
                                        bonusRule["maxLate"].ToString(),
                                        out maxLate);
                                }


                                // bonusAmount
                                if (bonusRule.ContainsKey("bonusAmount") &&
                                    bonusRule["bonusAmount"] != null)
                                {
                                    double.TryParse(
                                        bonusRule["bonusAmount"].ToString(),
                                        out bonusAmount);
                                }


                                // Leave condition
                                if (salaryRecord.TotalLeave > maxLeave)
                                    continue;


                                // Late condition
                                if (salaryRecord.LateDays > maxLate)
                                    continue;

                                salaryRecord.AttendanceBonus = bonusAmount;

                                return salaryRecord;
                            }
                            catch
                            {
                                // কোনো bonus rule invalid হলে
                                // পরের bonus rule check করবে
                                continue;
                            }
                        }
                    }
                    catch
                    {
                        // কোনো main rule invalid হলে
                        // salary process বন্ধ না করে next rule check করবে
                        continue;
                    }
                }

                // কোনো matching rule পাওয়া যায়নি
                salaryRecord.AttendanceBonus = 0;

                return salaryRecord;
            }
            catch
            {
                // JSON invalid / conversion error / unexpected error
                // কোনোভাবেই salary process বন্ধ হবে না

                if (salaryRecord != null)
                    salaryRecord.AttendanceBonus = 0;

                return salaryRecord;
            }
        }


        private bool IsIdMatched(object idsObject, object employeeId)
        {
            try
            {
                if (idsObject == null || employeeId == null)
                    return false;

                string currentId = employeeId.ToString()?.Trim();

                if (string.IsNullOrWhiteSpace(currentId))
                    return false;

                var ids = idsObject as object[];

                if (ids == null || ids.Length == 0)
                    return false;

                foreach (var id in ids)
                {
                    if (id == null)
                        continue;

                    string configuredId = id.ToString()?.Trim();

                    if (string.Equals(
                        configuredId,
                        currentId,
                        StringComparison.OrdinalIgnoreCase))
                    {
                        return true;
                    }
                }

                return false;
            }
            catch
            {
                return false;
            }
        }



        private double getOthersPay(string EmpId)
        {
            dt = new DataTable();
            dt=CRUD.ExecuteReturnDataTable("select  ISNULL(Sum(OtherPay),0) OtherPay from Payroll_OthersPay where EmpId='" + EmpId + "' AND IsActive='1' ");
            return double.Parse(dt.Rows[0]["OtherPay"].ToString());
        }
        private double getStampDeduction_old()
        {
          
            dt = new DataTable();
            dt=CRUD.ExecuteReturnDataTable("select StampDeduct from HRD_AllownceSetting where AllownceId =(select max(AllownceId) from HRD_AllownceSetting)");
            return double.Parse(dt.Rows[0]["StampDeduct"].ToString());
        }


        private double getStampDeduction(string StampPolicy,string paymentMethod)
        {

            JObject obj = JObject.Parse(StampPolicy);
            JArray conditions = (JArray)obj["conditions"];

            foreach (JObject condition in conditions)
            {
                if (condition["paymentMethod"]?.ToString() == paymentMethod)
                {
                    return int.Parse(condition["deductAmount"]?.ToString() ?? "0");
                }
            }
            return 0;


            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select StampDeduct from HRD_AllownceSetting where AllownceId =(select max(AllownceId) from HRD_AllownceSetting)");
            return double.Parse(dt.Rows[0]["StampDeduct"].ToString());
        }

        private double getOthersDeduction(string EmpId,string MonthName)
        {
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select PName,ISNULL(Sum(PAmount),0) PAmount from Payroll_Punishment where EmpId='" + EmpId + "' AND MonthName ='" + MonthName + "' ");
            return double.Parse(dt.Rows[0]["PAmount"].ToString());
        }
        private double getPF(DataRow employee,DateTime ToDate)
        {
            string _pfDate = employee["PfDate"].ToString();
            if (_pfDate.Trim().Length > 1)
            {
                string PFMember = employee["PfMember"].ToString();
                DateTime PfDate = DateTime.Parse(employee["PfDate"].ToString());
                if (PFMember.Equals("True") && PfDate <= ToDate)
                    return Round(double.Parse(employee["PFAmount"].ToString()));
               
            }
             return 0;
        }
        private double getAdvanceDeduction(string EmpId,DateTime FromDate)
        {
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select SL,LoanID,Month,Amount from Payroll_LoanMonthlySetup where Month='" +FromDate.ToString("yyyy-MM") + "- 01' and EmpId='" + EmpId + "'");
            if (dt != null && dt.Rows.Count > 0)
                return Round(double.Parse(dt.Rows[0]["Amount"].ToString()));
            return 0;
        }
        private double getPunishmentDeduction(string EmpId,DateTime FromDate)
        {
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select PAmount from Payroll_Punishment where EmpId='" + EmpId + "' and MonthName='"+ FromDate.ToString("MM-yyyy") + "'");
            if (dt != null && dt.Rows.Count > 0)
                return Round(double.Parse(dt.Rows[0]["PAmount"].ToString()));
            return 0;
        }
        private double getOTRate(double Salary)
        {
          //return Math.Round((Salary / 208) *2, 2); // here 208 is static.                
          return Math.Round((Salary * .005), 2); // 0.5 % of Gross for Mollah Fashion          
        }
        private double getOTAmout(string OverTime,double OTRate)
        {            
            string[] spltTime = OverTime.Split(':');
         
            double hours = double.Parse(spltTime[0]);
            double min = double.Parse(spltTime[1]);
            double secods = double.Parse(spltTime[2]);


      
            double secOttk = (OTRate / 3600) * secods;
            double minOttk = (OTRate / 60) * min;
            double hourlyot = OTRate * hours;
            return Round(secOttk+ minOttk+ hourlyot);             
        }
        private SalaryRecord getOverTime(SalaryRecord salaryRecord,DataRow employee)
        {
            salaryRecord.OTRate = getOTRate(double.Parse(employee["EmpPresentSalary"].ToString()));
           // salaryRecord.OTRate = getOTRate(double.Parse(employee["EmpPresentSalary"].ToString())); // Gross for Mollah Fashion
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable(@"DECLARE @maxOT VARCHAR(8) = '02:00:00' 
                                           Select  isnull(CAST(SUM(DATEDIFF(second, 0, case when ATTStatus='W' or ATTStatus='H' then '00:00:00' else case when TotalOverTime>@maxOT then  '02:0'+SUBSTRING(OutMin,2,1)+':'+OutSec else TotalOverTime end end)) / 3600 AS varchar(12)) + ':' + RIGHT('0' + CAST(SUM(DATEDIFF(second, 0, case when ATTStatus='W' or ATTStatus='H' then '00:00:00' else case when TotalOverTime>@maxOT then  '02:0'+SUBSTRING(OutMin,2,1)+':'+OutSec else TotalOverTime end end)) / 60 % 60 AS varchar(2)), 2) + ':' +RIGHT('0' + CAST(SUM(DATEDIFF(second, 0, case when ATTStatus='W' or ATTStatus='H' then '00:00:00' else case when TotalOverTime>@maxOT then  '02:0'+SUBSTRING(OutMin,2,1)+':'+OutSec else TotalOverTime end end)) % 60 AS varchar(2)), 2),'00:00:00') AS OverTime,isnull(CAST(SUM(DATEDIFF(second, 0, TotalOverTime)) / 3600 AS varchar(12)) + ':' + RIGHT('0' + CAST(SUM(DATEDIFF(second, 0, TotalOverTime)) / 60 % 60 AS varchar(2)), 2) + ':' +RIGHT('0' + CAST(SUM(DATEDIFF(second, 0, TotalOverTime)) % 60 AS varchar(2)), 2),'00:00:00') AS TotalOverTime from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND AttDate >='" +salaryRecord.FromDate.ToString("yyyy-MM-dd") + "' AND AttDate <= '" + salaryRecord.ToDate.ToString("yyyy-MM-dd") + "'  and IsOverTime='1' and IsActive='1'");
            if (dt!=null && dt.Rows.Count > 0)
            {
                //// normal overtime as per compliance
                //salaryRecord.OverTime = dt.Rows[0]["OverTime"].ToString();
                //salaryRecord.OverTimeAmount = getOTAmout(salaryRecord.OverTime, salaryRecord.OTRate);

                // normal overtime as per Mollah Fassion
                salaryRecord.OverTime = dt.Rows[0]["TotalOverTime"].ToString();
                salaryRecord.OverTimeAmount = getOTAmout(salaryRecord.OverTime, salaryRecord.OTRate);


                //total overtime for regular
                salaryRecord.TotalOverTime = dt.Rows[0]["TotalOverTime"].ToString();
                salaryRecord.TotalOTAmount = getOTAmout(salaryRecord.TotalOverTime, salaryRecord.OTRate);              

            }
            return salaryRecord;
        }
        private bool saveSalary(SalaryRecord salaryRecord)
        {
            int actualAbsent = salaryRecord.AbsentDay - salaryRecord.LWP;
           return  CRUD.Execute(@"insert into Payroll_MonthlySalarySheet(CompanyId,SftId,EmpId,EmpCardNo,YearMonth,DaysInMonth,Activeday,WeekendHoliday,PayableDays,CasualLeave,SickLeave,
                            AnnualLeave,OthersLeave,FestivalHoliday,AbsentDay,PresentDay,EmpPresentSalary,BasicSalary,HouseRent,MedicalAllownce,ConvenceAllownce,FoodAllownce,TechnicalAllowance,
                            OthersAllownce,AdvanceDeduction,AbsentDeduction,AttendanceBonus,Payable,OverTime,OverTimeAmount,TotalOTHour,OTRate,TotalOTAmount,NetPayable,Stampdeduct,
                            TotalSalary,DptId,DsgId,GrdName,EmpTypeId,EmpStatus,UserId,IsSeperationGeneration,GenerateDate,LateDays,LateFine,TiffinDays,TiffinTaka,TiffinBillAmount,HolidayWorkingDays,HolidayTaka,HoliDayBillAmount,ProvidentFund,
                            OthersPay,OthersDeduction,ProfitTax,NightbilAmount,NightBillDays,EmpNetGross,FromDate,ToDate,LWP,EmpSeparationId,Additional)
                            values('" + salaryRecord .CompanyId+@"',"+ salaryRecord.SftId + @",'"+ salaryRecord .EmpId+ @"','"+salaryRecord.EmpCardNo + @"','"+ salaryRecord.YearMonth.ToString("yyyy-MM-dd") + 
                            @"',"+salaryRecord.DaysInMonth+@","+salaryRecord.Activeday+@","+ salaryRecord.WeekendHoliday+ @","+ salaryRecord.PayableDays + @","+ salaryRecord.CasualLeave +
                            @"," + salaryRecord.SickLeave + @"," + salaryRecord.AnnualLeave + @"," + salaryRecord.OthersLeave + @"," + salaryRecord.FestivalHoliday + @"," + actualAbsent +
                            @"," + salaryRecord.PresentDay + @",'" + salaryRecord.EmpPresentSalary + @"','" + salaryRecord.BasicSalary + @"','" + salaryRecord.HouseRent +
                            @"','" + salaryRecord.MedicalAllownce + @"','" + salaryRecord.ConvenceAllownce + @"','" + salaryRecord.FoodAllownce +
                            @"','" + salaryRecord.TechnicalAllowance + @"','" + salaryRecord.OthersAllownce + @"','" + salaryRecord.AdvanceDeduction + @"','" + salaryRecord.AbsentDeduction +
                            @"','" + salaryRecord.AttendanceBonus + @"','" + salaryRecord.Payable +"','"+ salaryRecord .OverTime+ @"','"+ salaryRecord.OverTimeAmount + @"','" + salaryRecord.TotalOverTime + @"','" + salaryRecord.OTRate + @"','" + salaryRecord.TotalOTAmount +
                            @"','" + salaryRecord.NetPayable + @"','" + salaryRecord.Stampdeduct + @"','" + salaryRecord.TotalSalary + @"','" + salaryRecord.DptId + @"','" + salaryRecord.DsgId + @"','" + salaryRecord.GrdName +
                            @"','" + salaryRecord.EmpTypeId + @"','" + salaryRecord.EmpStatus + @"','" + salaryRecord.UserId + @"',"+ salaryRecord .IsSeperationGeneration+ ",'" + salaryRecord.GenerateDate.ToString("yyyy-MM-dd") +
                            @"','" + salaryRecord.LateDays + @"','" + salaryRecord.LateFine + @"','" + salaryRecord.TiffinDays + @"','" + salaryRecord.TiffinTaka +
                            @"','" + salaryRecord.TiffinBillAmount + @"','" + salaryRecord.HolidayWorkingDays + @"','" + salaryRecord.HolidayTaka + @"','" + salaryRecord.HoliDayBillAmount + @"','" + salaryRecord.ProvidentFund +
                            @"','" + salaryRecord.OthersPay + @"','" + salaryRecord.OthersDeduction + @"','" + salaryRecord.ProfitTax + @"','" + salaryRecord.NightbilAmount +
                            @"','" + salaryRecord.NightBillDays + @"','" + salaryRecord.EmpNetGross + @"','" + salaryRecord.FromDateForAll.ToString("yyyy-MM-dd") + @"','" + salaryRecord.ToDateForAll.ToString("yyyy-MM-dd") + @"','" + salaryRecord.LWP + @"',"+ salaryRecord.EmpSeparationId + ",'"+salaryRecord.Additional+ "')");

            
         
        }



        private bool saveSalaryComplaince(SalaryRecord salaryRecord)
        {
            int actualAbsent = salaryRecord.AbsentDay - salaryRecord.LWP;
            return CRUD.Execute(@"insert into Payroll_monthlysalarysheet_Compliances(CompanyId,SftId,EmpId,EmpCardNo,YearMonth,DaysInMonth,Activeday,WeekendHoliday,PayableDays,CasualLeave,SickLeave,
                            AnnualLeave,OthersLeave,FestivalHoliday,AbsentDay,PresentDay,EmpPresentSalary,BasicSalary,HouseRent,MedicalAllownce,ConvenceAllownce,FoodAllownce,TechnicalAllowance,
                            OthersAllownce,AdvanceDeduction,AbsentDeduction,AttendanceBonus,Payable,OverTime,OverTimeAmount,TotalOTHour,OTRate,TotalOTAmount,NetPayable,Stampdeduct,
                            TotalSalary,DptId,DsgId,GrdName,EmpTypeId,EmpStatus,UserId,IsSeperationGeneration,GenerateDate,LateDays,LateFine,TiffinDays,TiffinTaka,TiffinBillAmount,HolidayWorkingDays,HolidayTaka,HoliDayBillAmount,ProvidentFund,
                            OthersPay,OthersDeduction,ProfitTax,NightbilAmount,NightBillDays,EmpNetGross,FromDate,ToDate,LWP,EmpSeparationId)
                            values('" + salaryRecord.CompanyId + @"'," + salaryRecord.SftId + @",'" + salaryRecord.EmpId + @"','" + salaryRecord.EmpCardNo + @"','" + salaryRecord.YearMonth.ToString("yyyy-MM-dd") +
                             @"'," + salaryRecord.DaysInMonth + @"," + salaryRecord.Activeday + @"," + salaryRecord.WeekendHoliday + @"," + salaryRecord.PayableDays + @"," + salaryRecord.CasualLeave +
                             @"," + salaryRecord.SickLeave + @"," + salaryRecord.AnnualLeave + @"," + salaryRecord.OthersLeave + @"," + salaryRecord.FestivalHoliday + @"," + actualAbsent +
                             @"," + salaryRecord.PresentDay + @",'" + salaryRecord.EmpPresentSalary + @"','" + salaryRecord.BasicSalary + @"','" + salaryRecord.HouseRent +
                             @"','" + salaryRecord.MedicalAllownce + @"','" + salaryRecord.ConvenceAllownce + @"','" + salaryRecord.FoodAllownce +
                             @"','" + salaryRecord.TechnicalAllowance + @"','" + salaryRecord.OthersAllownce + @"','" + salaryRecord.AdvanceDeduction + @"','" + salaryRecord.AbsentDeduction +
                             @"','" + salaryRecord.AttendanceBonus + @"','" + salaryRecord.Payable + "','" + salaryRecord.OverTime + @"','" + salaryRecord.OverTimeAmount + @"','" + salaryRecord.TotalOverTime + @"','" + salaryRecord.OTRate + @"','" + salaryRecord.TotalOTAmount +
                             @"','" + salaryRecord.NetPayable + @"','" + salaryRecord.Stampdeduct + @"','" + salaryRecord.TotalSalary + @"','" + salaryRecord.DptId + @"','" + salaryRecord.DsgId + @"','" + salaryRecord.GrdName +
                             @"','" + salaryRecord.EmpTypeId + @"','" + salaryRecord.EmpStatus + @"','" + salaryRecord.UserId + @"'," + salaryRecord.IsSeperationGeneration + ",'" + salaryRecord.GenerateDate.ToString("yyyy-MM-dd") +
                             @"','" + salaryRecord.LateDays + @"','" + salaryRecord.LateFine + @"','" + salaryRecord.TiffinDays + @"','" + salaryRecord.TiffinTaka +
                             @"','" + salaryRecord.TiffinBillAmount + @"','" + salaryRecord.HolidayWorkingDays + @"','" + salaryRecord.HolidayTaka + @"','" + salaryRecord.HoliDayBillAmount + @"','" + salaryRecord.ProvidentFund +
                             @"','" + salaryRecord.OthersPay + @"','" + salaryRecord.OthersDeduction + @"','" + salaryRecord.ProfitTax + @"','" + salaryRecord.NightbilAmount +
                             @"','" + salaryRecord.NightBillDays + @"','" + salaryRecord.EmpNetGross + @"','" + salaryRecord.FromDateForAll.ToString("yyyy-MM-dd") + @"','" + salaryRecord.ToDateForAll.ToString("yyyy-MM-dd") + @"','" + salaryRecord.LWP + @"'," + salaryRecord.EmpSeparationId + ")");



        }
        private void savePFRecord(string EmpId, string YearMonth,double PFAmount)
        {
            try
            {
                CRUD.Execute("Delete PF_PFRecord where convert(varchar(10), Month,120)='" + YearMonth + "' and EmpID='" + EmpId + "'");
                CRUD.Execute("insert into PF_PFRecord values('" + EmpId + "','" + YearMonth + "','" +
                   PFAmount + "','" + PFAmount + "','0') ");
            }
            catch { }
        }
        // Tax generation plans an amount for every month. The employee record holds only the latest amount, so a
        // calculation made for later months must not change the tax of this month. An amount typed by HR
        // (not found among the planned months) is always respected.
        private double getTaxOfMonth(string EmpId, string YearMonth, double currentTax)
        {
            string tax = currentTax.ToString(System.Globalization.CultureInfo.InvariantCulture);
            DataTable dtTax = CRUD.ExecuteReturnDataTable("select max(TaxAmount) as TaxAmount from VatTax_IncomeTaxDetailsLog where EmpId='" + EmpId + "' and Month='" + YearMonth + "' " +
                "and exists(select 1 from VatTax_IncomeTaxDetailsLog where EmpId='" + EmpId + "' and isPaid=0 and round(TaxAmount,0)=" + tax + ")");
            if (dtTax == null || dtTax.Rows.Count == 0 || dtTax.Rows[0]["TaxAmount"] == DBNull.Value)
                return currentTax;
            return Round(double.Parse(dtTax.Rows[0]["TaxAmount"].ToString()));
        }
        private void updateTaxRecord(string EmpId, string YearMonth, double Tax)
        {
            try
            {
                
                CRUD.Execute("update VatTax_IncomeTaxDetailsLog set isPaid=1, TaxAmount=" + Tax.ToString(System.Globalization.CultureInfo.InvariantCulture) + " where EmpId='" + EmpId + "' and Month='" + YearMonth + "'");
            }
            catch { }
        }
        private void updateLoanStatus(string EmpId,string Month )
        {
            try
            {               
                    CRUD.Execute("Update Payroll_LoanMonthlySetup set IsPaid=1 Where EmpID='"+ EmpId + "' and Month='"+ Month + "'" );          
            }
            catch { }

        }
        // removes the regular sheet of a salary month (whatever its ToDate was) for the given employee types,
        // also catching employees of these types whose sheet was saved under another type
        private void salarySheetClearBySalaryMonth(DateTime SalaryMonth, string CompanyId, string EmpId, string EmpTypeIds, string generateFor)
        {
            try
            {
                if (string.IsNullOrEmpty(EmpTypeIds))
                    return;
                string tableName = (generateFor == "regular") ? "Payroll_MonthlySalarySheet" : "Payroll_monthlysalarysheet_Compliances";
                string empCondition = (EmpId == "0" || EmpId == "") ? "" : " and EmpId ='" + EmpId + "'";
                CRUD.Execute("delete from " + tableName + " where CompanyId='" + CompanyId + "' AND YearMonth='" + SalaryMonth.ToString("yyyy-MM-dd") + "' AND EmpStatus in ('1','8') AND IsSeperationGeneration='0'" + empCondition +
                    " AND (EmpTypeId in (" + EmpTypeIds + ") or EmpId in (select EmpId from Personnel_EmpCurrentStatus where IsActive=1 and CompanyId='" + CompanyId + "' and EmpTypeId in (" + EmpTypeIds + ")))");
            }
            catch { }
        }

        private void salarySheetClear(DateTime ToDate, string CompanyId,string EmpId)
        {
            try
            {
                EmpId = (EmpId == "0") ? "" : " and EmpId ='" + EmpId + "'";
                CRUD.Execute("delete from Payroll_MonthlySalarySheet where CompanyId='" + CompanyId + "'  AND YearMonth='" + ToDate.ToString("yyyy-MM") + "-01' And ToDate='" + ToDate.ToString("yyyy-MM-dd") + "' AND EmpStatus in ('1','8') AND IsSeperationGeneration='0' "+ EmpId);
            }
            catch { }
        }


        private void salarySheetClear_Complaince(DateTime ToDate, string CompanyId, string EmpId)
        {
            try
            {
                EmpId = (EmpId == "0") ? "" : " and EmpId ='" + EmpId + "'";
                CRUD.Execute("delete from Payroll_monthlysalarysheet_Compliances where CompanyId='" + CompanyId + "'  AND YearMonth='" + ToDate.ToString("yyyy-MM") + "-01' And ToDate='" + ToDate.ToString("yyyy-MM-dd") + "' AND EmpStatus in ('1','8') AND IsSeperationGeneration='0' " + EmpId);
            }
            catch { }
        }

        private void salarySheetClearForSeparation(DateTime ToDate, string CompanyId, string EmpIds)
        {
            try
            {
                // EmpId = (EmpId == "0") ? "" : " and EmpId ='" + EmpId + "'";
                //CRUD.Execute("delete from Payroll_MonthlySalarySheet where CompanyId='" + CompanyId + "'  AND YearMonth='" + ToDate.ToString("yyyy-MM") + "-01'  AND IsSeperationGeneration='1' " + EmpId);
                CRUD.Execute(@"DELETE FROM Payroll_MonthlySalarySheet 
               WHERE CompanyId = '" + CompanyId + @"' 
               AND YearMonth = '" + ToDate.ToString("yyyy-MM") + @"-01' 
               AND EmpId IN (" + EmpIds + ")");
            }
            catch { }
        }


        private void salarySheetClearForSeparation_complaince(DateTime ToDate, string CompanyId, string EmpIds)
        {
            try
            {
                //EmpId = (EmpId == "0") ? "" : " and EmpId ='" + EmpId + "'";
                CRUD.Execute("delete from Payroll_monthlysalarysheet_Compliances WHERE CompanyId = '" + CompanyId + @"' 
               AND YearMonth = '" + ToDate.ToString("yyyy-MM") + @"-01' 
               AND EmpId IN (" + EmpIds + ")");
            }
            catch { }
        }



        private Dictionary<string,string> getPayrollPolicy(string companyId,string compailance)
        {
            Dictionary<string, string> payrollPolicyDict = new Dictionary<string, string>();

            string query = "select PolicyType,PolicyJson from Payroll_Policies where CompanyId='"+ companyId + "' and PolicyCategory like '%"+ compailance + "%'";
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable(query);
            foreach (DataRow row in dt.Rows)
            {
                string policyType = row["PolicyType"].ToString();
                string policyJson = row["PolicyJson"].ToString();

                if (!payrollPolicyDict.ContainsKey(policyType))
                {
                    payrollPolicyDict.Add(policyType, policyJson);
                }
            }
            return payrollPolicyDict;
        }


        private double getAbsentDeduction(SalaryRecord salaryRecord,string AbsentDeduct,int absentDays)
        {
            JObject jObj = JObject.Parse(AbsentDeduct);
            JArray rulesArray = (JArray)jObj["rules"];

            foreach (JObject rule in rulesArray)
            {
                if (rule.ContainsKey("maxAbsent"))
                {
                    if (rule["maxAbsent"] != null)
                    {
                        int maxAbsent = (int)rule["maxAbsent"];
                        if (absentDays <= maxAbsent)
                        {
                            if (rule["deductFrom"].ToString() == "Basic")
                            {
                                return Round(salaryRecord.BasicSalary / 30 * salaryRecord.AbsentDay);
                            }
                            else
                            {
                                return Round(salaryRecord.EmpPresentSalary / salaryRecord.DaysInMonth * salaryRecord.AbsentDay);
                            }
                        }

                    }
                }
                else
                {
                    if (rule["deductFrom"].ToString() == "Basic")
                    {
                        return Round(salaryRecord.BasicSalary / 30 * salaryRecord.AbsentDay);
                    }
                    else
                    {
                        return Round(salaryRecord.EmpPresentSalary / salaryRecord.DaysInMonth * salaryRecord.AbsentDay);
                    }
                }
                

              
               
            }

            return 0;
            



            //string deductFrom = getAbsentDeduction(AbsentDeduction, salaryRecord.AbsentDay);
            //double amount = 0;
            //if (deductFrom == "Basic")
            //{
            //    amount= Round(salaryRecord.BasicSalary / 30 * salaryRecord.AbsentDay);
            //}
            //else
            //{
            //    amount = Round(salaryRecord.EmpPresentSalary / salaryRecord.DaysInMonth * salaryRecord.AbsentDay);
            //}

        }


        private Dictionary<string, DataRow> getAllAdvanceDeduction(DateTime FromDate, string EmpId)
        {
            query = "select EmpID,Amount from Payroll_LoanMonthlySetup where Month='" + FromDate.ToString("yyyy-MM") + "-01'";
            if (EmpId != "" && EmpId != "0")
                query += " and EmpId='" + EmpId + "'";
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable(query);
            return convertDatatableToDict(dt, "EmpId");
        }

        private Dictionary<string, List<DataRow>> getAllPunishment(string EmpId, DateTime FromDate)
        {
            string query = "select EmpId,PAmount,PName from Payroll_Punishment where MonthName='"
                            + FromDate.ToString("MM-yyyy") + "'";

            if (EmpId != "" && EmpId != "0")
                query += " and EmpId='" + EmpId + "'";

            DataTable dt = CRUD.ExecuteReturnDataTable(query);

            return dt.AsEnumerable()
                     .GroupBy(r => r["EmpId"].ToString())
                     .ToDictionary(
                         g => g.Key,
                         g => g.ToList()
                     );
        }


        public Dictionary<string, DataRow> convertDatatableToDict(DataTable dt, string keyName)
        {
            try
            {
                var dict = new Dictionary<string, DataRow>();

                foreach (DataRow row in dt.Rows)
                {
                    if (row[keyName] != DBNull.Value)
                    {
                        string key = row[keyName].ToString();
                        if (!dict.ContainsKey(key))
                            dict[key] = row;
                    }
                }

                return dict;
            }
            catch (Exception ex) { return null; }
        }

        private double CalculatedNightBill(string empType,string nightBillAllowance,int NightBillDays)
        {
            JObject jObj = JObject.Parse(nightBillAllowance);
            JArray rulesArray = (JArray)jObj["rules"];
            double nightBillAmount = 0;
            foreach(var rule in rulesArray)
            {
                if(empType== rule["empType"].ToString())
                {
                    nightBillAmount = Convert.ToInt32(rule["nightBill"].ToString()) * NightBillDays;
                    return nightBillAmount;
                }
            }
            return nightBillAmount;
        }


        private bool HasCompleteDutyDays()
        {
            // whole salary period of the month setup (it may start in the previous month, e.g. 26th to 25th)
            string periodFrom = salaryRecord.FromDateForAll.ToString("yyyy-MM-dd");
            string periodTo = salaryRecord.ToDate.ToString("yyyy-MM-dd");
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select distinct format(ATTDate,'yyyy-MM-dd') as WeekendDate from v_tblAttendanceRecord where  ATTDate>='" + periodFrom + "' and  ATTDate<='" + periodTo + "' and EmpId='" + salaryRecord.EmpId + "' and ATTStatus in('W','H') ");
            int totalDays = dt.Rows.Count;
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select distinct format(ATTDate,'yyyy-MM-dd') as ATTDate from v_tblAttendanceRecord where EmpId='" + salaryRecord.EmpId + "' AND ATTStatus In ('P','L')  AND AttDate >='" + periodFrom + "' AND AttDate <= '" + periodTo + "' AND PaybleDays='1' ");
            totalDays += dt.Rows.Count;

            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select distinct format(ATTDate,'yyyy-MM-dd') as WeekendDate from v_tblAttendanceRecord where  ATTDate>='" + periodFrom + "' and  ATTDate<='" + periodTo + "' and EmpId='" + salaryRecord.EmpId + "' and ATTStatus in('LV') ");
            totalDays += dt.Rows.Count;
            if (totalDays != salaryRecord.DaysInMonth)
                return false;
            else
              return true;
        }



        private void ClearFinalSattlementSheet(DateTime ToDate, string CompanyId, string EmpId)
        {
            try
            {
                EmpId = (EmpId == "0") ? "" : " and EmpId ='" + EmpId + "'";
                CRUD.Execute("delete from Payroll_FinalSettlemnet where CompanyId='" + CompanyId + "'  AND convert(varchar(7),RetirementEffectiveDate)='" + ToDate.ToString("yyyy-MM") + "'" + EmpId);
            }
            catch (Exception ex) { }
        }



        private double getStampDeduction()
        {

            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable("select StampDeduct from HRD_AllownceSetting where AllownceId =(select max(AllownceId) from HRD_AllownceSetting)");
            return double.Parse(dt.Rows[0]["StampDeduct"].ToString());
        }



        public void InsertPayrollFinalSettlement(string empId, string empTypeId, string empName, int dsgId, int dptId, string empCard, string empSeparationId, DateTime empJoiningDate, DateTime effectiveDate, int totalWorkingDays, float basicSalary,
       float houseRent, float medicalAllowenece, float foodAllowenece, float convenceAllowenece, float empPresentSalary, string companyId, string yearMonth, double stamDeducation, int noticeDay,DataTable dtEarnLeave)
        {

            int NetPayable = 0;
            int paybleDays = 0;
            double otRate = 0;
            double totalOtAmount = 0;
            double othersDeduction = 0;
            double attendanceBonus = 0;
            double payableEarnLeaveDays = 0;
            double payableEarnLeaveAmount = 0;
            string totalOtHour = "00:00:00";
            DataTable dtEL = earnLeave(empId, yearMonth);
            DataTable dtSalary = getLastMonthSalary(empId, yearMonth, companyId);
            string paymentFor = dtEarnLeave.Rows[0]["PaymentOn"].ToString();
            if (dtSalary.Rows.Count > 0)
            {
                NetPayable = Convert.ToInt32(dtSalary.Rows[0]["NetPayable"].ToString());
                paybleDays = Convert.ToInt32(dtSalary.Rows[0]["PayableDays"].ToString());
                totalOtHour = dtSalary.Rows[0]["OverTime"].ToString();
                otRate = Convert.ToDouble(dtSalary.Rows[0]["OTRate"]);
                totalOtAmount = Convert.ToDouble(dtSalary.Rows[0]["OverTimeAmount"]);
                othersDeduction = Convert.ToDouble(dtSalary.Rows[0]["OthersDeduction"]);
                attendanceBonus = Convert.ToDouble(dtSalary.Rows[0]["AttendanceBonus"]);

            }
            if (dtEL.Rows.Count > 0)
            {
                payableEarnLeaveDays = Convert.ToDouble(dtEL.Rows[0]["PayableEarnLeaveDays"]);
                payableEarnLeaveAmount = Convert.ToDouble(dtEL.Rows[0]["PayableAmount"]);
                if (payableEarnLeaveAmount == 0)
                    payableEarnLeaveDays = 0;
            }
           
            if (paymentFor == "Basic")
                payableEarnLeaveAmount = (double.Parse(dtSalary.Rows[0]["BasicSalary"].ToString())/ int.Parse(dtSalary.Rows[0]["DaysInMonth"].ToString()))* payableEarnLeaveDays;
            else
                payableEarnLeaveAmount = (double.Parse(dtSalary.Rows[0]["EmpPresentSalary"].ToString())/ int.Parse(dtSalary.Rows[0]["DaysInMonth"].ToString()))* payableEarnLeaveDays; 
          
            double totalDays = (effectiveDate - empJoiningDate).TotalDays;
            // get service benefit
            var (ServiceBenefitAmount, serviceBefitDays) = CalculateServiceBenefit(empJoiningDate, effectiveDate, basicSalary, totalDays);
            double noticeDeduction = CalculateNoticePay(basicSalary, noticeDay);
            double total = (NetPayable + payableEarnLeaveAmount + ServiceBenefitAmount) - (noticeDeduction + stamDeducation);

            string insertQuery = $@"INSERT INTO Payroll_FinalSettlemnet 
                    (EmpId,EmpTypeId, DsgId, DptId, EmpCard, RegistrationId, EmpJoiningDate, RetirementEffectiveDate, TotalWorkingDays, Basic, HomeAllowence, MedicalAllowenece, FoodAllowence, ConvenceAllowence, EmpTotalSalary, MonthlyPayroll, TotalOtHours, OtRate, TotalOtAmount, AttendanceBonus, 
                    RetirementBenefits_Days, RetirementBenefits_Amount, EarnLeave, EarnLeaveAmount, StampDeduction, OthersDeducation, NoticeDeduction_Days, NoticeDeduction_Amount, ServiceBenefits_Days, ServiceBenefits_Amount, SuspensionAllowance, CompensationAmount_Days, CompensationAmount_Amount, TerminationNotice120DaysWages, Total, CompanyId,PayableDays) 
                    VALUES 
                    ('{empId}',{empTypeId}, {dsgId}, {dptId}, '{empCard}', '{empSeparationId}', '{empJoiningDate:yyyy-MM-dd}', '{effectiveDate:yyyy-MM-dd}', {totalDays}, {basicSalary}, {houseRent}, {medicalAllowenece}, {foodAllowenece}, {convenceAllowenece}, {empPresentSalary}, {NetPayable}, 
                    '{totalOtHour}', {otRate}, {totalOtAmount}, {attendanceBonus}, 
                    0, 
                    0,
                    {payableEarnLeaveDays}, {payableEarnLeaveAmount}, {stamDeducation}, {othersDeduction}, 
                    {noticeDay}, 
                    {noticeDeduction},
                    {serviceBefitDays}, -- ServiceBenefits_Days 
                    {ServiceBenefitAmount}, -- ServiceBenefits_Amount 
                    0, -- SuspensionAllowance 
                    0, -- CompensationAmount_Days 
                    0, -- CompensationAmount_Amount 
                    0, -- TerminationNotice120DaysWages 
                    {total}, '{companyId}',{paybleDays})";

            CRUD.Execute(insertQuery);

        }




        private (double ServiceBenefitAmount, double serviceBefitDays) CalculateServiceBenefit(DateTime empJoiningDate, DateTime effectiveDate, float basicSalary, double totalDays)
        {
            double payableYears = totalDays / 365;
            double serviceBenefitAmnt = 0;
            double days = 0;

            if (payableYears >= 5 && payableYears < 10)
            {
                days = Math.Round(payableYears * 14, 2);
                serviceBenefitAmnt = Math.Round((basicSalary / 30) * days, 0);
            }
            else if (payableYears >= 10)
            {
                days = Math.Round(payableYears * 30, 2);
                serviceBenefitAmnt = Math.Round((basicSalary / 30) * days, 0);
            }
            return (serviceBenefitAmnt, days);
        }


        private double CalculateNoticePay(float totalSalary, int days)
        {
            double noticeDeduction = (totalSalary / 30) * days;
            return noticeDeduction;
        }

        private DataTable earnLeave(string empId, string yearMonth)
        {
            try
            {
                string date = new DateTime(DateTime.ParseExact(yearMonth, "dd-MM-yyyy", null).Year, DateTime.ParseExact(yearMonth, "dd-MM-yyyy", null).Month, 1).ToString("yyyy-MM-dd");

                string query = "select PayableEarnLeaveDays,Round(PayableAmount,0)as PayableAmount from Payroll_EarnLeavePaymentSheet  where EmpId='" + empId + "' and YearMonth='" + date + "' and IsSeparated=1";
                DataTable dt = CRUD.ExecuteReturnDataTable(query);
                return dt;
            }
            catch (Exception ex)
            {

                return dt;
            }

        }


        private DataTable getLastMonthSalary(string empId, string yearMonth, string comapnyId)
        {
            try
            {
                string date = new DateTime(DateTime.ParseExact(yearMonth, "dd-MM-yyyy", null).Year, DateTime.ParseExact(yearMonth, "dd-MM-yyyy", null).Month, 1).ToString("yyyy-MM-dd");

                string query = "select DaysInMonth,EmpPresentSalary,BasicSalary,OverTime,OverTimeAmount,OTRate,AttendanceBonus,OthersDeduction,NetPayable,PayableDays  from Payroll_MonthlySalarySheet Where CompanyId='" + comapnyId + "' and EmpId='" + empId + "' and YearMonth='" + date + "' and IsSeperationGeneration=1";
                DataTable dt = CRUD.ExecuteReturnDataTable(query);
                return dt;
            }
            catch (Exception ex)
            {
                return dt;
            }

        }

        // holidays inside the salary period (month setup may run e.g. 26th to 25th)
        private DataTable  getHollidayList(DateTime fromDate, DateTime toDate, string companyId)
        {
            string query = $"select hw.hdate,has.salaryType,has.Multiplier,has.HolidayType from tblHolydayWork  hw inner join HolidayAllowanceSettings has on hw.HCode=has.HolidayId where has.companyId='{companyId}' and has.isactive=1  and  hw.HDate >= '{fromDate:yyyy-MM-dd}' AND hw.HDate <= '{toDate:yyyy-MM-dd}'";
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable(query);
            if (dt.Rows.Count > 0)
            {
                return dt;
            }
            return null;
        }


        private (int Count, decimal Amount) CalculateHolidayAllowance(
        string empId,
        string empType,
        string dsgId,
        decimal grossSalary,
    int daysInMonth,DateTime fromDate, DateTime toDate, DataTable holidayList)
        {
            if (holidayList == null)
                return (0, 0);
            int holidayCount = 0;
            decimal amount = 0;
            decimal foodAllowance = 0;

            DataTable attendanceDates = EmployeeWorkedInHoliday(empId, fromDate, toDate);

            HashSet<DateTime> workedDates = attendanceDates.AsEnumerable()
                .Select(r => Convert.ToDateTime(r["AttDate"]).Date)
                .ToHashSet();
      
             if(!workedDates.Any())
                return (holidayCount, amount);
            foreach (DataRow holiday in holidayList.Rows)
            {
                DateTime holidayDate =
                    Convert.ToDateTime(holiday["HDate"]).Date;

                string holidayType =
                    holiday["HolidayType"].ToString();

                if (workedDates.Contains(holidayDate))
                {
                    holidayCount++;

                    if (!string.IsNullOrEmpty(holidayType) && holidayType.Equals("EID", StringComparison.OrdinalIgnoreCase))
                    {
                        amount += (grossSalary / 26) * 2;

                        if (empType == "1" || empType == "2")
                        {
                            foodAllowance += 170;
                        }
                    }
                    else
                    {
                        if (empType == "1")
                        {
                            amount += grossSalary / 26;
                        }
                        else
                        {
                            amount += grossSalary / daysInMonth;
                        }
                    }
                }
            }

            return (holidayCount, amount);
        }

        private DataTable EmployeeWorkedInHoliday(string empId, DateTime fromDate, DateTime toDate)
        {
            string query = $@"SELECT CAST(AttDate AS DATE) AS AttDate FROM tblAttendanceRecord
            WHERE EmpId = '{empId}'  AND HolidayCount = 1 AND AttDate >= '{fromDate:yyyy-MM-dd}' AND AttDate <= '{toDate:yyyy-MM-dd}'";
            return CRUD.ExecuteReturnDataTable(query);
        }



        private (string times,double amount) calculatelatelateDeductCal()
        {

            return ("19", 5000);
        }


    
            public  string GetAdditionalSummaryJosn(DataTable dtAttendance, string empId,double mobilebillDeduct,double returnPerDeduc, Dictionary<string, (decimal KPIScore, decimal KPIBonusAmount)> kpiCache, Dictionary<string, int> grantOTCache)
            {
                DataRow row = dtAttendance == null ? null : dtAttendance.AsEnumerable()
                    .FirstOrDefault(r => r["EmpId"].ToString() == empId);
               var KpIData = GetKPIData(empId,kpiCache);
                // no attendance in the period: attendance values are 0, but KPI and deductions must still be kept
                Func<string, int> att = col => (row == null || row[col] == DBNull.Value) ? 0 : Convert.ToInt32(row[col]);
            var obj = new
                {
                    TotalWorkingHour= att("TotalWorkingHour"),
                    WeekendDutyMinutes = att("WeekendDutyMinutes"),
                    WeekendDutyDays = att("WeekendDutyDays"),
                    HolidayDutyMinutes = att("HolidayDutyMinutes"),
                    HolidayDutyDays = att("HolidayDutyDays"),
                    LateMinutes = att("LateMinutes"),
                    OTMinutes = att("OTMinutes"),
                    KPIScore = KpIData.KPIScore,
                    KPIAMount = KpIData.KPIBonusAmount,
                    MobileBillDeduct = mobilebillDeduct,
                    ReturnPercelDedc = returnPerDeduc,
                    GrantOTMinutes = grantOTCache.TryGetValue(empId, out int minutes) ? minutes : 0,
            };

                return new JavaScriptSerializer().Serialize(obj);
            }


        private (double mobileDaduction, double retrunPercellDeduct, double totalDeduction)
        getPunishementJosn(Dictionary<string, List<DataRow>> allPunishmentDeductions, string empId)
        {
            double mobile = 0;
            double returnParcel = 0;
            double other = 0;

            if (allPunishmentDeductions.TryGetValue(empId, out var rows))
            {
                foreach (DataRow row in rows)
                {
                    string pName = row["PName"].ToString().Trim().ToLower();
                    double amount = Convert.ToDouble(row["PAmount"]);

                    switch (pName)
                    {
                        // adjustment page saves "Mobile Bill deduction"; older rows may have "Mobile Bill"
                        case "mobile bill":
                        case "mobile bill deduction":
                            mobile += amount;
                            break;

                        case "retrun percel deduction":
                            returnParcel += amount;
                            break;

                        default:
                            other += amount;
                            break;
                    }
                }
            }

            return (mobile, returnParcel, mobile + returnParcel + other);
        }

        // empId given: summary of that employee only (separation uses the employee's own period)
        private  DataTable getAllAdditionalSummary(string fromDate,string toDate,string empId = "")
        {
            string empCondition = string.IsNullOrEmpty(empId) ? "" : " AND EmpId='" + empId + "'";
            string query = @"SELECT
            EmpId,
            SUM(CASE WHEN ATTStatus not in('W','H') THEN DATEDIFF(HOUR, '00:00:00', StayTime) ELSE 0 END) AS TotalWorkingHour,
            SUM(CASE WHEN ATTStatus = 'W' THEN DATEDIFF(MINUTE, '00:00:00', StayTime) ELSE 0 END) AS WeekendDutyMinutes,
            SUM(CASE WHEN ATTStatus = 'W' AND StayTime > '00:00:00' THEN 1  ELSE 0  END) AS WeekendDutyDays,
            SUM(CASE WHEN ATTStatus = 'H' THEN DATEDIFF(MINUTE, '00:00:00', StayTime) ELSE 0 END) AS HolidayDutyMinutes,
            SUM(CASE WHEN ATTStatus = 'H' AND StayTime > '00:00:00' THEN 1  ELSE 0 END) AS HolidayDutyDays,
            -- only payable days: a non payable day is already deducted in full as absent
            SUM(CASE WHEN PaybleDays = '1' THEN DATEDIFF(MINUTE, '00:00:00', LateTime) ELSE 0 END) AS LateMinutes,
            SUM(DATEDIFF(MINUTE, '00:00:00', TotalOverTime)) AS OTMinutes

            FROM tblAttendanceRecord WHERE ATTDate BETWEEN '" + fromDate + "' AND '"+ toDate + "'" + empCondition + " GROUP BY EmpId; ";

            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable(query);
            return dt;
        }

        private Dictionary<string, (decimal KPIScore, decimal KPIBonusAmount)> GetKPICache(string salaryMonth)
        {
           string query= $@"SELECT EmpId, KPIScore, KPIBonusAmount FROM Payroll_MonthlyKPIBonus
                              WHERE SalaryMonth='{salaryMonth}'";
            dt = new DataTable();
            dt =CRUD.ExecuteReturnDataTable(query);
            return dt.AsEnumerable()
                     .ToDictionary(
                         r => r["EmpId"].ToString(),
                         r => (
                             Convert.ToDecimal(r["KPIScore"]),
                             Convert.ToDecimal(r["KPIBonusAmount"])
                         ));
        }

        private (decimal KPIScore, decimal KPIBonusAmount) GetKPIData(string empId,Dictionary<string, (decimal KPIScore, decimal KPIBonusAmount)> kpiCache)
        {
            if (kpiCache.TryGetValue(empId, out var kpi))
            {
                return kpi;
            }

            return (0, 0);
        }



        private  Dictionary<string, int> GetGrantOTCache(string companyId,string fromDate,string toDate,string empId = "")
        {
            string empCondition = string.IsNullOrEmpty(empId) ? "" : " AND ot.EmpId='" + empId + "'";
            string query = @"SELECT  ot.EmpId,SUM(CASE WHEN DATEDIFF(MINUTE, '00:00:00', at.OverTime) <= DATEDIFF(MINUTE, '00:00:00', ot.OverTimeLimit) THEN DATEDIFF(MINUTE, '00:00:00', at.OverTime) ELSE DATEDIFF(MINUTE, '00:00:00', ot.OverTimeLimit) END) AS GrantOverTimeMinutes FROM tblOvertimeConfiguration ot INNER JOIN tblAttendanceRecord at ON ot.OverTimeDate = at.ATTDate AND ot.EmpId = at.EmpId WHERE ot.CompanyId = '"+companyId+"' AND ot.OverTimeDate >= '"+fromDate+"' AND ot.OverTimeDate <= '"+toDate+@"'" + empCondition + @"
              GROUP BY ot.EmpId";
            dt = new DataTable();
            dt = CRUD.ExecuteReturnDataTable(query);
            return dt.AsEnumerable().ToDictionary(
                 r => r["EmpId"].ToString(),
                 r => Convert.ToInt32(r["GrantOverTimeMinutes"])
             );
        }
    }
}