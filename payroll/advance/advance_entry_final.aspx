<%@ Page Title="Advance Entry Panel" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="advance_entry_final.aspx.cs" Inherits="SigmaERP.payroll.advance.advance_entry_final" %>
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
        <advance:Nav runat="server" Title="Advance Entry Panel" Icon="fa-file-invoice-dollar" Active="advance/advance" Subtitle="Add an advance and set its installment" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel ClientIDMode="Static" ID="up1" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
            <Triggers>
                <asp:AsyncPostBackTrigger ControlID="ddlCompanyList" />
                <asp:AsyncPostBackTrigger ControlID="ddlEmpCardNo" />
                <asp:AsyncPostBackTrigger ControlID="gvLoans" />
                <asp:AsyncPostBackTrigger ControlID="btnAdd" />
                <asp:PostBackTrigger ControlID="btnRefundWaive" />
            </Triggers>
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-user"></i> Employee and advance</h5></div>
                    <div class="asset-card__body">
                        <div class="tax-grid">
                            <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlCompanyList" runat="server" AutoPostBack="True" ClientIDMode="Static" CssClass="form-control" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Employee <span class="required-star">*</span></label><asp:DropDownList ID="ddlEmpCardNo" runat="server" AutoPostBack="True" ClientIDMode="Static" CssClass="form-control" OnSelectedIndexChanged="ddlEmpCardNo_SelectedIndexChanged"></asp:DropDownList></div>
                        </div>
                        <asp:Panel runat="server" ClientIDMode="Static" ID="pnlForEdit" CssClass="advance-box">
                            <div class="tax-grid bonus-search">
                                <div class="tax-field"><label class="form-label">Taken date <span class="required-star">*</span></label><asp:TextBox ID="txtEntryDate" runat="server" autocomplete="off" ClientIDMode="Static" CssClass="form-control" placeholder="dd-MM-yyyy"></asp:TextBox><asp:CalendarExtender ID="txtEntryDate_CalendarExtender" runat="server" Format="dd-MM-yyyy" TargetControlID="txtEntryDate"></asp:CalendarExtender></div>
                                <div class="tax-field"><label class="form-label">Amount <span class="required-star">*</span></label><asp:TextBox ID="txtAdvanceAmount" runat="server" autocomplete="off" ClientIDMode="Static" CssClass="form-control"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">Remarks</label><asp:TextBox ID="txtRemarks" runat="server" autocomplete="off" ClientIDMode="Static" CssClass="form-control"></asp:TextBox></div>
                                <div class="tax-btns is-plain tax-field"><asp:Button ID="btnAdd" runat="server" ClientIDMode="Static" CssClass="tax-btn" OnClick="btnAdd_Click" OnClientClick="return ValidationForAddLoan();" Text="Add" /></div>
                            </div>
                        </asp:Panel>
                        <div class="tax-table-wrap">
                            <asp:GridView ID="gvLoans" runat="server" AutoGenerateColumns="false" ClientIDMode="Static" CssClass="tax-table" GridLines="None" DataKeyNames="LoanDetailsID" OnRowCommand="gvLoans_RowCommand">
                                <Columns>
                                    <asp:TemplateField HeaderText="Taken date"><ItemTemplate><asp:Label ID="lblTakenDate" runat="server" Text='<%# Eval("TakenDate") %>'></asp:Label></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Amount" ItemStyle-CssClass="num" HeaderStyle-CssClass="num"><ItemTemplate><asp:Label ID="lblAmount" runat="server" Text='<%# Eval("Amount") %>'></asp:Label></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Remarks"><ItemTemplate><asp:Label ID="lblRemarks" runat="server" Text='<%# Eval("Remarks") %>'></asp:Label></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Edit"><ItemTemplate><asp:LinkButton ID="lnkEdit" runat="server" ClientIDMode="Static" CssClass="tax-link" CommandArgument="<%# Container.DataItemIndex %>" CommandName="alter" Text="Alter"></asp:LinkButton></ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Remove"><ItemTemplate><asp:LinkButton ID="lnkRemove" runat="server" ClientIDMode="Static" CssClass="tax-link tax-link-danger" CommandArgument='<%# Eval("LoanDetailsID") %>' CommandName="removerow" OnClientClick="return confirm('Are you sure, you want to remove the record?')" Text="Remove"></asp:LinkButton></ItemTemplate></asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>
                </div>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-calculator"></i> Deduction</h5></div>
                    <div class="asset-card__body">
                        <div class="tax-grid">
                            <div class="tax-field"><label class="form-label">Total amount <span class="required-star">*</span></label><asp:TextBox ID="txtTotalAmount" runat="server" ClientIDMode="Static" CssClass="form-control" Enabled="false">0</asp:TextBox></div>
                            <div runat="server" id="trPaid" visible="false" class="tax-field"><label class="form-label">Paid</label><asp:TextBox ID="txtPaid" runat="server" ClientIDMode="Static" CssClass="form-control" Enabled="false">0</asp:TextBox></div>
                            <div runat="server" id="trDue" visible="false" class="tax-field"><label class="form-label">Due</label><asp:TextBox ID="txtDue" runat="server" ClientIDMode="Static" CssClass="form-control" Enabled="false">0</asp:TextBox></div>
                            <div class="tax-field"><label class="form-label">Deduction starts from <span class="required-star">*</span></label><asp:TextBox ID="txtStartMonth" runat="server" ClientIDMode="Static" CssClass="form-control" placeholder="MM-yyyy" autocomplete="off"></asp:TextBox><asp:CalendarExtender ID="txtStartMonth_CalendarExtender" Format="MM-yyyy" runat="server" TargetControlID="txtStartMonth"></asp:CalendarExtender></div>
                            <div class="tax-field"><label class="form-label">Installment amount <span class="required-star">*</span></label><asp:TextBox ID="txtInstallmentAmount" runat="server" ClientIDMode="Static" CssClass="form-control"></asp:TextBox></div>
                        </div>
                        <asp:Panel runat="server" ClientIDMode="Static" ID="pnlRefundWaive" CssClass="advance-box is-warning">
                            <p runat="server" id="pRefundWaiveMsg" class="advance-question">Do you want to refund the due?</p>
                            <p class="tax-hint">Please fill in the form below and submit.</p>
                            <div class="tax-grid">
                                <div class="tax-field"><label class="form-label"><span runat="server" id="lblRefundWaiveDate">Refund Date</span> <span class="required-star">*</span></label><asp:TextBox ID="txtRefundWaiveDate" runat="server" ClientIDMode="Static" CssClass="form-control" placeholder="dd-MM-yyyy" autocomplete="off"></asp:TextBox><asp:CalendarExtender ID="CalendarExtender1" Format="dd-MM-yyyy" runat="server" TargetControlID="txtRefundWaiveDate"></asp:CalendarExtender></div>
                                <div runat="server" id="divRefundAmount" class="tax-field"><label class="form-label">Refund amount <span class="required-star">*</span></label><asp:TextBox ID="txtRefund" runat="server" ClientIDMode="Static" CssClass="form-control"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">Attach document (if any)</label><asp:FileUpload ID="FileUploadDoc" runat="server" /></div>
                            </div>
                            <div class="tax-field"><label class="form-label">Comment <span class="required-star">*</span></label><asp:TextBox ID="txtComment" runat="server" ClientIDMode="Static" CssClass="form-control" TextMode="MultiLine"></asp:TextBox></div>
                        </asp:Panel>
                        <div class="tax-btns">
                            <asp:Button ID="btnSave" runat="server" Text="Submit" ClientIDMode="Static" CssClass="tax-btn" OnClick="btnSave_Click" />
                            <asp:Button ID="btnRefundWaive" runat="server" Text="Submit" ClientIDMode="Static" CssClass="tax-btn" OnClick="btnRefundWaive_Click" />
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
    <script type="text/javascript">
            $(document).ready(function () {

                $("#ddlEmpCardNo").select2();
            });

            function load() {
                if ($.fn.select2) $("#ddlEmpCardNo").select2();
            }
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
             function ValidationForAddLoan() {
                try {

                    if ($('#txtEntryDate').val().trim().length == 0) {
                        showMessage('Please select advance taken date', 'error');
                        $('#txtEntryDate').focus(); return false;
                    }

                    if ($('#txtAdvanceAmount').val().trim().length == 0) {
                        showMessage('Please enter advance amount', 'error');
                        $('#txtAdvanceAmount').focus(); return false;
                    }
                    


                    return true;
                }
                catch (exception) {
                    showMessage(exception, error)
                }
        }

        </script>
</asp:Content>
