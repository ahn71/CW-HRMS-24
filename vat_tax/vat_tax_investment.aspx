<%@ Page Title="Investment Entry" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="vat_tax_investment.aspx.cs" Inherits="SigmaERP.vat_tax.vat_tax_investment" %>
<%@ Register Src="~/vat_tax/TaxNav.ascx" TagPrefix="tax" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <script src="/scripts/vat-tax.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" AsyncPostBackTimeout="900"></asp:ScriptManager>
    <div class="asset-page tax-page">
        <tax:Nav runat="server" Title="Investment Entry" Icon="fa-piggy-bank" Active="vat-tax-root/investment" Subtitle="Investments of an employee that count for the tax rebate" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ID="UpdatePanel4" runat="server">
            <ContentTemplate>
                <div class="row">
                    <div class="col-lg-12">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-pen"></i> Yearly investment</h5></div>
                            <div class="asset-card__body">
<div class="tax-grid">
                                <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlCompanyName" runat="server" ClientIDMode="Static" CssClass="form-control " AutoPostBack="true" OnSelectedIndexChanged="ddlCompanyName_SelectedIndexChanged"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Income year <span class="required-star">*</span></label><asp:DropDownList ID="ddlInvstYear" runat="server" ClientIDMode="Static" CssClass="form-control tax-search" AutoPostBack="true" OnSelectedIndexChanged="ddlInvstYear_SelectedIndexChanged"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Employee <span class="required-star">*</span></label><asp:DropDownList ID="ddlEmployeeList" runat="server" ClientIDMode="Static" CssClass="form-control tax-search" AutoPostBack="true" OnSelectedIndexChanged="ddlEmployeeList_SelectedIndexChanged"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">(1) Life insurance premium <span class="required-star">*</span></label><asp:TextBox ID="txtLifeInsurPremium" runat="server" ClientIDMode="Static" CssClass="form-control" Text="0" data-required="(1) Life insurance premium" data-number="(1) Life insurance premium"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">(2) Deposit pension scheme <span class="required-star">*</span></label><asp:TextBox ID="txtContrDepositPensionScheme" runat="server" ClientIDMode="Static" CssClass="form-control" Text="0" data-required="(2) Deposit pension scheme" data-number="(2) Deposit pension scheme"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">(3) Approved savings certificate <span class="required-star">*</span></label><asp:TextBox ID="txtInvstInApprSavingsCertificate" runat="server" ClientIDMode="Static" CssClass="form-control" Text="0" data-required="(3) Approved savings certificate" data-number="(3) Approved savings certificate"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">(4) Debenture, stock or shares <span class="required-star">*</span></label><asp:TextBox ID="txtInvstInApprDebentureOrDebentureStock_StockOrShares" runat="server" ClientIDMode="Static" CssClass="form-control" Text="0" data-required="(4) Debenture, stock or shares" data-number="(4) Debenture, stock or shares"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">(5) Provident fund (PF Act 1925) <span class="required-star">*</span></label><asp:TextBox ID="txtContrPFWhichPFAct1925Applies" runat="server" ClientIDMode="Static" CssClass="form-control" Text="0" data-required="(5) Provident fund (PF Act 1925)" data-number="(5) Provident fund (PF Act 1925)"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">(6) Super annuation fund <span class="required-star">*</span></label><asp:TextBox ID="txtContrSuperAnnuationFund" runat="server" ClientIDMode="Static" CssClass="form-control" Text="0" data-required="(6) Super annuation fund" data-number="(6) Super annuation fund"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">(7) Benevolent fund and group insurance <span class="required-star">*</span></label><asp:TextBox ID="txtContrBenevolentFundAndGroupInsurPremium" runat="server" ClientIDMode="Static" CssClass="form-control" Text="0" data-required="(7) Benevolent fund and group insurance" data-number="(7) Benevolent fund and group insurance"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">(8) Zakat fund <span class="required-star">*</span></label><asp:TextBox ID="txtContrZakatFund" runat="server" ClientIDMode="Static" CssClass="form-control" Text="0" data-required="(8) Zakat fund" data-number="(8) Zakat fund"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">(9) Others <span class="required-star">*</span></label><asp:TextBox ID="txtOthers" runat="server" ClientIDMode="Static" CssClass="form-control" Text="0" data-required="(9) Others" data-number="(9) Others"></asp:TextBox></div>
</div><p class="tax-hint">The company provident fund of the employee is added automatically, do not enter it here.</p>
                                <div class="tax-btns">
                                    <asp:Button ID="btnSave" ClientIDMode="Static" CssClass="tax-btn tax-btn-primary" runat="server" Text="Save" OnClientClick="return taxValidate();" OnClick="btnSave_Click" />
                                    <asp:Button ID="btnNew" ClientIDMode="Static" CssClass="tax-btn" runat="server" Text="New" OnClick="btnNew_Click" />
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-12">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-list"></i> Investments of the selected employee</h5></div>
                            <div class="asset-card__body">
                                <div class="tax-table-wrap"><asp:GridView ID="gvvatraxrateSettings" runat="server" CssClass="tax-table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="SL,EmpId" OnRowCommand="gvvatraxrateSettings_RowCommand" OnRowDataBound="gvvatraxrateSettings_RowDataBound">
                            <EmptyDataTemplate><div class="tax-empty">No investment found. Select an employee to see the list.</div></EmptyDataTemplate>
                            <Columns>
                                <asp:BoundField DataField="InvstYear" HeaderText="Income year" />
                                <asp:BoundField DataField="LifeInsurPremium" HeaderText="(1)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="ContrDepositPensionScheme" HeaderText="(2)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="InvstInApprSavingsCertificate" HeaderText="(3)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="InvstInApprDebentureOrDebentureStock_StockOrShares" HeaderText="(4)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="ContrPFWhichPFAct1925Applies" HeaderText="(5)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="ContrSuperAnnuationFund" HeaderText="(6)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="ContrBenevolentFundAndGroupInsurPremium" HeaderText="(7)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="ContrZakatFund" HeaderText="(8)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="Others" HeaderText="(9)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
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
