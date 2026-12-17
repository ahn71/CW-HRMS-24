using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Web;

namespace SigmaERP.personnel
{
    /// <summary>
    /// Unit wise employee ID card (front + back).
    /// Design is chosen from the employee's unit name (HRDUnits.UnitName):
    ///   "Hian ..."                 -> Hian Courier design
    ///   "Tasneem Beauty Box ..."   -> TBB design
    ///   anything else (Paikarighor HO / Factory) -> PKG design
    /// A4 page: 3 columns x 2 rows, top row = front, bottom row = back of the same employee.
    /// Card size 153 x 243 pt (2.125in x 3.375in).
    /// </summary>
    public partial class employe_Idcard : System.Web.UI.Page
    {
        private const int CardsPerSheet = 3;
        private const string TemplatePath = "idcard_templates/";
        private const string HianEmergencyContact = "+880 1897-662143";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadEmployeCard();
            }
        }

        private void LoadEmployeCard()
        {
            DataTable dt = Session["__WorkerID__"] as DataTable;
            if (dt == null || dt.Rows.Count == 0)
            {
                ltlEmployeeCards.Text = "<div class='empty-msg'>No employee selected. Please select employees from the ID Card page and click Preview.</div>";
                return;
            }

            string rootURL = System.Configuration.ConfigurationManager.AppSettings["rootURLForAPI"];
            string sessionCompanyId = Session["__GetCompanyId__"] != null ? Session["__GetCompanyId__"].ToString() : "";

            // group same unit cards together (stable sort keeps the original department ordering)
            var rows = dt.Rows.Cast<DataRow>()
                .Select(r => new { Row = r, Design = GetDesign(Col(r, "UnitName")) })
                .OrderBy(x => DesignOrder(x.Design))
                .ToList();

            StringBuilder html = new StringBuilder();
            for (int i = 0; i < rows.Count; i += CardsPerSheet)
            {
                var chunk = rows.Skip(i).Take(CardsPerSheet).ToList();
                StringBuilder fronts = new StringBuilder();
                StringBuilder backs = new StringBuilder();

                for (int c = 0; c < CardsPerSheet; c++)
                {
                    if (c < chunk.Count)
                    {
                        DataRow r = chunk[c].Row;
                        string design = chunk[c].Design;
                        string companyId = Col(r, "CompanyId");
                        if (companyId == "") companyId = sessionCompanyId;
                        fronts.Append(BuildFront(r, design, rootURL, companyId));
                        backs.Append(BuildBack(r, design));
                    }
                    else
                    {
                        fronts.Append("<div class='slot'></div>");
                        backs.Append("<div class='slot'></div>");
                    }
                }

                html.Append("<div class='sheet'><div class='grid'>");
                html.Append(fronts);
                html.Append(backs);
                html.Append("</div></div>");
            }

            ltlEmployeeCards.Text = html.ToString();
            ltlInfo.Text = H(rows.Count + " card(s), " + ((rows.Count + CardsPerSheet - 1) / CardsPerSheet) + " page(s)");
        }

        // ----------------------------------------------------------------------------------
        // Card builders
        // ----------------------------------------------------------------------------------

        private string BuildFront(DataRow r, string design, string rootURL, string companyId)
        {
            DateTime doj = ParseDate(Col(r, "EmpJoiningDate"));
            string dojText = doj == DateTime.MinValue ? "" :
                (design == "tbb" ? doj.ToString("dd-MMM-yy", CultureInfo.InvariantCulture)
                                 : doj.ToString("dd MMM, yyyy", CultureInfo.InvariantCulture));

            string contact = design == "hian" ? FormatPhoneSpaced(Col(r, "MobileNo")) : FormatPhone(Col(r, "MobileNo"));

            string picture = Col(r, "EmpPicture");
            string signature = Col(r, "SignatureImage");

            StringBuilder sb = new StringBuilder();
            sb.Append("<div class='card ").Append(design).Append("'>");
            sb.Append("<img class='bg' src='").Append(TemplatePath).Append(design).Append("_front.png' alt='' />");

            sb.Append("<div class='photo'>");
            if (picture != "")
                sb.Append("<img src='").Append(H(rootURL + "/" + companyId + "/EmployeeImage/" + picture)).Append("' alt='' />");
            sb.Append("</div>");

            sb.Append("<div class='t fit name'>").Append(H(Col(r, "EmpName"))).Append("</div>");
            sb.Append("<div class='t fit dsg'>").Append(H(Col(r, "DsgName"))).Append("</div>");
            sb.Append("<div class='t fit v v1'>").Append(H(Col(r, "DptName"))).Append("</div>");
            sb.Append("<div class='t fit v v2'>").Append(H(Col(r, "EmpCardNo"))).Append("</div>");
            sb.Append("<div class='t fit v v3'>").Append(H(dojText)).Append("</div>");
            sb.Append("<div class='t fit v v4'>").Append(H(Col(r, "BloodGroup"))).Append("</div>");
            sb.Append("<div class='t fit v v5'>").Append(H(contact)).Append("</div>");

            sb.Append("<div class='sig'>");
            if (signature != "")
                sb.Append("<img src='").Append(H(rootURL + "/" + companyId + "/EmployeeSignature/" + signature)).Append("' alt='' />");
            sb.Append("</div>");

            sb.Append("</div>");
            return sb.ToString();
        }

        private string BuildBack(DataRow r, string design)
        {
            StringBuilder sb = new StringBuilder();
            sb.Append("<div class='card ").Append(design).Append("-b'>");
            sb.Append("<img class='bg' src='").Append(TemplatePath).Append(design).Append("_back.png' alt='' />");

            if (design == "hian")
            {
                string address = Col(r, "PresentAd");
                if (address == "") address = Col(r, "PermanentAd");
                sb.Append("<div class='addr'>").Append(H(address)).Append("</div>");
            }

            // Hian: one fixed emergency contact for every card; other units: employee's own emergency number
            string emergency = design == "hian" ? HianEmergencyContact : FormatPhone(Col(r, "EmergencyPhoneNo"));
            sb.Append("<div class='t fit emg'>").Append(H(emergency)).Append("</div>");
            sb.Append("</div>");
            return sb.ToString();
        }

        // ----------------------------------------------------------------------------------
        // Helpers
        // ----------------------------------------------------------------------------------

        /// <summary>Match the unit name with the ID card design file names (Hian / TBB / PKG).</summary>
        private static string GetDesign(string unitName)
        {
            string u = (unitName ?? "").ToLowerInvariant();
            if (u.Contains("hian")) return "hian";
            if (u.Contains("tasneem") || u.Contains("tbb") || u.Contains("beauty")) return "tbb";
            return "pkg"; // Paikarighor HO / Paikarighor Factory / default
        }

        private static int DesignOrder(string design)
        {
            switch (design)
            {
                case "pkg": return 0;
                case "tbb": return 1;
                default: return 2;
            }
        }

        private static string Col(DataRow r, string column)
        {
            if (!r.Table.Columns.Contains(column) || r[column] == DBNull.Value) return "";
            return r[column].ToString().Trim();
        }

        private static string H(string s)
        {
            return HttpUtility.HtmlEncode(s ?? "");
        }

        private static DateTime ParseDate(string s)
        {
            DateTime d;
            if (DateTime.TryParseExact(s,
                    new[] { "dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "yyyy/MM/dd", "dd/MM/yyyy", "MM/dd/yyyy" },
                    CultureInfo.InvariantCulture, DateTimeStyles.None, out d))
                return d;
            return DateTime.TryParse(s, out d) ? d : DateTime.MinValue;
        }

        /// <summary>Returns the 10 digit local part of a Bangladeshi mobile number, or null.</summary>
        private static string LocalPart(string phone)
        {
            string digits = new string((phone ?? "").Where(char.IsDigit).ToArray());
            if (digits.StartsWith("880")) digits = digits.Substring(3);
            else if (digits.StartsWith("0")) digits = digits.Substring(1);
            return digits.Length == 10 ? digits : null;
        }

        /// <summary>+8801XXXXXXXXX (TBB / PKG / emergency style).</summary>
        private static string FormatPhone(string phone)
        {
            string local = LocalPart(phone);
            return local == null ? (phone ?? "").Trim() : "+880" + local;
        }

        /// <summary>+880 1XXX XXX XXX (Hian front style).</summary>
        private static string FormatPhoneSpaced(string phone)
        {
            string local = LocalPart(phone);
            return local == null ? (phone ?? "").Trim()
                : "+880 " + local.Substring(0, 4) + " " + local.Substring(4, 3) + " " + local.Substring(7, 3);
        }
    }
}
