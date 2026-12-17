<%@ Page Title="Bonus Process" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="bonus_generation.aspx.cs" Inherits="SigmaERP.payroll.bonus_generation" %>
<%@ Register Src="~/payroll/BonusNav.ascx" TagPrefix="bonus" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <link href="/style/bonus.css" rel="stylesheet" />
    <script src="/scripts/bonus.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>
    <div class="asset-page tax-page bonus-page">
        <bonus:Nav runat="server" Title="Bonus Process" Icon="fa-cogs" Active="bonus/bonus-process" Subtitle="Generate the bonus sheet (actual)" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <asp:UpdatePanel runat="server" ID="up2" UpdateMode="Conditional">
            <Triggers>
                <asp:AsyncPostBackTrigger ControlID="ddlCompanyList" />
                <asp:PostBackTrigger ControlID="btnGeneration" />
            </Triggers>
            <ContentTemplate>
                <div class="row">
                    <div class="col-lg-5">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-play-circle"></i> Process bonus</h5></div>
                            <div class="asset-card__body">
                                <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlCompanyList" runat="server" CssClass="form-control" AutoPostBack="true" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged" ClientIDMode="Static"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Bonus <span class="required-star">*</span></label><asp:DropDownList ID="ddlSelectBonusMonth" runat="server" CssClass="form-control" ClientIDMode="Static"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Except card no</label><asp:TextBox ID="txtExceptedEmpCardNo" ClientIDMode="Static" runat="server" CssClass="form-control" placeholder="990001,990002,990003" autocomplete="off"></asp:TextBox><div class="tax-hint">Separate card numbers with a comma.</div></div>
                                <div class="tax-field">
                                    <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbIsBonusPer" CssClass="bonus-check" Text="Is Bonus % ?" />
                                    <asp:TextBox CssClass="form-control" ID="txtPerOfBonus" runat="server">50</asp:TextBox>
                                </div>
                                <asp:TextBox CssClass="form-control" ID="txtGenerateMonth" Visible="false" runat="server"></asp:TextBox>
                                <div class="tax-btns">
                                    <asp:Button ID="btnGeneration" OnClick="btnGeneration_Click" OnClientClick="return imgShow();" runat="server" CssClass="tax-btn" Text="Process" />
                                    <asp:Button ID="Button3" runat="server" Text="Close" PostBackUrl="~/payroll_default.aspx" CssClass="tax-btn" />
                                </div>
                                <asp:Image ID="imgLoading" runat="server" ImageUrl="~/images/loading.gif" ClientIDMode="Static" CssClass="bonus-loading" AlternateText="Processing" />
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-7">
                        <div class="asset-card">
                            <div class="asset-card__header"><h5><i class="fas fa-list"></i> Processed bonus</h5></div>
                            <div class="asset-card__body">
                                <div class="tax-table-wrap">
                                    <asp:GridView runat="server" ID="gvSalaryList" CssClass="tax-table" GridLines="None" DataKeyNames="BID" AutoGenerateColumns="false" OnRowCommand="gvSalaryList_RowCommand" OnRowDataBound="gvSalaryList_RowDataBound">
                                        <EmptyDataTemplate><div class="tax-empty">No bonus has been processed yet.</div></EmptyDataTemplate>
                                        <Columns>
                                            <asp:TemplateField><HeaderTemplate>SL</HeaderTemplate><ItemTemplate><%#Container.DataItemIndex+1 %></ItemTemplate></asp:TemplateField>
                                            <asp:BoundField DataField="BonusType" HeaderText="Bonus" />
                                            <asp:BoundField DataField="Worker" HeaderText="Worker" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                            <asp:BoundField DataField="Staff" HeaderText="Staff" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                            <asp:BoundField DataField="Total" HeaderText="Total" ItemStyle-CssClass="num" HeaderStyle-CssClass="num" />
                                            <asp:TemplateField HeaderText="Delete"><ItemTemplate>
                                                <asp:Button ID="btnRemove" runat="server" CssClass="tax-link tax-link-danger" CommandName="Remove" Text="Delete" CommandArgument='<%#((GridViewRow)Container).RowIndex%>' />
                                            </ItemTemplate></asp:TemplateField>
                                        </Columns>
                                    </asp:GridView>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
    <script type="text/javascript">   
        function imgShow() {
            $('#imgLoading').show();
            return;
        }
        function processing() {
            $('#imgLoading').show();
            $.ajax({
                url: "/WebForm1.aspx",
                type: "get",
                data: {},
                success: function (response) {
                    var res = JSON.parse(response);
                    if (response.complete == 1) {
                        alert('alert');
                        $('#imgLoading').hide();
                        //process complete
                    } else {
                        $('#imgLoading').hide();
                        //process failed
                    }
                },
                error: function (jqXHR, textStatus, errorThrown) {
                    console.log(textStatus, errorThrown);
                }


            });
        }
        $(document).ready(function () {

            $('#imgLoading').hide();
            //Progressbar initialization
            $("#progressbar").progressbar({ value: 0 });
            //Button click event
            $("#btnGenerate").click(function (e) {

                e.preventDefault();

                //Disabling button
                //$("#operation").attr('disabled', 'disabled');
                //Making sure that progress indicate 0
                $("#progressbar").progressbar('value', 0);


                var companyId = $('#ddlCompanyList').val();
                var smonth = $('#ddlSelectBonusMonth').val();
                if (!InputValidationBasket()) return;
                // return;
                //Call PageMethod which triggers long running operation
                PageMethods.Operation(smonth, companyId, function (result) {
                    if (result) {
                        //Updating progress
                        $("#progressbar").progressbar('value', result.progress)
                        //Setting the timer
                        setTimeout($.updateProgressbar, 500);
                    }
                });
            });
        });


        function InputValidationBasket() {
            try {
                if ($('#ddlSelectBonusMonth').val().trim().length <= 1) {
                    showMessage('Please select bonus generate month', 'error');
                    $('#ddlSelectBonusMonth').focus(); return false;
                }
                return true;
            }
            catch (exception) {
                showMessage(exception, error)
            }
        }


    </script>
</asp:Content>
