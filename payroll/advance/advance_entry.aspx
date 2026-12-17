<%@ Page Title="Current Advance List" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="advance_entry.aspx.cs" Inherits="SigmaERP.payroll.advance.advance_entry" %>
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
        <advance:Nav runat="server" Title="Current Advance List" Icon="fa-hand-holding-usd" Active="advance/advance" Subtitle="Edit, refund, waive or close an advance" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <div id="divElementContainer" runat="server" class="asset-card" visible="false">
            <div class="asset-card__header"><h5><i class="fas fa-filter"></i> Filter</h5></div>
            <div class="asset-card__body">
                <asp:UpdatePanel ID="UpdatePanel1" runat="server">
                    <Triggers>
                        <asp:AsyncPostBackTrigger ControlID="btnSearch" />
                        <asp:AsyncPostBackTrigger ControlID="ddlCompanyList" />
                        <asp:AsyncPostBackTrigger ControlID="ddlDepartmentList" />
                    </Triggers>
                    <ContentTemplate>
                        <div class="tax-grid bonus-search">
                            <div class="tax-field"><label class="form-label">Company</label><asp:DropDownList ID="ddlCompanyList" ClientIDMode="Static" CssClass="form-control" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Department</label><asp:DropDownList ID="ddlDepartmentList" CssClass="form-control" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlDivisionName_SelectedIndexChanged"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Line / Group</label><asp:DropDownList ID="ddlGrouping" CssClass="form-control" runat="server"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Card no</label><asp:TextBox ID="txtCardNo" runat="server" CssClass="form-control" ClientIDMode="Static" MaxLength="12"></asp:TextBox></div>
                            <div class="tax-field"><label class="form-label">Year</label><asp:DropDownList runat="server" ID="ddlChoseYear" CssClass="form-control" AutoPostBack="True" OnSelectedIndexChanged="ddlChoseYear_SelectedIndexChanged"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">From date</label><asp:TextBox ID="txtFromDate" runat="server" CssClass="form-control" ClientIDMode="Static" MaxLength="12" autocomplete="off"></asp:TextBox><asp:CalendarExtender ID="txtFromDate_CalendarExtender" runat="server" Format="dd-MM-yyyy" TargetControlID="txtFromDate"></asp:CalendarExtender></div>
                            <div class="tax-field"><label class="form-label">To date</label><asp:TextBox ID="txtToDate" runat="server" CssClass="form-control" ClientIDMode="Static" MaxLength="12" autocomplete="off"></asp:TextBox><asp:CalendarExtender ID="txtToDate_CalendarExtender" runat="server" Format="dd-MM-yyyy" TargetControlID="txtToDate"></asp:CalendarExtender></div>
                            <div class="tax-btns tax-field"><asp:Button runat="server" ID="btnSearch" CssClass="tax-btn" Text="Search" OnClick="btnSearch_Click" /></div>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>
        <div class="asset-card">
            <div class="asset-card__header">
                <h5><i class="fas fa-list"></i> Running advances</h5>
                <a runat="server" id="btnAddNew" href="/hrms/advance/add" class="tax-btn tax-btn-primary">Add New</a>
            </div>
            <div class="asset-card__body">
                <asp:UpdateProgress ID="UpdateProgress1" runat="server"><ProgressTemplate><div class="tax-busy">Please wait, processing</div></ProgressTemplate></asp:UpdateProgress>
                <asp:UpdatePanel runat="server" ID="up2" UpdateMode="Conditional">
                    <ContentTemplate>
                        <div class="tax-table-wrap">
                            <asp:GridView ID="gvAdvanceInfo" runat="server" CssClass="tax-table" GridLines="None" DataKeyNames="LoanID" AutoGenerateColumns="false" AllowPaging="True" OnPageIndexChanging="gvAdvanceInfo_PageIndexChanging" PageSize="25" OnRowDataBound="gvAdvanceInfo_RowDataBound" OnRowCommand="gvAdvanceInfo_RowCommand">
                                <PagerStyle CssClass="bonus-pager" />
                                <EmptyDataTemplate><div class="tax-empty">No running advance found.</div></EmptyDataTemplate>
                                <Columns>
                                    <asp:TemplateField HeaderText="SL"><ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate></asp:TemplateField>
                                    <asp:BoundField DataField="EmpCardNo" HeaderText="Card no" />
                                    <asp:BoundField DataField="EmpName" HeaderText="Name" />
                                    <asp:BoundField DataField="LoanAmount" HeaderText="Advance" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="InstallmentAmount" HeaderText="Installment" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="DeductFrom" HeaderText="Deduct from" />
                                    <asp:BoundField DataField="PaidAmount" HeaderText="Paid" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                    <asp:BoundField DataField="DueAmount" HeaderText="Due" ItemStyle-CssClass="num advance-due" HeaderStyle-CssClass="num" />
                                    <asp:TemplateField HeaderText="Edit"><ItemTemplate><asp:Button runat="server" ID="btnAlter" Text="Edit" CommandName="alter" CssClass="tax-link " CommandArgument='<%# Eval("EmpId") %>' /></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Refund"><ItemTemplate><asp:Button runat="server" ID="btnRefund" Text="Refund" CommandName="refund" CssClass="tax-link advance-refund" CommandArgument='<%# Eval("EmpId") %>' OnClientClick="return confirm('Are you sure you want to refund it?');" /></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Waive"><ItemTemplate><asp:Button runat="server" ID="btnWaive" Text="Waive" CommandName="waive" CssClass="tax-link " CommandArgument='<%# Eval("EmpId") %>' OnClientClick="return confirm('Are you sure you want to waive it?');" /></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Paid"><ItemTemplate><asp:Button runat="server" ID="btnPaid" Text="Paid" CommandName="paid" CssClass="tax-link bonus-up" CommandArgument='<%# Eval("EmpId") %>' OnClientClick="return confirm('Are you sure you want to paid it?');" /></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Delete"><ItemTemplate><asp:Button runat="server" ID="btnRemove" Text="Delete" CommandName="remove" CssClass="tax-link tax-link-danger" CommandArgument='<%#((GridViewRow)Container).RowIndex %>' /></ItemTemplate></asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>
    </div>
        <script type="text/javascript">            
            function InputValidationBasket() {
                try {

                    if ($('#txtEntryDate').val().trim().length == 0) {
                        showMessage('Please select advance taken date', 'error');
                        $('#txtEntryDate').focus(); return false;
                    }

                    if ($('#txtAdvanceAmount').val().trim().length == 0) {
                        showMessage('Please enter advance amount', 'error');
                        $('#txtAdvanceAmount').focus(); return false;
                    }
                    if ($('#txtStartMonth').val().trim().length == 0) {
                        showMessage('Please select start month', 'error');
                        $('#txtStartMonth').focus(); return false;
                    }

                    if ($('#txtNoOfInstallment').val().trim().length == 0) {
                        showMessage('Please type number of installment', 'error');
                        $('#txtNoOfInstallment').focus(); return false;
                    }

                    return true;
                }
                catch (exception) {
                    showMessage(exception, error)
                }
            }          
        </script>
</asp:Content>
