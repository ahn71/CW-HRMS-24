<%@ Page Title="Festival Bonus Sheet" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="festival_bonus.aspx.cs" Inherits="SigmaERP.payroll.festival_bonus" %>
<%@ Register Src="~/payroll/BonusNav.ascx" TagPrefix="bonus" TagName="Nav" %>
<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="asp" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <link href="/style/bonus.css" rel="stylesheet" />
    <script src="/scripts/bonus.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <div class="asset-page tax-page bonus-page">
        <bonus:Nav runat="server" Title="Festival Bonus Sheet" Icon="fa-gift" Active="" Subtitle="Festival bonus sheet and bank list" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ID="up1" runat="server" UpdateMode="Conditional">
            <Triggers>
                <asp:AsyncPostBackTrigger ControlID="rblSelectEmployeeType" />
                <asp:AsyncPostBackTrigger ControlID="ddlDivisionName" />
            </Triggers>
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-filter"></i> Report options</h5></div>
                    <div class="asset-card__body">
                        <div class="tax-grid">
                            <div class="tax-field"><label class="form-label">Bonus type</label><asp:DropDownList ID="ddlMonthID" ClientIDMode="Static" CssClass="form-control" OnChange="getSalaryMonth();" runat="server"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Division</label><asp:DropDownList ID="ddlDivisionName" CssClass="form-control" runat="server" OnSelectedIndexChanged="ddlDivisionName_SelectedIndexChanged" AutoPostBack="True"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Individual card</label><asp:DropDownList ID="ddlCardNo" CssClass="form-control" runat="server"></asp:DropDownList></div>
                        </div>
                        <div class="tax-grid">
                            <div class="tax-field"><label class="form-label">Employee type</label><asp:RadioButtonList ID="rbEmpTypeList" runat="server" CssClass="tax-radio" RepeatLayout="Flow" AutoPostBack="True" OnSelectedIndexChanged="rbEmpTypeList_SelectedIndexChanged"></asp:RadioButtonList></div>
                            <div class="tax-field"><label class="form-label">Language</label><asp:RadioButtonList ID="rbLanguage" runat="server" CssClass="tax-radio" RepeatLayout="Flow" AutoPostBack="True">
                                    <asp:ListItem Value="0">Bangla</asp:ListItem>
                                    <asp:ListItem Value="1" Selected="True">English</asp:ListItem>
                                </asp:RadioButtonList></div>
                        </div>
                        <div class="tax-field"><asp:RadioButtonList ID="rblSelectEmployeeType" runat="server" CssClass="tax-radio" RepeatLayout="Flow" AutoPostBack="True" OnSelectedIndexChanged="rblSelectEmployeeType_SelectedIndexChanged" RepeatDirection="Horizontal"></asp:RadioButtonList></div>
                        <label class="form-label">Selected items</label>
                        <div class="tax-picker">
                            <asp:ListBox ID="lstAll" runat="server"></asp:ListBox>
                            <div class="tax-picker__btns">
                                <asp:Button ID="btnAddItem" CssClass="tax-btn" runat="server" Text="&gt;" ToolTip="Add selected" OnClick="btnAddItem_Click" />
                                <asp:Button ID="btnAddAllItem" CssClass="tax-btn" runat="server" Text="&gt;&gt;" ToolTip="Add all" OnClick="btnAddAllItem_Click" />
                                <asp:Button ID="btnRemoveItem" CssClass="tax-btn" runat="server" Text="&lt;" ToolTip="Remove selected" OnClick="btnRemoveItem_Click" />
                                <asp:Button ID="btnRemoveAllItem" CssClass="tax-btn" runat="server" Text="&lt;&lt;" ToolTip="Remove all" OnClick="btnRemoveAllItem_Click" />
                            </div>
                            <asp:ListBox ID="lstSelected" runat="server"></asp:ListBox>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ID="up2" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
                <div class="tax-btns">
                    <asp:Button ID="btnPreview" CssClass="tax-btn" runat="server" Text="Preview" OnClick="btnPreview_Click" />
                    <asp:Button ID="btnBankBonusList" CssClass="tax-btn" runat="server" Text="Bank Bonus List" OnClick="btnBankBonusList_Click" />
                    <asp:Button ID="Button3" runat="server" Text="Close" PostBackUrl="~/default.aspx" CssClass="tax-btn" />
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
    <script type="text/javascript">
        function getSalaryMonth() {

            var val = document.getElementById('ddlMonthID').value;
            document.getElementById('txtMonthId').value = val;

        }

        function CloseWindowt() {
            window.close();
        }

        function goToNewTabandWindow(url) {
            window.open(url);

        }

    </script>
</asp:Content>
