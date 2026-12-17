<%@ Page Title="Advance" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="advance_index.aspx.cs" Inherits="SigmaERP.payroll.advance_index" %>
<%@ Register Src="~/payroll/advance/AdvanceNav.ascx" TagPrefix="advance" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <link href="/style/bonus.css" rel="stylesheet" />
    <script src="/scripts/bonus.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <div class="asset-page tax-page bonus-page">
        <advance:Nav runat="server" Title="Advance" Icon="fa-hand-holding-usd" Active="" Subtitle="Employee advance, installments and reports" />
        <% if (IsRouteExists("advance")) { %>
        <div class="tax-tiles">
            <% if (IsRouteExists("advance/advance")) { %><a class="tax-tile" href="/hrms/advance/advance"><i class="fas fa-file-invoice-dollar"></i><div><b>Advance Entry Panel</b><span>Current advances of employees</span></div></a><% } %>
            <% if (IsRouteExists("advance/adv-monthly-installment")) { %><a class="tax-tile" href="/hrms/advance/adv-monthly-installment"><i class="fas fa-calendar-day"></i><div><b>Monthly Installment Setup</b><span>Installments to cut this month</span></div></a><% } %>
            <% if (IsRouteExists("advance/advance-report")) { %><a class="tax-tile" href="/hrms/advance/advance-report"><i class="fas fa-file-alt"></i><div><b>Advance Reports</b><span>Information and details</span></div></a><% } %>
            <% if (IsRouteExists("advance/list")) { %><a class="tax-tile" href="/hrms/advance/list"><i class="fas fa-list-alt"></i><div><b>Advance List</b><span>Paid, refunded and waived</span></div></a><% } %>
        </div>
        <% } %>
    </div>
</asp:Content>
