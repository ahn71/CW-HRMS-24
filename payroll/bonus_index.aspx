<%@ Page Title="Bonus" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="bonus_index.aspx.cs" Inherits="SigmaERP.payroll.bonus_index" %>
<%@ Register Src="~/payroll/BonusNav.ascx" TagPrefix="bonus" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <link href="/style/bonus.css" rel="stylesheet" />
    <script src="/scripts/bonus.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <div class="asset-page tax-page bonus-page">
        <bonus:Nav runat="server" Title="Bonus" Icon="fa-gift" Active="" Subtitle="Bonus setup, process and reports" />
        <% if (IsRouteExists("bonus")) { %>
        <div class="tax-tiles">
            <% if (IsRouteExists("bonus/bonus-setup")) { %>
            <a runat="server" id="aBonusSetup" class="tax-tile" href="/hrms/bonus/bonus-setup"><i class="fas fa-money-check-alt"></i><div><b>Bonus Setup</b><span>Bonus name, religion and dates</span></div></a>
            <a runat="server" id="aBonusSetupc" class="tax-tile" href="/payroll/bonus_setupc.aspx"><i class="fas fa-money-check-alt"></i><div><b>Bonus Setup</b><span>Bonus name, religion and dates</span></div></a>
            <% } %>
            <% if (IsRouteExists("bonus/bonus-month-setup")) { %>
            <a runat="server" id="aBonusMonthSetup" class="tax-tile" href="/hrms/bonus/bonus-month-setup"><i class="fas fa-calendar-alt"></i><div><b>Bonus Month Setup</b><span>Service slabs and percentages</span></div></a>
            <a runat="server" id="aBonusMonthSetupc" class="tax-tile" href="/payroll/bonus_month_setupc.aspx"><i class="fas fa-calendar-alt"></i><div><b>Bonus Month Setup</b><span>Service slabs and percentages</span></div></a>
            <% } %>
            <% if (IsRouteExists("bonus/bonus-process")) { %>
            <a runat="server" id="aBonusGenerate" class="tax-tile" href="/hrms/bonus/bonus-process"><i class="fas fa-cogs"></i><div><b>Bonus Process</b><span>Generate the bonus sheet</span></div></a>
            <a runat="server" id="aBonusGeneratec" class="tax-tile" href="/payroll/bonus_generationc.aspx"><i class="fas fa-cogs"></i><div><b>Bonus Process</b><span>Generate the bonus sheet</span></div></a>
            <% } %>
            <% if (IsRouteExists("bonus/bonus-inc-dec")) { %>
            <a runat="server" id="aBonusRiseFall" class="tax-tile" href="/hrms/bonus/bonus-inc-dec"><i class="fas fa-exchange-alt"></i><div><b>Increase and Decrease</b><span>Adjust one employee's bonus</span></div></a>
            <% } %>
            <% if (IsRouteExists("bonus/bonus-report")) { %>
            <a runat="server" id="aBonusSheet" class="tax-tile" href="/hrms/bonus/bonus-report"><i class="fas fa-receipt"></i><div><b>Bonus Sheet</b><span>Sheet by department or employee</span></div></a>
            <a runat="server" id="aBonusSheetc" class="tax-tile" href="/payroll/bonus_sheet_Reportc.aspx"><i class="fas fa-receipt"></i><div><b>Bonus Sheet</b><span>Sheet by department or employee</span></div></a>
            <% } %>
            <% if (IsRouteExists("bonus/bonus-summary")) { %>
            <div runat="server" id="aBonusSummary" class="bonus-tile-wrap"><a class="tax-tile" href="/hrms/bonus/bonus-summary"><i class="fas fa-chart-pie"></i><div><b>Bonus Summary</b><span>Totals by department</span></div></a></div>
            <% } %>
            <% if (IsRouteExists("bonus/bonus-miss-report")) { %>
            <a runat="server" id="aBonusMissSheet" class="tax-tile" href="/hrms/bonus/bonus-miss-report"><i class="fas fa-user-times"></i><div><b>Bonus Miss Sheet</b><span>Employees without this bonus</span></div></a>
            <% } %>
        </div>
        <% } %>
    </div>
</asp:Content>
