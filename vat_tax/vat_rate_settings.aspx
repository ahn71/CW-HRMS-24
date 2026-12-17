<%@ Page Title="Tax Rate Settings" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="vat_rate_settings.aspx.cs" Inherits="SigmaERP.vat_tax.vat_rate_settings" %>
<%@ Register Src="~/vat_tax/TaxNav.ascx" TagPrefix="tax" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <script src="/scripts/vat-tax.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" AsyncPostBackTimeout="900"></asp:ScriptManager>
    <div class="asset-page tax-page">
        <tax:Nav runat="server" Title="Tax Rate Settings" Icon="fa-percent" Active="vat-tax-root/rate" Subtitle="Income tax slabs by taxpayer type" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <div class="tax-note"><i class="fas fa-info-circle"></i><div>Enter each slab as a running range in order, for example 0 to 400000, then 400001 to 700000. The last slab is applied to all remaining income.</div></div>
        <asp:UpdatePanel ID="UpdatePanel4" runat="server">
            <ContentTemplate>
                <div class="row">
                    <div class="col-lg-5">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-pen"></i> Tax slab</h5></div>
                            <div class="asset-card__body">
                                <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlCompanyName" runat="server" ClientIDMode="Static" CssClass="form-control " AutoPostBack="true" OnSelectedIndexChanged="ddlCompanyName_SelectedIndexChanged"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Taxpayer type <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblTaxpayerType" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal" AutoPostBack="true" OnSelectedIndexChanged="rblTaxpayerType_SelectedIndexChanged">
                                    <asp:ListItem Selected="True" Value="0">General</asp:ListItem>
                                    <asp:ListItem Value="1">Women and 65+</asp:ListItem>
                                    <asp:ListItem Value="2">Person with disability</asp:ListItem>
                                    <asp:ListItem Value="3">War-wounded freedom fighter</asp:ListItem>
                                </asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Slab name <span class="required-star">*</span></label><asp:TextBox ID="txtSlabName" runat="server" ClientIDMode="Static" CssClass="form-control" MaxLength="60" data-required="Slab name" placeholder="First / Next"></asp:TextBox></div>
                                <div class="row"><div class="col-sm-6">
                                <div class="tax-field"><label class="form-label">From (Tk) <span class="required-star">*</span></label><asp:TextBox ID="txtFromTaka" runat="server" ClientIDMode="Static" CssClass="form-control" data-required="From" data-number="From"></asp:TextBox></div>
                                </div><div class="col-sm-6">
                                <div class="tax-field"><label class="form-label">To (Tk) <span class="required-star">*</span></label><asp:TextBox ID="txttoTaka" runat="server" ClientIDMode="Static" CssClass="form-control" data-required="To" data-number="To"></asp:TextBox></div>
                                </div><div class="col-sm-6">
                                <div class="tax-field"><label class="form-label">Rate (%) <span class="required-star">*</span></label><asp:TextBox ID="txtincometaxrate" runat="server" ClientIDMode="Static" CssClass="form-control" data-required="Rate" data-number="Rate"></asp:TextBox></div>
                                </div><div class="col-sm-6">
                                <div class="tax-field"><label class="form-label">Order <span class="required-star">*</span></label><asp:TextBox ID="txtOrder" runat="server" ClientIDMode="Static" CssClass="form-control" data-required="Order" data-number="Order"></asp:TextBox></div>
                                </div></div>
                                <div class="tax-btns">
                                    <asp:Button ID="btnSave" ClientIDMode="Static" CssClass="tax-btn tax-btn-primary" runat="server" Text="Save" OnClientClick="return taxValidate();" OnClick="btnSave_Click" />
                                    <asp:Button ID="btnNew" ClientIDMode="Static" CssClass="tax-btn" runat="server" Text="New" OnClick="btnNew_Click" />
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-7">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-list"></i> Slabs of the selected taxpayer type</h5></div>
                            <div class="asset-card__body">
                                <div class="tax-table-wrap"><asp:GridView ID="gvvatraxrateSettings" runat="server" CssClass="tax-table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="RSN,CompanyId,Taxpayer" OnRowCommand="gvvatraxrateSettings_RowCommand" OnRowDataBound="gvvatraxrateSettings_RowDataBound">
                            <EmptyDataTemplate><div class="tax-empty">No slab is set for this taxpayer type.</div></EmptyDataTemplate>
                            <Columns>
                                <asp:BoundField DataField="CompanyName" HeaderText="Company" />
                                <asp:BoundField DataField="SlabName" HeaderText="Slab" />
                                <asp:BoundField DataField="FromTaka" HeaderText="From" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="ToTaka" HeaderText="To" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="IncomeTaxRate" HeaderText="Rate (%)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="RateOrder" HeaderText="Order" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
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
