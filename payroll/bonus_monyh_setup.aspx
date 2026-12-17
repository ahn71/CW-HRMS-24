<%@ Page Title="Bonus Month Setup" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="bonus_monyh_setup.aspx.cs" Inherits="SigmaERP.payroll.bonud_monyh_setup" %>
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
        <bonus:Nav runat="server" Title="Bonus Month Setup" Icon="fa-calendar-alt" Active="bonus/bonus-month-setup" Subtitle="Service slabs and percentages (actual)" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ID="up1" runat="server" UpdateMode="Conditional">
            <Triggers>
                <asp:PostBackTrigger ControlID="chkAttendnaceStatus" />
            </Triggers>
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__body">
                    <asp:TabContainer ID="tc1" runat="server" CssClass="bonus-tabs" AutoPostBack="true" OnActiveTabChanged="tc1_ActiveTabChanged" ActiveTabIndex="0">
                        <asp:TabPanel ID="tab1" runat="server" TabIndex="0">
                            <HeaderTemplate>Bonus Month Setup</HeaderTemplate>
                            <ContentTemplate>
                                <div class="tax-grid">
                                    <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlComapnyList" runat="server" ClientIDMode="Static" CssClass="form-control" AutoPostBack="True" OnSelectedIndexChanged="ddlComapnyList_SelectedIndexChanged"></asp:DropDownList></div>
                                    <div class="tax-field"><label class="form-label">Bonus name <span class="required-star">*</span></label><asp:DropDownList ID="dlSelectBonusYearAndType" runat="server" ClientIDMode="Static" CssClass="form-control" AutoPostBack="True" OnSelectedIndexChanged="dlSelectBonusYearAndType_SelectedIndexChanged"></asp:DropDownList></div>
                                </div>
                                <asp:Label ID="lblStatus" runat="server" CssClass="bonus-status"></asp:Label>
                                <div class="tax-table-wrap">
                                    <asp:GridView runat="server" ID="gvBonusMonthList" CssClass="tax-table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="SL" OnRowDataBound="gvSetupedList_RowDataBound">
                                        <Columns>
                                            <asp:BoundField DataField="SlabType" HeaderText="Slab type" />
                                            <asp:BoundField DataField="EquivalentMonth" HeaderText="Equivalent month" />
                                            <asp:TemplateField HeaderText="Equivalent days"><ItemTemplate>
                                                <asp:TextBox ID="txtEquivalentdays" runat="server" TextMode="SingleLine" CssClass="bonus-cell" Text='<%#(Eval("EquivalentDays").ToString())%>' AutoComplete="off" MaxLength="3"></asp:TextBox>
                                            </ItemTemplate></asp:TemplateField>
                                            <asp:TemplateField HeaderText="Chosen"><ItemTemplate>
                                                <asp:CheckBox ID="chkChosen" runat="server" Checked='<%#bool.Parse(Eval("Chosen").ToString())%>' AutoPostBack="true" />
                                            </ItemTemplate></asp:TemplateField>
                                            <asp:TemplateField HeaderText="Percent (%)"><ItemTemplate>
                                                <asp:TextBox ID="txtPercentage" runat="server" TextMode="SingleLine" CssClass="bonus-cell" Text='<%#(Eval("Percentage").ToString())%>' AutoComplete="off" MaxLength="3"></asp:TextBox>
                                            </ItemTemplate></asp:TemplateField>
                                        </Columns>
                                    </asp:GridView>
                                </div>
                                <asp:Button ID="btnPopup" runat="server" Style="display: none;" Text="Close" />
                            </ContentTemplate>
                        </asp:TabPanel>
                        <asp:TabPanel runat="server" ID="tab2" TabIndex="1">
                            <HeaderTemplate>Setup List</HeaderTemplate>
                            <ContentTemplate>
                                <div class="tax-table-wrap">
                                    <asp:GridView runat="server" ID="gvSetupedList" CssClass="tax-table" GridLines="None" AutoGenerateColumns="False" OnRowDataBound="gvSetupedList_RowDataBound">
                                        <EmptyDataTemplate><div class="tax-empty">No bonus month is set up yet.</div></EmptyDataTemplate>
                                        <Columns>
                                            <asp:TemplateField><HeaderTemplate>SL</HeaderTemplate><ItemTemplate><%#Container.DataItemIndex+1 %></ItemTemplate></asp:TemplateField>
                                            <asp:BoundField DataField="BonusType" HeaderText="Bonus title" />
                                            <asp:BoundField DataField="SetupedDate" HeaderText="Setup date" />
                                        </Columns>
                                    </asp:GridView>
                                </div>
                            </ContentTemplate>
                        </asp:TabPanel>
                    </asp:TabContainer>
                    <div runat="server" id="footer">
                        <table id="tblGenreateType" runat="server" visible="False" class="bonus-block">
                            <tr runat="server">
                                <td runat="server">
                                    <div class="tax-grid">
                                        <div class="tax-field"><label class="form-label">Bonus generate on</label><asp:RadioButtonList ID="rblGenerateType" runat="server" CssClass="tax-radio" RepeatDirection="Horizontal" RepeatLayout="Flow">
                                            <asp:ListItem Value="Gross Salary">Gross Salary</asp:ListItem>
                                            <asp:ListItem Selected="True">Basic Salary</asp:ListItem>
                                        </asp:RadioButtonList></div>
                                        <div class="tax-field"><label class="form-label">Attendance</label><asp:CheckBox runat="server" ID="chkAttendnaceStatus" Text="Depends on attendance status" OnCheckedChanged="chkAttendnaceStatus_CheckedChanged" AutoPostBack="true" CssClass="bonus-check" /></div>
                                    </div>
                                </td>
                            </tr>
                        </table>
                        <div runat="server" id="attStatusList" visible="false" class="bonus-checks">
                            <asp:CheckBox runat="server" ID="chekALL" Text="ALL" CssClass="bonus-check" />
                            <asp:CheckBox runat="server" ID="chkP" Text="P" CssClass="bonus-check" />
                            <asp:CheckBox runat="server" ID="chkA" Text="A" CssClass="bonus-check" />
                            <asp:CheckBox runat="server" ID="chkW" Text="W" CssClass="bonus-check" />
                            <asp:CheckBox runat="server" ID="chkH" Text="H" CssClass="bonus-check" />
                            <asp:CheckBox runat="server" ID="chkL" Text="L" CssClass="bonus-check" />
                        </div>
                    </div>
                    <div class="tax-btns bonus-actions" runat="server" id="btnSection">
                        <asp:Button runat="server" ID="btnSet" Text="Set" CssClass="tax-btn" OnClick="btnSet_Click" />
                        <asp:Button runat="server" ID="btnDelete" Text="Delete" CssClass="tax-btn" OnClientClick="return confirm('Are you sure you want to delete?');" OnClick="btnDelete_Click" />
                    </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
