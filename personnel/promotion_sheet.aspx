<%@ Page Title="Promotion Report" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="promotion_sheet.aspx.cs" Inherits="SigmaERP.personnel.promotion_sheet" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <%-- Same look as hrms/payroll/promotion-entry.aspx --%>
    <style>
        .w-100 { width: 100%; }
        .justify-between { justify-content: space-between; }
        .me-2 { margin-right: 0.5rem; }
        i { margin-right: 0 !important; }
        label { margin-left: 0 !important; margin-bottom: 3px; }
        .form-control { height: 40px !important; }
        .swal2-container { z-index: 99999 !important; }
        .emp-type-list { list-style: none; padding: 0; margin: 0; }
        .emp-type-list li { padding: 5px 0; }
        .emp-type-list label { margin-left: 8px !important; cursor: pointer; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <div class="mt-1">
        <div class="products_page product_page--grid mb-30">
            <div class="container-fluid">
                <div class="row justify-content-center">
                    <div class="col-lg-3 col-sm-12 mb-lg-0 mb-30">
                        <div class="card">
                            <div id="toggleEmpType" class="card-header px-20 py-15" style="cursor: pointer;">
                                <h6 class="d-flex justify-between align-items-center fw-500 w-100">
                                    <span class="d-flex align-items-center" style="font-size: 16px; color: black;">
                                        <img src="/hrms/img/svg/sliders.svg" alt="sliders" class="me-2" style="height: 16px; width: 16px;">
                                        Filter by EmpType
                                    </span>
                                    <i id="arrowIconEmpType" class="fas fa-chevron-down"></i>
                                </h6>
                            </div>
                            <div class="card-body" id="empTypeBody">
                                <asp:RadioButtonList ID="rbEmpList" runat="server" RepeatLayout="UnorderedList" CssClass="emp-type-list"></asp:RadioButtonList>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-9 mt-xl-0 mt-lg-30">
                        <div class="card">
                            <div class="card-body position-relative" style="padding-top: 15px !important;">
                                <div class="userDatatable adv-table-table global-shadow border-light-0 w-100">
                                    <h6 class="mb-15">Promotion Report Panel</h6>
                                    <asp:UpdatePanel ID="up1" runat="server">
                                        <ContentTemplate>
                                            <div class="row g-3 align-items-end">
                                                <div class="col-lg-4 mb-10">
                                                    <label for="ddlCompany" class="color-dark fs-14 fw-500">Company</label>
                                                    <asp:DropDownList ID="ddlCompany" ClientIDMode="Static" CssClass="form-control ih-medium ip-gray radius-xs b-light" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlCompany_SelectedIndexChanged"></asp:DropDownList>
                                                </div>
                                                <div class="col-lg-4 mb-10">
                                                    <label for="ddlMonthName" class="color-dark fs-14 fw-500">Month <span class="text-danger">*</span></label>
                                                    <asp:DropDownList ID="ddlMonthName" ClientIDMode="Static" CssClass="form-control ih-medium ip-gray radius-xs b-light" runat="server"></asp:DropDownList>
                                                </div>
                                                <div class="col-lg-4 mb-10">
                                                    <asp:Button ID="btnpreview" ClientIDMode="Static" CssClass="btn btn-primary w-100" Style="height: 40px;" runat="server" Text="Preview" OnClick="btnpreview_Click" />
                                                </div>
                                            </div>
                                        </ContentTemplate>
                                    </asp:UpdatePanel>
                                    <div class="alert alert-info text-center mt-3" role="alert">
                                        <strong>Note:</strong>&nbsp;Select a month and preview. The report opens in a new tab.
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <script type="text/javascript">
        function goToNewTabandWindow(url) {
            window.open(url);
        }
        function showWarning(text) {
            Swal.fire({ icon: 'warning', title: 'Warning', text: text });
        }
        $('#toggleEmpType').on('click', function () {
            $('#empTypeBody').toggle();
            $('#arrowIconEmpType').toggleClass('fa-chevron-down fa-chevron-up');
        });
    </script>
</asp:Content>
