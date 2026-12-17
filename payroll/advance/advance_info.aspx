<%@ Page Title="Advance Reports" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="advance_info.aspx.cs" Inherits="SigmaERP.payroll.advance_info" %>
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
        <advance:Nav runat="server" Title="Advance Reports" Icon="fa-file-alt" Active="advance/advance-report" Subtitle="Advance information and details" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ID="up1" runat="server" UpdateMode="Conditional">
            <Triggers>
                <asp:AsyncPostBackTrigger ControlID="ddlCompanyName" />
                <asp:AsyncPostBackTrigger ControlID="rblGenerateType" />
                <asp:AsyncPostBackTrigger ControlID="ddlSelectMonth" />
            </Triggers>
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-filter"></i> Report options</h5></div>
                    <div class="asset-card__body">
                        <h1 runat="server" visible="false" id="WarningMessage" class="bonus-warning">You do not have access permission.</h1>
                        <table runat="server" visible="true" id="tblGenerateType" class="bonus-block">
                            <tr>
                                <td><div class="tax-field"><label class="form-label">Report</label><asp:RadioButtonList ID="rblReportType" runat="server" CssClass="tax-radio" RepeatDirection="Horizontal" RepeatLayout="Flow">
                                        <asp:ListItem Selected="True" Value="allInfo">All Advance Info</asp:ListItem>
                                        <asp:ListItem Value="allDetails">All Advance Details</asp:ListItem>
                                    </asp:RadioButtonList></div></td>
                            </tr>
                            <tr id="trForCompanyList" runat="server">
                                <td><div class="tax-grid">
                                    <div class="tax-field"><label class="form-label">Company</label><asp:DropDownList ID="ddlCompanyName" runat="server" ClientIDMode="Static" CssClass="form-control" AutoPostBack="True" OnSelectedIndexChanged="ddlCompanyName_SelectedIndexChanged"></asp:DropDownList></div>
                                    <div class="tax-field"><label class="form-label">Employees</label><asp:RadioButtonList ID="rblGenerateType" runat="server" CssClass="tax-radio" RepeatDirection="Horizontal" RepeatLayout="Flow" AutoPostBack="True" OnSelectedIndexChanged="rblGenerateType_SelectedIndexChanged">
                                        <asp:ListItem Selected="True" Text="All" Value="0"></asp:ListItem>
                                        <asp:ListItem Selected="False" Text="Individual" Value="1"></asp:ListItem>
                                    </asp:RadioButtonList></div>
                                </div></td>
                                <td style="display: none"><asp:DropDownList ID="ddlSelectMonth" runat="server" ClientIDMode="Static" CssClass="form-control" AutoPostBack="True"></asp:DropDownList></td>
                            </tr>
                            <tr style="display: none">
                                <td><asp:DropDownList Visible="true" ID="ddlShiftName" runat="server" ClientIDMode="Static" CssClass="form-control" AutoPostBack="True" OnSelectedIndexChanged="ddlShiftName_SelectedIndexChanged"></asp:DropDownList></td>
                            </tr>
                            <tr>
                                <td><div class="tax-grid">
                                    <div class="tax-field"><label class="form-label">Employee type</label><asp:RadioButtonList ID="rblEmpType" runat="server" CssClass="tax-radio" RepeatDirection="Horizontal" RepeatLayout="Flow"></asp:RadioButtonList></div>
                                    <div class="tax-field"><label class="form-label">Card no</label><asp:TextBox ID="txtEmpCardNo" runat="server" ClientIDMode="Static" placeholder="For individual" CssClass="form-control" Enabled="False"></asp:TextBox></div>
                                </div></td>
                            </tr>
                        </table>
                        <asp:Panel ID="pnl1" runat="server">
                            <div id="divDepartmentList" runat="server">
                                <label class="form-label">Departments <span class="required-star">*</span></label>
                                <div class="tax-picker">
                                    <asp:ListBox ID="lstAll" runat="server" SelectionMode="Multiple"></asp:ListBox>
                                    <div class="tax-picker__btns">
                                        <asp:Button ID="btnAddItem" CssClass="tax-btn" runat="server" Text="&gt;" ToolTip="Add selected" OnClick="btnAddItem_Click" />
                                        <asp:Button ID="btnAddAllItem" CssClass="tax-btn" runat="server" Text="&gt;&gt;" ToolTip="Add all" OnClick="btnAddAllItem_Click" />
                                        <asp:Button ID="btnRemoveItem" CssClass="tax-btn" runat="server" Text="&lt;" ToolTip="Remove selected" OnClick="btnRemoveItem_Click" />
                                        <asp:Button ID="btnRemoveAllItem" CssClass="tax-btn" runat="server" Text="&lt;&lt;" ToolTip="Remove all" OnClick="btnRemoveAllItem_Click" />
                                    </div>
                                    <asp:ListBox ID="lstSelected" runat="server" ClientIDMode="Static" SelectionMode="Multiple"></asp:ListBox>
                                </div>
                            </div>
                        </asp:Panel>
                        <div class="tax-btns bonus-actions">
                            <asp:Button ID="btnPreview" runat="server" CssClass="tax-btn" Text="Preview" OnClick="btnPreview_Click" />
                            <asp:Button ID="Button3" runat="server" Text="Close" PostBackUrl="~/payroll_default.aspx" CssClass="tax-btn" />
                        </div>
                        <asp:UpdateProgress ID="UpdateProgress1" runat="server"><ProgressTemplate><div class="tax-busy">Please wait, processing</div></ProgressTemplate></asp:UpdateProgress>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
    <script type="text/javascript">
        function InputValidationBasket() {
            try {

                if ($('#txtEmpCardNo').val().trim().length < 4) {
                    showMessage('Please select To Date', 'error');
                    $('#txtToDate').focus(); return true;
                }
                return true;
            }
            catch (exception) {
                showMessage(exception, error)
            }
        }

        function CloseWindowt() {
            window.close();
        }

        function goToNewTabandWindow(url) {
            window.open(url);

        }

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
