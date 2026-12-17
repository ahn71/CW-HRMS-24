using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace SigmaERP.classes
{
    public class TaxPeriod
    {
        public int TaxId;
        public string TaxYears;
        public bool IsFinal;          // OrderNo 0 = final, otherwise probable
        public DateTime FromMonth;
        public DateTime ToMonth;

        public int IncomeYear { get { return TaxRules.IncomeYearOf(FromMonth); } }
        public DateTime YearStart { get { return new DateTime(IncomeYear, 7, 1); } }
        public DateTime YearEnd { get { return new DateTime(IncomeYear + 1, 6, 30); } }
    }

    public class TaxEmployee
    {
        public string EmpId;
        public decimal PresentSalary;
        public bool IsPfMember;
        public DateTime? JoiningDate;
    }

    /// <summary>Setup shared by every employee of one taxpayer / employee type.</summary>
    public class TaxSetup
    {
        public decimal BasicPercentForTax;
        public decimal BasicPercentForSalary;
        public decimal MedicalPercent;
        public decimal PfPercent;
        public decimal MinimumTax;
        public decimal FreeHouseRent;
        public decimal FreeMedical;
        public decimal FreeConveyance;
        public List<TaxSlab> TaxSlabs;
        public List<TaxSlab> RebateSlabs;
    }

    /// <summary>
    /// Calculates and saves the tax of one employee. Everything of one employee is saved in one
    /// transaction, so a failure never leaves half of a calculation behind.
    /// </summary>
    public class Tax_Calculation
    {
        private readonly SqlConnection con;
        private readonly string userId;
        private readonly string companyId;
        private readonly TaxPeriod period;
        private SqlTransaction tran;

        public Tax_Calculation(SqlConnection openConnection, string userId, string companyId, TaxPeriod period)
        {
            con = openConnection;
            this.userId = userId;
            this.companyId = companyId;
            this.period = period;
        }

        /// <returns>the monthly tax</returns>
        public decimal Generate(TaxEmployee emp, TaxSetup setup)
        {
            // first month of this income year the employee is paid for
            DateTime firstMonth = period.YearStart;
            if (emp.JoiningDate.HasValue && emp.JoiningDate.Value > firstMonth)
                firstMonth = new DateTime(emp.JoiningDate.Value.Year, emp.JoiningDate.Value.Month, 1);
            int months = MonthCount(firstMonth, period.YearEnd);
            if (months <= 0)
                throw new InvalidOperationException("joined after this tax year");

            using (tran = con.BeginTransaction())
            {
                TaxInput input = new TaxInput
                {
                    Rules = TaxRules.For(period.IncomeYear),
                    TaxSlabs = setup.TaxSlabs,
                    RebateSlabs = setup.RebateSlabs,
                    BasicPercent = setup.BasicPercentForTax,
                    MedicalPercent = setup.MedicalPercent,
                    MinimumTax = setup.MinimumTax,
                    FreeHouseRent = setup.FreeHouseRent,
                    FreeMedical = setup.FreeMedical,
                    FreeConveyance = setup.FreeConveyance,
                    Investment = Investment(emp.EmpId),
                    YearlySalary = emp.PresentSalary * months
                };
                if (period.IsFinal)
                {
                    // the months up to December keep the salary of the first (probable) calculation
                    decimal firstHalfSalary;
                    DateTime january = new DateTime(period.IncomeYear + 1, 1, 1);
                    if (firstMonth < january && PreviousYearlySalary(emp.EmpId, out firstHalfSalary))
                    {
                        int firstHalf = MonthCount(firstMonth, january.AddDays(-1));
                        input.YearlySalary = firstHalfSalary / months * firstHalf + emp.PresentSalary * (months - firstHalf);
                    }
                    input.Bonus = BonusAmount(emp.EmpId);
                    input.EarnLeave = EarnLeaveAmount(emp.EmpId);
                }
                else
                {
                    // probable: two festival bonuses a year
                    input.Bonus = emp.PresentSalary * setup.BasicPercentForTax / 100m * 2m * months / 12m;
                }
                if (emp.IsPfMember)
                    input.EmployerPF = input.YearlySalary * setup.BasicPercentForSalary / 100m * setup.PfPercent / 100m;

                TaxResult result = TaxEngine.Calculate(input);
                decimal paidTax;
                int paidMonths = PaidMonths(emp.EmpId, firstMonth, out paidTax);
                decimal monthlyTax = TaxEngine.MonthlyTax(result.NetTax, paidTax, months, paidMonths);

                SaveCalculation(emp.EmpId, input, result, monthlyTax);
                SaveMonthlyLog(emp.EmpId, firstMonth, monthlyTax);
                Execute("update Personnel_EmpCurrentStatus set IncomeTax=@Tax where EmpId=@EmpId and IsActive=1",
                    P("@Tax", monthlyTax), P("@EmpId", emp.EmpId));
                tran.Commit();
                return monthlyTax;
            }
        }

        private static int MonthCount(DateTime from, DateTime to)
        {
            return (to.Year - from.Year) * 12 + to.Month - from.Month + 1;
        }

        private bool PreviousYearlySalary(string empId, out decimal salary)
        {
            object value = Scalar("select top 1 t.PresentSalary from VatTax_IncomeTax t inner join VatTax_Years y on y.TaxId=t.TaxId " +
                "where t.EmpId=@EmpId and t.TaxId<>@TaxId and y.FromMonth>=@From and y.FromMonth<=@To " +
                "order by case when y.OrderNo=0 then 1 else 0 end, y.OrderNo, t.TaxId",
                P("@EmpId", empId), P("@TaxId", period.TaxId), P("@From", period.YearStart), P("@To", period.YearEnd));
            salary = TaxEngine.ToDecimal(value);
            return salary > 0;
        }

        private decimal Investment(string empId)
        {
            string[] columns = { "LifeInsurPremium", "ContrDepositPensionScheme", "InvstInApprSavingsCertificate", "InvstInApprDebentureOrDebentureStock_StockOrShares",
                                 "ContrPFWhichPFAct1925Applies", "ContrSuperAnnuationFund", "ContrBenevolentFundAndGroupInsurPremium", "ContrZakatFund", "Others" };
            decimal total = 0;
            using (SqlCommand cmd = Command("select top 1 * from VatTax_EmpInvestment where InvstYear=@Year and EmpId=@EmpId order by SL desc", P("@Year", period.TaxYears), P("@EmpId", empId)))
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                if (reader.Read())
                    foreach (string column in columns)
                        total += TaxEngine.ToDecimal(reader[column]);
            }
            return total;
        }

        private decimal BonusAmount(string empId)
        {
            return TaxEngine.ToDecimal(Scalar("select sum(BonusAmount) from v_Payroll_YearlyBonusSheet where EmpId=@EmpId and CalculationDate>=@From and CalculationDate<@To",
                P("@EmpId", empId), P("@From", period.YearStart), P("@To", period.YearEnd.AddDays(1))));
        }

        private decimal EarnLeaveAmount(string empId)
        {
            return TaxEngine.ToDecimal(Scalar("select top 1 NetTotal from Leave_YearlyEarnLeaveGeneration where EmpId=@EmpId and Year(EarnLeavePerviousStartYear)=@Year",
                P("@EmpId", empId), P("@Year", period.IncomeYear)));
        }

        // a month is counted once, even if older versions saved it more than once
        private int PaidMonths(string empId, DateTime firstMonth, out decimal paidTax)
        {
            paidTax = 0;
            int months = 0;
            using (SqlCommand cmd = Command("select max(TaxAmount) from VatTax_IncomeTaxDetailsLog where EmpId=@EmpId and isPaid=1 and [Month]>=@From and [Month]<=@To group by [Month]",
                P("@EmpId", empId), P("@From", firstMonth), P("@To", period.YearEnd)))
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    paidTax += TaxEngine.ToDecimal(reader[0]);
                    months++;
                }
            }
            return months;
        }

        private void SaveMonthlyLog(string empId, DateTime firstMonth, decimal monthlyTax)
        {
            DateTime month = period.FromMonth < firstMonth ? firstMonth : period.FromMonth;
            for (; month <= period.ToMonth; month = month.AddMonths(1))
            {
                // months already deducted from a salary are never touched
                Execute("delete VatTax_IncomeTaxDetailsLog where EmpId=@EmpId and [Month]=@Month and isPaid=0; " +
                    "if not exists(select 1 from VatTax_IncomeTaxDetailsLog where EmpId=@EmpId and [Month]=@Month) " +
                    "insert into VatTax_IncomeTaxDetailsLog(EmpId,[Month],TaxAmount,TaxYears,isPaid) values(@EmpId,@Month,@Tax,@Years,0)",
                    P("@EmpId", empId), P("@Month", month), P("@Tax", monthlyTax), P("@Years", period.TaxYears));
            }
        }

        private void SaveCalculation(string empId, TaxInput input, TaxResult r, decimal monthlyTax)
        {
            Execute("delete VatTax_TaxCalculation where EmpId=@EmpId and TaxId=@TaxId; delete VatTax_RebateCalculation where EmpId=@EmpId and TaxId=@TaxId; " +
                "delete VatTax_IncomeTax where EmpId=@EmpId and TaxId=@TaxId", P("@EmpId", empId), P("@TaxId", period.TaxId));

            Execute("insert into VatTax_IncomeTax(TaxId,EmpId,CompanyId,PresentSalary,BasicSalary,Bonus,PF_Amount,EL_Amount,OthersIncome,Total_Taxable_Income,OthersAllowance," +
                "Conveyance,ConveyanceTaxFree,HouseRent,HouseRentTaxFree,Madical,MadicalTaxFree,TotalTax,Rebatable,NetPayableTax,PerMonthTax,EmpEmprContribution,GenerateDate,UserId," +
                "MaxInvestmentAmount,TotalInvestmentAmount,RebatableInvestment) values(@TaxId,@EmpId,@CompanyId,@PresentSalary,@Basic,@Bonus,@PF,@EL,@Others,@Taxable,@OthersAllowance," +
                "@Conveyance,@ConveyanceFree,@HouseRent,@HouseRentFree,@Medical,@MedicalFree,@TotalTax,@Rebate,@NetTax,@Monthly,@PFBoth,@Date,@UserId,@MaxInvest,@TotalInvest,@RebatableInvest)",
                P("@TaxId", period.TaxId), P("@EmpId", empId), P("@CompanyId", companyId), P("@PresentSalary", input.YearlySalary), P("@Basic", r.Basic), P("@Bonus", input.Bonus),
                P("@PF", input.EmployerPF), P("@EL", input.EarnLeave), P("@Others", r.TaxableOthers), P("@Taxable", r.TaxableIncome), P("@OthersAllowance", r.OthersAllowance),
                P("@Conveyance", r.Conveyance), P("@ConveyanceFree", r.ConveyanceFree), P("@HouseRent", r.HouseRent), P("@HouseRentFree", r.HouseRentFree),
                P("@Medical", r.Medical), P("@MedicalFree", r.MedicalFree), P("@TotalTax", r.TotalTax), P("@Rebate", r.Rebate), P("@NetTax", r.NetTax), P("@Monthly", monthlyTax),
                P("@PFBoth", r.PFBothSides), P("@Date", DateTime.Now), P("@UserId", userId), P("@MaxInvest", r.MaxInvestment), P("@TotalInvest", r.TotalInvestment),
                P("@RebatableInvest", r.RebatableInvestment));

            SaveLines("VatTax_TaxCalculation", "TaxableAmount", empId, r.TaxLines);
            SaveLines("VatTax_RebateCalculation", "RebatableAmount", empId, r.RebateLines);
        }

        private void SaveLines(string table, string resultColumn, string empId, List<TaxSlabLine> lines)
        {
            for (int i = 0; i < lines.Count; i++)
                Execute("insert into " + table + "(TaxId,EmpId,SlabName,Amount,Rate," + resultColumn + ",OrderNo) values(@TaxId,@EmpId,@Name,@Amount,@Rate,@Result,@OrderNo)",
                    P("@TaxId", period.TaxId), P("@EmpId", empId), P("@Name", lines[i].Name), P("@Amount", lines[i].Amount), P("@Rate", lines[i].Rate), P("@Result", lines[i].Result), P("@OrderNo", i));
        }

        private static SqlParameter P(string name, object value)
        {
            if (value is decimal)
                value = Math.Round((decimal)value, 2, MidpointRounding.AwayFromZero);
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        private SqlCommand Command(string sql, params SqlParameter[] parameters)
        {
            SqlCommand cmd = new SqlCommand(sql, con, tran);
            cmd.Parameters.AddRange(parameters);
            return cmd;
        }

        private object Scalar(string sql, params SqlParameter[] parameters)
        {
            using (SqlCommand cmd = Command(sql, parameters))
                return cmd.ExecuteScalar();
        }

        private void Execute(string sql, params SqlParameter[] parameters)
        {
            using (SqlCommand cmd = Command(sql, parameters))
                cmd.ExecuteNonQuery();
        }
    }
}
