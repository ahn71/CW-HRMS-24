<%@ Page Title="Tax Allowance Settings" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="allowance_calculation_settingsvat.aspx.cs" Inherits="SigmaERP.vat_tax.allowance_calculation_settingsvat" %>
<%@ Register Src="~/vat_tax/TaxNav.ascx" TagPrefix="tax" TagName="Nav" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/style/vat-tax.css" rel="stylesheet" />
    <script src="/scripts/vat-tax.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" AsyncPostBackTimeout="900"></asp:ScriptManager>
    <div class="asset-page tax-page">
        <tax:Nav runat="server" Title="Tax Allowance Settings" Icon="fa-sliders-h" Active="vat-tax-root/vat-tax-allowance" Subtitle="How the salary is split for the tax calculation" />
        <asp:UpdatePanel ID="uplMessage" runat="server">
            <ContentTemplate><p class="tax-msg" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
        </asp:UpdatePanel>
        <div class="tax-note"><i class="fas fa-info-circle"></i><div>Step 1 decides how each part of the salary is counted. Step 2 holds the percentages. An employee type without this setup is skipped when tax is generated.</div></div>
        <asp:UpdatePanel ID="UpdatePanel5" runat="server">
            <ContentTemplate>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-sitemap"></i> Step 1: Calculation plan</h5></div>
                    <div class="asset-card__body">
<div class="tax-grid">
                                <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlCompanyList" runat="server" ClientIDMode="Static" CssClass="form-control " AutoPostBack="true" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Employee type <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblEmpType" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Salary type <span class="required-star">*</span></label><asp:RadioButtonList ID="rblSalaryType" runat="server" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal" AutoPostBack="True" OnSelectedIndexChanged="rblSalaryType_SelectedIndexChanged"><asp:ListItem Value="Scale" Text="Scale"></asp:ListItem><asp:ListItem Value="Gross" Text="Gross"></asp:ListItem><asp:ListItem Value="Gross Scale" Text="Gross Scale"></asp:ListItem></asp:RadioButtonList></div>
</div><div class="tax-grid">
                                <div class="tax-field"><label class="form-label">Basic <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblBasic" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"><asp:ListItem Text="Percentage (%)" Value="0"></asp:ListItem><asp:ListItem Text="Amount (৳)" Value="1"></asp:ListItem><asp:ListItem Text="Not count" Value="2"></asp:ListItem></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">House rent <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblHouseRent" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"><asp:ListItem Text="Percentage (%)" Value="0"></asp:ListItem><asp:ListItem Text="Amount (৳)" Value="1"></asp:ListItem><asp:ListItem Text="Not count" Value="2"></asp:ListItem></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Medical <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblMedical" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"><asp:ListItem Text="Percentage (%)" Value="0"></asp:ListItem><asp:ListItem Text="Amount (৳)" Value="1"></asp:ListItem><asp:ListItem Text="Not count" Value="2"></asp:ListItem></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Food <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblFood" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"><asp:ListItem Text="Percentage (%)" Value="0"></asp:ListItem><asp:ListItem Text="Amount (৳)" Value="1"></asp:ListItem><asp:ListItem Text="Not count" Value="2"></asp:ListItem></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Conveyance <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblConvence" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"><asp:ListItem Text="Percentage (%)" Value="0"></asp:ListItem><asp:ListItem Text="Amount (৳)" Value="1"></asp:ListItem><asp:ListItem Text="Not count" Value="2"></asp:ListItem></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Technical <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblTechnical" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"><asp:ListItem Text="Percentage (%)" Value="0"></asp:ListItem><asp:ListItem Text="Amount (৳)" Value="1"></asp:ListItem><asp:ListItem Text="Not count" Value="2"></asp:ListItem></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Others <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblOthers" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"><asp:ListItem Text="Percentage (%)" Value="0"></asp:ListItem><asp:ListItem Text="Amount (৳)" Value="1"></asp:ListItem><asp:ListItem Text="Not count" Value="2"></asp:ListItem></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Provident fund <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblProvident" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal"><asp:ListItem Text="Percentage (%)" Value="0"></asp:ListItem><asp:ListItem Text="Amount (৳)" Value="1"></asp:ListItem><asp:ListItem Text="Not count" Value="2"></asp:ListItem></asp:RadioButtonList></div>
