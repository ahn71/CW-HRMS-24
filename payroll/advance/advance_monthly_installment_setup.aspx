<%@ Page Title="Monthly Installment Setup" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="advance_monthly_installment_setup.aspx.cs" Inherits="SigmaERP.payroll.advance.advance_monthly_installment_setup" %>
<%@ Register Src="~/payroll/advance/AdvanceNav.ascx" TagPrefix="advance" TagName="Nav" %>
<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="asp" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <link href="/style/bonus.css" rel="stylesheet" />
    <script src="/scripts/bonus.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <div class="asset-page tax-page bonus-page">
        <advance:Nav runat="server" Title="Monthly Installment Setup" Icon="fa-calendar-day" Active="advance/adv-monthly-installment" Subtitle="Choose the installments to cut this month" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ID="up1" runat="server" UpdateMode="Conditional">
            <Triggers>
                <asp:AsyncPostBackTrigger ControlID="ddlCompanyList" />
            </Triggers>
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-search"></i> Find advances</h5></div>
                    <div class="asset-card__body">
                        <div class="tax-field"><label class="form-label">Employee type</label><asp:RadioButtonList runat="server" ID="rblEmpType" CssClass="tax-radio" RepeatLayout="Flow" AutoPostBack="true" RepeatDirection="Horizontal"></asp:RadioButtonList></div>
                        <div class="tax-grid bonus-search">
                            <div class="tax-field"><label class="form-label">Company</label><asp:DropDownList ID="ddlCompanyList" runat="server" AutoPostBack="true" CssClass="form-control" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Month</label><asp:TextBox ID="txtDate" runat="server" ClientIDMode="Static" CssClass="form-control" placeholder="MM-yyyy"></asp:TextBox><asp:CalendarExtender ID="CalendarExtender1" TargetControlID="txtDate" Format="MM-yyyy" runat="server"></asp:CalendarExtender></div>
                            <div class="tax-btns tax-field">
                                <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="tax-btn" OnClick="btnSearch_Click" />
                                <asp:Button ID="btnSet" runat="server" Text="Set" CssClass="tax-btn" OnClick="btnSet_Click" />
                            </div>
                        </div>
                        <asp:UpdateProgress ID="UpdateProgress1" runat="server"><ProgressTemplate><div class="tax-busy">Please wait, processing</div></ProgressTemplate></asp:UpdateProgress>
                    </div>
                </div>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-list"></i> <asp:Label runat="server" ID="lblTtile"></asp:Label></h5></div>
                    <div class="asset-card__body">
                        <div class="tax-table-wrap">
                            <asp:GridView ID="gvAdvaceList" runat="server" CssClass="tax-table" GridLines="None" AutoGenerateColumns="false" DataKeyNames="SL,LoanID,EmpID,CompanyID,MonthID" OnRowCommand="gvAdvaceList_RowCommand" OnRowDataBound="gvAdvaceList_RowDataBound" ShowFooter="true">
                                <EmptyDataTemplate><div class="tax-empty">No advance found for this month.</div></EmptyDataTemplate>
                                <Columns>
                                    <asp:TemplateField HeaderText="SL"><ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate></asp:TemplateField>
                                    <asp:BoundField DataField="EmpCardNo" HeaderText="Card no" />
                                    <asp:BoundField DataField="EmpName" HeaderText="Name" />
                                    <asp:BoundField DataField="EmpType" HeaderText="Type" />
                                    <asp:BoundField DataField="LoanAmount" HeaderText="Advance" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="DeductFrom" HeaderText="Start month" />
                                    <asp:BoundField DataField="PaidInstallmentNo" HeaderText="Paid ins. no" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="PaidAmount" HeaderText="Paid" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:TemplateField HeaderText="Due" ItemStyle-CssClass="num" HeaderStyle-CssClass="num"><ItemTemplate><asp:Label ID="lblDueAmount" runat="server" Enabled="false" CssClass="advance-due" Text='<%# Eval("DueAmount")%>'></asp:Label></ItemTemplate></asp:TemplateField>
                                    <asp:BoundField DataField="DefaultInstallmentAmount" HeaderText="Default ins." ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="Month" HeaderText="Cut month" />
                                    <asp:TemplateField HeaderText="Cut amount">
                                        <ItemTemplate><asp:TextBox ID="txtInstallmentAmount" runat="server" Enabled="false" CssClass="bonus-cell" autocomplete="off" Text='<%# Eval("InstallmentAmount")%>'></asp:TextBox></ItemTemplate>
                                        <FooterTemplate>Total: <asp:Label ID="lblTotalInstallmentAmount" Text="0" runat="server" /></FooterTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Choose"><ItemTemplate><asp:CheckBox ID="SelectCheckBox" runat="server" Checked="true" OnCheckedChanged="SelectCheckBox_CheckedChanged" AutoPostBack="true" /></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Change"><ItemTemplate><asp:Button ID="btnEdit" Text="Edit" runat="server" CssClass="tax-link" CommandName="Alter" CommandArgument="<%#((GridViewRow)Container).RowIndex %>" /></ItemTemplate></asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
