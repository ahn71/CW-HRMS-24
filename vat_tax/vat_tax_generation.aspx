<%@ Page Title="Tax Process" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="vat_tax_generation.aspx.cs" Inherits="SigmaERP.vat_tax.vat_tax_generation" %>
<%@ Register Src="~/vat_tax/TaxNav.ascx" TagPrefix="tax" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <script src="/scripts/vat-tax.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" AsyncPostBackTimeout="900"></asp:ScriptManager>
    <div class="asset-page tax-page">
        <tax:Nav runat="server" Title="Tax Process" Icon="fa-cogs" Active="vat-tax/process" Subtitle="Calculate the yearly tax and the monthly deduction" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ID="up2" runat="server">
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-play"></i> Generate tax</h5></div>
                    <div class="asset-card__body">
                                <div class="tax-field"><label class="form-label">Generate for <span class="required-star">*</span></label><asp:RadioButtonList ID="rbGenaratingType" runat="server" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal" AutoPostBack="true" OnSelectedIndexChanged="rbGenaratingType_SelectedIndexChanged"><asp:ListItem Selected="True" Value="0">All employees</asp:ListItem><asp:ListItem Value="1">One employee</asp:ListItem></asp:RadioButtonList></div>
                        <div class="tax-grid">
                                <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlCompanyList" runat="server" ClientIDMode="Static" CssClass="form-control " AutoPostBack="true" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Tax period <span class="required-star">*</span></label><asp:DropDownList ID="ddlTaxYears" runat="server" ClientIDMode="Static" CssClass="form-control " ></asp:DropDownList></div>
                            <asp:Panel ID="pnlEmployee" runat="server" Visible="false">
                                <div class="tax-field"><label class="form-label">Employee <span class="required-star">*</span></label><asp:DropDownList ID="ddlEmpCardNo" runat="server" ClientIDMode="Static" CssClass="form-control tax-search" ></asp:DropDownList></div>
                            </asp:Panel>
                        </div>
                        <p class="tax-hint">You can generate again at any time. Months already deducted from salary are kept, and the remaining tax is spread over the remaining months.</p>
                        <div class="tax-btns"><asp:Button ID="btnGenerate" CssClass="tax-btn tax-btn-primary" ClientIDMode="Static" runat="server" Text="Generate" OnClick="btnGenerate_Click" /></div>
                        <asp:UpdateProgress ID="UpdateProgress1" runat="server" AssociatedUpdatePanelID="up2"><ProgressTemplate><div class="tax-busy">Please wait, processing</div></ProgressTemplate></asp:UpdateProgress>
                    </div>
                </div>
                <asp:Panel ID="pnlResult" runat="server" Visible="false">
                    <div class="tax-stats">
                        <div class="tax-stat"><asp:Label ID="lblDone" runat="server"></asp:Label>Employees generated</div>
                        <div class="tax-stat"><asp:Label ID="lblProblem" runat="server"></asp:Label>Employees with a problem</div>
                        <div class="tax-stat"><asp:Label ID="lblTotal" runat="server"></asp:Label>Total monthly tax (Tk)</div>
                    </div>
                    <div class="asset-card">
                        <div class="asset-card__header"><h5><i class="fas fa-exclamation-circle"></i> Problems</h5></div>
                        <div class="asset-card__body tax-table-wrap">
                            <asp:GridView ID="gvProblems" runat="server" CssClass="tax-table" GridLines="None" AutoGenerateColumns="False">
                                <EmptyDataTemplate><div class="tax-empty">No problem found.</div></EmptyDataTemplate>
                                <Columns>
                                    <asp:BoundField DataField="Employee" HeaderText="Employee" />
                                    <asp:BoundField DataField="Problem" HeaderText="Problem" />
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>
                </asp:Panel>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
