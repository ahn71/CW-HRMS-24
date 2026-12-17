<%@ Page Title="Tax Years Setup" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="vat_tax_years.aspx.cs" Inherits="SigmaERP.vat_tax.vat_tax_years" %>
<%@ Register Src="~/vat_tax/TaxNav.ascx" TagPrefix="tax" TagName="Nav" %>
<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="asp" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <script src="/scripts/vat-tax.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" AsyncPostBackTimeout="900"></asp:ScriptManager>
    <div class="asset-page tax-page">
        <tax:Nav runat="server" Title="Tax Years Setup" Icon="fa-calendar-alt" Active="vat-tax-root/years-setup" Subtitle="Periods for probable and final tax calculation" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <div class="tax-note"><i class="fas fa-info-circle"></i><div>An income year runs from July to June. Set a probable period first (July to December) and a final period for the rest (January to June).</div></div>
        <asp:UpdatePanel ID="UpdatePanel4" runat="server">
            <ContentTemplate>
                <div class="row">
                    <div class="col-lg-5">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-pen"></i> Tax period</h5></div>
                            <div class="asset-card__body">
                                <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlCompanyName" runat="server" ClientIDMode="Static" CssClass="form-control " AutoPostBack="true" OnSelectedIndexChanged="ddlCompanyName_SelectedIndexChanged"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">From month <span class="required-star">*</span></label><asp:TextBox ID="txtFromMonth" runat="server" ClientIDMode="Static" CssClass="form-control" data-required="From month" placeholder="MM-yyyy" autocomplete="off"></asp:TextBox><asp:CalendarExtender ID="CalendarExtender1" runat="server" Format="MM-yyyy" TargetControlID="txtFromMonth"></asp:CalendarExtender></div>
                                <div class="tax-field"><label class="form-label">To month <span class="required-star">*</span></label><asp:TextBox ID="txtToMonth" runat="server" ClientIDMode="Static" CssClass="form-control" data-required="To month" placeholder="MM-yyyy" autocomplete="off"></asp:TextBox><asp:CalendarExtender ID="CalendarExtender4" runat="server" Format="MM-yyyy" TargetControlID="txtToMonth"></asp:CalendarExtender></div>
                                <div class="tax-field"><label class="form-label">Generation type <span class="required-star">*</span></label><asp:DropDownList ID="ddlGenerateType" runat="server" ClientIDMode="Static" CssClass="form-control " ></asp:DropDownList></div>
                                <div class="tax-btns">
                                    <asp:Button ID="btnSave" ClientIDMode="Static" CssClass="tax-btn tax-btn-primary" runat="server" Text="Save" OnClientClick="return taxValidate();" OnClick="btnSave_Click" />
                                    <asp:Button ID="btnNew" ClientIDMode="Static" CssClass="tax-btn" runat="server" Text="New" OnClick="btnNew_Click" />
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-7">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-list"></i> Tax periods</h5></div>
                            <div class="asset-card__body">
                                <div class="tax-table-wrap"><asp:GridView ID="gvvatraxrateSettings" runat="server" CssClass="tax-table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="TaxId,CompanyId,OrderNo" OnRowCommand="gvvatraxrateSettings_RowCommand" OnRowDataBound="gvvatraxrateSettings_RowDataBound">
                            <EmptyDataTemplate><div class="tax-empty">No tax period is set.</div></EmptyDataTemplate>
                            <Columns>
                                <asp:BoundField DataField="FromMonth" HeaderText="From month" />
                                <asp:BoundField DataField="ToMonth" HeaderText="To month" />
                                <asp:BoundField DataField="TaxYears" HeaderText="Income year" />
                                <asp:BoundField DataField="Type" HeaderText="Generation" />
                                <asp:TemplateField HeaderText="Edit"><ItemTemplate>
                                    <asp:LinkButton ID="lnkAlter" runat="server" CssClass="tax-link" CommandName="Alter" CommandArgument="<%#((GridViewRow)Container).RowIndex%>" Text="Edit"></asp:LinkButton>
                                </ItemTemplate></asp:TemplateField>
                                <asp:TemplateField HeaderText="Delete"><ItemTemplate>
                                    <asp:LinkButton ID="lnkDelete" runat="server" CssClass="tax-link tax-link-danger" CommandName="deleterow" CommandArgument="<%#((GridViewRow)Container).RowIndex%>" Text="Delete" OnClientClick="return confirm('Are you sure to delete?');"></asp:LinkButton>
                                </ItemTemplate></asp:TemplateField>
                            </Columns>
                        </asp:GridView></div>
                            </div>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
