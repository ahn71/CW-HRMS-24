<%@ Page Title="VAT and Tax" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="vat_tax_index.aspx.cs" Inherits="SigmaERP.vat_tax.vat_tax_index" %>
<%@ Register Src="~/vat_tax/TaxNav.ascx" TagPrefix="tax" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <script src="/scripts/vat-tax.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" AsyncPostBackTimeout="900"></asp:ScriptManager>
    <div class="asset-page tax-page">
        <tax:Nav runat="server" Title="VAT and Tax" Icon="fa-landmark" Active="" Subtitle="Salary income tax setup, process and reports" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <div class="tax-tiles">
            <% if (IsRouteExists("vat-tax-root/vat-tax-allowance")) { %><a class="tax-tile" href="/hrms/vat-tax-root/vat-tax-allowance"><i class="fas fa-sliders-h"></i><div><b>Allowance Calculation</b><span>Basic, medical and PF percentages</span></div></a><% } %>
            <% if (IsRouteExists("vat-tax-root/rate")) { %><a class="tax-tile" href="/hrms/vat-tax-root/rate"><i class="fas fa-percent"></i><div><b>Tax Rates</b><span>Income tax slabs</span></div></a><% } %>
            <% if (IsRouteExists("vat-tax-root/tax-free")) { %><a class="tax-tile" href="/hrms/vat-tax-root/tax-free"><i class="fas fa-shield-alt"></i><div><b>Tax Free Allowance</b><span>Limits before 2023</span></div></a><% } %>
            <% if (IsRouteExists("vat-tax-root/rebatable-rate-set")) { %><a class="tax-tile" href="/hrms/vat-tax-root/rebatable-rate-set"><i class="fas fa-hand-holding-usd"></i><div><b>Rebate Rates</b><span>Rebate slabs before 2023</span></div></a><% } %>
            <% if (IsRouteExists("vat-tax-root/years-setup")) { %><a class="tax-tile" href="/hrms/vat-tax-root/years-setup"><i class="fas fa-calendar-alt"></i><div><b>Tax Years Setup</b><span>Probable and final periods</span></div></a><% } %>
            <% if (IsRouteExists("vat-tax-root/investment")) { %><a class="tax-tile" href="/hrms/vat-tax-root/investment"><i class="fas fa-piggy-bank"></i><div><b>Investment</b><span>Yearly employee investment</span></div></a><% } %>
            <% if (IsRouteExists("vat-tax/process")) { %><a class="tax-tile" href="/hrms/vat-tax/process"><i class="fas fa-cogs"></i><div><b>Tax Process</b><span>Generate monthly tax</span></div></a><% } %>
            <% if (IsRouteExists("vat-tax/report")) { %><a class="tax-tile" href="/hrms/vat-tax/report"><i class="fas fa-file-invoice-dollar"></i><div><b>Tax Reports</b><span>Individual reports and tax sheet</span></div></a><% } %>
        </div>
    </div>
</asp:Content>
