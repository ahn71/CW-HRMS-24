using SigmaERP.classes;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI.WebControls;
using Newtonsoft.Json;
using SigmaERP.hrms.BLL;

namespace SigmaERP.hrms.settings
{
    // Letter Template (Personnel -> Letter Template, route hrms/personnel/letter-template).
    // Design one template per letter type, then preview / download it for one
    // employee or for every employee matching the filters (one A4 page each).
    public partial class reportGenerate : System.Web.UI.Page
    {
        private const string CompanyId = "0001";
        private const string DefaultPdfApiUrl = "https://localhost:44322/api/pdf/convert";

        public string AvailableFieldsJson { get; private set; } = "[]";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                classes.commonTask.loadDepartment(ddlDepartment);
                ddlDepartment.Items.Insert(0, new ListItem("-- All Departments --", ""));
                LoadDesignations();
                classes.commonTask.LoadUnit(CompanyId, ddlUnit);
                ddlUnit.Items.Insert(0, new ListItem("-- All Units --", ""));
                LoadEmployees();
                LoadTemplateForLetterType(ddlLetterType.SelectedValue);
                LoadAvailableFields();
            }
            else
            {
                AvailableFieldsJson = ViewState["ReportBuilderAvailableFields"] as string ?? "[]";
                // Panel.Visible is kept in ViewState, so without this the preview
                // would pop up again after every later postback (Save, filters...).
                pnlPreview.Visible = false;
            }
        }

        // ---------------- Filters ----------------
        // Department / Designation / Unit / Employee are all optional. Leaving one
        // empty means "do not filter by this", so the same page covers one
        // employee, one department/designation/unit, or everyone.

        protected void ddlDepartment_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadDesignations();
            LoadEmployees();
        }

        protected void ddlDesignation_SelectedIndexChanged(object sender, EventArgs e) => LoadEmployees();

        protected void ddlUnit_SelectedIndexChanged(object sender, EventArgs e) => LoadEmployees();

        protected void ddlLetterType_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadTemplateForLetterType(ddlLetterType.SelectedValue);
        }

        private void LoadDesignations()
        {
            string sql = "SELECT DsgId, DsgName FROM HRD_Designation WHERE DsgStatus = 'True'";
            if (!string.IsNullOrWhiteSpace(ddlDepartment.SelectedValue))
                sql += " AND DptId = '" + SqlSafe(ddlDepartment.SelectedValue) + "'";
            sql += " ORDER BY DsgName";

            DataTable designations = CRUD.ExecuteReturnDataTable(sql) ?? new DataTable();
            ddlDesignation.Items.Clear();
            ddlDesignation.Items.Add(new ListItem("-- All Designations --", ""));
            foreach (DataRow row in designations.Rows)
                ddlDesignation.Items.Add(new ListItem(row["DsgName"].ToString(), row["DsgId"].ToString()));
        }

        // The employee list follows the selected Department / Designation / Unit.
        private void LoadEmployees()
        {
            DataTable employees = GetEmployees(ddlDepartment.SelectedValue, ddlDesignation.SelectedValue, ddlUnit.SelectedValue, "", listOnly: true);
            ddlEmployee.Items.Clear();
            ddlEmployee.Items.Add(new ListItem("-- All Employees --", ""));
            foreach (DataRow row in employees.Rows)
                ddlEmployee.Items.Add(new ListItem(row["card_no"] + " - " + row["name"], row["employee_id"].ToString()));
        }

        // The field toolbox is generated from the SELECT aliases in GetEmployees().
        // Add a new aliased column there and it automatically becomes insertable.
        private void LoadAvailableFields()
        {
            DataTable schema = GetEmployees("", "", "", "", schemaOnly: true);
            var fields = schema.Columns.Cast<DataColumn>().Select(c => c.ColumnName).ToList();
            AvailableFieldsJson = JsonConvert.SerializeObject(fields);
            ViewState["ReportBuilderAvailableFields"] = AvailableFieldsJson;
        }

        // ---------------- Template load ----------------

        private static readonly Dictionary<string, string> DefaultTemplates = new Dictionary<string, string>
        {
            ["Promotion"] = "Date: {{date}}\n\nDear {{name}},\nYou have been promoted from the position of {{designation}}.\n\n{{company_name}}",
            ["Appointment"] = "Date: {{date}}\n\n{{name}} has been appointed as {{designation}} in the {{department}} department.\n\n{{company_name}}",
            ["Dismissal"] = "Date: {{date}}\n\nThe employment of {{name}} in the {{department}} department has been terminated.\n\n{{company_name}}",
            ["NightDutyBill"] = "Date: {{date}}\n\nNight duty bill approval for {{name}} (Employee ID: {{card_no}}).\n\n{{company_name}}",
            ["Custom"] = ""
        };

        // Each letter type owns one template. Selecting a type reloads its saved
        // design; if none exists yet, the standard text is shown instead.
        private void LoadTemplateForLetterType(string letterType)
        {
            const string sql = @"SELECT TOP 1 TemplateName, TemplateBodyHtml FROM Settings.LetterTemplates
                                 WHERE LetterType = @LetterType AND ISNULL(IsActive, 1) = 1
                                 ORDER BY TemplateId DESC";
            try
            {
                using (var connection = new SqlConnection(Glory.getConnectionString()))
                using (var command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@LetterType", SqlDbType.NVarChar, 50).Value = letterType ?? string.Empty;
                    connection.Open();
                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            txtTemplateName.Text = reader["TemplateName"] as string ?? string.Empty;
                            // Old (DevExpress) templates are full HTML documents; the editor needs the body (+ its styles).
                            TemplateHtml = ExtractDocumentBody(reader["TemplateBodyHtml"] as string ?? string.Empty);
                            return;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Could not load the saved template: " + ex.Message, false);
            }

            txtTemplateName.Text = string.Empty;
            TemplateHtml = PlainTextToHtml(DefaultTemplates.TryGetValue(letterType ?? "", out string text) ? text : "");
        }

        // The editor opens templates as HTML, where plain "\n" line breaks are
        // ignored. Turn the plain default text into real paragraphs.
        private static string PlainTextToHtml(string text)
        {
            if (string.IsNullOrEmpty(text)) return string.Empty;
            var lines = text.Replace("\r\n", "\n").Split('\n')
                .Select(line => "<p>" + (line.Length == 0 ? "&nbsp;" : HttpUtility.HtmlEncode(line)) + "</p>");
            return string.Concat(lines);
        }

        // The editor (TinyMCE, in the browser) works with HTML directly. Its HTML
        // travels Base64-encoded in a hidden field, so ASP.NET request validation
        // never sees raw HTML ("potentially dangerous Request.Form value").
        private string TemplateHtml
        {
            get
            {
                try
                {
                    return string.IsNullOrEmpty(hfTemplateHtml.Value)
                        ? string.Empty
                        : Encoding.UTF8.GetString(Convert.FromBase64String(hfTemplateHtml.Value));
                }
                catch (FormatException) { return string.Empty; }
            }
            set { hfTemplateHtml.Value = Convert.ToBase64String(Encoding.UTF8.GetBytes(value ?? string.Empty)); }
        }

        private string GetEditorHtml() => TemplateHtml;

        // ---------------- Save template ----------------

        protected void btnSaveTemplate_Click(object sender, EventArgs e)
        {
            string letterType = ddlLetterType.SelectedValue;
            string templateName = string.IsNullOrWhiteSpace(txtTemplateName.Text)
                ? ddlLetterType.SelectedItem.Text + " Template"
                : txtTemplateName.Text.Trim();
            string body = GetEditorHtml();
            TemplateHtml = body;
            txtTemplateName.Text = templateName;

            string user = Session["__UserId__"]?.ToString() ?? User?.Identity?.Name ?? "system";
            string error = SaveTemplateUnicode(templateName, letterType, body, user);
            if (error == null)
                ShowMessage("\"" + templateName + "\" saved successfully.", true);
            else
                ShowMessage("Unable to save the template. " + error, false);
        }

        // Parameterized NVARCHAR values keep Bengali text intact. One row per
        // letter type: update it when it exists, otherwise insert it.
        private static string SaveTemplateUnicode(string templateName, string letterType, string body, string user)
        {
            const string sql = @"IF EXISTS (SELECT 1 FROM Settings.LetterTemplates WHERE LetterType = @LetterType)
    UPDATE Settings.LetterTemplates SET TemplateName = @TemplateName, TemplateBodyHtml = @TemplateBodyHtml, CreatedBy = @CreatedBy, IsActive = 1
    WHERE LetterType = @LetterType
ELSE
    INSERT INTO Settings.LetterTemplates (TemplateName, LetterType, TemplateBodyHtml, CreatedBy, CreatedDate, IsActive, CompanyId)
    VALUES (@TemplateName, @LetterType, @TemplateBodyHtml, @CreatedBy, GETDATE(), 1, @CompanyId)";

            try
            {
                using (var connection = new SqlConnection(Glory.getConnectionString()))
                using (var command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@TemplateName", SqlDbType.NVarChar, 250).Value = templateName ?? string.Empty;
                    command.Parameters.Add("@LetterType", SqlDbType.NVarChar, 50).Value = letterType ?? string.Empty;
                    command.Parameters.Add("@TemplateBodyHtml", SqlDbType.NVarChar, -1).Value = body ?? string.Empty;
                    command.Parameters.Add("@CreatedBy", SqlDbType.NVarChar, 150).Value = user ?? string.Empty;
                    command.Parameters.Add("@CompanyId", SqlDbType.NVarChar, 20).Value = CompanyId;
                    connection.Open();
                    command.ExecuteNonQuery();
                    return null;
                }
            }
            catch (Exception ex)
            {
                return ex.Message;
            }
        }

        // ---------------- Preview ----------------
        // Preview and PDF use the same renderer, so every filtered employee gets
        // exactly one A4 page in both places.

        protected void btnPreview_Click(object sender, EventArgs e)
        {
            string template = GetEditorHtml();
            TemplateHtml = template;

            DataTable employees = GetSelectedEmployees();
            if (employees.Rows.Count == 0)
            {
                ShowMessage("No employees were found for the selected filters.", false);
                return;
            }

            var pages = new StringBuilder();
            foreach (DataRow employee in employees.Rows)
                pages.Append("<article class='rb-a4-page'>").Append(RenderEmployeeTemplate(template, employee)).Append("</article>");

            int count = employees.Rows.Count;
            string plural = count == 1 ? string.Empty : "s";
            litPreviewPages.Text = pages.ToString();
            litPreviewSummary.Text = HttpUtility.HtmlEncode(ddlLetterType.SelectedItem.Text) + " &middot; " + count + " employee" + plural + " / " + count + " A4 page" + plural;
            pnlPreview.Visible = true;
        }

        // ---------------- Generate PDF ----------------

        protected void btnGeneratePdf_Click(object sender, EventArgs e)
        {
            string template = GetEditorHtml();
            TemplateHtml = template;

            DataTable employees = GetSelectedEmployees();
            if (employees.Rows.Count == 0)
            {
                ShowMessage("No employees were found for the selected filters.", false);
                return;
            }

            // Each employee's page is rendered only from that employee's own row.
            var pages = new List<string>();
            foreach (DataRow row in employees.Rows)
                pages.Add(RenderEmployeeTemplate(template, row));

            string fileName = employees.Rows.Count == 1
                ? "Letter_" + SafeFileName(employees.Rows[0]["card_no"].ToString()) + ".pdf"
                : "Letters_" + ddlLetterType.SelectedValue + "_" + DateTime.Now.ToString("yyyyMMdd_HHmm") + ".pdf";

            byte[] fileBytes = null;
            string apiError = null;
            try
            {
                string html = string.Concat(pages.Select(p => "<section class='report-pdf-page'>" + p + "</section>"));
                fileBytes = GeneratePdfFromApi(BuildPdfHtml(html), fileName);
            }
            catch (Exception ex)
            {
                apiError = ex.Message;
            }

            // The PDF API (CW-HRMS-API) is not always running. Build the PDF in-process instead.
            if (fileBytes == null || fileBytes.Length == 0)
            {
                try
                {
                    fileBytes = GeneratePdfLocally(pages);
                }
                catch (Exception ex)
                {
                    ShowMessage("PDF could not be generated. " + ex.Message + (apiError == null ? "" : " (PDF service: " + apiError + ")"), false);
                    return;
                }
            }

            if (fileBytes == null || fileBytes.Length == 0)
            {
                ShowMessage("The PDF service returned an empty file.", false);
                return;
            }

            Response.Clear();
            Response.ContentType = "application/pdf";
            Response.AddHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");
            Response.BinaryWrite(fileBytes);
            Response.Flush();
            Response.End();
        }

        // ---------------- Data ----------------

        // Every alias in this SELECT becomes a {{token}} in the editor toolbox.
        // listOnly = true is used for the employee dropdown and skips the heavy columns.
        private DataTable GetEmployees(string dptId, string dsgId, string unitId, string empId, bool schemaOnly = false, bool listOnly = false)
        {
            string updatedByColumn = GetCurrentStatusUserColumn();
            string updatedByJoin = updatedByColumn == null
                ? "LEFT JOIN Users ubu ON 1 = 0"
                : "LEFT JOIN Users ubu ON ubu.UserId = cs.[" + updatedByColumn + "]";

            string columns = listOnly
                ? "ei.EmpId AS employee_id, ei.EmpCardNo AS card_no, ei.EmpName AS name"
                : @"
                    -- Basic / current position
                    ei.EmpId AS employee_id, ei.EmpCardNo AS card_no, ei.EmpProximityNo AS proximity_no,
                    ei.EmpName AS name, ei.EmpNameBn AS name_bn,
                    dsg.DsgName AS designation, dsg.DsgNameBn AS designation_bn,
                    dpt.DptName AS department, dpt.DptNameBn AS department_bn,
                    unt.UnitName AS unit_name, grp.GName AS group_name, grd.GrdName AS grade_name, sft.SftName AS shift_name,
                    com.CompanyName AS company_name, com.CompanyNameBangla AS company_name_bn,
                    com.Address AS company_address, com.AddressBangla AS company_address_bn,
                    CONVERT(VARCHAR(20), ei.EmpJoiningDate, 106) AS joining_date,
                    CONVERT(VARCHAR(20), GETDATE(), 106) AS date,

                    -- Salary / increment
                    cs.EmpPresentSalary AS present_salary, cs.PreEmpSalary AS previous_salary,
                    cs.BasicSalary AS basic_salary, cs.PreBasicSalary AS previous_basic_salary,
                    cs.HouseRent AS house_rent, cs.MedicalAllownce AS medical_allowance,
                    cs.FoodAllownce AS food_allowance, cs.ConvenceAllownce AS conveyance_allowance,
                    cs.OthersAllownce AS others_allowance,
                    cs.IncrementAmount AS increment_amount, cs.PreIncrementAmount AS previous_increment_amount,
                    cs.EffectiveMonth AS increment_month,
                    CONVERT(VARCHAR(20), cs.DateofUpdate, 106) AS update_date,
                    cs.OrderRefNo AS order_ref_no, CONVERT(VARCHAR(20), cs.OrderRefDate, 106) AS order_ref_date,
                    cs.Remarks AS status_remarks,

                    -- Previous position (promotion / transfer letters)
                    pdpt.DptName AS previous_department, pdpt.DptNameBn AS previous_department_bn,
                    pdsg.DsgName AS previous_designation, pdsg.DsgNameBn AS previous_designation_bn,
                    pgrd.GrdName AS previous_grade,

                    -- User who saved the current status row
                    CASE WHEN ISNULL(ub.EmpName, '') <> '' THEN ub.EmpName
                         ELSE LTRIM(RTRIM(ISNULL(ubu.FirstName, '') + ' ' + ISNULL(ubu.LastName, ''))) END AS updated_by_name,
                    ubdsg.DsgName AS updated_by_designation, ubdpt.DptName AS updated_by_department,

                    -- Personal
                    pep.FatherName AS father_name, pep.FatherNameBn AS father_name_bn,
                    pep.MotherName AS mother_name, pep.MotherNameBN AS mother_name_bn,
                    pep.HusbandOrWifeName AS spouse_name,
                    CONVERT(VARCHAR(20), pep.DateOfBirth, 106) AS date_of_birth,
                    pep.Sex AS gender, pep.BloodGroup AS blood_group, pep.MaritialStatus AS marital_status,
                    pep.Nationality AS nationality, pep.NationIDCardNo AS nid_no, rlg.RName AS religion,
                    qlf.QName AS last_qualification, pep.NoOfExperience AS total_experience,
                    ea.MobileNo AS mobile_no, ea.Email AS email,

                    -- Address
                    ea.PreVillage AS present_village, ea.PrePO AS present_post_office,
                    prth.ThaName AS present_thana, prds.DstName AS present_district,
                    ea.PerVillage AS permanent_village, ea.PerPO AS permanent_post_office,
                    peth.ThaName AS permanent_thana, peds.DstName AS permanent_district,
                    STUFF(ISNULL(', ' + NULLIF(ea.PreVillage, ''), '') + ISNULL(', ' + NULLIF(ea.PrePO, ''), '')
                        + ISNULL(', ' + NULLIF(prth.ThaName, ''), '') + ISNULL(', ' + NULLIF(prds.DstName, ''), ''), 1, 2, '') AS present_address,
                    STUFF(ISNULL(', ' + NULLIF(ea.PerVillage, ''), '') + ISNULL(', ' + NULLIF(ea.PerPO, ''), '')
                        + ISNULL(', ' + NULLIF(peth.ThaName, ''), '') + ISNULL(', ' + NULLIF(peds.DstName, ''), ''), 1, 2, '') AS permanent_address,

                    -- Education (latest + full list)
                    edu.Degree AS last_degree, edu.Institute AS last_institute,
                    CAST(edu.[Year] AS NVARCHAR(20)) AS last_passing_year, CAST(edu.Result AS NVARCHAR(50)) AS last_result,
                    STUFF((SELECT '; ' + ISNULL(e.Degree, '') + ISNULL(', ' + e.Institute, '')
                                 + ISNULL(' (' + CAST(e.[Year] AS NVARCHAR(20)) + ')', '')
                                 + ISNULL(' - ' + CAST(e.Result AS NVARCHAR(50)), '')
                           FROM Personnel_EmpEducation e WHERE e.EmpId = ei.EmpId ORDER BY e.SN
                           FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS education_list,

                    -- Experience (latest + full list)
                    exp1.CompanyName AS last_company, exp1.Designation AS last_company_designation,
                    CAST(exp1.YearOfExp AS NVARCHAR(20)) AS last_company_years,
                    STUFF((SELECT '; ' + ISNULL(x.Designation, '') + ISNULL(', ' + x.CompanyName, '')
                                 + ISNULL(' (' + CAST(x.YearOfExp AS NVARCHAR(20)) + ' yrs)', '')
                           FROM Personnel_EmpExperience x WHERE x.EmpId = ei.EmpId ORDER BY x.SN
                           FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS experience_list,

                    -- Separation (termination / resignation letters)
                    sst.EmpStatusName AS separation_type, CONVERT(VARCHAR(20), sep.EffectiveDate, 106) AS separation_date,
                    sep.Remarks AS separation_remarks";

            string heavyJoins = listOnly ? "" : @"
                LEFT JOIN HRD_Department pdpt ON cs.PreDptId = pdpt.DptId
                LEFT JOIN HRD_Designation pdsg ON cs.PreDsgId = pdsg.DsgId
                LEFT JOIN HRD_Grade pgrd ON cs.PreGrdId = pgrd.GrdId
                " + updatedByJoin + @"
                LEFT JOIN Personnel_EmployeeInfo ub ON ub.EmpId = ubu.ReferenceID
                LEFT JOIN Personnel_EmpCurrentStatus ubcs ON ubcs.EmpId = ub.EmpId AND ubcs.IsActive = 1
                LEFT JOIN HRD_Designation ubdsg ON ubcs.DsgId = ubdsg.DsgId
                LEFT JOIN HRD_Department ubdpt ON ubcs.DptId = ubdpt.DptId
                OUTER APPLY (SELECT TOP 1 * FROM Personnel_EmpPersonnal p WHERE p.EmpId = ei.EmpId) pep
                LEFT JOIN HRD_Religion rlg ON pep.RId = rlg.RId
                LEFT JOIN HRD_Qualification qlf ON TRY_CONVERT(INT, pep.LastEdQualification) = qlf.QId
                OUTER APPLY (SELECT TOP 1 * FROM Personnel_EmpAddress a WHERE a.EmpId = ei.EmpId) ea
                LEFT JOIN HRDThanaInfo prth ON ea.PreThanaId = prth.ThaId
                LEFT JOIN HRD_District prds ON ea.PreCity = prds.DstId
                LEFT JOIN HRDThanaInfo peth ON ea.PerThanaId = peth.ThaId
                LEFT JOIN HRD_District peds ON ea.PerCity = peds.DstId
                OUTER APPLY (SELECT TOP 1 * FROM Personnel_EmpEducation e WHERE e.EmpId = ei.EmpId ORDER BY e.SN DESC) edu
                OUTER APPLY (SELECT TOP 1 * FROM Personnel_EmpExperience x WHERE x.EmpId = ei.EmpId ORDER BY x.SN DESC) exp1
                OUTER APPLY (SELECT TOP 1 * FROM Personnel_EmpSeparation s WHERE s.EmpId = ei.EmpId
                             AND s.EffectiveDate >= ei.EmpJoiningDate -- ignore separations from before a rejoin
                             ORDER BY s.EmpSeparationId DESC) sep
                LEFT JOIN HRD_EmpStatus sst ON CAST(sst.EmpStatus AS VARCHAR(10)) = sep.SeparationType";

            string sql = @"SELECT " + (schemaOnly ? "TOP 0 " : "") + columns + @"
                FROM Personnel_EmployeeInfo ei
                INNER JOIN Personnel_EmpCurrentStatus cs ON ei.EmpId = cs.EmpId AND cs.IsActive = 1
                INNER JOIN HRD_Department dpt ON cs.DptId = dpt.DptId
                INNER JOIN HRD_Shift sft ON cs.SftId = sft.SftId
                INNER JOIN HRD_CompanyInfo com ON cs.CompanyId = com.CompanyId
                LEFT JOIN HRD_Designation dsg ON cs.DsgId = dsg.DsgId
                LEFT JOIN HRD_Group grp ON cs.GId = grp.GId
                LEFT JOIN HRD_Grade grd ON cs.GrdId = grd.GrdId
                LEFT JOIN HRDUnits unt ON cs.UnitId = unt.UnitId" + heavyJoins + @"
                WHERE cs.CompanyId = '" + CompanyId + "' AND cs.EmpStatus IN ('1','8')";

            if (!string.IsNullOrWhiteSpace(dptId)) sql += " AND cs.DptId = '" + SqlSafe(dptId) + "'";
            if (!string.IsNullOrWhiteSpace(dsgId)) sql += " AND cs.DsgId = '" + SqlSafe(dsgId) + "'";
            if (!string.IsNullOrWhiteSpace(unitId)) sql += " AND cs.UnitId = '" + SqlSafe(unitId) + "'";
            if (!string.IsNullOrWhiteSpace(empId)) sql += " AND ei.EmpId = '" + SqlSafe(empId) + "'";
            sql += " ORDER BY dpt.DptName, ei.EmpCardNo";

            return CRUD.ExecuteReturnDataTable(sql) ?? new DataTable();
        }

        // Personnel_EmpCurrentStatus is written by stored procedures that are not in this
        // project, so the column holding the saving user is looked up once at runtime.
        private static string _currentStatusUserColumn;
        private static bool _currentStatusUserColumnChecked;

        private static string GetCurrentStatusUserColumn()
        {
            if (_currentStatusUserColumnChecked) return _currentStatusUserColumn;

            const string sql = @"SELECT TOP 1 c.name FROM sys.columns c
                WHERE c.object_id = OBJECT_ID('dbo.Personnel_EmpCurrentStatus')
                  AND c.name IN ('UpdatedBy','UserId','CreatedBy','EntryBy','EntryUserId')
                ORDER BY CASE c.name WHEN 'UpdatedBy' THEN 1 WHEN 'UserId' THEN 2 WHEN 'CreatedBy' THEN 3 ELSE 4 END";
            DataTable dt = CRUD.ExecuteReturnDataTable(sql);
            _currentStatusUserColumn = dt != null && dt.Rows.Count > 0 ? dt.Rows[0][0].ToString() : null;
            _currentStatusUserColumnChecked = true;
            return _currentStatusUserColumn;
        }

        private DataTable GetSelectedEmployees()
        {
            return GetEmployees(ddlDepartment.SelectedValue, ddlDesignation.SelectedValue, ddlUnit.SelectedValue, ddlEmployee.SelectedValue);
        }

        // ---------------- Rendering ----------------

        private static readonly Regex TokenWithMarkup = new Regex(@"\{\{([\s\S]*?)\}\}", RegexOptions.Compiled);
        private static readonly Regex HtmlTag = new Regex(@"<[^>]+>", RegexOptions.Compiled);

        private static string RenderEmployeeTemplate(string template, DataRow employee)
        {
            var safeFieldMap = TokenEngine.BuildFieldMap(employee)
                .ToDictionary(pair => pair.Key, pair => HttpUtility.HtmlEncode(pair.Value));

            // Formatting a token in the editor can split it into several spans
            // ({{<span>name</span>}}). Strip that markup so the token still merges.
            string normalized = TokenWithMarkup.Replace(template ?? string.Empty,
                m => "{{" + HtmlTag.Replace(m.Groups[1].Value, string.Empty) + "}}");

            string merged = TokenEngine.Merge(normalized, safeFieldMap);
            // Legacy templates may be plain text. Editor templates are HTML,
            // where formatting newlines must never be converted to <br/> tags.
            if (!Regex.IsMatch(merged, @"<[a-z][^>]*>", RegexOptions.IgnoreCase))
                merged = merged.Replace("\r\n", "<br/>").Replace("\n", "<br/>");
            return ExtractDocumentBody(merged);
        }

        // Old templates (DevExpress) are complete HTML documents. Preview/PDF only take its
        // body, while keeping its embedded styles.
        private static string ExtractDocumentBody(string html)
        {
            if (string.IsNullOrWhiteSpace(html)) return string.Empty;

            string styles = string.Concat(Regex.Matches(html, @"<style\b[^>]*>[\s\S]*?</style>", RegexOptions.IgnoreCase)
                .Cast<Match>()
                .Select(match => match.Value));
            Match body = Regex.Match(html, @"<body\b[^>]*>([\s\S]*?)</body>", RegexOptions.IgnoreCase);
            return styles + (body.Success ? body.Groups[1].Value : html);
        }

        private static string BuildPdfHtml(string content)
        {
            const string printCss = @"<style>
                @page { size: A4; margin: 12mm 15mm; }
                html,body { margin:0; padding:0; color:#172b4d; font-family:Arial,'Noto Sans Bengali',sans-serif; font-size:12pt; line-height:1.35; }
                .report-pdf-page { page-break-after:always; break-after:page; }
                .report-pdf-page:last-child { page-break-after:auto; break-after:auto; }
                p { margin:0 0 7px; line-height:1.35; }
                h1,h2,h3 { margin:0 0 10px; line-height:1.2; }
                table { border-collapse:collapse; margin:6px 0; page-break-inside:auto; break-inside:auto; max-width:100%; }
                tr { page-break-inside:avoid; break-inside:avoid; }
                td,th { vertical-align:top; }
                img { max-width:100% !important; max-height:none !important; height:auto; object-fit:contain; }
            </style>";
            return "<!DOCTYPE html><html><head><meta charset='utf-8' />" + printCss + "</head><body>" + content + "</body></html>";
        }

        // Fallback when the PDF API is down: DevExpress RichEdit converts the HTML in-process.
        // Every employee gets its own section, and each section starts on a new A4 page.
        private static byte[] GeneratePdfLocally(IList<string> pages)
        {
            using (var server = new DevExpress.XtraRichEdit.RichEditDocumentServer())
            using (var ms = new MemoryStream())
            {
                var doc = server.Document;
                doc.Unit = DevExpress.Office.DocumentUnit.Millimeter;
                for (int i = 0; i < pages.Count; i++)
                {
                    if (i > 0) doc.AppendSection();
                    doc.AppendHtmlText("<html><head><meta charset='utf-8' /></head><body style=\"font-family:Arial,'Noto Sans Bengali',sans-serif;font-size:12pt;\">"
                        + pages[i] + "</body></html>");
                }

                foreach (var section in doc.Sections)
                {
                    section.Page.PaperKind = DevExpress.Drawing.Printing.DXPaperKind.A4;
                    section.Margins.Top = 12; section.Margins.Bottom = 12;
                    section.Margins.Left = 15; section.Margins.Right = 15;
                }

                server.ExportToPdf(ms);
                return ms.ToArray();
            }
        }

        // PDF service URL can be overridden with <add key="PdfApiUrl" value="..."/> in Web.config.
        private static byte[] GeneratePdfFromApi(string html, string fileName)
        {
            string apiUrl = ConfigurationManager.AppSettings["PdfApiUrl"];
            if (string.IsNullOrWhiteSpace(apiUrl)) apiUrl = DefaultPdfApiUrl;

            ServicePointManager.SecurityProtocol |= SecurityProtocolType.Tls12;
            string json = JsonConvert.SerializeObject(new { Html = html, FileName = fileName });

            var request = (HttpWebRequest)WebRequest.Create(apiUrl);
            request.Method = "POST";
            request.ContentType = "application/json; charset=utf-8";
            request.Timeout = 300000;

            byte[] payload = Encoding.UTF8.GetBytes(json);
            request.ContentLength = payload.Length;
            using (Stream stream = request.GetRequestStream())
                stream.Write(payload, 0, payload.Length);

            using (var response = (HttpWebResponse)request.GetResponse())
            using (Stream responseStream = response.GetResponseStream())
            using (var ms = new MemoryStream())
            {
                responseStream.CopyTo(ms);
                return ms.ToArray();
            }
        }

        // ---------------- Helpers ----------------

        private void ShowMessage(string text, bool success)
        {
            litMessage.Text = "<div class='rb-alert " + (success ? "rb-alert-ok" : "rb-alert-err") + "'>" + HttpUtility.HtmlEncode(text) + "</div>";
        }

        private static string SafeFileName(string value)
        {
            string name = Regex.Replace(value ?? string.Empty, @"[^\w\-]", "");
            return name.Length == 0 ? "Employee" : name;
        }

        private static string SqlSafe(string value) => (value ?? string.Empty).Replace("'", "''");
    }
}