</div>
                        <div class="tax-btns"><asp:Button runat="server" ID="btnSave" CssClass="tax-btn tax-btn-primary" Text="Save"  OnClick="btnSave_Click" /><asp:Button runat="server" ID="btnClear" CssClass="tax-btn" Text="Clear" OnClick="btnClear_Click" /></div>
                        <div class="tax-table-wrap" style="margin-top: 22px"><asp:GridView runat="server" ID="gvSalaryCalculationList" CssClass="tax-table" GridLines="None" DataKeyNames="AlCalId" AutoGenerateColumns="False" OnRowCommand="gvSalaryCalculationList_RowCommand" OnRowDataBound="gvSalaryCalculationList_RowDataBound">
                            <EmptyDataTemplate><div class="tax-empty">Nothing is set yet.</div></EmptyDataTemplate>
                            <Columns>
                                <asp:TemplateField HeaderText="SL"><ItemTemplate><%#Container.DataItemIndex+1 %></ItemTemplate></asp:TemplateField>
                                <asp:BoundField DataField="BasicAllowance" HeaderText="Basic" />
                                <asp:BoundField DataField="MedicalAllownce" HeaderText="Medical" />
                                <asp:BoundField DataField="FoodAllownce" HeaderText="Food" />
                                <asp:BoundField DataField="ConvenceAllownce" HeaderText="Conveyance" />
                                <asp:BoundField DataField="TechnicalAllowance" HeaderText="Technical" />
                                <asp:BoundField DataField="HouseRent" HeaderText="House rent" />
                                <asp:BoundField DataField="OthersAllowance" HeaderText="Others" />
                                <asp:BoundField DataField="ProvidentFund" HeaderText="Provident fund" />
                                <asp:BoundField DataField="EntryDate" HeaderText="Entry date" />
                                <asp:BoundField DataField="EmpType" HeaderText="Type" />
                                <asp:BoundField DataField="SalaryType" HeaderText="Salary type" />
                                <asp:TemplateField HeaderText="Edit"><ItemTemplate><asp:Button ID="btnEdit" runat="server" CssClass="tax-link" CommandName="Alter" Text="Edit" CommandArgument='<%#((GridViewRow)Container).RowIndex%>' /></ItemTemplate></asp:TemplateField>
                            </Columns>
                        </asp:GridView></div>
                    </div>
                </div>
                <div class="asset-card">
                    <div class="asset-card__header"><h5><i class="fas fa-percent"></i> Step 2: Percentages and amounts</h5></div>
                    <div class="asset-card__body">
<div class="tax-grid">
                                <div class="tax-field"><label class="form-label">Company <span class="required-star">*</span></label><asp:DropDownList ID="ddlCompanyList2" runat="server" ClientIDMode="Static" CssClass="form-control " AutoPostBack="true" OnSelectedIndexChanged="ddlCompanyList2_SelectedIndexChanged"></asp:DropDownList></div>
                                <div class="tax-field"><label class="form-label">Employee type <span class="required-star">*</span></label><asp:RadioButtonList runat="server" ID="rblEmployeeType2" CssClass="tax-radio" RepeatLayout="Flow" RepeatDirection="Horizontal" AutoPostBack="True" OnSelectedIndexChanged="rblEmpType2_SelectedIndexChanged"></asp:RadioButtonList></div>
                                <div class="tax-field"><label class="form-label">Salary type</label><asp:Label ID="lblSalaryType" runat="server" Font-Bold="True"></asp:Label></div>
