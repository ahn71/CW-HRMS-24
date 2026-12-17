<%@ Page Title="Tax Free Allowance" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="taxfreeallowance.aspx.cs" Inherits="SigmaERP.vat_tax.taxfreeallowance" %>
<%@ Register Src="~/vat_tax/TaxNav.ascx" TagPrefix="tax" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <script src="/scripts/vat-tax.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" AsyncPostBackTimeout="900"></asp:ScriptManager>
    <div class="asset-page tax-page">
        <tax:Nav runat="server" Title="Tax Free Allowance" Icon="fa-shield-alt" Active="vat-tax-root/tax-free" Subtitle="Yearly tax free limits of the allowances" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <div class="tax-note"><i class="fas fa-info-circle"></i><div>These amounts are used only for income years before July 2023. From 2023-2024 one third of the salary income, up to the legal limit, is tax free automatically.</div></div>
        <asp:UpdatePanel ID="UpdatePanel4" runat="server">
            <ContentTemplate>
                <div class="row">
                    <div class="col-lg-5">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-pen"></i> Yearly tax free limits</h5></div>
                            <div class="asset-card__body">
                                <div class="tax-field"><label class="form-label">Conveyance allowance (Tk) <span class="required-star">*</span></label><asp:TextBox ID="txtConvenceAllownce" runat="server" ClientIDMode="Static" CssClass="form-control" data-required="Conveyance allowance" data-number="Conveyance allowance"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">House rent (Tk) <span class="required-star">*</span></label><asp:TextBox ID="txtHouseRent" runat="server" ClientIDMode="Static" CssClass="form-control" data-required="House rent" data-number="House rent"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">Medical allowance (Tk) <span class="required-star">*</span></label><asp:TextBox ID="txtMedicalAllownce" runat="server" ClientIDMode="Static" CssClass="form-control" data-required="Medical allowance" data-number="Medical allowance"></asp:TextBox></div>
                                <div class="tax-btns">
                                    <asp:Button ID="btnSave" ClientIDMode="Static" CssClass="tax-btn tax-btn-primary" runat="server" Text="Save" OnClientClick="return taxValidate();" OnClick="btnSave_Click" />
                                    <asp:Button ID="btnNew" ClientIDMode="Static" CssClass="tax-btn" runat="server" Text="New" OnClick="btnNew_Click" />
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-7">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-list"></i> Current limits</h5></div>
                            <div class="asset-card__body">
                                <div class="tax-table-wrap"><asp:GridView ID="gvtaxfreeallowance" runat="server" CssClass="tax-table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="TFSN" OnRowCommand="gvtaxfreeallowance_RowCommand" OnRowDataBound="gvtaxfreeallowance_RowDataBound">
                            <EmptyDataTemplate><div class="tax-empty">No tax free limit is set.</div></EmptyDataTemplate>
                            <Columns>
                                <asp:BoundField DataField="ConvenceAllownce" HeaderText="Conveyance" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="HouseRent" HeaderText="House rent" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="MedicalAllownce" HeaderText="Medical" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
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
