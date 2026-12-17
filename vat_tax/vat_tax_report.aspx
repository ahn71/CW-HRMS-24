<%@ Page Title="Tax Reports" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="vat_tax_report.aspx.cs" Inherits="SigmaERP.vat_tax.vat_tax_report" %>
<%@ Register Src="~/vat_tax/TaxNav.ascx" TagPrefix="tax" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <script src="/scripts/vat-tax.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" AsyncPostBackTimeout="900"></asp:ScriptManager>
    <div class="asset-page tax-page">
        <tax:Nav runat="server" Title="Tax Reports" Icon="fa-file-invoice-dollar" Active="vat-tax/report" Subtitle="Calculation, income, investment and tax sheet" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ID="up1" runat="server">
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-filter"></i> Report options</h5></div>
                    <div class="asset-card__body">
                                <div class="tax-field"><label class="form-label">Report <span class="required-star">*</span></label><asp:RadioButtonList ID="rblReportType" runat="server" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"><asp:ListItem Value="IndividualTaxCalculation" Text="Individual calculation" Selected="True"></asp:ListItem><asp:ListItem Value="IndividualIncome" Text="Individual income"></asp:ListItem><asp:ListItem Value="IndividualInvestment" Text="Individual investment"></asp:ListItem><asp:ListItem Value="TaxSheet" Text="Tax sheet"></asp:ListItem></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Employees <span class="required-star">*</span></label><asp:RadioButtonList ID="rblGenerateType" runat="server" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal" AutoPostBack="True" OnSelectedIndexChanged="rblGenerateType_SelectedIndexChanged"><asp:ListItem Selected="True" Text="All" Value="0"></asp:ListItem><asp:ListItem Text="Individual" Value="1"></asp:ListItem></asp:RadioButtonList></div>
                        <div class="tax-grid">
                                <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlCompanyName" runat="server" ClientIDMode="Static" CssClass="form-control " AutoPostBack="true" OnSelectedIndexChanged="ddlCompanyName_SelectedIndexChanged"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Tax period <span class="required-star">*</span></label><asp:DropDownList ID="ddlSelectMonth" runat="server" ClientIDMode="Static" CssClass="form-control " ></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Card no</label><asp:TextBox ID="txtEmpCardNo" runat="server" ClientIDMode="Static" CssClass="form-control" Enabled="False" MaxLength="20" placeholder="For individual, last 4 digits or more"></asp:TextBox></div>
                        </div>
                        <asp:Panel ID="pnl1" runat="server">
                            <label class="form-label">Departments <span class="required-star">*</span></label>
                            <div class="tax-picker">
                                <asp:ListBox ID="lstAll" runat="server" SelectionMode="Multiple"></asp:ListBox>
                                <div class="tax-picker__btns">
                                    <asp:Button ID="btnAddItem" CssClass="tax-btn" runat="server" Text="&gt;" ToolTip="Add selected" OnClick="btnAddItem_Click" />
                                    <asp:Button ID="btnAddAllItem" CssClass="tax-btn" runat="server" Text="&gt;&gt;" ToolTip="Add all" OnClick="btnAddAllItem_Click" />
                                    <asp:Button ID="btnRemoveItem" CssClass="tax-btn" runat="server" Text="&lt;" ToolTip="Remove selected" OnClick="btnRemoveItem_Click" />
                                    <asp:Button ID="btnRemoveAllItem" CssClass="tax-btn" runat="server" Text="&lt;&lt;" ToolTip="Remove all" OnClick="btnRemoveAllItem_Click" />
                                </div>
                                <asp:ListBox ID="lstSelected" SelectionMode="Multiple" ClientIDMode="Static" runat="server"></asp:ListBox>
                            </div>
                        </asp:Panel>
                        <div class="tax-btns" style="margin-top: 18px"><asp:Button ID="btnPreview" runat="server" CssClass="tax-btn tax-btn-primary" Text="Preview" OnClick="btnPreview_Click" /></div>
                        <asp:UpdateProgress ID="UpdateProgress1" runat="server"><ProgressTemplate><div class="tax-busy">Please wait, processing</div></ProgressTemplate></asp:UpdateProgress>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