</div><div class="tax-grid">
                                <div class="tax-field"><label class="form-label">Basic <asp:Label runat="server" ID="lblBasic"></asp:Label></label><asp:TextBox ID="txtBasic" runat="server" ClientIDMode="Static" CssClass="form-control" data-number="Basic"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">Medical <asp:Label runat="server" ID="lblMedical"></asp:Label></label><asp:TextBox ID="txtMedical" runat="server" ClientIDMode="Static" CssClass="form-control" data-number="Medical"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">Food <asp:Label runat="server" ID="lblFood"></asp:Label></label><asp:TextBox ID="txtFood" runat="server" ClientIDMode="Static" CssClass="form-control" data-number="Food"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">Conveyance <asp:Label runat="server" ID="lblConvience"></asp:Label></label><asp:TextBox ID="txtConvience" runat="server" ClientIDMode="Static" CssClass="form-control" data-number="Conveyance"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">Technical <asp:Label runat="server" ID="lblTechnical"></asp:Label></label><asp:TextBox ID="txtTechnical" runat="server" ClientIDMode="Static" CssClass="form-control" data-number="Technical"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">House rent <asp:Label runat="server" ID="lblHouse"></asp:Label></label><asp:TextBox ID="txtHouse" runat="server" ClientIDMode="Static" CssClass="form-control" data-number="House rent"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">Others <asp:Label runat="server" ID="lblOthers"></asp:Label></label><asp:TextBox ID="txtOthers" runat="server" ClientIDMode="Static" CssClass="form-control" data-number="Others"></asp:TextBox></div>
                                <div class="tax-field"><label class="form-label">Provident fund <asp:Label runat="server" ID="lblPF"></asp:Label></label><asp:TextBox ID="txtPF" runat="server" ClientIDMode="Static" CssClass="form-control" data-number="Provident fund"></asp:TextBox></div>
</div>
                        <div class="tax-btns"><asp:Button runat="server" ID="btnSave2" CssClass="tax-btn tax-btn-primary" Text="Save" OnClientClick="return taxValidate();" OnClick="btnSave2_Click" /><asp:Button runat="server" ID="btnClear2" CssClass="tax-btn" Text="Clear" OnClick="btnClear2_Click" /></div>
                        <div class="tax-table-wrap" style="margin-top: 22px"><asp:GridView runat="server" ID="gvAllowanceAmountList" CssClass="tax-table" GridLines="None" DataKeyNames="AllownceId,AlCalId,EmpTypeId" AutoGenerateColumns="False" OnRowCommand="gvSalaryCalculationAmountList_RowCommand" OnRowDataBound="gvSalaryCalculationList_RowDataBound">
                            <EmptyDataTemplate><div class="tax-empty">Nothing is set yet.</div></EmptyDataTemplate>
                            <Columns>
                                <asp:TemplateField HeaderText="SL"><ItemTemplate><%#Container.DataItemIndex+1 %></ItemTemplate></asp:TemplateField>
                                <asp:BoundField DataField="BasicAllowance" HeaderText="Basic" />
                                <asp:BoundField DataField="MedicalAllownce" HeaderText="Medical" />
                                <asp:BoundField DataField="FoodAllownce" HeaderText="Food" />
                                <asp:BoundField DataField="ConvenceAllownce" HeaderText="Conveyance" />
                                <asp:BoundField DataField="TechnicalAllowance" HeaderText="Technical" />
                                <asp:BoundField DataField="HouseRent" HeaderText="House rent" />
                                <asp:BoundField DataField="OthersAllowance" HeaderText="Others" />
                                <asp:BoundField DataField="PFAllowance" HeaderText="Provident fund" />
                                <asp:BoundField DataField="EntryDate" HeaderText="Entry date" />
                                <asp:BoundField DataField="EmpType" HeaderText="Type" />
                                <asp:BoundField DataField="SalaryType" HeaderText="Salary type" />
                                <asp:TemplateField HeaderText="Edit"><ItemTemplate><asp:Button ID="btnEdit" runat="server" CssClass="tax-link" CommandName="Alter" Text="Edit" CommandArgument='<%#((GridViewRow)Container).RowIndex%>' /></ItemTemplate></asp:TemplateField>
                            </Columns>
                        </asp:GridView></div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
