using adviitRuntimeScripting;
using ComplexScriptingSystem;
using SigmaERP.classes;
using SigmaERP.hrms.BLL;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace SigmaERP.vat_tax
{
    public partial class vat_tax_generation : System.Web.UI.Page
    {
        //permission=409
        protected void Page_Load(object sender, EventArgs e)
        {
            int[] pagePermission = { 409 };
            sqlDB.connectionString = Glory.getConnectionString();
            sqlDB.connectDB();
            lblMessage.InnerText = "";
            if (!AccessControl.hasPermission(pagePermission).Any())
                Response.Redirect(Routing.defualtUrl);
            if (!IsPostBack)
            {
                HttpCookie getCookies = Request.Cookies["userInfo"];
                ViewState["__getUserId__"] = getCookies["__getUserId__"].ToString();
                ViewState["__CompanyId__"] = getCookies["__CompanyId__"].ToString();
                commonTask.LoadBranch(ddlCompanyList, ViewState["__CompanyId__"].ToString());
                ddlCompanyList.Enabled = commonTask.HasBranch();
                ddlCompanyList.SelectedValue = ViewState["__CompanyId__"].ToString();
                LoadCompanyData();
            }
        }

        private void LoadCompanyData()
        {
            commonTask.loadTaxYearsUnpaid(ddlTaxYears, ddlCompanyList.SelectedValue);
            // only employee types that have a tax allowance setup can be generated
            Employee.LoadEmpCardNoWithNameByCompany(ddlEmpCardNo, ddlCompanyList.SelectedValue,
                "select EmpTypeId from Payroll_AllowanceCalculationSetting where CalculationType='vattax' and CompanyId='" + ddlCompanyList.SelectedValue + "'", "Select Employee");
        }

        protected void ddlCompanyList_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadCompanyData();
        }

        protected void rbGenaratingType_SelectedIndexChanged(object sender, EventArgs e)
        {
            pnlEmployee.Visible = rbGenaratingType.SelectedValue == "1";
        }

        protected void btnGenerate_Click(object sender, EventArgs e)
        {
            pnlResult.Visible = false;
            if (ddlCompanyList.SelectedIndex < 1) { lblMessage.InnerText = "warning->Please select a company."; return; }
            if (ddlTaxYears.SelectedIndex < 1) { lblMessage.InnerText = "warning->Please select a tax year."; return; }
            bool single = rbGenaratingType.SelectedValue == "1";
            if (single && ddlEmpCardNo.SelectedIndex < 1) { lblMessage.InnerText = "warning->Please select an employee."; return; }

            try
            {
                // the page works on its own connection, so two users can generate at the same time
                using (SqlConnection con = new SqlConnection(Glory.getConnectionString()))
                {
                    con.Open();
                    Generate(con, ddlCompanyList.SelectedValue, int.Parse(ddlTaxYears.SelectedValue.Split('|')[0]), single ? ddlEmpCardNo.SelectedValue : "");
                }
            }
            catch (Exception ex)
            {
                lblMessage.InnerText = "error->" + ex.Message;
            }
        }

        private void Generate(SqlConnection con, string companyId, int taxId, string empId)
        {
            TaxPeriod period = LoadPeriod(con, companyId, taxId);
            Dictionary<string, TaxSetup> setups = LoadSetups(con, companyId, period);
            Dictionary<string, List<TaxSlab>> slabs = new Dictionary<string, List<TaxSlab>>();

            DataTable employees = Query(con, "select distinct v.EmpId,v.EmpTypeId,et.EmpType,v.EmpPresentSalary,v.Sex,v.DateOfBirth,v.PfMember,ei.EmpJoiningDate,ei.EmpName,v.EmpCardNo " +
                "from v_Personnel_EmpCurrentStatus v inner join Personnel_EmployeeInfo ei on ei.EmpId=v.EmpId inner join HRD_EmployeeType et on et.EmpTypeId=v.EmpTypeId " +
                "where v.EmpStatus in('1','8') and v.ActiveSalary='true' and v.IsActive='1' and v.CompanyId=@CompanyId and (@EmpId='' or v.EmpId=@EmpId) order by v.EmpCardNo",
                new SqlParameter("@CompanyId", companyId), new SqlParameter("@EmpId", empId));
            if (employees.Rows.Count == 0)
                throw new InvalidOperationException("No active employee found.");

            Tax_Calculation calculation = new Tax_Calculation(con, ViewState["__getUserId__"].ToString(), companyId, period);
            DataTable problems = new DataTable();
            problems.Columns.Add("Employee");
            problems.Columns.Add("Problem");
            HashSet<string> typesWithoutSetup = new HashSet<string>();
            int done = 0;
            decimal totalMonthly = 0;
            foreach (DataRow row in employees.Rows)
            {
                TaxSetup setup;
                if (!setups.TryGetValue(row["EmpTypeId"].ToString(), out setup))
                {
                    typesWithoutSetup.Add(row["EmpType"].ToString());
                    continue;
                }
                try
                {
                    DateTime? birth = ToDate(row["DateOfBirth"]);
                    bool womanOrSenior = row["Sex"].ToString().Trim().Equals("Female", StringComparison.OrdinalIgnoreCase)
                        || (birth.HasValue && birth.Value.AddYears(65) <= period.YearEnd);
                    string taxpayer = womanOrSenior ? "1" : "0";
                    if (!slabs.ContainsKey(taxpayer))
                        slabs[taxpayer] = TaxEngine.ReadSlabs(Query(con, "select FromTaka,ToTaka,IncomeTaxRate from VatTax_Rate where CompanyId=@CompanyId and Taxpayer=@Taxpayer order by RateOrder",
                            new SqlParameter("@CompanyId", companyId), new SqlParameter("@Taxpayer", taxpayer)));
                    if (slabs[taxpayer].Count == 0)
                        throw new InvalidOperationException("tax rate is not set for " + (womanOrSenior ? "Women and 65+" : "General") + " taxpayers");
                    setup.TaxSlabs = slabs[taxpayer];

                    totalMonthly += calculation.Generate(new TaxEmployee
                    {
                        EmpId = row["EmpId"].ToString(),
                        PresentSalary = TaxEngine.ToDecimal(row["EmpPresentSalary"]),
                        IsPfMember = row["PfMember"].ToString() == "True" || row["PfMember"].ToString() == "1",
                        JoiningDate = ToDate(row["EmpJoiningDate"])
                    }, setup);
                    done++;
                }
                catch (Exception ex)
                {
                    problems.Rows.Add(row["EmpCardNo"] + " " + row["EmpName"], ex.Message);
                }
            }
            foreach (string type in typesWithoutSetup)
                problems.Rows.Add("Employee type: " + type, "Skipped, no tax allowance setup for this type");

            pnlResult.Visible = true;
            lblDone.Text = done.ToString();
            lblProblem.Text = (problems.Rows.Count - typesWithoutSetup.Count).ToString();
            lblTotal.Text = totalMonthly.ToString("N0");
            gvProblems.DataSource = problems;
            gvProblems.DataBind();
            lblMessage.InnerText = problems.Rows.Count == 0
                ? "success->Tax generated for " + done + " employee(s)."
                : "warning->Tax generated for " + done + " employee(s). Please check the problem list.";
        }

        private TaxPeriod LoadPeriod(SqlConnection con, string companyId, int taxId)
        {
            DataTable dt = Query(con, "select TaxId,TaxYears,OrderNo,FromMonth,ToMonth from VatTax_Years where TaxId=@TaxId and CompanyId=@CompanyId",
                new SqlParameter("@TaxId", taxId), new SqlParameter("@CompanyId", companyId));
            if (dt.Rows.Count == 0)
                throw new InvalidOperationException("Tax year not found.");
            DateTime from = Convert.ToDateTime(dt.Rows[0]["FromMonth"]);
            int incomeYear = TaxRules.IncomeYearOf(from);
            return new TaxPeriod
            {
                TaxId = taxId,
                // always July - June, older setups starting in January were saved under the next year
                TaxYears = incomeYear + "-" + (incomeYear + 1),
                IsFinal = int.Parse(dt.Rows[0]["OrderNo"].ToString()) == 0,
                FromMonth = from,
                ToMonth = Convert.ToDateTime(dt.Rows[0]["ToMonth"])
            };
        }

        private Dictionary<string, TaxSetup> LoadSetups(SqlConnection con, string companyId, TaxPeriod period)
        {
            DataTable minimum = Query(con, "select top 1 MinimumTax from VatTax_MinimumTax where IsActive=1");
            if (minimum.Rows.Count == 0)
                throw new InvalidOperationException("Minimum tax is not set.");
            bool oldLaw = !TaxRules.For(period.IncomeYear).UsesAct2023;
            DataTable free = Query(con, "select top 1 ConvenceAllownce,HouseRent,MedicalAllownce from VatTax_TaxFreeAllowance");
            if (oldLaw && free.Rows.Count == 0)
                throw new InvalidOperationException("Tax free allowance is not set.");
            List<TaxSlab> rebate = TaxEngine.ReadSlabs(Query(con, "select FromTaka,ToTaka,IncomeTaxRate from VatTax_Rebatable_Rate where CompanyId=@CompanyId order by RateOrder", new SqlParameter("@CompanyId", companyId)));

            DataTable dt = Query(con, "select cs.EmpTypeId,cs.CalculationType,has.BasicAllowance,has.MedicalAllownce,has.PFAllowance from HRD_AllownceSetting has " +
                "inner join Payroll_AllowanceCalculationSetting cs on has.AlCalId=cs.AlCalId where cs.CompanyId=@CompanyId order by has.AllownceId", new SqlParameter("@CompanyId", companyId));
            Dictionary<string, TaxSetup> setups = new Dictionary<string, TaxSetup>();
            foreach (DataRow row in dt.Select("CalculationType='vattax'"))
            {
                decimal basic = TaxEngine.ToDecimal(row["BasicAllowance"]);
                if (basic <= 0 || basic > 100)
                    throw new InvalidOperationException("Basic must be a percentage between 1 and 100 in the tax allowance setup.");
                DataRow[] salary = dt.Select("CalculationType='salary' and EmpTypeId='" + row["EmpTypeId"] + "'");
                decimal salaryBasic = salary.Length > 0 ? TaxEngine.ToDecimal(salary[salary.Length - 1]["BasicAllowance"]) : 0;
                setups[row["EmpTypeId"].ToString()] = new TaxSetup
                {
                    BasicPercentForTax = basic,
                    BasicPercentForSalary = salaryBasic > 0 ? salaryBasic : basic,
                    MedicalPercent = TaxEngine.ToDecimal(row["MedicalAllownce"]),
                    PfPercent = TaxEngine.ToDecimal(row["PFAllowance"]),
                    MinimumTax = TaxEngine.ToDecimal(minimum.Rows[0]["MinimumTax"]),
                    FreeConveyance = free.Rows.Count == 0 ? 0 : TaxEngine.ToDecimal(free.Rows[0]["ConvenceAllownce"]),
                    FreeHouseRent = free.Rows.Count == 0 ? 0 : TaxEngine.ToDecimal(free.Rows[0]["HouseRent"]),
                    FreeMedical = free.Rows.Count == 0 ? 0 : TaxEngine.ToDecimal(free.Rows[0]["MedicalAllownce"]),
                    RebateSlabs = rebate
                };
            }
            if (setups.Count == 0)
                throw new InvalidOperationException("Tax allowance calculation is not set for this company.");
            return setups;
        }

        private static DateTime? ToDate(object value)
        {
            if (value is DateTime)
                return (DateTime)value;
            DateTime date;
            string[] formats = { "yyyy-MM-dd", "dd-MM-yyyy", "dd/MM/yyyy" };
            return DateTime.TryParseExact(value.ToString().Trim(), formats, CultureInfo.InvariantCulture, DateTimeStyles.None, out date) ? date : (DateTime?)null;
        }

        private static DataTable Query(SqlConnection con, string sql, params SqlParameter[] parameters)
        {
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                cmd.Parameters.AddRange(parameters);
                DataTable dt = new DataTable();
                new SqlDataAdapter(cmd).Fill(dt);
                return dt;
            }
        }
    }
}
