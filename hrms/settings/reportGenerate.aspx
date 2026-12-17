<%@ Page Title="Letter Template" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="reportGenerate.aspx.cs" Inherits="SigmaERP.hrms.settings.reportGenerate" ValidateRequest="false" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Noto+Sans+Bengali:wght@400;500;600;700&display=swap" rel="stylesheet" />
    <%-- TinyMCE 6.8.5 is MIT licensed: free, no API key, no license banner. --%>
    <script src="https://cdn.jsdelivr.net/npm/tinymce@6.8.5/tinymce.min.js" referrerpolicy="origin"></script>
    <style>
        :root {
            --rb-navy: #102a43;
            --rb-blue: #1463d9;
            --rb-sky: #eef5ff;
            --rb-line: #dce6f3;
            --rb-ink: #172b4d;
            --rb-muted: #6b7b93
        }

        .report-builder {
            font-family: Inter,'Noto Sans Bengali',sans-serif;
            color: var(--rb-ink);
            max-width: 1600px;
            margin: 20px auto 34px;
            padding: 0 18px
        }

        .rb-top {
            background: linear-gradient(120deg,#0d2544,#1769e5);
            border-radius: 18px;
            padding: 22px 26px;
            color: #fff;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 13px 30px #12335a2e
        }

        .rb-eyebrow {
            font-size: 11px;
            letter-spacing: 1.6px;
            text-transform: uppercase;
            opacity: .7;
            font-weight: 700
        }

        .rb-top h2 {
            font-size: 25px;
            margin: 5px 0 0;
            font-weight: 800
        }

        .rb-top p {
            margin: 4px 0 0;
            opacity: .76;
            font-size: 13px
        }

        .rb-status {
            background: #ffffff1c;
            border: 1px solid #ffffff35;
            border-radius: 10px;
            padding: 9px 12px;
            font-size: 12px
        }

            .rb-status i {
                display: inline-block;
                width: 7px;
                height: 7px;
                border-radius: 50%;
                background: #63e6be;
                margin-right: 6px
            }

        .rb-filter-card {
            background: #fff;
            border: 1px solid var(--rb-line);
            border-radius: 16px;
            margin: 18px 0;
            padding: 18px 20px;
            box-shadow: 0 4px 16px #1c4f8510
        }

        .rb-card-title {
            font-weight: 800;
            font-size: 14px
        }

        .rb-card-note {
            color: var(--rb-muted);
            font-size: 12px;
            margin-top: 3px
        }

        .rb-filters {
            display: grid;
            grid-template-columns: 1.25fr repeat(4,1fr);
            gap: 12px;
            margin-top: 15px
        }

        .rb-field label {
            font-size: 11px;
            color: var(--rb-muted);
            display: block;
            font-weight: 700;
            margin: 0 0 6px
        }

        .rb-field select, .rb-field input {
            border: 1px solid var(--rb-line);
            border-radius: 8px;
            width: 100%;
            height: 38px;
            padding: 0 10px;
            background: #fbfdff;
            outline: none;
            color: var(--rb-ink)
        }

            .rb-field select:focus, .rb-field input:focus {
                border-color: #4b91ef;
                box-shadow: 0 0 0 3px #dbeafe
            }

        .rb-workspace {
            display: grid;
            grid-template-columns: 270px minmax(0,1fr);
            gap: 18px;
            align-items: start
        }

        .rb-sidebar {
            background: #fff;
            border: 1px solid var(--rb-line);
            border-radius: 16px;
            position: sticky;
            top: 12px;
            overflow: hidden
        }

        .rb-side-head {
            padding: 17px 17px 12px;
            border-bottom: 1px solid #edf2f7
        }

            .rb-side-head strong {
                font-size: 14px;
                display: block
            }

            .rb-side-head span {
                font-size: 11px;
                color: var(--rb-muted)
            }

        .rb-search {
            position: relative;
            margin: 12px 15px
        }

            .rb-search input {
                box-sizing: border-box;
                width: 100%;
                padding: 9px 11px;
                border: 1px solid var(--rb-line);
                border-radius: 8px;
                outline: none;
                font-size: 12px
            }

        .rb-token-list {
            max-height: calc(100vh - 330px);
            min-height: 350px;
            overflow-y: auto;
            padding: 2px 11px 13px
        }

        .rb-token {
            display: flex;
            align-items: center;
            gap: 9px;
            width: 100%;
            box-sizing: border-box;
            text-align: left;
            border: 1px solid #e5edf7;
            border-radius: 9px;
            background: #fff;
            margin: 6px 0;
            padding: 9px 8px;
            cursor: pointer;
            user-select: none;
            transition: background .16s, border-color .16s, transform .16s, box-shadow .16s
        }

            .rb-token:hover {
                background: #f1f7ff;
                border-color: #9bc4fa;
                box-shadow: 0 3px 9px #2563eb14;
                transform: translateX(2px)
            }

            .rb-token:active {
                transform: translateX(1px) scale(.99)
            }

        .rb-token-icon {
            width: 27px;
            height: 27px;
            display: grid;
            place-items: center;
            border-radius: 7px;
            background: #e7f0ff;
            color: #1463d9;
            font-size: 13px;
            font-weight: 800
        }

        .rb-token-name {
            font-size: 12px;
            font-weight: 700;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap
        }

        .rb-token-key {
            font-size: 10px;
            color: #3971b8;
            margin-top: 2px;
            font-family: Consolas,'Courier New',monospace
        }

        .rb-editor-card {
            background: #fff;
            border: 1px solid var(--rb-line);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 6px 18px #1d4e8911
        }

        .rb-editor-head {
            padding: 17px 20px;
            border-bottom: 1px solid #edf2f7;
            display: flex;
            align-items: center;
            gap: 13px
        }

            .rb-editor-head label {
                font-size: 11px;
                color: var(--rb-muted);
                font-weight: 700;
                white-space: nowrap
            }

        .rb-template-name {
            width: 300px;
            border: 1px solid var(--rb-line);
            border-radius: 8px;
            padding: 9px 11px;
            outline: none;
            font-weight: 600
        }

        .rb-insert-tools {
            margin-left: auto;
            display: flex;
            gap: 7px
        }

        .rb-lite-btn {
            border: 1px solid var(--rb-line);
            background: #fff;
            border-radius: 7px;
            padding: 8px 10px;
            color: #39526f;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer
        }

            .rb-lite-btn:hover {
                background: var(--rb-sky);
                color: var(--rb-blue)
            }

        .rb-canvas-wrap {
            padding: 20px;
            background: #f5f8fc
        }

        .rb-canvas-wrap .tox-tinymce {
            border: 1px solid var(--rb-line);
            border-radius: 12px
        }

        .rb-token[draggable="true"] {
            cursor: grab
        }


        .rb-drop-hint {
            padding: 9px 13px;
            background: #eaf3ff;
            border: 1px dashed #86b8f7;
            border-radius: 8px;
            font-size: 12px;
            color: #2763ad;
            margin-bottom: 12px
        }

            .rb-drop-hint b {
                font-weight: 800
            }

        .rb-actions {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 16px 20px;
            border-top: 1px solid #edf2f7;
            background: #fff
        }

            .rb-actions .rb-action-note {
                font-size: 11px;
                color: var(--rb-muted);
                margin-right: auto
            }

        .rb-button {
            border: 0;
            border-radius: 8px;
            padding: 10px 15px;
            font-weight: 700;
            font-size: 12px;
            cursor: pointer
        }

        .rb-preview {
            background: #eef4fb;
            color: #31516f
        }

        .rb-save {
            background: #1664d9;
            color: #fff;
            box-shadow: 0 5px 12px #1664d94a
        }

        .rb-download {
            background: #102a43;
            color: #fff
        }

        .rb-message {
            padding: 0 2px
        }

        .rb-preview-modal { position:fixed; inset:0; z-index:10050; display:flex; flex-direction:column; background:#f1f5f9; overflow:hidden }
        .rb-preview-modal-head { display:flex; align-items:center; gap:12px; padding:14px 18px; background:#fff; border-bottom:1px solid var(--rb-line) }
        .rb-preview-modal-head strong { font-size:14px }
        .rb-preview-modal-head span { color:var(--rb-muted); font-size:12px; margin-right:auto }
        .rb-preview-close { color:#39526f; text-decoration:none; font-weight:700; font-size:12px }
        .rb-preview-pages { flex:1; overflow:auto; padding:24px; }
        .rb-a4-page { width:210mm; min-height:297mm; box-sizing:border-box; margin:0 auto 22px; padding:12mm 15mm; background:#fff; box-shadow:0 4px 18px #102a4330; color:#172b4d; page-break-after:always; line-height:1.35 }
        .rb-a4-page p { margin:0 0 7px; line-height:1.35 }
        .rb-a4-page h1, .rb-a4-page h2, .rb-a4-page h3 { margin:0 0 10px; line-height:1.2 }
        .rb-a4-page table {  margin: -7px 0 6px 0; border-collapse:collapse; page-break-inside:auto }
        .rb-a4-page tr { page-break-after:auto }
        .rb-a4-page td, .rb-a4-page th { vertical-align:top }
        /* Preserve editor image size and side alignment; only stop overflow. */
        .rb-a4-page img { max-width:100% !important; max-height:none !important; height:auto; object-fit:contain }
        .rb-a4-page:last-child { page-break-after:auto }
        @media print { @page { size:A4; margin:12mm 15mm } body * { visibility:hidden } .rb-preview-modal, .rb-preview-modal * { visibility:visible } .rb-preview-modal { position:absolute; inset:0; border:0 } .rb-preview-modal-head { display:none } .rb-preview-pages { max-height:none; overflow:visible; padding:0 } .rb-a4-page { box-shadow:none; margin:0; width:auto; min-height:0; padding:0; page-break-after:always }  }

        .rb-empty {
            padding: 18px 8px;
            text-align: center;
            color: #93a2b5;
            font-size: 12px
        }

        @media(max-width:900px) {
            .rb-workspace {
                grid-template-columns: 1fr
            }

            .rb-sidebar {
                position: static
            }

            .rb-token-list {
                max-height: 240px;
                min-height: 0
            }

            .rb-filters {
                grid-template-columns: 1fr 1fr
            }

            .rb-editor-head {
                flex-wrap: wrap
            }

            .rb-insert-tools {
                margin-left: 0
            }

            .rb-template-name {
                width: 100%
            }
        }

        @media(max-width:580px) {
            .rb-top {
                align-items: flex-start
            }

            .rb-status {
                display: none
            }

            .rb-filters {
                grid-template-columns: 1fr
            }

            .rb-actions {
                flex-wrap: wrap
            }

                .rb-actions .rb-action-note {
                    width: 100%
                }
        }

        /* Letter type + an UpdatePanel that holds the 4 optional filters */
        .rb-filters {
            grid-template-columns: 1.25fr 4fr
        }

        .rb-filter-group {
            display: grid;
            grid-template-columns: repeat(4,1fr);
            gap: 12px
        }

        .rb-alert {
            margin: 14px 0 0;
            padding: 11px 14px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 600
        }

        .rb-alert-ok {
            background: #e8f7ef;
            border: 1px solid #b6e4c9;
            color: #146c43
        }

        .rb-alert-err {
            background: #fdecec;
            border: 1px solid #f5c2c2;
            color: #b42318
        }

        .rb-template-field {
            display: flex;
            align-items: center;
            gap: 10px
        }

        .rb-loading {
            font-size: 11px;
            color: var(--rb-blue);
            font-weight: 600
        }

        .rb-preview-close {
            border: 0;
            background: none;
            cursor: pointer
        }

        /* Searchable dropdowns (Select2) styled like the other filter fields */
        .rb-field .select2-container {
            width: 100% !important
        }

        .rb-field .select2-container .select2-selection--single {
            height: 38px;
            border: 1px solid var(--rb-line);
            border-radius: 8px;
            background: #fbfdff;
            outline: none
        }

        .rb-field .select2-container .select2-selection--single .select2-selection__rendered {
            line-height: 36px;
            padding-left: 10px;
            padding-right: 28px;
            color: var(--rb-ink);
            font-size: 13px
        }

        .rb-field .select2-container .select2-selection--single .select2-selection__arrow {
            height: 36px
        }

        .rb-field .select2-container--focus .select2-selection--single,
        .rb-field .select2-container--open .select2-selection--single {
            border-color: #4b91ef;
            box-shadow: 0 0 0 3px #dbeafe
        }

        .rb-select2-drop {
            border-color: #9bc4fa !important;
            border-radius: 8px !important;
            overflow: hidden;
            font-size: 13px
        }

        .rb-select2-drop .select2-search__field {
            border: 1px solid var(--rb-line) !important;
            border-radius: 6px;
            padding: 6px 8px !important;
            outline: none
        }

        .rb-select2-drop .select2-results__option--highlighted {
            background: var(--rb-blue) !important
        }

        @media(max-width:1100px) {
            .rb-filters {
                grid-template-columns: 1fr
            }

            .rb-filter-group {
                grid-template-columns: 1fr 1fr
            }
        }

        @media(max-width:580px) {
            .rb-filter-group {
                grid-template-columns: 1fr
            }
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager runat="server" ID="scr1" />
    <main class="report-builder">
        <header class="rb-top">
            <div>
                <div class="rb-eyebrow">Personnel</div>
                <h2>Letter Template</h2>
                <p>Design a letter once, then preview or download it for one employee or a whole group.</p>
            </div>
            <div class="rb-status"><i></i>One template per letter type</div>
        </header>

        <section class="rb-filter-card">
            <div class="rb-card-title">Letter &amp; Employees</div>
            <div class="rb-card-note">Pick a letter type to load its template. Leave a filter on "All" to include everyone.</div>
            <div class="rb-filters">
                <div class="rb-field">
                    <label>Letter Type</label>
                    <%-- Full postback: changing the letter type reloads the editor document. --%>
                    <asp:DropDownList ID="ddlLetterType" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlLetterType_SelectedIndexChanged">
                        <asp:ListItem Text="Promotion Letter" Value="Promotion" />
                        <asp:ListItem Text="Appointment Letter" Value="Appointment" />
                        <asp:ListItem Text="Dismissal Letter" Value="Dismissal" />
                        <asp:ListItem Text="Lady Worker Night Duty Bill" Value="NightDutyBill" />
                        <asp:ListItem Text="Custom Letter" Value="Custom" />
                    </asp:DropDownList>
                </div>
                <%-- Partial postback: the filters cascade without touching the editor. --%>
                <asp:UpdatePanel ID="upFilters" runat="server" UpdateMode="Conditional">
                    <ContentTemplate>
                        <div class="rb-filter-group">
                            <div class="rb-field">
                                <label>Department</label>
                                <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="rb-searchable" data-placeholder="Search department..." AutoPostBack="true" OnSelectedIndexChanged="ddlDepartment_SelectedIndexChanged" />
                            </div>
                            <div class="rb-field">
                                <label>Designation</label>
                                <asp:DropDownList ID="ddlDesignation" runat="server" CssClass="rb-searchable" data-placeholder="Search designation..." AutoPostBack="true" OnSelectedIndexChanged="ddlDesignation_SelectedIndexChanged" />
                            </div>
                            <div class="rb-field">
                                <label>Unit</label>
                                <asp:DropDownList ID="ddlUnit" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlUnit_SelectedIndexChanged" />
                            </div>
                            <div class="rb-field">
                                <label>Specific Employee
                                    <asp:UpdateProgress ID="upFiltersProgress" runat="server" AssociatedUpdatePanelID="upFilters" DisplayAfter="150">
                                        <ProgressTemplate><span class="rb-loading">Loading...</span></ProgressTemplate>
                                    </asp:UpdateProgress>
                                </label>
                                <asp:DropDownList ID="ddlEmployee" runat="server" CssClass="rb-searchable" data-placeholder="Search by card no or name..." />
                            </div>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
            <div class="rb-message">
                <asp:Literal ID="litMessage" runat="server" />
            </div>
        </section>
        <div class="rb-workspace">
            <aside class="rb-sidebar">
                <div class="rb-side-head"><strong>Data Fields</strong><span>Drag a field into the editor or click to insert it.</span></div>
                <div class="rb-search">
                    <input id="fieldSearch" type="search" placeholder="Search fields..." autocomplete="off" /></div>
                <div class="rb-token-list" id="tokenList" data-fields="<%: AvailableFieldsJson %>"></div>
            </aside>
            <section class="rb-editor-card">
                <div class="rb-editor-head">
                    <div class="rb-template-field">
                        <label for="<%= txtTemplateName.ClientID %>">Letter Template Name</label>
                        <asp:TextBox ID="txtTemplateName" runat="server" CssClass="rb-template-name" MaxLength="250" placeholder="e.g. Promotion Letter (Bangla)" /></div>
                    <div class="rb-insert-tools">
                        <button type="button" class="rb-lite-btn" id="addTitle">Add Title</button>
                        <button type="button" class="rb-lite-btn" id="addLogo">Insert Logo</button></div>
                </div>
                <div class="rb-canvas-wrap">
                    <%-- Free TinyMCE editor. The textarea has no name, so the raw HTML is never posted;
                         the HTML travels Base64-encoded in hfTemplateHtml (no "potentially dangerous Request.Form" error). --%>
                    <textarea id="templateEditor" style="visibility:hidden;height:720px"></textarea>
                    <asp:HiddenField ID="hfTemplateHtml" runat="server" ClientIDMode="Static" /></div>
                <div class="rb-actions"><span class="rb-action-note">Save your changes before downloading the PDF.</span>
                    <asp:Button ID="btnPreview" runat="server" Text="Preview" OnClick="btnPreview_Click" CssClass="rb-button rb-preview" OnClientClick="return syncEditor();" /><asp:Button ID="btnSaveTemplate" runat="server" Text="Submit / Save" OnClick="btnSaveTemplate_Click" CssClass="rb-button rb-save" OnClientClick="return syncEditor();" /><asp:Button ID="btnGeneratePdf" runat="server" Text="Download PDF" OnClick="btnGeneratePdf_Click" CssClass="rb-button rb-download" OnClientClick="return syncEditor();" /></div>
            </section>
        </div>
        <asp:Panel ID="pnlPreview" runat="server" CssClass="rb-preview-modal" Visible="false">
            <div class="rb-preview-modal-head"><strong>Print Preview</strong><span><asp:Literal ID="litPreviewSummary" runat="server" /></span><button type="button" class="rb-preview-close" id="closePreview">Close preview</button><button type="button" class="rb-lite-btn" onclick="window.print()">Print</button></div>
            <div class="rb-preview-pages"><asp:Literal ID="litPreviewPages" runat="server" /></div>
        </asp:Panel>
    </main>
    <script>
        (function () {
            var list = document.getElementById('tokenList'), search = document.getElementById('fieldSearch');
            var fields = [];
            try { fields = JSON.parse(list.getAttribute('data-fields') || '[]'); } catch (e) { fields = []; }

            function label(v) { return v.replace(/_/g, ' ').replace(/\b\w/g, function (c) { return c.toUpperCase(); }); }
            // ---------------- Editor (TinyMCE 6, MIT licence, free) ----------------
            var hidden = document.getElementById('hfTemplateHtml');
            function toBase64(s) { return btoa(unescape(encodeURIComponent(s || ''))); }
            function fromBase64(s) { try { return s ? decodeURIComponent(escape(atob(s))) : ''; } catch (e) { return ''; } }
            function editor() { return window.tinymce ? tinymce.get('templateEditor') : null; }
            function insertText(text) { var ed = editor(); if (ed) { ed.focus(); ed.insertContent(ed.dom.encode(text)); } }
            function insertHtml(html) { var ed = editor(); if (ed) { ed.focus(); ed.insertContent(html); } }

            // Paragraph spacing (gap after a line) presets for the "Spacing" button.
            var spacing = [['None', '0px'], ['Small', '4px'], ['Normal', '7px'], ['Medium', '12px'], ['Large', '20px'], ['Extra large', '32px']];
            var blockSelector = 'p,h1,h2,h3,h4,h5,h6,li,div,td,th,blockquote';
            var spacingFormats = {};
            spacing.forEach(function (s, i) {
                spacingFormats['gapafter' + i] = { selector: blockSelector, styles: { 'margin-bottom': s[1] } };
                spacingFormats['gapbefore' + i] = { selector: blockSelector, styles: { 'margin-top': s[1] } };
            });

            // Same look as the A4 preview/PDF so what you see is what prints.
            var pageCss =
                "html{background:#e9eef5;padding:18px 0}" +
                "body{box-sizing:border-box;width:210mm;min-height:297mm;margin:0 auto;padding:12mm 15mm;background:#fff;box-shadow:0 4px 18px #102a4330;" +
                "color:#172b4d;font-family:Arial,'Noto Sans Bengali',sans-serif;font-size:12pt;line-height:1.35}" +
                "p{margin:0 0 7px}h1,h2,h3{margin:0 0 10px;line-height:1.2}table{border-collapse:collapse}td,th{vertical-align:top}" +
                "img{max-width:100%;height:auto}.mce-pagebreak{border-top:2px dashed #86b8f7;width:100%;height:6px;margin:14px 0}" +
                "@media (max-width:900px){body{width:auto;min-height:0}}";

            function initEditor() {
                if (!window.tinymce) {
                    document.getElementById('templateEditor').style.visibility = 'visible';
                    document.getElementById('templateEditor').value = 'Editor could not load. Please check the internet connection and reload the page.';
                    return;
                }
                tinymce.init({
                    selector: '#templateEditor',
                    height: 720,
                    menubar: 'edit insert format table tools',
                    promotion: false,
                    branding: false,
                    plugins: 'advlist lists table image link code fullscreen pagebreak charmap searchreplace visualblocks wordcount',
                    toolbar: 'undo redo | blocks fontfamily fontsize | bold italic underline strikethrough forecolor backcolor | ' +
                        'alignleft aligncenter alignright alignjustify | lineheight spacing indent outdent | ' +
                        'bullist numlist | table image hr pagebreak | removeformat visualblocks code fullscreen',
                    toolbar_mode: 'wrap',
                    font_size_formats: '8pt 9pt 10pt 11pt 12pt 13pt 14pt 16pt 18pt 20pt 22pt 24pt 28pt 32pt 36pt 48pt',
                    line_height_formats: '1 1.15 1.25 1.35 1.5 1.75 2 2.5 3',
                    font_family_formats: "Arial=Arial,sans-serif;Noto Sans Bengali='Noto Sans Bengali',sans-serif;SolaimanLipi=SolaimanLipi,sans-serif;" +
                        "Kalpurush=Kalpurush,sans-serif;Nikosh=Nikosh,sans-serif;Times New Roman='Times New Roman',serif;Calibri=Calibri,sans-serif;" +
                        "Georgia=Georgia,serif;Verdana=Verdana,sans-serif;Courier New='Courier New',monospace",
                    content_css: 'https://fonts.googleapis.com/css2?family=Noto+Sans+Bengali:wght@400;500;600;700&display=swap',
                    content_style: pageCss,
                    formats: spacingFormats,
                    // Keep Bangla as real characters, keep image paths/data as they are.
                    entity_encoding: 'raw',
                    convert_urls: false,
                    // Templates saved by the old editor carry a <style> block inside the body.
                    valid_children: '+body[style]',
                    extended_valid_elements: 'style[type|media]',
                    table_default_styles: { 'border-collapse': 'collapse', 'width': '100%' },
                    image_advtab: true,
                    image_dimensions: true,
                    paste_data_images: true,
                    // Logos / pictures are stored inside the template (no upload folder needed).
                    file_picker_types: 'image',
                    file_picker_callback: function (callback) {
                        var input = document.createElement('input'); input.type = 'file'; input.accept = 'image/*';
                        input.onchange = function () {
                            var file = this.files[0]; if (!file) return;
                            var reader = new FileReader();
                            reader.onload = function () { callback(reader.result, { alt: file.name }); };
                            reader.readAsDataURL(file);
                        };
                        input.click();
                    },
                    images_upload_handler: function (blobInfo) {
                        return Promise.resolve('data:' + blobInfo.blob().type + ';base64,' + blobInfo.base64());
                    },
                    setup: function (ed) {
                        ed.ui.registry.addMenuButton('spacing', {
                            text: 'Spacing',
                            tooltip: 'Gap before / after the paragraph',
                            fetch: function (done) {
                                var items = [];
                                spacing.forEach(function (s, i) {
                                    items.push({ type: 'menuitem', text: 'Gap after: ' + s[0] + ' (' + s[1] + ')', onAction: function () { ed.formatter.apply('gapafter' + i); } });
                                });
                                items.push({ type: 'separator' });
                                spacing.forEach(function (s, i) {
                                    items.push({ type: 'menuitem', text: 'Gap before: ' + s[0] + ' (' + s[1] + ')', onAction: function () { ed.formatter.apply('gapbefore' + i); } });
                                });
                                items.push({ type: 'separator' });
                                items.push({ type: 'menuitem', text: 'Insert blank space (1 line)', onAction: function () { ed.insertContent('<p>&nbsp;</p>'); } });
                                items.push({ type: 'menuitem', text: 'Insert blank space (big)', onAction: function () { ed.insertContent('<div style="height:40px">&nbsp;</div>'); } });
                                done(items);
                            }
                        });
                        ed.on('init', function () { ed.setContent(fromBase64(hidden.value)); ed.undoManager.clear(); ed.setDirty(false); });
                    }
                });
            }

            fields.forEach(function (field) {
                var item = document.createElement('button'); item.type = 'button'; item.className = 'rb-token'; item.title = 'Insert {{' + field + '}}';
                var icon = document.createElement('span'); icon.className = 'rb-token-icon'; icon.textContent = '{ }';
                var text = document.createElement('span');
                var name = document.createElement('div'); name.className = 'rb-token-name'; name.textContent = label(field);
                var key = document.createElement('div'); key.className = 'rb-token-key'; key.textContent = '{{' + field + '}}';
                text.appendChild(name); text.appendChild(key); item.appendChild(icon); item.appendChild(text);
                item.onclick = function () { insertText('{{' + field + '}}'); };
                item.draggable = true;
                item.ondragstart = function (e) { e.dataTransfer.setData('text/plain', '{{' + field + '}}'); };
                list.appendChild(item);
            });
            if (!fields.length) list.innerHTML = '<div class="rb-empty">No fields found.</div>';

            search.addEventListener('input', function () {
                var q = this.value.toLowerCase(), visible = 0;
                [].forEach.call(list.querySelectorAll('.rb-token'), function (x) {
                    var show = x.textContent.toLowerCase().indexOf(q) > -1; x.style.display = show ? 'flex' : 'none'; if (show) visible++;
                });
                var empty = list.querySelector('.rb-empty-search');
                if (!visible && fields.length) {
                    if (!empty) { empty = document.createElement('div'); empty.className = 'rb-empty rb-empty-search'; empty.textContent = 'No matching fields.'; list.appendChild(empty); }
                } else if (empty) { empty.parentNode.removeChild(empty); }
            });
            // Enter in the search box must not submit the form.
            search.addEventListener('keydown', function (e) { if (e.keyCode === 13) e.preventDefault(); });

            // Department / Designation / Employee get a search box (Select2 from HRMS.Master).
            // Select2 loads after this page's content, so start on window load, and run again
            // after every filter refresh because the UpdatePanel replaces the dropdowns.
            function initSearchableDropdowns() {
                if (!window.jQuery || !jQuery.fn.select2) return;
                jQuery('select.rb-searchable').each(function () {
                    var $dd = jQuery(this);
                    if ($dd.hasClass('select2-hidden-accessible')) $dd.select2('destroy');
                    $dd.select2({
                        width: '100%',
                        placeholder: $dd.data('placeholder') || 'Search...',
                        dropdownCssClass: 'rb-select2-drop',
                        language: { noResults: function () { return 'No match found'; } }
                    });
                });
            }
            window.addEventListener('load', function () {
                initEditor();
                initSearchableDropdowns();
                if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager)
                    Sys.WebForms.PageRequestManager.getInstance().add_endRequest(initSearchableDropdowns);
            });

            // Copy the editor HTML into the hidden field (Base64) before every postback button.
            window.syncEditor = function () {
                var ed = editor();
                if (ed) hidden.value = toBase64(ed.getContent());
                return true;
            };
            // The letter type dropdown also posts back; keep the hidden field current for it too.
            var form = document.forms[0];
            if (form) form.addEventListener('submit', function () { window.syncEditor(); });
            document.getElementById('addTitle').onclick = function () { insertHtml('<h2 style="text-align:center;margin:0 0 12px">LETTER TITLE</h2>'); };
            document.getElementById('addLogo').onclick = function () { var ed = editor(); if (ed) { ed.focus(); ed.execCommand('mceImage'); } };

            var closePreview = document.getElementById('closePreview');
            if (closePreview) closePreview.onclick = function () { var modal = this.closest('.rb-preview-modal'); if (modal) modal.style.display = 'none'; };
            document.addEventListener('keydown', function (e) {
                var modal = document.querySelector('.rb-preview-modal');
                if (e.keyCode === 27 && modal && modal.style.display !== 'none') modal.style.display = 'none';
            });
        })();
    </script>
</asp:Content>
