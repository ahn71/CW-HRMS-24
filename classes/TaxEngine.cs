using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;

namespace SigmaERP.classes
{
    /// <summary>
    /// Yearly legal limits of the salary tax. "incomeYear" is the year in which the income year starts
    /// (July 2026 - June 2027 = 2026). When the Finance Act changes a limit, add a new block in For().
    /// </summary>
    public class TaxRules
    {
        public bool UsesAct2023;              // false = Income Tax Ordinance 1984 (separate house rent / medical / conveyance exemption)
        public decimal SalaryExemptionCap;    // one third of the employment income, at most this amount, is tax free
        public decimal RebateIncomePercent;   // rebate limit 1: % of the taxable income
        public decimal RebateInvestPercent;   // rebate limit 2: % of the actual investment
        public decimal RebateCap;             // rebate limit 3: fixed amount

        public static TaxRules For(int incomeYear)
        {
            if (incomeYear >= 2026)
                return new TaxRules { UsesAct2023 = true, SalaryExemptionCap = 500000m, RebateIncomePercent = 3m, RebateInvestPercent = 10m, RebateCap = 750000m };
            if (incomeYear == 2025)
                return new TaxRules { UsesAct2023 = true, SalaryExemptionCap = 500000m, RebateIncomePercent = 3m, RebateInvestPercent = 15m, RebateCap = 1000000m };
            if (incomeYear >= 2023)
                return new TaxRules { UsesAct2023 = true, SalaryExemptionCap = 450000m, RebateIncomePercent = 3m, RebateInvestPercent = 15m, RebateCap = 1000000m };
            return new TaxRules { UsesAct2023 = false };
        }

        /// <summary>The income year (July - June) a month belongs to.</summary>
        public static int IncomeYearOf(DateTime month)
        {
            return month.Month >= 7 ? month.Year : month.Year - 1;
        }
    }

    public class TaxSlab
    {
        public decimal Width;   // amount of income that falls in this slab
        public decimal Rate;
    }

    public class TaxSlabLine
    {
        public string Name;
        public decimal Amount;
        public decimal Rate;
        public decimal Result;
    }

    public class TaxInput
    {
        public decimal YearlySalary;
        public decimal Bonus;
        public decimal EarnLeave;
        public decimal EmployerPF;
        public decimal BasicPercent;
        public decimal MedicalPercent;
        public decimal Investment;
        public decimal MinimumTax;
        // used only for the years before the Income Tax Act 2023
        public decimal FreeHouseRent;
        public decimal FreeMedical;
        public decimal FreeConveyance;
        public List<TaxSlab> RebateSlabs;

        public TaxRules Rules;
        public List<TaxSlab> TaxSlabs;
    }

    public class TaxResult
    {
        public decimal Basic, OthersAllowance, HouseRent, Medical, Conveyance;
        public decimal HouseRentFree, MedicalFree, ConveyanceFree, TaxableOthers;
        public decimal TaxableIncome, TotalTax, Rebate, NetTax;
        public decimal PFBothSides, MaxInvestment, TotalInvestment, RebatableInvestment;
        public List<TaxSlabLine> TaxLines = new List<TaxSlabLine>();
        public List<TaxSlabLine> RebateLines = new List<TaxSlabLine>();
    }

