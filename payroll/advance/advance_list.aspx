<%@ Page Title="Advance List" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="advance_list.aspx.cs" Inherits="SigmaERP.payroll.advance.advance_list" %>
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
        <advance:Nav runat="server" Title="Advance List" Icon="fa-list-alt" Active="advance/list" Subtitle="Paid, refunded and waived advances" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <div class="asset-card">
            <div class="asset-card__header"><h5><i class="fas fa-filter"></i> Filter</h5></div>
            <div class="asset-card__body">
                <asp:UpdatePanel ID="UpdatePanel1" runat="server">
                    <Triggers>
                        <asp:AsyncPostBackTrigger ControlID="btnSearch" />
                    </Triggers>
                    <ContentTemplate>
                        <div class="tax-grid bonus-search">
                            <div class="tax-field" runat="server" visible="false"><label class="form-label">Company</label><asp:DropDownList ID="ddlCompanyList" ClientIDMode="Static" CssClass="form-control" runat="server"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Employee type</label><asp:RadioButtonList runat="server" ClientIDMode="Static" ID="rblEmpType" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"></asp:RadioButtonList></div>
                            <div class="tax-field"><label class="form-label">Status</label><asp:DropDownList ID="ddlStatus" ClientIDMode="Static" CssClass="form-control" runat="server"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Card no</label><asp:TextBox runat="server" ClientIDMode="Static" ID="txtEmpCardNo" CssClass="form-control"></asp:TextBox></div>
                            <div class="tax-btns tax-field"><asp:Button runat="server" ID="btnSearch" CssClass="tax-btn" Text="Search" OnClick="btnSearch_Click" /></div>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
                <asp:UpdateProgress ID="UpdateProgress1" runat="server"><ProgressTemplate><div class="tax-busy">Please wait, processing</div></ProgressTemplate></asp:UpdateProgress>
            </div>
        </div>
        <div class="asset-card">
            <div class="asset-card__header"><h5><i class="fas fa-list"></i> Closed advances</h5></div>
            <div class="asset-card__body">
                <asp:UpdatePanel runat="server" ID="up2" UpdateMode="Conditional">
                    <Triggers>
                        <asp:AsyncPostBackTrigger ControlID="btnSearch" EventName="Click" />
                    </Triggers>
                    <ContentTemplate>
                        <div class="tax-table-wrap">
                            <asp:GridView ID="gvAdvanceInfo" CssClass="tax-table" GridLines="None" runat="server" DataKeyNames="LoanID" AutoGenerateColumns="false" AllowPaging="True" OnPageIndexChanging="gvAdvanceInfo_PageIndexChanging" PageSize="25" OnRowDataBound="gvAdvanceInfo_RowDataBound" OnRowCommand="gvAdvanceInfo_RowCommand">
                                <PagerStyle CssClass="bonus-pager" />
                                <EmptyDataTemplate><div class="tax-empty">No advance found.</div></EmptyDataTemplate>
                                <Columns>
                                    <asp:TemplateField HeaderText="SL"><ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate></asp:TemplateField>
                                    <asp:BoundField DataField="EmpCardNo" HeaderText="Card no" />
                                    <asp:BoundField DataField="EmpName" HeaderText="Name" />
                                    <asp:BoundField DataField="LoanAmount" HeaderText="Advance" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="InstallmentAmount" HeaderText="Installment" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="DeductFrom" HeaderText="Deduct from" />
                                    <asp:BoundField DataField="LastInstallmentMonth" HeaderText="Last installment" />
                                    <asp:BoundField DataField="PaidAmount" HeaderText="Paid" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="DueAmount" HeaderText="Due" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:TemplateField HeaderText="Status"><ItemTemplate><span class="advance-status"><asp:Label runat="server" ClientIDMode="Static" ID="lblStatus" CssClass='<%#Bind("Status") %>' Text='<%# Bind("Status") %>'></asp:Label></span></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Document"><ItemTemplate><asp:HyperLink runat="server" ClientIDMode="Static" ID="hlAttachment" Target="_blank" CssClass="tax-link">View</asp:HyperLink></ItemTemplate></asp:TemplateField>
                                    <asp:BoundField DataField="StatusDate" HeaderText="Date" />
                                    <asp:BoundField DataField="StatusNote" HeaderText="Comment" />
                                </Columns>
                            </asp:GridView>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>
    </div>
        </asp:Content>
