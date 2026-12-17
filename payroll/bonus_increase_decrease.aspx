<%@ Page Title="Bonus Increase and Decrease" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="bonus_increase_decrease.aspx.cs" Inherits="SigmaERP.payroll.bonus_decrease" %>
<%@ Register Src="~/payroll/BonusNav.ascx" TagPrefix="bonus" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <link href="/style/bonus.css" rel="stylesheet" />
    <script src="/scripts/bonus.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <div class="asset-page tax-page bonus-page">
        <bonus:Nav runat="server" Title="Bonus Increase and Decrease" Icon="fa-exchange-alt" Active="bonus/bonus-inc-dec" Subtitle="Adjust one employee's bonus" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ID="up1" runat="server" UpdateMode="Conditional">
            <Triggers>
                <asp:AsyncPostBackTrigger ControlID="btnSearch" />
                <asp:AsyncPostBackTrigger ControlID="ddlCompanyList" />
                <asp:AsyncPostBackTrigger ControlID="ddlBonusType" />
            </Triggers>
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-search"></i> Find employees</h5></div>
                    <div class="asset-card__body">
                        <h1 runat="server" visible="false" id="WarningMessage" class="bonus-warning">You do not have access permission.</h1>
                        <table runat="server" visible="true" id="tblGenerateType" class="bonus-block">
                            <tr>
                                <td><div class="tax-grid bonus-search">
                                    <div class="tax-field"><label class="form-label">Company</label><asp:DropDownList ID="ddlCompanyList" runat="server" AutoPostBack="true" CssClass="form-control" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged"></asp:DropDownList></div>
                                    <div class="tax-field"><label class="form-label">Bonus type</label><asp:DropDownList ID="ddlBonusType" runat="server" ClientIDMode="Static" CssClass="form-control" AutoPostBack="True" OnSelectedIndexChanged="ddlBonusType_SelectedIndexChanged"></asp:DropDownList></div>
                                    <div class="tax-field"><label class="form-label">Card no</label><asp:TextBox ID="txtEmpCardNo" runat="server" ClientIDMode="Static" placeholder="For certain employee" CssClass="form-control"></asp:TextBox></div>
                                    <div class="tax-btns tax-field"><asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="tax-btn" OnClick="btnSearch_Click" /></div>
                                </div></td>
                            </tr>
                        </table>
                    </div>
                </div>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-users"></i> Employee bonus</h5></div>
                    <div class="asset-card__body">
                        <div class="tax-table-wrap">
                            <asp:GridView ID="gvBonusList" CssClass="tax-table" GridLines="None" runat="server" AutoGenerateColumns="false" DataKeyNames="SL" OnRowCommand="gvBonusList_RowCommand" OnRowDataBound="gvBonusList_RowDataBound">
                                <EmptyDataTemplate><div class="tax-empty">No employee found.</div></EmptyDataTemplate>
                                <Columns>
                                    <asp:TemplateField HeaderText="SL"><ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate></asp:TemplateField>
                                    <asp:BoundField DataField="EmpCardNo" HeaderText="Card no" />
                                    <asp:BoundField DataField="EmpName" HeaderText="Name" />
                                    <asp:BoundField DataField="DsgName" HeaderText="Designation" />
                                    <asp:BoundField DataField="EmpJoiningDate" HeaderText="Joining date" />
                                    <asp:BoundField DataField="PresentSalary" HeaderText="Gross" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="BasicSalary" HeaderText="Basic" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="BonusAmount" HeaderText="Bonus" ItemStyle-CssClass="num bonus-strong" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="Percentage" HeaderText="Bonus (%)" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:TemplateField HeaderText="Amount"><ItemTemplate>
                                        <asp:TextBox ID="txtInDe_Crease" runat="server" Enabled="false" Text="0" CssClass="bonus-cell" autocomplete="off"></asp:TextBox>
                                    </ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Change"><ItemTemplate>
                                        <div class="bonus-row-btns">
                                            <asp:Button ID="btnIncrease" Text="Increase" runat="server" CssClass="tax-link bonus-up" CommandName="Increase" CommandArgument="<%#((GridViewRow)Container).RowIndex %>" />
                                            <asp:Button ID="btnDecrease" Text="Decrease" runat="server" CssClass="tax-link tax-link-danger" CommandName="Decrease" CommandArgument="<%#((GridViewRow)Container).RowIndex %>" />
                                        </div>
                                    </ItemTemplate></asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
