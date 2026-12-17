<%@ Page Title="Separation"  Language="C#" MasterPageFile="~/personnel_NestedMaster.Master" AutoEventWireup="true" CodeBehind="separation.aspx.cs" Inherits="SigmaERP.personnel.separation" %>
<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="asp" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script type="text/javascript">
        var oldgridcolor;
        function SetMouseOver(element) {
            oldgridcolor = element.style.backgroundColor;
            element.style.backgroundColor = '#fdf2f2';
            element.style.cursor = 'pointer';
        }
        function SetMouseOut(element) {
            element.style.backgroundColor = oldgridcolor;
        }
    </script>
    <style>
        /* =========================================================
           Separation page – application theme (maroon #750000)
           ========================================================= */
        .sep-page {
            --sep-primary: #750000;
            --sep-primary-dark: #5a0000;
            --sep-primary-soft: #fbf1f1;
            --sep-border: #e3e6ea;
            --sep-text: #1f2933;
            --sep-muted: #6b7280;
            --sep-bg: #f5f6f8;
            margin: 8px 0 20px 0;
            color: var(--sep-text);
            font-size: 13px;
        }

        /* ---------- Page header ---------- */
        .sep-header {
            display: flex;
            align-items: center;
            gap: 14px;
            background: #fff;
            border: 1px solid var(--sep-border);
            border-left: 4px solid var(--sep-primary);
            border-radius: 8px;
            padding: 14px 18px;
            margin-bottom: 14px;
            box-shadow: 0 1px 2px rgba(16, 24, 40, .04);
        }
        .sep-header-icon {
            width: 42px; height: 42px;
            border-radius: 10px;
            background: var(--sep-primary-soft);
            color: var(--sep-primary);
            display: flex; align-items: center; justify-content: center;
            font-size: 18px;
            flex-shrink: 0;
        }
        .sep-header h2 { margin: 0; font-size: 18px; font-weight: 700; color: var(--sep-text); }
        .sep-header p { margin: 2px 0 0 0; color: var(--sep-muted); font-size: 12.5px; }

        /* ---------- Tabs ---------- */
        .sep-tabs {
            background: #fff;
            border: 1px solid var(--sep-border);
            border-radius: 8px;
            box-shadow: 0 1px 2px rgba(16, 24, 40, .04);
            overflow: hidden;
        }
        .sep-tabs .ajax__tab_header {
            background: #fff !important;
            background-image: none !important;
            border-bottom: 1px solid var(--sep-border);
            padding: 0 10px !important;
            height: auto !important;
            white-space: nowrap;
            overflow-x: auto;
            font-family: inherit;
        }
        .sep-tabs .ajax__tab_header > span,
        .sep-tabs .ajax__tab_header .ajax__tab_outer,
        .sep-tabs .ajax__tab_header .ajax__tab_inner {
            background: none !important;
            background-image: none !important;
            height: auto !important;
            margin: 0 !important;
            padding: 0 !important;
            border: 0 !important;
        }
        .sep-tabs .ajax__tab_header .ajax__tab_outer { display: inline-block; }
        .sep-tabs .ajax__tab_header .ajax__tab_tab {
            display: inline-block;
            margin: 0 !important;
            padding: 14px 18px 12px 18px !important;
            height: auto !important;
            font-size: 13px !important;
            font-weight: 600 !important;
            color: var(--sep-muted) !important;
            background: none !important;
            background-image: none !important;
            border: 0 !important;
            border-bottom: 3px solid transparent !important;
            text-decoration: none !important;
            outline: none;
            transition: color .15s, border-color .15s, background-color .15s;
        }
        .sep-tabs .ajax__tab_header .ajax__tab_tab i { margin-right: 7px; font-size: 13px; }
        .sep-tabs .ajax__tab_header .ajax__tab_hover .ajax__tab_tab {
            color: var(--sep-primary) !important;
            background: var(--sep-primary-soft) !important;
        }
        .sep-tabs .ajax__tab_header .ajax__tab_active .ajax__tab_tab {
            color: var(--sep-primary) !important;
            border-bottom-color: var(--sep-primary) !important;
            background: #fff !important;
        }
        .sep-tabs .ajax__tab_body {
            background: var(--sep-bg) !important;
            border: 0 !important;
            padding: 16px !important;
            font-family: inherit !important;
            font-size: 13px !important;
        }

        /* ---------- Cards ---------- */
        .sep-card {
            background: #fff;
            border: 1px solid var(--sep-border);
            border-radius: 8px;
            box-shadow: 0 1px 2px rgba(16, 24, 40, .04);
            margin-bottom: 16px;
        }
        .sep-card-head {
            display: flex; align-items: center; justify-content: space-between;
            padding: 12px 16px;
            border-bottom: 1px solid var(--sep-border);
        }
        .sep-card-head h3 {
            margin: 0; font-size: 14px; font-weight: 700; color: var(--sep-text);
        }
        .sep-card-head h3 i { color: var(--sep-primary); margin-right: 8px; }
        .sep-card-body { padding: 16px; }
        .sep-card-body.flush { padding: 0; }

        .sep-layout {
            display: grid;
            grid-template-columns: minmax(320px, 380px) 1fr;
            gap: 16px;
            align-items: start;
        }
        .sep-layout .sep-card { margin-bottom: 0; }
        @media (max-width: 1100px) { .sep-layout { grid-template-columns: 1fr; } }

        /* ---------- Form fields ---------- */
        .sep-field { margin-bottom: 14px; }
        .sep-field > label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            color: #4b5563;
            margin-bottom: 5px;
        }
        .sep-field .req { color: #c81e1e; margin-left: 2px; }
        .sep-field-row { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }

        .sep-page .form-control {
            height: 38px;
            width: 100% !important;
            max-width: none !important;
            border: 1px solid #d0d5dd;
            border-radius: 6px;
            box-shadow: none;
            font-size: 13px;
            color: var(--sep-text);
            padding: 6px 10px;
        }
        .sep-page textarea.form-control { height: 70px; resize: vertical; }
        .sep-page .form-control:focus {
            border-color: var(--sep-primary);
            box-shadow: 0 0 0 3px rgba(117, 0, 0, .12);
            outline: none;
        }
        .sep-page .form-control[disabled] { background: #f3f4f6; }

        /* ---------- Toolbar (filters) ---------- */
        .sep-toolbar {
            display: flex;
            flex-wrap: wrap;
            align-items: flex-end;
            gap: 12px;
            padding: 14px 16px;
            border-bottom: 1px solid var(--sep-border);
            background: #fcfcfd;
            border-radius: 8px 8px 0 0;
        }
        .sep-toolbar .sep-field { margin-bottom: 0; }
        .sep-toolbar .f-company { width: 220px; }
        .sep-toolbar .f-emp { flex: 1 1 300px; min-width: 260px; max-width: 460px; }
        .sep-toolbar .f-date { width: 140px; }
        .sep-toolbar .f-actions { display: flex; gap: 8px; }

        /* ---------- Buttons ---------- */
        .sep-page .sep-btn {
            display: inline-flex; align-items: center; justify-content: center;
            height: 38px;
            padding: 0 18px;
            border-radius: 6px;
            border: 1px solid var(--sep-primary);
            background: var(--sep-primary);
            color: #fff;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            box-shadow: none;
            text-shadow: none;
            transition: background-color .15s, border-color .15s, color .15s;
        }
        .sep-page .sep-btn:hover { background: var(--sep-primary-dark); border-color: var(--sep-primary-dark); color: #fff; }
        .sep-page .sep-btn.light { background: #fff; color: #374151; border-color: #d0d5dd; }
        .sep-page .sep-btn.light:hover { background: #f3f4f6; color: var(--sep-text); }
        .sep-page .sep-btn.danger { background: #fff; color: #b42318; border-color: #f2c4c0; }
        .sep-page .sep-btn.danger:hover { background: #fef3f2; }
        .sep-actions {
            display: flex; flex-wrap: wrap; gap: 8px;
            padding-top: 14px; margin-top: 4px;
            border-top: 1px solid var(--sep-border);
        }

        .sep-page .sep-btn-sm {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 5px;
            font-size: 12px;
            font-weight: 600;
            border: 1px solid transparent;
            cursor: pointer;
            line-height: 1.5;
        }
        .sep-page .sep-btn-sm.edit { background: #ecfdf3; color: #027a48; border-color: #abefc6; }
        .sep-page .sep-btn-sm.edit:hover { background: #d1fadf; }
        .sep-page .sep-btn-sm.del { background: #fef3f2; color: #b42318; border-color: #fecdca; }
        .sep-page .sep-btn-sm.del:hover { background: #fee4e2; }
        .sep-page .sep-btn-sm.ok { background: #027a48; color: #fff; border-color: #027a48; padding: 6px 14px; }
        .sep-page .sep-btn-sm.ok:hover { background: #05603a; }

        /* ---------- Grids ---------- */
        .sep-table-wrap { overflow-x: auto; }
        .sep-page table.sep-table {
            width: 100%;
            border-collapse: collapse;
            border: 0;
            font-size: 12.5px;
            background: #fff;
        }
        .sep-page table.sep-table th {
            background: var(--sep-primary) !important;
            color: #fff !important;
            font-weight: 600;
            font-size: 12px;
            text-align: left;
            padding: 10px 12px;
            border: 0;
            white-space: nowrap;
        }
        .sep-page table.sep-table td {
            padding: 9px 12px;
            border: 0;
            border-bottom: 1px solid #eef0f3;
            vertical-align: middle;
        }
        .sep-page table.sep-table tr:nth-child(even) { background: #fafbfc; }
        .sep-page table.sep-table tr.sep-pager { background: #fff !important; }
        .sep-page table.sep-table th.center, .sep-page table.sep-table td.center { text-align: center; }
        .sep-page table.sep-table .form-control { height: 32px; font-size: 12.5px; }
        .sep-page table.sep-table .wd { max-width: 130px !important; margin: 0 auto; text-align: center; }
        .sep-page table.sep-table .sep-pager td { background: #fff !important; border: 0; padding: 10px 12px; }
        .sep-page table.sep-table .sep-pager table td { padding: 0 2px; }
        .sep-page table.sep-table .sep-pager a,
        .sep-page table.sep-table .sep-pager span {
            display: inline-block; min-width: 30px; height: 30px; line-height: 28px;
            padding: 0 8px; text-align: center;
            border: 1px solid #d0d5dd; border-radius: 5px;
            color: #374151; text-decoration: none; font-weight: 600;
        }
        .sep-page table.sep-table .sep-pager span { background: var(--sep-primary); border-color: var(--sep-primary); color: #fff; }
        .sep-page table.sep-table .sep-pager a:hover { background: var(--sep-primary-soft); }
        .sep-empty { text-align: center; color: var(--sep-muted); padding: 28px 12px !important; }
        .sep-empty i { display: block; font-size: 22px; margin-bottom: 6px; color: #c4c9d1; }

        /* ---------- select2 (matches form-control) ---------- */
        .sep-page .select2-container { width: 100% !important; }
        .sep-page .select2-container--default .select2-selection--single {
            height: 38px;
            border: 1px solid #d0d5dd;
            border-radius: 6px;
            outline: none;
        }
        .sep-page .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 36px;
            padding-left: 10px;
            padding-right: 52px;
            font-size: 13px;
            color: var(--sep-text);
        }
        .sep-page .select2-container--default .select2-selection--single .select2-selection__placeholder { color: #98a2b3; }
        .sep-page .select2-container--default .select2-selection--single .select2-selection__clear {
            height: 36px; margin-right: 28px; color: #98a2b3; font-size: 16px; font-weight: 400;
        }
        .sep-page .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 36px; width: 30px; top: 0; right: 2px;
        }
        .sep-page .select2-container--default .select2-selection--single .select2-selection__arrow b { display: none !important; }
        .sep-page .select2-container--default .select2-selection--single .select2-selection__arrow::after {
            content: "";
            position: absolute;
            top: 50%; left: 50%;
            width: 7px; height: 7px;
            border-right: 2px solid #667085;
            border-bottom: 2px solid #667085;
            transform: translate(-50%, -70%) rotate(45deg);
        }
        .sep-page .select2-container--open .select2-selection--single .select2-selection__arrow::after {
            transform: translate(-50%, -30%) rotate(-135deg);
        }
        .sep-page .select2-container--focus .select2-selection--single,
        .sep-page .select2-container--open .select2-selection--single {
            border-color: var(--sep-primary);
            box-shadow: 0 0 0 3px rgba(117, 0, 0, .12);
        }
        .select2-container--default .select2-results__option--highlighted[aria-selected],
        .select2-container--default .select2-results__option--highlighted.select2-results__option--selectable {
            background-color: #750000 !important;
            color: #fff !important;
        }
        .select2-dropdown { border-color: #d0d5dd !important; border-radius: 6px !important; font-size: 13px; }
        .select2-search--dropdown .select2-search__field { border-radius: 5px; border-color: #d0d5dd !important; height: 32px; }

        /* ---------- Calendar ---------- */
        .ajax__calendar { z-index: 1000; position: relative; }
        .ajax__calendar table tr { height: auto !important; font-size: 10px !important; width: auto !important; }
        .ajax__calendar_days table tr td { padding: 0; font-size: 11px; }
        .ajax__calendar_days table tr td:first-child { padding: 0 !important; font-size: 11px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row">
        <div class="col-md-12 ds_nagevation_bar">
            <div style="margin-top: 5px">
                <ul>
                    <li><a href="/default.aspx">Dashboard</a></li>
                    <li><a href="#">/</a></li>
                    <li> <a href="<%= Session["__topMenuForPersonnel__"] %>">Personnel</a></li>
                    <li><a href="#">/</a></li>
                    <li><a href="#" class="ds_negevation_inactive">Employee Separation</a></li>
                </ul>
            </div>
        </div>
    </div>
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

    <asp:UpdatePanel ID="uplMessage" runat="server">
        <ContentTemplate>
            <p class="message" id="lblMessage" clientidmode="Static" runat="server"></p>
        </ContentTemplate>
    </asp:UpdatePanel>
    <asp:HiddenField ID="hfSaveStatus" ClientIDMode="Static" runat="server" Value="Save" />
    <asp:HiddenField ID="hfSeparationId" ClientIDMode="Static" runat="server" Value="Save" />
    <asp:HiddenField ID="upSave" runat="server" ClientIDMode="Static" />
    <asp:HiddenField ID="upupdate" runat="server" ClientIDMode="Static" />
    <asp:HiddenField ID="updelete" runat="server" ClientIDMode="Static" />

    <div class="sep-page">

        <div class="sep-header">
            <div class="sep-header-icon"><i class="fa-solid fa-user-xmark"></i></div>
            <div>
                <h2>Employee Separation</h2>
                <p>Record separations, review the separated list, re-activate employees and track the activation history.</p>
            </div>
        </div>

        <asp:TabContainer ID="tabSeperationPanel" runat="server" CssClass="sep-tabs">

            <%-- ===================== TAB 1 : ENTRY & PENDING ===================== --%>
            <asp:TabPanel ID="tabPanel1" runat="server">
                <HeaderTemplate><i class="fa-solid fa-file-circle-plus"></i>Separation Entry &amp; Pending</HeaderTemplate>
                <ContentTemplate>
                    <div class="sep-layout">

                        <div class="sep-card">
                            <div class="sep-card-head">
                                <h3><i class="fa-solid fa-pen-to-square"></i>Separation Details</h3>
                            </div>
                            <div class="sep-card-body">
                                <asp:UpdatePanel ID="up1" runat="server">
                                    <Triggers>
                                        <asp:AsyncPostBackTrigger ControlID="gvSeparationList" />
                                    </Triggers>
                                    <ContentTemplate>
                                        <div class="sep-field">
                                            <label>Company <span class="req">*</span></label>
                                            <asp:DropDownList ID="ddlCompany" ClientIDMode="Static" CssClass="form-control" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlCompany_SelectedIndexChanged">
                                            </asp:DropDownList>
                                        </div>

                                        <div class="sep-field">
                                            <label>Employee <span class="req">*</span></label>
                                            <asp:DropDownList ID="ddlEmpCardNo" runat="server" ClientIDMode="Static" CssClass="form-control"></asp:DropDownList>
                                        </div>

                                        <div class="sep-field-row">
                                            <div class="sep-field">
                                                <label>Effective Date <span class="req">*</span></label>
                                                <asp:TextBox ID="txtEffectiveDate" runat="server" ClientIDMode="Static" CssClass="form-control" autocomplete="off" placeholder="dd-mm-yyyy"></asp:TextBox>
                                                <asp:CalendarExtender ID="txtEffectiveDate_CalendarExtender" Format="dd-MM-yyyy" runat="server" TargetControlID="txtEffectiveDate">
                                                </asp:CalendarExtender>
                                            </div>
                                            <div class="sep-field">
                                                <label>Notice Pay (Deduct Days)</label>
                                                <asp:TextBox runat="server" ID="txtdeductNotice" CssClass="form-control" placeholder="0" TextMode="Number" min="0"></asp:TextBox>
                                            </div>
                                        </div>

                                        <div class="sep-field">
                                            <label>Separation Type <span class="req">*</span></label>
                                            <asp:DropDownList ID="ddlSeparationType" runat="server" ClientIDMode="Static" CssClass="form-control">
                                            </asp:DropDownList>
                                        </div>

                                        <div class="sep-field">
                                            <label>Remarks</label>
                                            <asp:TextBox ID="txtRemarks" runat="server" ClientIDMode="Static" CssClass="form-control" TextMode="MultiLine" placeholder="Optional note"></asp:TextBox>
                                        </div>

                                        <div class="sep-actions">
                                            <asp:Button ID="btnSave" ClientIDMode="Static" CssClass="sep-btn" runat="server" Text="Save" OnClientClick="return InputValidation();" OnClick="btnSave_Click" />
                                            <asp:Button ID="btnClear" CssClass="sep-btn light" runat="server" Text="Clear" OnClientClick="ClearInputBox()" OnClick="btnClear_Click" />
                                            <asp:Button ID="btnDelete" CssClass="sep-btn danger" runat="server" Text="Delete" OnClick="btnDelete_Click" />
                                            <asp:Button ID="btnClose" CssClass="sep-btn light" runat="server" PostBackUrl="~/default.aspx" Text="Close" />
                                        </div>
                                    </ContentTemplate>
                                </asp:UpdatePanel>
                            </div>
                        </div>

                        <div class="sep-card">
                            <div class="sep-card-head">
                                <h3><i class="fa-solid fa-hourglass-half"></i>Pending Separations</h3>
                            </div>
                            <asp:UpdatePanel ID="up2" runat="server">
                                <Triggers>
                                    <asp:AsyncPostBackTrigger ControlID="btnSave" />
                                    <asp:AsyncPostBackTrigger ControlID="btnClear" />
                                    <asp:AsyncPostBackTrigger ControlID="btnDelete" />
                                    <asp:AsyncPostBackTrigger ControlID="ddlSearchCompany" />
                                </Triggers>
                                <ContentTemplate>
                                    <div class="sep-toolbar">
                                        <div class="sep-field f-company">
                                            <label>Company</label>
                                            <asp:DropDownList ID="ddlSearchCompany" ClientIDMode="Static" CssClass="form-control" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlSearchCompany_SelectedIndexChanged">
                                            </asp:DropDownList>
                                        </div>
                                        <div class="sep-field f-emp">
                                            <label>Employee</label>
                                            <asp:DropDownList ID="ddlSearchEmp" ClientIDMode="Static" CssClass="form-control emp-search" runat="server"></asp:DropDownList>
                                        </div>
                                        <div class="f-actions">
                                            <asp:Button ID="btnFind" runat="server" Text="Search" CssClass="sep-btn" OnClick="btnFind_Click" />
                                            <asp:Button ID="btnRefresh" runat="server" Text="Reset" CssClass="sep-btn light" OnClick="btnRefresh_Click" />
                                        </div>
                                    </div>

                                    <div class="sep-table-wrap">
                                        <asp:GridView ID="gvSeparationList" runat="server" Width="100%" CssClass="sep-table" GridLines="None" AutoGenerateColumns="false"
                                            DataKeyNames="EmpSeparationId,EmpTypeId,Remarks,EmpId,DeductionDaysNoticePay" AllowPaging="true" PageSize="20"
                                            OnRowCommand="gvSeparationList_RowCommand" OnPageIndexChanging="gvSeparationList_PageIndexChanging" OnRowDataBound="gvSeparationList_RowDataBound">
                                            <PagerStyle CssClass="sep-pager" />
                                            <EmptyDataRowStyle CssClass="sep-empty" />
                                            <EmptyDataTemplate><i class="fa-regular fa-folder-open"></i>No pending separation found</EmptyDataTemplate>
                                            <Columns>
                                                <asp:BoundField DataField="EmpSeparationId" HeaderText="EmpSeparationId" Visible="false" />
                                                <asp:BoundField DataField="EmpTypeId" HeaderText="EmpTypeId" Visible="false" />
                                                <asp:BoundField DataField="EmpCardNo" HeaderText="Card No" />
                                                <asp:BoundField DataField="EmpName" HeaderText="Name" />
                                                <asp:BoundField DataField="EmpType" HeaderText="Type" />
                                                <asp:BoundField DataField="EffectiveDate" HeaderText="Effective" />
                                                <asp:BoundField DataField="EmpStatusName" HeaderText="Sep. Type" />
                                                <asp:BoundField DataField="EntryDate" HeaderText="Entry Date" />
                                                <asp:BoundField DataField="DeductionDaysNoticePay" HeaderText="Notice Days" HeaderStyle-CssClass="center" ItemStyle-CssClass="center" />
                                                <asp:BoundField DataField="Remarks" HeaderText="Remarks" Visible="false" />
                                                <asp:TemplateField HeaderText="Edit" HeaderStyle-CssClass="center" ItemStyle-CssClass="center">
                                                    <ItemTemplate>
                                                        <asp:Button ID="btnAlter" runat="server" CommandName="Alter" CommandArgument="<%#((GridViewRow)Container).RowIndex%>" Text="Edit" CssClass="sep-btn-sm edit" />
                                                    </ItemTemplate>
                                                </asp:TemplateField>
                                                <asp:TemplateField HeaderText="Delete" HeaderStyle-CssClass="center" ItemStyle-CssClass="center">
                                                    <ItemTemplate>
                                                        <asp:Button ID="btnRemove" runat="server" CommandName="Remove" CommandArgument="<%#((GridViewRow)Container).RowIndex%>" OnClientClick="return confirm('Do you want to delete this record ?')" Text="Delete" CssClass="sep-btn-sm del" />
                                                    </ItemTemplate>
                                                </asp:TemplateField>
                                            </Columns>
                                        </asp:GridView>
                                    </div>
                                </ContentTemplate>
                            </asp:UpdatePanel>
                        </div>

                    </div>
                </ContentTemplate>
            </asp:TabPanel>

            <%-- ===================== TAB 2 : SEPARATION LIST ===================== --%>
            <asp:TabPanel ID="tabSeperationList" runat="server" TabIndex="1">
                <HeaderTemplate><i class="fa-solid fa-list-ul"></i>Separation List</HeaderTemplate>
                <ContentTemplate>
                    <asp:UpdatePanel runat="server">
                        <Triggers>
                            <asp:AsyncPostBackTrigger ControlID="ddlCompanyCurrentList" />
                        </Triggers>
                        <ContentTemplate>
                            <div class="sep-card">
                                <div class="sep-toolbar">
                                    <div class="sep-field f-company">
                                        <label>Company</label>
                                        <asp:DropDownList ID="ddlCompanyCurrentList" ClientIDMode="Static" CssClass="form-control" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlCompanyCurrentList_SelectedIndexChanged">
                                        </asp:DropDownList>
                                    </div>
                                    <div class="sep-field f-emp">
                                        <label>Employee</label>
                                        <asp:DropDownList ID="ddlEmpFilterList" ClientIDMode="Static" CssClass="form-control emp-search" runat="server"></asp:DropDownList>
                                    </div>
                                    <div class="f-actions">
                                        <asp:Button runat="server" ID="btnSplSearch" ClientIDMode="Static" Text="Search" CssClass="sep-btn" OnClick="btnSplSearch_Click" />
                                    </div>
                                </div>
                                <div class="sep-table-wrap">
                                    <asp:GridView ID="gvCurrentSeperationList" runat="server" Width="100%" CssClass="sep-table" GridLines="None" AutoGenerateColumns="false"
                                        AllowPaging="true" PageSize="20" OnPageIndexChanging="gvCurrentSeperationList_PageIndexChanging" OnRowCommand="gvSeparationList_RowCommand" OnRowDataBound="gvCurrentSeperationList_RowDataBound">
                                        <PagerStyle CssClass="sep-pager" />
                                        <EmptyDataRowStyle CssClass="sep-empty" />
                                        <EmptyDataTemplate><i class="fa-regular fa-folder-open"></i>No separated employee found</EmptyDataTemplate>
                                        <Columns>
                                            <asp:BoundField DataField="EmpCardNo" HeaderText="Card No" />
                                            <asp:BoundField DataField="EmpName" HeaderText="Name" />
                                            <asp:BoundField DataField="EmpType" HeaderText="Emp Type" />
                                            <asp:BoundField DataField="EffectiveDate" HeaderText="Effective" />
                                            <asp:BoundField DataField="EmpStatusName" HeaderText="Separation Type" />
                                            <asp:BoundField DataField="EntryDate" HeaderText="Entry Date" />
                                            <asp:BoundField DataField="UserName" HeaderText="Entry By" />
                                            <asp:BoundField DataField="Remarks" HeaderText="Remarks" Visible="false" />
                                        </Columns>
                                    </asp:GridView>
                                </div>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </ContentTemplate>
            </asp:TabPanel>

            <%-- ===================== TAB 3 : ACTIVATION PANEL ===================== --%>
            <asp:TabPanel ID="tabSeperationActivation" runat="server" TabIndex="2">
                <HeaderTemplate><i class="fa-solid fa-user-check"></i>Activation Panel</HeaderTemplate>
                <ContentTemplate>
                    <asp:UpdatePanel runat="server">
                        <Triggers>
                            <asp:AsyncPostBackTrigger ControlID="ddlCompanyListActive" />
                            <asp:AsyncPostBackTrigger ControlID="btnSearch" />
                        </Triggers>
                        <ContentTemplate>
                            <div class="sep-card">
                                <div class="sep-toolbar">
                                    <div class="sep-field f-company">
                                        <label>Company</label>
                                        <asp:DropDownList ID="ddlCompanyListActive" ClientIDMode="Static" CssClass="form-control" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlCompanyListActive_SelectedIndexChanged">
                                        </asp:DropDownList>
                                    </div>
                                    <div class="sep-field f-emp">
                                        <label>Employee</label>
                                        <asp:DropDownList ID="ddlEmpFilterActivation" ClientIDMode="Static" CssClass="form-control emp-search" runat="server"></asp:DropDownList>
                                    </div>
                                    <div class="sep-field f-date">
                                        <label>From Date</label>
                                        <asp:TextBox runat="server" ID="txtFromDate" ClientIDMode="Static" CssClass="form-control" autocomplete="off" placeholder="dd-mm-yyyy"></asp:TextBox>
                                        <asp:CalendarExtender ID="txtFromDate_CalendarExtender" runat="server" Format="dd-MM-yyyy" TargetControlID="txtFromDate">
                                        </asp:CalendarExtender>
                                    </div>
                                    <div class="sep-field f-date">
                                        <label>To Date</label>
                                        <asp:TextBox runat="server" ID="txtToDate" ClientIDMode="Static" CssClass="form-control" autocomplete="off" placeholder="dd-mm-yyyy"></asp:TextBox>
                                        <asp:CalendarExtender ID="CalendarExtender1" runat="server" Format="dd-MM-yyyy" TargetControlID="txtToDate">
                                        </asp:CalendarExtender>
                                    </div>
                                    <div class="f-actions">
                                        <asp:Button runat="server" ID="btnSearch" ClientIDMode="Static" Text="Search" CssClass="sep-btn" OnClick="btnSearch_Click" />
                                        <asp:Button runat="server" ID="btnCleartxt" ClientIDMode="Static" Text="Clear" CssClass="sep-btn light" OnClientClick="return Clear()" />
                                    </div>
                                </div>
                                <div class="sep-table-wrap">
                                    <asp:GridView ID="gvCurrentSeperationListForActivation" runat="server" Width="100%" DataKeyNames="EmpSeparationId,EmpId" CssClass="sep-table" GridLines="None" AutoGenerateColumns="false"
                                        AllowPaging="true" PageSize="20" OnPageIndexChanging="gvCurrentSeperationListForActivation_PageIndexChanging" OnRowCommand="gvCurrentSeperationListForActivation_RowCommand" OnRowDataBound="gvCurrentSeperationListForActivation_RowDataBound">
                                        <PagerStyle CssClass="sep-pager" />
                                        <EmptyDataRowStyle CssClass="sep-empty" />
                                        <EmptyDataTemplate><i class="fa-regular fa-folder-open"></i>No separated employee waiting for activation</EmptyDataTemplate>
                                        <Columns>
                                            <asp:BoundField DataField="EmpCardNo" HeaderText="Card No" />
                                            <asp:BoundField DataField="EmpName" HeaderText="Name" />
                                            <asp:BoundField DataField="EmpType" HeaderText="Emp Type" />
                                            <asp:BoundField DataField="DptName" HeaderText="Department" />
                                            <asp:BoundField DataField="DsgName" HeaderText="Designation" />
                                            <asp:BoundField DataField="EmpStatusName" HeaderText="Separation Type" />
                                            <asp:BoundField DataField="EffectiveDate" HeaderText="Separation Date" />
                                            <asp:TemplateField HeaderText="Active Date" HeaderStyle-CssClass="center" ItemStyle-CssClass="center">
                                                <ItemTemplate>
                                                    <asp:TextBox ID="txtActiveDate" runat="server" CssClass="form-control wd" autocomplete="off" Text='<%#Bind("CurrentDate") %>'></asp:TextBox>
                                                    <asp:CalendarExtender ID="txtActiveDate_CalendarExtender" runat="server" Format="dd-MM-yyyy" TargetControlID="txtActiveDate">
                                                    </asp:CalendarExtender>
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                            <asp:TemplateField HeaderText="Remarks">
                                                <ItemTemplate>
                                                    <asp:TextBox ID="txtRemarks" runat="server" CssClass="form-control" placeholder="Remarks"></asp:TextBox>
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                            <asp:TemplateField HeaderText="Action" HeaderStyle-CssClass="center" ItemStyle-CssClass="center">
                                                <ItemTemplate>
                                                    <asp:Button runat="server" ID="btnActive" CommandName="Active" CommandArgument='<%#((GridViewRow)Container).RowIndex%>' OnClientClick="return confirm('Do you want to active this employee ?')" Text="Activate" CssClass="sep-btn-sm ok" />
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                        </Columns>
                                    </asp:GridView>
                                </div>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </ContentTemplate>
            </asp:TabPanel>

            <%-- ===================== TAB 4 : ACTIVATION LOG ===================== --%>
            <asp:TabPanel ID="TabPanel2" runat="server" TabIndex="3">
                <HeaderTemplate><i class="fa-solid fa-clock-rotate-left"></i>Activation Log</HeaderTemplate>
                <ContentTemplate>
                    <asp:UpdatePanel runat="server">
                        <Triggers>
                            <asp:AsyncPostBackTrigger ControlID="ddlCompanyListActiveLog" />
                            <asp:AsyncPostBackTrigger ControlID="btnSearchLog" />
                        </Triggers>
                        <ContentTemplate>
                            <div class="sep-card">
                                <div class="sep-toolbar">
                                    <div class="sep-field f-company">
                                        <label>Company</label>
                                        <asp:DropDownList ID="ddlCompanyListActiveLog" ClientIDMode="Static" CssClass="form-control" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlCompanyListActiveLog_SelectedIndexChanged">
                                        </asp:DropDownList>
                                    </div>
                                    <div class="sep-field f-emp">
                                        <label>Employee</label>
                                        <asp:DropDownList ID="ddlEmpFilterLog" ClientIDMode="Static" CssClass="form-control emp-search" runat="server"></asp:DropDownList>
                                    </div>
                                    <div class="f-actions">
                                        <asp:Button runat="server" ID="btnSearchLog" ClientIDMode="Static" Text="Search" CssClass="sep-btn" OnClick="btnSearchLog_Click" />
                                    </div>
                                </div>
                                <div class="sep-table-wrap">
                                    <asp:GridView ID="gvSeparationActivitionLog" runat="server" Width="100%" CssClass="sep-table" GridLines="None" AutoGenerateColumns="false"
                                        AllowPaging="true" PageSize="20" OnPageIndexChanging="gvSeparationActivitionLog_PageIndexChanging">
                                        <PagerStyle CssClass="sep-pager" />
                                        <EmptyDataRowStyle CssClass="sep-empty" />
                                        <EmptyDataTemplate><i class="fa-regular fa-folder-open"></i>No activation history found</EmptyDataTemplate>
                                        <Columns>
                                            <asp:BoundField DataField="EmpCardNo" HeaderText="Card No" />
                                            <asp:BoundField DataField="EmpName" HeaderText="Name" />
                                            <asp:BoundField DataField="EmpType" HeaderText="Emp Type" />
                                            <asp:BoundField DataField="DptName" HeaderText="Department" />
                                            <asp:BoundField DataField="DsgName" HeaderText="Designation" />
                                            <asp:BoundField DataField="ActiveDate" HeaderText="Activated On" />
                                            <asp:BoundField DataField="Remark" HeaderText="Remark" />
                                            <asp:BoundField DataField="UName" HeaderText="Activated By" />
                                        </Columns>
                                    </asp:GridView>
                                </div>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </ContentTemplate>
            </asp:TabPanel>
        </asp:TabContainer>
    </div>

    <script type="text/javascript">
        $(document).ready(function () {
            load();
        });

        // Re-apply select2 after every UpdatePanel partial postback
        if (typeof (Sys) !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () { load(); });
        }

        // All employee dropdowns: search by Card No, Name or Proximity No
        function load() {
            applySelect2($("#ddlEmpCardNo"), 'Search card / name / proximity');
            $(".emp-search").each(function () {
                applySelect2($(this), 'All employees');
            });
        }
        function applySelect2($dl, text) {
            if (!$dl.length) return;
            if ($dl.hasClass('select2-hidden-accessible')) $dl.select2('destroy');
            $dl.select2({
                width: '100%',
                placeholder: { id: '0', text: text },
                allowClear: true,
                language: { noResults: function () { return 'No employee found'; } }
            });
        }

        function Clear() {
            $('#ddlEmpFilterActivation').val('0').trigger('change');
            $('#txtFromDate').val('');
            $('#txtToDate').val('');
            return false;
        }

        function ClearInputBox() {
            $('#txtEffectiveDate').val('');
            $('#txtRemarks').val('');
            $('#btnSave').val("Save");
            $('#hfSaveStatus').val("Save");
            load();
        }

        function InputValidation() {
            try {
                var isSave = $('#btnSave').val() == "Save";
                var emp = $('#ddlEmpCardNo').val();
                if (isSave && (!emp || emp == "0")) {
                    lblMessage.innerText = "Please select an employee (search by card, name or proximity)";
                    $('#ddlEmpCardNo').select2('open');
                    return false;
                }
                else if ($('#txtEffectiveDate').val().trim().length < 8) {
                    lblMessage.innerText = "Please enter Effective Date";
                    $('#txtEffectiveDate').focus();
                    return false;
                }
                else if (!$('#ddlSeparationType').val() || $('#ddlSeparationType').val() == "50") {
                    lblMessage.innerText = "Please select Separation Type";
                    $('#ddlSeparationType').focus();
                    return false;
                }
                return true;
            }
            catch (exception) {
                return true;
            }
        }
    </script>
</asp:Content>
