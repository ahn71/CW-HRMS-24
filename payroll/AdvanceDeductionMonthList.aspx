<%@ Page Title="Advance Deduction Months" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="AdvanceDeductionMonthList.aspx.cs" Inherits="SigmaERP.payroll.AdvanceDeductionMonthList" %>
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
        <advance:Nav runat="server" Title="Advance Deduction Months" Icon="fa-calendar-check" Active="" Subtitle="Months in which an advance was deducted" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel runat="server" ID="up1" UpdateMode="Conditional">
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-list"></i> <asp:Label runat="server" ID="lblTtile">Advance Deduction Month List</asp:Label></h5></div>
                    <div class="asset-card__body">
                        <div class="tax-table-wrap">
                            <asp:GridView ID="gvAdvaceList" runat="server" CssClass="tax-table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="AdvanceId" OnRowCommand="gvAdvaceList_RowCommand">
                                <EmptyDataTemplate><div class="tax-empty">No advance found.</div></EmptyDataTemplate>
                                <Columns>
                                    <asp:TemplateField Visible="False"><ItemTemplate><asp:HiddenField ID="HiddenField1" runat="server" Value='<%# Bind("AdvanceId") %>' /></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="View"><ItemTemplate><asp:Button ID="btnEdit" Text="Deduction Months" runat="server" CssClass="tax-link" CommandName="ADML" CommandArgument="<%#((GridViewRow)Container).RowIndex %>" /></ItemTemplate></asp:TemplateField>
                                    <asp:BoundField DataField="EmpCardNo" HeaderText="Card no" />
                                    <asp:BoundField DataField="EmpName" HeaderText="Name" />
                                    <asp:BoundField DataField="AdvanceAmount" HeaderText="Advance" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="InstallmentNo" HeaderText="Ins. no" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="InstallmentAmount" HeaderText="Ins. amount" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="StartMonth" HeaderText="Start month" />
                                    <asp:BoundField DataField="EntryDate" HeaderText="Date" />
                                    <asp:BoundField DataField="EmpType" HeaderText="Type" />
                                    <asp:BoundField DataField="PaidInstallmentNo" HeaderText="Paid ins. no" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>
                </div>
                <input type="button" id="btnShow" runat="server" value="ClickME" style="display: none" />
                <asp:ModalPopupExtender runat="server" ID="mpe1" PopupControlID="Panel1" TargetControlID="btnShow" CancelControlID="btnClose" BackgroundCssClass="advance-modal-back"></asp:ModalPopupExtender>
                <asp:Panel ID="Panel1" runat="server" CssClass="advance-modal" Style="display: none">
                    <div class="advance-modal__head">
                        <b>Installment Paid Month List</b>
                        <asp:ImageButton ID="btnClose" runat="server" CssClass="advance-modal__close" ImageUrl="~/images/icon/close03.png" AlternateText="Close" />
                    </div>
                    <div class="tax-table-wrap">
                        <asp:GridView ID="gvSettingsMonths" CssClass="tax-table" GridLines="None" AutoGenerateColumns="false" runat="server">
                            <EmptyDataTemplate><div class="tax-empty">No installment has been paid yet.</div></EmptyDataTemplate>
                            <Columns>
                                <asp:BoundField DataField="InstallmentAmount" HeaderText="Ins. amount" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="PaidInstallmentNo" HeaderText="Paid ins. no" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                <asp:BoundField DataField="PaidMonth" HeaderText="Paid month" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </asp:Panel>
                <asp:Label runat="server" ID="Label1"></asp:Label>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