    /// <summary>Pure tax arithmetic: no database and no shared state.</summary>
    public static class TaxEngine
    {
        public static TaxResult Calculate(TaxInput x)
        {
            TaxResult r = new TaxResult();
            r.Basic = x.YearlySalary * x.BasicPercent / 100m;
            r.OthersAllowance = x.YearlySalary - r.Basic;
            r.HouseRent = Math.Min(r.Basic / 2m, r.OthersAllowance);
            r.Medical = Math.Min(r.Basic * x.MedicalPercent / 100m, r.OthersAllowance - r.HouseRent);
            r.Conveyance = r.OthersAllowance - r.HouseRent - r.Medical;

            decimal totalIncome = x.YearlySalary + x.Bonus + x.EarnLeave + x.EmployerPF;
            if (x.Rules.UsesAct2023)
            {
                // one exemption on the whole employment income; spread over the allowance columns for the reports
                decimal free = Math.Min(totalIncome / 3m, x.Rules.SalaryExemptionCap);
                r.HouseRentFree = Math.Min(r.HouseRent, free);
                r.MedicalFree = Math.Min(r.Medical, free - r.HouseRentFree);
                r.ConveyanceFree = free - r.HouseRentFree - r.MedicalFree;
            }
            else
            {
                r.HouseRentFree = Math.Min(r.HouseRent, x.FreeHouseRent);
                r.MedicalFree = Math.Min(r.Medical, x.FreeMedical);
                r.ConveyanceFree = Math.Min(r.Conveyance, x.FreeConveyance);
            }
            r.TaxableOthers = r.OthersAllowance - r.HouseRentFree - r.MedicalFree - r.ConveyanceFree;
            r.TaxableIncome = r.Basic + x.Bonus + x.EarnLeave + x.EmployerPF + r.TaxableOthers;
            r.TaxLines = ApplySlabs(r.TaxableIncome, x.TaxSlabs);
            r.TotalTax = Sum(r.TaxLines);

            r.PFBothSides = x.EmployerPF * 2m;
            r.TotalInvestment = r.PFBothSides + x.Investment;
            if (r.TotalTax <= 0)
                return r;

            if (x.Rules.UsesAct2023)
            {
                // the investment on which the rebate percentage reaches the income / fixed limit
                decimal maxRebate = Math.Min(r.TaxableIncome * x.Rules.RebateIncomePercent / 100m, x.Rules.RebateCap);
                r.MaxInvestment = maxRebate * 100m / x.Rules.RebateInvestPercent;
                r.RebatableInvestment = Math.Min(r.TotalInvestment, r.MaxInvestment);
                r.Rebate = r.RebatableInvestment * x.Rules.RebateInvestPercent / 100m;
                r.RebateLines.Add(new TaxSlabLine { Name = "First", Amount = r.RebatableInvestment, Rate = x.Rules.RebateInvestPercent, Result = r.Rebate });
            }
            else
            {
                r.MaxInvestment = Math.Min((r.TaxableIncome - x.EmployerPF) * 25m / 100m, 15000000m);
                r.RebatableInvestment = Math.Min(r.TotalInvestment, r.MaxInvestment);
                r.RebateLines = ApplySlabs(r.RebatableInvestment, x.RebateSlabs ?? new List<TaxSlab>());
                r.Rebate = Sum(r.RebateLines);
            }
            r.NetTax = Math.Max(r.TotalTax - r.Rebate, x.MinimumTax);
            return r;
        }

        /// <summary>Tax still to be paid, spread over the months that are left. Never negative.</summary>
        public static decimal MonthlyTax(decimal netTax, decimal paidTax, int taxableMonths, int paidMonths)
        {
            int left = taxableMonths - paidMonths;
            if (left <= 0 || netTax <= paidTax)
                return 0;
            return Math.Round((netTax - paidTax) / left, 0, MidpointRounding.AwayFromZero);
        }

        /// <summary>
        /// Turns the rate setup (FromTaka, ToTaka, IncomeTaxRate ordered by RateOrder) into slab widths.
        /// Two ways of entry are accepted: a running range (0-400000, 400001-700000 ...) and the
        /// older "next amount" style where ToTaka itself is the size of the slab.
        /// </summary>
        public static List<TaxSlab> ReadSlabs(DataTable dt)
        {
            bool isRange = dt.Rows.Count > 1;
            for (int i = 1; i < dt.Rows.Count && isRange; i++)
            {
                decimal gap = ToDecimal(dt.Rows[i]["FromTaka"]) - ToDecimal(dt.Rows[i - 1]["ToTaka"]);
                if (gap != 0 && gap != 1)
                    isRange = false;
                // the last slab is "the rest", its upper limit does not matter
                else if (i < dt.Rows.Count - 1 && ToDecimal(dt.Rows[i]["ToTaka"]) <= ToDecimal(dt.Rows[i]["FromTaka"]))
                    isRange = false;
            }
            List<TaxSlab> slabs = new List<TaxSlab>();
            for (int i = 0; i < dt.Rows.Count; i++)
            {
                decimal width = ToDecimal(dt.Rows[i]["ToTaka"]);
                if (isRange && i > 0)
                    width -= ToDecimal(dt.Rows[i - 1]["ToTaka"]);
                slabs.Add(new TaxSlab { Width = width, Rate = ToDecimal(dt.Rows[i]["IncomeTaxRate"]) });
            }
            return slabs;
        }

        public static decimal ToDecimal(object value)
        {
            if (value == null || value == DBNull.Value)
                return 0;
            if (!(value is string))
                return Convert.ToDecimal(value, CultureInfo.InvariantCulture);
            decimal result;
            return decimal.TryParse(((string)value).Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out result) ? result : 0;
        }

        private static List<TaxSlabLine> ApplySlabs(decimal amount, List<TaxSlab> slabs)
        {
            List<TaxSlabLine> lines = new List<TaxSlabLine>();
            decimal rest = amount;
            for (int i = 0; i < slabs.Count && rest > 0; i++)
            {
                // the last slab takes everything that is left
                decimal part = i == slabs.Count - 1 ? rest : Math.Min(rest, slabs[i].Width);
                lines.Add(new TaxSlabLine { Name = i == 0 ? "First" : "Next", Amount = part, Rate = slabs[i].Rate, Result = part * slabs[i].Rate / 100m });
                rest -= part;
            }
            return lines;
        }

        private static decimal Sum(List<TaxSlabLine> lines)
        {
            decimal total = 0;
            foreach (TaxSlabLine line in lines)
                total += line.Result;
            return total;
        }
    }
}
