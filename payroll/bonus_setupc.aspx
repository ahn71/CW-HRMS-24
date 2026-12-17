<%@ Page Title="Bonus Setup" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="bonus_setupc.aspx.cs" Inherits="SigmaERP.payroll.bonus_setupc" %>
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
        <bonus:Nav runat="server" Title="Bonus Setup" Icon="fa-money-check-alt" Active="bonus/bonus-setup" Subtitle="Bonus name, religion and dates" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:HiddenField ID="hfSaveStatus" runat="server" ClientIDMode="Static" Value="Save" />
        <asp:HiddenField ID="hfBId" runat="server" ClientIDMode="Static" Value="0" />
        <asp:HiddenField ID="hfUpdateAction" runat="server" ClientIDMode="Static" Value="False" />
        <asp:HiddenField ID="hfWriteAction" runat="server" ClientIDMode="Static" Value="False" />
        <asp:UpdatePanel ID="up1" runat="server" UpdateMode="Conditional">
            <Triggers>
                <asp:AsyncPostBackTrigger ControlID="btnSave" />
                <asp:AsyncPostBackTrigger ControlID="ddlCompanyName" />
                <asp:AsyncPostBackTrigger ControlID="rblGenerateByReligion" />
            </Triggers>
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-pen"></i> Bonus details</h5></div>
                    <div class="asset-card__body">
                        <div class="tax-grid">
                            <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList runat="server" ID="ddlCompanyName" CssClass="form-control" OnSelectedIndexChanged="ddlCompanyName_SelectedIndexChanged" AutoPostBack="True"></asp:DropDownList></div>
                            <div class="tax-field"><label class="form-label">Bonus name <span class="required-star">*</span></label><asp:TextBox ID="txtBonusName" runat="server" ClientIDMode="Static" CssClass="form-control" autocomplete="off"></asp:TextBox></div>
                        </div>
                        <div class="tax-field"><label class="form-label">Generate by religion <span class="required-star">*</span></label><asp:RadioButtonList ID="rblGenerateByReligion" runat="server" CssClass="tax-radio" RepeatDirection="Horizontal" AutoPostBack="True" OnSelectedIndexChanged="rblGenerateByReligion_SelectedIndexChanged" RepeatColumns="1" RepeatLayout="Flow"></asp:RadioButtonList></div>
                        <div class="tax-grid">
                            <div class="tax-field"><label class="form-label">Payment date <span class="required-star">*</span></label><asp:TextBox ID="txtPaymentDate" runat="server" ClientIDMode="Static" CssClass="form-control" placeholder="dd-MM-yyyy" autocomplete="off"></asp:TextBox><asp:CalendarExtender ID="txtPaymentDate_CalendarExtender" runat="server" TargetControlID="txtPaymentDate" Format="dd-MM-yyyy"></asp:CalendarExtender></div>
                            <div class="tax-field"><label class="form-label">Config date <span class="required-star">*</span></label><asp:TextBox ID="txtConfigDate" runat="server" ClientIDMode="Static" CssClass="form-control" placeholder="dd-MM-yyyy" autocomplete="off"></asp:TextBox><asp:CalendarExtender ID="txtConfigDate_CalendarExtender" runat="server" TargetControlID="txtConfigDate" Format="dd-MM-yyyy"></asp:CalendarExtender></div>
                            <div class="tax-field"><label class="form-label">Calculation date <span class="required-star">*</span></label><asp:TextBox ID="txtCalculationDate" runat="server" ClientIDMode="Static" CssClass="form-control" placeholder="dd-MM-yyyy" autocomplete="off"></asp:TextBox><asp:CalendarExtender ID="txtCalculationDate_CalendarExtender" runat="server" TargetControlID="txtCalculationDate" Format="dd-MM-yyyy"></asp:CalendarExtender></div>
                        </div>
                        <div class="tax-field"><label class="form-label">Status <span class="required-star">*</span></label><asp:RadioButtonList ID="rblStatus" runat="server" CssClass="tax-radio" RepeatDirection="Horizontal" ClientIDMode="Static">
                                <asp:ListItem Selected="True" Value="1">Active</asp:ListItem>
                                <asp:ListItem Value="0">Inactive</asp:ListItem>
                            </asp:RadioButtonList></div>
                        <div class="tax-btns">
                            <asp:Button ID="btnSave" runat="server" Text="Save" CssClass="tax-btn" OnClientClick="return InputValidationBasket();" OnClick="btnSave_Click" ClientIDMode="Static" />
                            <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="tax-btn" OnClick="btnClear_Click" />
                            <asp:Button ID="Button3" runat="server" Text="Close" PostBackUrl="~/payroll_default.aspx" CssClass="tax-btn" />
                        </div>
                    </div>
                </div>
                <div runat="server" id="divBonusList" class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-list"></i> Bonus list</h5></div>
                    <div class="asset-card__body">
                        <div class="tax-table-wrap">
                            <asp:GridView ID="gvBonusSetupList" runat="server" CssClass="tax-table" GridLines="None" DataKeyNames="BId,CompanyId,Status,RId" AutoGenerateColumns="false" AllowPaging="true" OnRowCommand="gvBonusSetupList_RowCommand" OnRowDeleting="gvBonusSetupList_RowDeleting" OnRowDataBound="gvBonusSetupList_RowDataBound">
                                <PagerStyle CssClass="bonus-pager" />
                                <EmptyDataTemplate><div class="tax-empty">No bonus is set up for this company.</div></EmptyDataTemplate>
                                <Columns>
                                    <asp:BoundField DataField="BonusName" HeaderText="Bonus name" />
                                    <asp:BoundField DataField="Religion" HeaderText="Religion" />
                                    <asp:BoundField DataField="PaymentDate" HeaderText="Payment date" />
                                    <asp:BoundField DataField="ConfigDate" HeaderText="Config date" />
                                    <asp:BoundField DataField="CalculationDate" HeaderText="Calculation date" />
                                    <asp:TemplateField HeaderText="Active"><ItemTemplate>
                                        <asp:CheckBox ID="chkStatus" runat="server" Checked='<%#bool.Parse(Eval("Status").ToString())%>' />
                                    </ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Edit"><ItemTemplate>
                                        <asp:Button runat="server" ID="btnAlter" CssClass="tax-link" Text="Edit" CommandName="Alter" CommandArgument='<%#((GridViewRow)Container).RowIndex %>' />
                                    </ItemTemplate></asp:TemplateField>
                                    <asp:TemplateField HeaderText="Delete"><ItemTemplate>
                                        <asp:Button runat="server" ID="btnDelete" CssClass="tax-link tax-link-danger" Text="Delete" CommandName="Delete" CommandArgument='<%#((GridViewRow)Container).RowIndex %>' OnClientClick="return confirm('Do you want to delete ?')" />
                                    </ItemTemplate></asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
    <script type="text/javascript">
        $(function () {
            $("#btnDelete").removeClass("css_btn");
            $("#btnDelete").hide();
        })
        function InputValidationBasket() {
            try {
                if ($('#txtBonusName').val().trim().length == 0) {
                    showMessage('Please type bonus name', 'error');
                    $('#txtBonusName').focus(); return false;
                }
                if ($('#txtPaymentDate').val().trim().length == 0) {
                    showMessage('Please select payment date', 'error');
                    $('#txtPaymentDate').focus(); return false;
                }

                if ($('#txtConfigDate').val().trim().length == 0) {
                    showMessage('Please select config date', 'error');
                    $('#txtConfigDate').focus(); return false;
                }

                if ($('#txtCalculationDate').val().trim().length == 0) {
                    showMessage('Please select calculation date', 'error');
                    $('#txtCalculationDate').focus(); return false;
                }
                return true;
            }
            catch (exception) {
                showMessage(exception, error)
            }
        }

        function ClearInputBox() {
            try {
                $('#txtBonusName').val('');
                $('#txtPaymentDate').val('');
                $('#txtConfigDate').val('');
                $('#txtCalculationDate').val('');
                $('#btnSave').val('Save');
                $('#hfSaveStatus').val('Save');

                if ($('#hfWriteAction').val() == 'True') {
                    $('#btnSave').addClass("css_btn");
                    $('#btnSave').prop("disabled", false);

                   
                }
                $('#txtBonusName').prop('disabled', false);
               
                $('#btnDelete').removeClass("css_btn");
                $("#btnDelete").hide();
                $('#hfWriteAction').val('False');
                $('#hfBId').val('0');
            }
            catch (exception) {
                showMessage(exception, error)
            }
        }

        function yesDelete()
        {
            if ($('#hfWriteAction').val() == 'True') {
                var IsDelete = confirm('Are you sure, you want to delete the record?');
                if (IsDelete) return true;
                else return false;
            }
            else return fals;
        }

        function editBonus(getId)
        {
            try
            {
                $("#btnDelete").addClass("css_btn");
                $("#btnDelete").show();

                $('#txtBonusName').prop('disabled', true);
               
               
                $('#txtBonusName').val($('#r_' + getId + ' td:first-child').html());
                $('#txtPaymentDate').val($('#r_' + getId + ' td:nth-child(2)').html());
                $('#txtConfigDate').val($('#r_' + getId + ' td:nth-child(3)').html());
                $('#txtCalculationDate').val($('#r_' + getId + ' td:nth-child(4)').html());
                $('#btnSave').val('Update');

                
               

                if ($('#hfUpdateAction').val() == 'True') {
                    $('#btnSave').addClass("css_btn");
                    $('#btnSave').prop("disabled", false);
                }
                else {
                   

                    $('#btnSave').removeClass("css_btn");
                    $('#btnSave').prop("disabled", true);
                }


                $('#hfBId').val(getId);
                $('#hfSaveStatus').val('Update');
                if ($('#r_' + getId + ' td:nth-child(5)').html() == 'True') {

                    document.getElementById('rblStatus').rows[0].cells[0].childNodes[0].checked = true; 
                    document.getElementById('rblStatus').rows[0].cells[1].childNodes[0].checked = false;
                }
                else {

                    document.getElementById('rblStatus').rows[0].cells[0].childNodes[0].checked = false; 
                    document.getElementById('rblStatus').rows[0].cells[1].childNodes[0].checked = true; 
                }

               
                
            }
            catch (exception) {
                showMessage(exception, error)
            }
        }
    </script>
</asp:Content>
