<%@ Page Title="" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="promotion-entry.aspx.cs" Inherits="SigmaERP.hrms.payroll.promotion_entry" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
            <style>
            .packagesTable {
                padding: 0 !important;
            }

            td {
                text-align: left;
            }

            .w-100 {
                width: 100%;
            }

            .justify-between {
                justify-content: space-between;
            }

            .me-2 { 
                margin-right: 0.5rem;
            }

            i {
                margin-right: 0 !important;
            }
             label{
                 margin-left: 0 !important;
             }
             .row > *{
                 margin-top: 0 !important;
             }


            .swal2-container {
                z-index: 99999 !important;
            }
            .uil-money-insert{
                margin-right:5px;
            }

            label{
                margin-bottom:3px;
            }
            .form-control {
                height: 40px !important;
            }
            
        /* The label must stay on one line: the theme gives buttons a fixed height */
        .entry-mode, #bulkBar .btn {
            white-space: nowrap;
            flex-shrink: 0;
            width: auto;
        }
        </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    
            <div class="mt-1">
        <div class="products_page product_page--grid mb-30">
            <div class="container-fluid">
                <div class="row justify-content-center">
                    <div class="col-lg-3 col-sm-12 mb-lg-0 mb-30">
                        <div class="card" id="EmpTypeSection">
                            <div id="toggleEmpType" class="card-header px-20 py-15" style="cursor: pointer;">
                                <h6 class="d-flex justify-between align-items-center fw-500 w-100">
                                    <span class="d-flex align-items-center" style="font-size: 16px; color: black;">
                                        <img src="../img/svg/sliders.svg" alt="sliders" class="me-2" style="height: 16px; width: 16px;">
                                        Filter by EmpType
                                    </span>
                                    <i id="arrowIconEmpType" class="fas fa-chevron-down"></i>
                                </h6>
                            </div>
                            <div class="card-body">
                                <aside>
                                    <div class="card border-0 shadow-none mt-10 collapse show" id="multiCollapseExample4">
                                        <div class="product-brands">
                                            <ul id="empTypeList" class="list-unstyled mb-0"></ul>
                                        </div>
                                    </div>
                                </aside>
                            </div>
                        </div>

                        <div class="card" id="unitSection">
                            <div id="toggleFilter" class="card-header px-20 py-15" style="cursor: pointer;">
                                <h6 class="d-flex justify-between align-items-center fw-500 w-100">
                                    <span class="d-flex align-items-center" style="font-size:16px; color:black";>
                                        <img src="../img/svg/sliders.svg" alt="sliders" class=" me-2" style="height: 16px !important; width: 16px !important">
                                        Filter by Unit
                                    </span>
                                    <i id="arrowIcon" class="fas fa-chevron-down"></i> <!-- Arrow icon -->
                                </h6>
                            </div>
                            <div class="card-body">
                                <aside class="">
                                    <div class="card border-0 shadow-none multi-collapse mt-10 collapse show" id="multiCollapseExample1">
                                        <div class="product-brands" overflow-y: auto;">
                                            <ul id="UnitList">
                                              
                                            </ul>
                                        </div>
                                    </div>
                                </aside>
                            </div>
                        </div>
                        <div class="card mt-1">
                            <div id="toggleDepartment" class="card-header px-20 py-15" style="cursor: pointer;">
                                <h6 class="d-flex justify-between align-items-center fw-500 w-100">
                                    <span class="d-flex align-items-center"  style="font-size:16px; color:black";>
                                        <img src="../img/svg/sliders.svg" alt="sliders" class=" me-2"  style="height: 16px !important; width: 16px !important">
                                        Filter by Department
                                    </span>
                                    <i id="arrowIcondpt" class="fas fa-chevron-down"></i>
                                    <!-- Arrow icon -->
                                </h6>
                            </div>
                            <div class="card-body">
                                <aside class="">
                                    <div class="card border-0 shadow-none multi-collapse mt-10 collapse show" id="multiCollapseExample2">
                                        <div class="product-brands"  overflow-y: auto;">
                                            <ul id="departmentList">
                                                <!-- Checkboxes will be injected here -->
                                            </ul>
                                        </div>
                                    </div>
                                </aside>
                            </div>
                        </div>
                    </div>
                    <div class=" col-lg-9 mt-xl-0 mt-lg-30">

                        <div class="row product-page-list justify-content-center">
                            <div class="col-12 mb-25 px-10">
                                <div class="card ">
                                    <div class="card-body position-relative" style="padding-top: 15px !important;">

                                        <div class="userDatatable adv-table-table global-shadow border-light-0 w-100 ">
                                            <div class="">
                                                <div class="ad-table-table__header d-flex justify-content-between mb-15">
                                                    <%--Table Search Area--%>
                                                    <div class="container-fluid" style="padding-left:0px !important; padding-right:0px !important">
                                                        <div class="row row-cols-1 row-cols-sm-2 row-cols-md-3 row-cols-lg-4 g-3 align-items-end">

                                                            <!-- Search Input -->



                                                            <div class="col-lg-4">
                                                                
                                                                <div class="input-group mt-2">
                                                                    <span class="input-group-text bg-white border-end-0">
                                                                        <i class="uil uil-search"></i>
                                                                    </span>
                                                                    <input type="text" id="txtEmpCardNo" class="form-control border-start-0" placeholder="Type Employee ID" aria-describedby="searchIcon">
                                                                     <button type="button" title="Search" id="btnSearch" onclick="SearchEmployee()"
                                                                        class="btn btn-primary text-center"
                                                                        style="padding: 7px;">
                                                                        <i class="fas fa-search"  style="font-size: 18px"></i>
                                                                    </button>
                                                                </div>
                                                            </div>
                                                             <div class="col-lg-4">
                                                                 <h6>Promotion / Increment Panel</h6>
                                                             </div>
                                                             <div class="col-lg-4">
                                                                 <div class="btn-group w-100" role="group" aria-label="Entry mode">
                                                                     <button type="button" class="btn btn-sm btn-primary entry-mode" data-mode="single"><i class="fas fa-user"></i>&nbsp;Single Entry</button>
                                                                     <button type="button" class="btn btn-sm btn-outline-primary entry-mode" data-mode="bulk"><i class="fas fa-users"></i>&nbsp;Bulk Entry</button>
                                                                 </div>
                                                             </div>

                                                        </div>
                                                    </div>
                                                    <%--Close--%>
                                                </div>

                                               <%-- <div id="alertContainer" class="alert alert-info text-center mt-3" role="alert" style="height:200px">
                                                    <strong>Note:</strong> Please filter employees first before setting up the weekend schedule.
                                                </div>--%>

                                                <%--<div id="dateWiseAlert" class="alert alert-success text-center mt-3" role="alert">--%>
                                                    <%--<strong id="dateWiseAlertText">Note:</strong> Please filter employees first before setting up the weekend schedule.--%>
                                                <%--</div>--%>
                                                
                                                <%--<div id="dayWiseAlertText" class="alert alert-success text-center mt-3" role="alert">
                                                    <strong>01-01-2025 Weekend Employee </strong> 
                                                </div>--%>






                                                <div id="bulkBar" class="alert alert-info justify-content-between align-items-center" style="display: none;">
                                                    <span><strong id="bulkCount">0</strong> employee(s) selected</span>
                                                    <span>
                                                        <button type="button" class="btn btn-sm btn-light d-inline-block" onclick="clearBulkSelection()">Clear</button>
                                                        <button type="button" class="btn btn-sm btn-primary d-inline-block" id="btnOpenBulk" onclick="openBulkModal()" disabled>Set Promotion / Increment</button>
                                                    </span>
                                                </div>

                                                <div id="employeeContainer">
                                                      <table class="table mb-0 packagesTable table-borderless adv-table"
                                                    data-sorting="true" data-filtering="false" data-paging="true" data-paging-size="10">
                                                </table>
                                                </div>

                                

                                                <div class="modal fade" id="bulkModal" tabindex="-1" aria-labelledby="bulkModalLabel" aria-hidden="true">
                                                    <div class="modal-dialog modal-xl">
                                                        <div class="modal-content">
                                                            <div class="modal-header">
                                                                <h5 class="modal-title" id="bulkModalLabel">Bulk Promotion / Increment</h5>
                                                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                                            </div>
                                                            <div class="modal-body pt-10">
                                                                <div class="row">
                                                                    <div class="col-lg-4 mb-10">
                                                                        <label for="bulkType" class="color-dark fs-14 fw-500">Type <span class="text-danger">*</span></label>
                                                                        <select id="bulkType" class="form-control ih-medium ip-gray radius-xs b-light">
                                                                            <option value="">---Select---</option>
                                                                            <option value="2">Special Increment</option>
                                                                            <option value="3">Promotion</option>
                                                                            <option value="4">Promotion with Increment</option>
                                                                        </select>
                                                                    </div>
                                                                    <div class="col-lg-4 mb-10">
                                                                        <label for="bulkDate" class="color-dark fs-14 fw-500">Effective Date <span class="text-danger">*</span></label>
                                                                        <input type="date" id="bulkDate" class="form-control ih-medium ip-gray radius-xs b-light" />
                                                                    </div>
                                                                    <div class="col-lg-4 mb-10">
                                                                        <label for="bulkGrade" class="color-dark fs-14 fw-500">Grade</label>
                                                                        <select id="bulkGrade" class="form-control ih-medium ip-gray radius-xs b-light"></select>
                                                                    </div>
                                                                    <div class="col-lg-4 mb-10 bulk-increment">
                                                                        <label for="bulkIncrement" class="color-dark fs-14 fw-500">Increment for all</label>
                                                                        <div class="input-group">
                                                                            <input type="number" min="0" id="bulkIncrement" class="form-control ih-medium ip-gray radius-xs b-light" />
                                                                            <select id="bulkIncrementMode" class="form-control ih-medium ip-gray radius-xs b-light" style="max-width: 110px">
                                                                                <option value="amount">Amount</option>
                                                                                <option value="percent">% of Gross</option>
                                                                            </select>
                                                                        </div>
                                                                    </div>
                                                                    <div class="col-lg-4 mb-10 bulk-promotion">
                                                                        <label for="bulkDepartment" class="color-dark fs-14 fw-500">Department for all</label>
                                                                        <select id="bulkDepartment" class="form-control ih-medium ip-gray radius-xs b-light"></select>
                                                                    </div>
                                                                    <div class="col-lg-4 mb-10 bulk-promotion">
                                                                        <label for="bulkDesignation" class="color-dark fs-14 fw-500">Designation for all</label>
                                                                        <select id="bulkDesignation" class="form-control ih-medium ip-gray radius-xs b-light"></select>
                                                                    </div>
                                                                </div>
                                                                <small class="text-muted">The values above fill every row. You can still change any row below before saving.</small>
                                                                <div class="mt-10" style="max-height: 45vh; overflow: auto;">
                                                                    <table class="table table-bordered mb-0">
                                                                        <thead>
                                                                            <tr>
                                                                                <th>Employee</th>
                                                                                <th>Current Salary</th>
                                                                                <th class="bulk-increment">Increment</th>
                                                                                <th class="bulk-increment">New Salary</th>
                                                                                <th class="bulk-promotion">New Department</th>
                                                                                <th class="bulk-promotion">New Designation</th>
                                                                                <th></th>
                                                                            </tr>
                                                                        </thead>
                                                                        <tbody id="bulkRows"></tbody>
                                                                    </table>
                                                                </div>
                                                            </div>
                                                            <div class="modal-footer">
                                                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                                                                <button type="button" class="btn btn-primary" id="btnSaveBulk" onclick="SaveBulk()">Save All</button>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>

                                                <div class="modal fade" id="salaryModal" tabindex="-1" aria-labelledby="salaryModalLabel" aria-hidden="true">
                                                    <div class="modal-dialog modal-xl">
                                                        <!-- Large Modal -->
                                                        <div class="modal-content">
                                                            <div class="modal-header">
                                                                <h5 class="modal-title" id="salaryModalLabel">Set Employee Promotion</h5>
                                                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                                            </div>

                                                            <div class="modal-body pb-0 pt-10">
                                                                <form id="salaryForm">
                                                                    <input type="hidden" id="empIdField" name="empId">

                                                                    <div class="row">
                                                                       
                                                                
                                                                            <div class="col-lg-8 mb-10">
                                                                                <div class="row">
                                                                                  <div class="col-lg-4">
                                                                            <label for="ddlPromotionType" class="color-dark fs-14 fw-500 align-center">Type</label>
                                                                            <div class="input-group">
                                                                                
                                                                                <select name="ddlPromotionType" id="ddlPromotionType" class="form-control ih-medium ip-gray radius-xs b-light">
                                                                                    <option value="">---Select---</option>
                                                                                    <option value="2">Special Increment</option>
                                                                                    <option value="3">Promotion</option>
                                                                                    <option value="4">Promotion with Increment</option>
                                                                                </select>
                                                                            </div>
                                                                            <span class="text-danger" id="errordlPromotionType"></span>
                                                                                      </div>
                                                                                          <div class="col-lg-4 mb-10">
                                                                                        <label for="ddlEmpType" class="color-dark fs-14 fw-500 mb-1">Employee Type</label>
                                                                                        <div class="input-group">

                                                                                          <select
                                                                                                      name="ddlEmpType"
                                                                                                      id="ddlEmpType"
                                                                                                      class="form-control ih-medium ip-gray radius-xs b-light">
                                                                                                      <option value="">--- Select ---</option>
                                                                                                  </select>
                                                                                        </div>
                                                                                        <span class="text-danger" id="errorEmpType"></span>
                                                                                    </div>
                                                                                    <div class="col-lg-4 mb-10" id="divDepartment">
                                                                                        <label for="ddlDepartment" class="color-dark fs-14 fw-500 mb-1">Department</label>
                                                                                        <div class="input-group">
                                                                                            <select name="ddlDepartment" id="ddlDepartment" class="form-control ih-medium ip-gray radius-xs b-light"></select>
                                                                                        </div>
                                                                                        <span class="text-danger" id="ddlDepartmentError"></span>
                                                                                    </div>

                                                                                    <!-- Designation -->
                                                                                    <div class="col-lg-4 mb-10" id="divDesignation">
                                                                                        <label for="ddlDesignation" class="color-dark fs-14 fw-500 mb-1">Designation</label>
                                                                                        <div class="input-group">
                                                                                            <select name="ddlDesignation" id="ddlDesignation" class="form-control ih-medium ip-gray radius-xs b-light"></select>
                                                                                        </div>
                                                                                        <span class="text-danger" id="ddlDesignationError"></span>
                                                                                    </div>

                                                                                    <!-- Group -->
                                                                                    <div class="col-lg-4 mb-10" id="divGroup">
                                                                                        <label for="ddlGroup" class="color-dark fs-14 fw-500 mb-1">Group</label>
                                                                                        <div class="input-group">
                                                                                            <select name="ddlGroup" id="ddlGroup" class="form-control ih-medium ip-gray radius-xs b-light"></select>
                                                                                        </div>
                                                                                        <span class="text-danger" id="ddlGroupError"></span>
                                                                                    </div>
                                                                                     <div class="col-lg-4 mb-10">
                                                                                        <label for="ddlOvertTime" class="color-dark fs-14 fw-500 align-center">Over Time </label>
                                                                                        <div class="input-group">

                                                                                            <select name="ddlOvertTime" id="ddlOvertTime" class="form-control ih-medium ip-gray radius-xs b-light">
                                                                                                
                                                                                                <option value="1" selected >Yes</option>
                                                                                                <option value="0">No</option>
                                                                                                <option value="">Single Rate</option>
                                                                                           
                                                                                            </select>
                                                                                        </div>
                                                                                        <span class="text-danger" id="ddlOvertTimeError"></span>
                                                                                    </div>
                                                                                     
                                                                                      
                                                                                    <div class="col-lg-4">
                                                                            <label for="ddlPaymentMethod" class="color-dark fs-14 fw-500 align-center">Payment Method</label>
                                                                            <div class="input-group">
                                                                                
                                                                                <select name="ddlPaymentMethod" id="ddlPaymentMethod" class="form-control ih-medium ip-gray radius-xs b-light">
                                                                                    <option value="">---Select---</option>
                                                                                    <option value="0">Cash</option>
                                                                                    <option value="1">Bank</option>
                                                                                    <option value="2">Bkash</option>
                                                                                    <option value="3">Check</option>
                                                                                </select>
                                                                            </div>
                                                                            <span class="text-danger" id="errorDataAccessLevel"></span>
                                                                                      </div>

                                                                               
                                                                                     <div class="col-lg-4 mb-10">
                                                                                        <label for="ddlSalaryBank" class="color-dark fs-14 fw-500 align-center">Salary Bank</label>
                                                                                        <div class="input-group ">
                                                                                          
                                                                                            <select name="ddlSalaryBankName" id="ddlSalaryBank" class="form-control ih-medium ip-gray radius-xs b-light">

                                                                                           
                                                                                            </select>
                                                                                        </div>
                                                                                        <span class="text-danger" id="ddlSalaryBankError"></span>
                                                                                    </div>

                                                                                     <div class="col-lg-4">
                                                                                        <div class="form-group">
                                                                                            <label for="txtAccountNo" class=" color-dark fs-14 fw-500 align-center">Account No</label>
                                                                                            <div class="with-icon">
                                                                                                <span class="las la-money-bill"></span>
                                                                                                <input type="text" class="form-control ih-medium ip-gray radius-xs b-light" id="txtAccountNo">
                                                                                            </div>
                                                                                        </div>
                                                                                    </div>






                                                                                    <div class="col-lg-4 mb-10" id="divGrade">
                                                                                        <label for="ddlGrade" class="color-dark fs-14 fw-500 mb-1">Grade</label>
                                                                                        <div class="input-group">
                                                                                            <select name="ddlGrade" id="ddlGrade" class="form-control ih-medium ip-gray radius-xs b-light"></select>
                                                                                        </div>
                                                                                        <span class="text-danger" id="ddlGradeError"></span>
                                                                                    </div>
                                                                                    <div class="col-lg-4 mb-10" id="divIncrementAmount">
                                                                                        <label for="txtIncrementAmount" class="color-dark fs-14 fw-500 mb-1">Increment Amount</label>
                                                                                        <div class="input-group">
                                                                                            <input type="number" id="txtIncrementAmount" name="txtIncrementAmount"
                                                                                                class="form-control ih-medium ip-gray radius-xs b-light"  />
                                                                                        </div>
                                                                                        <span class="text-danger" id="txtIncrementAmountError"></span>
                                                                                    </div>

                                                                                     <div class="col-lg-4">
                                                                                        <div class="form-group">
                                                                                            <label for="txtGross" class=" color-dark fs-14 fw-500 align-center">Gross</label>
                                                                                            <div class="with-icon">
                                                                                                <span class="las la-money-bill"></span>
                                                                                                <input type="number" disabled class="form-control ih-medium ip-gray radius-xs b-light" id="txtGross">
                                                                                            </div>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="col-lg-4 mb-10">
                                                                                        <label for="txtEffectiveDate" class="color-dark fs-14 fw-500 mb-1">Effective Date</label>
                                                                                        <div class="input-group">

                                                                                             <input
                                                                                                      type="date"
                                                                                                      name="txtEffectiveDate"
                                                                                                      id="txtEffectiveDate"
                                                                                                      class="form-control ih-medium ip-gray radius-xs b-light" />
                                                                                        </div>
                                                                                        <span class="text-danger" id="errortxtEffectiveDate"></span>
                                                                                    </div>
                                                                            
                                                                                </div>
                                                                                <div style="display: flex; justify-content: center; margin-top: 5px; margin-bottom: 5px;">
                                                                                    <button id="btnToggleDetails" type="button"
                                                                                        style="padding: 4px 10px; font-size: 12px; border-radius: 4px; border: 1px solid #007bff; background-color: #007bff; color: white; cursor: pointer;">
                                                                                        Show Details <i class="fas fa-chevron-down"></i>
                                                                                    </button>
                                                                                </div>




                                                                                <div class="row" id="salaryFieldsContainer"style="display:none"></div>



                                                                            </div>

                                                                        <div class="col-lg-4">
                                                                          <div class="card shadow-sm rounded p-3">
                                                                            <div class="text-center">
                                                                              <!-- Profile Image -->
                                                                              <img id="empImage" src="/hrms/user_img_default.jpg" alt="Employee Photo"
                                                                                   class="rounded-circle mb-3" width="100" height="100" />

                                                                              <!-- Employee Info -->
                                                                              <h5 id="empName" class="mb-1 fw-bold"></h5>
                                                                              <p id="empDesignation" class="mb-1 text-muted"></p>
                                                                              <p id="empDepartment" class="mb-1 text-muted"></p>

                                                                              <!-- Details -->
                                                                              <ul class="list-group list-group-flush mt-3 text-start">
                                                                                <li class="list-group-item py-1"><strong>Employee Id:</strong> <span id="empCardNo"></span></li>
                                                                                <li class="list-group-item py-1"><strong>Type:</strong> <span id="empType"></span></li>
                                                                                <li class="list-group-item py-1"><strong>Grade:</strong> <span id="grdName"></span></li>
                                                                                <li class="list-group-item py-1"><strong>Joining Date:</strong> <span id="joiningDate"></span></li>
                                                                                <li class="list-group-item py-1"><strong>Current Salary:</strong> <span id="empSalary"></span></li>

                                                                                
                                                                            


                                                                              </ul>
                                                                            </div>
                                                                          </div>
                                                                        </div>

                                                                    </div>

                                                            


                                                                </form>
                                                            </div>

                                                            <div class="modal-footer">
                                                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                                                                <button type="button" class="btn btn-primary" id="saveSalaryBtn" onclick="SaveSalary();">Submit</button>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>




                                            </div>
                                        </div>
             
                                    </div>

     
                             
                                </div>

                            </div>

                        </div>
                    </div>
                </div>
            </div>
        </div>
         </div>

                                                                        

        <script>
            var rootUrl = '<%= Session["__RootUrl__"]%>';
            var CompanyID = '<%= Session["__GetCompanyId__"]%>';
            var IsAdministrator = '<%= Session["__GetISAdministetor__"]%>';
            var getEmployeeeUrl = `${rootUrl}/api/Employee/employees`;
          

            var GetBankInfoURL = `${rootUrl}/api/BankInfo/basicInfo/${CompanyID}`;
            var GeGradeInfoURL = `${rootUrl}/api/Grade/grades?CompanyId=${CompanyID}`;
            var GetSalaryStractureURL = `${rootUrl}/api/Salary/salary-structure/${CompanyID}`;
            var GetEmployeeInfoByeIdURL = `${rootUrl}/api/Salary/SalaryInfo/${CompanyID}`;


            var getDepartmentUrl = `${rootUrl}/api/Department/basicInfo/${CompanyID}`;
            var getDesignationUrl = `${rootUrl}/api/Designation/basicInfo?CompanyId=${CompanyID}`;
            var getGroupUrl = `${rootUrl}/api/Group/basicInfo?CompanyId=${CompanyID}`;
            var getUnitUrl = `${rootUrl}/api/Unit/basicInfo?CompanyId=${CompanyID}`;
            var getEmpTypeUrl = `${rootUrl}/api/EmployeeType/basicInfo`;
            var PostSalarySaveURL = `${rootUrl}/api/Salary/PromotionOrIncrement/save`;
            var PostBulkSaveURL = `${rootUrl}/api/Salary/PromotionOrIncrement/bulk-save`;



            var token = '<%= Session["__UserToken__"] %>';


            $(document).ready(function () {

                GetEmployees();
                $('#toggleFilter').on('click', function () {
                    unitToggle();
                });

                $('#toggleDepartment').on('click', function () {
                    DepartmentToggle();
                });

                $('#toggleEmpType').on('click', function () {
                    EmpTypetToggle();
                });

                const today = new Date();
                const formattedDate = formatDate(today);

                $('#txtStartDate').val(formattedDate);
                $('#txtEndDate').val(formattedDate);


                GetUnit();
                GetDepartment();
                GetSalaryStracture();
                GetEmpType();
                GetDesignation();
            });


            function unitToggle() {
                const unitList = $('#UnitList');
                const arrowIcon = $('#arrowIcon');

                unitList.toggle();

                if (unitList.is(':visible')) {
                    arrowIcon.removeClass('fa-chevron-up').addClass('fa-chevron-down');
                } else {
                    arrowIcon.removeClass('fa-chevron-down').addClass('fa-chevron-up');
                }
            }

            function EmpTypetToggle() {
                const unitList = $('#empTypeList');
                const arrowIcon = $('#arrowIconEmpType');

                unitList.toggle();

                if (unitList.is(':visible')) {
                    arrowIcon.removeClass('fa-chevron-up').addClass('fa-chevron-down');
                } else {
                    arrowIcon.removeClass('fa-chevron-down').addClass('fa-chevron-up');
                }
            }

            function DepartmentToggle() {
                const unitList = $('#departmentList');
                const arrowIcon = $('#arrowIcondpt');

                unitList.toggle(); 

                if (unitList.is(':visible')) {
                    arrowIcon.removeClass('fa-chevron-up').addClass('fa-chevron-down');
                } else {
                    arrowIcon.removeClass('fa-chevron-down').addClass('fa-chevron-up');
                }
            }


            function formatDate(date) {
                const day = String(date.getDate()).padStart(2, '0');
                const month = String(date.getMonth() + 1).padStart(2, '0');
                const year = date.getFullYear();
                return `${year}-${month}-${day}`;
            }
            function SearchEmployee() {


                GetEmployees();

            }

            function showAttendanceHideEmployee() {
                $('#attendanceContainer').hide();
            }


            function GetEmployees() {
                  const EmpCardNo = $('#txtEmpCardNo').val();
                const EmpType = $('#ddlSearchType').val();

                const deptQuery = getSelectedDepartmentQuery();
                const unitQuery = getSelectedUnitQuery();
                const empTypeQuery = getSelectedEmpTypeQuery();

                let empCardNo = '';
               

                if (EmpCardNo && EmpCardNo.length > 0) {
                    empCardNo = `&EmpCardNo=${encodeURIComponent(EmpCardNo)}`;
                }

             
                const url = `${getEmployeeeUrl}?CompanyId=${CompanyID}&${deptQuery}${empCardNo}&${empTypeQuery}&${unitQuery}`;

                ApiCall(url, token)
                    .then(response => {
                        if (response.statusCode === 200) {
                            const message = `Weekend employee data loaded for the period:`;
                            bindTableData(response.data);

                        } else {
                            console.error('API Error:', response.message);
                        }
                    })
                    .catch(error => {
                    console.error('Employee search failed:', error);
                    bindTableData([]);
                    Swal.fire({ icon: 'info', title: 'No Employee', text: (error && error.message) || 'No employee found.' });
                    });
            }


            let allEmployeeData = [];
            let entryMode = 'single';
            const bulkSelected = new Map();   // empId -> employee, kept across searches and table pages
            let selectedEmpId = null;
                        function bindTableData(data) {
                const $table = $('.adv-table');
                const defaultImage = '/hrms/user_img_default.jpg';

                allEmployeeData = data;
                if ($table.data('footable')) {
                    $table.data('footable').destroy();
                }

                $table.html('');
                data.forEach((row, index) => {
                    row.serial = index + 1;
                    if (bulkSelected.has(row.empId)) bulkSelected.set(row.empId, row);   // latest salary
                    row.select = `<input type="checkbox" class="bulkCheckbox" value="${row.empId}" ${bulkSelected.has(row.empId) ? 'checked' : ''} />`;
                    row.userImage = null;
                    const userImage = row.empImage || defaultImage;

                    row.action = `
            <div class="actions">
                <ul class="">
                    <li>
                        <a href="javascript:void(0)"
                         data-emp-id="${row.empId}" 
                         data-emp-type="${row.empType}" 
                         class="btn btn-primary btn-sm text-white delete-btn remove">
                            <i class="uil uil-money-insert"></i>Set Salary
                        </a>
                    </li>
                </ul>
            </div>`;
                    row.userImage = `
            <div class="user-details-container d-flex align-items-center">
                <img src="${userImage}" alt="User Image" class="user-image" style="width: 40px; height: 40px; margin-right: 10px;">
                <div>
                    <a href="javascript:void(0)" class="user-name" data-id="${row.empId}">${row.empName}</a>
                    <div class="user-role">${row.dsgName}</div>
                    <div class="user-role">${row.dptName}</div>
                </div>
            </div>
        `.trim();
                });

                const columns = [
                    { name: "serial", title: "SL", breakpoints: "xs sm", type: "number", className: "userDatatable-content" },
                    { name: "userImage", title: "Name", className: "userDatatable-content", type: "html" },
                    { name: "empCardNo", title: "Employee ID", className: "userDatatable-content" },
                    { name: "empType", title: "Emp Type", className: "userDatatable-content" },
                    { name: "empPresentSalary", title: "Salary", className: "userDatatable-content" },
                    { name: "joiningDate", title: "Joining Date", className: "userDatatable-content" },
                    { name: "action", title: "Action", className: "userDatatable-content" }
                ];
                if (entryMode === 'bulk') {
                    columns.pop();
                    columns.unshift({ name: "select", title: '<input type="checkbox" id="selectAllBulk" />', sortable: false, type: "html" });
                }

                try {
                    $table.footable({
                        columns: columns,
                        rows: data,
                        filtering: { enabled: false },
                        paging: { enabled: true, size: 10 },
                        sorting: true
                    }).off('postinit.ft.table').on('postinit.ft.table', function () {
                        $('.footable-loader').hide();
                        updateBulkSelection();
                    });


                } catch (error) {
                    console.error("Error initializing table:", error);

                }

              

        }

        // --- Bulk entry ---
        let bulkRows = [];   // { emp, increment, dptId, dsgId, error }

        $(document).on('click', '.entry-mode', function () {
            entryMode = $(this).data('mode');
            $('.entry-mode').removeClass('btn-primary').addClass('btn-outline-primary');
            $(this).removeClass('btn-outline-primary').addClass('btn-primary');
            $('#bulkBar').css('display', entryMode === 'bulk' ? 'flex' : 'none');
            bindTableData(allEmployeeData);
        });

        $(document).on('change', '#selectAllBulk', function () {
            const isChecked = $(this).is(':checked');
            allEmployeeData.forEach(emp => isChecked ? bulkSelected.set(emp.empId, emp) : bulkSelected.delete(emp.empId));
            bindTableData(allEmployeeData);
        });

        $(document).on('change', '.bulkCheckbox', function () {
            const emp = allEmployeeData.find(x => x.empId === this.value);
            if (this.checked && emp) bulkSelected.set(emp.empId, emp);
            else bulkSelected.delete(this.value);
            updateBulkSelection();
        });

        function updateBulkSelection() {
            $('#bulkCount').text(bulkSelected.size);
            $('#btnOpenBulk').prop('disabled', bulkSelected.size === 0);
            $('#selectAllBulk').prop('checked', allEmployeeData.length > 0 && allEmployeeData.every(emp => bulkSelected.has(emp.empId)));
        }

        function clearBulkSelection() {
            bulkSelected.clear();
            bindTableData(allEmployeeData);
            updateBulkSelection();
        }

        // Same lists as the single form, with "No change" in place of "Select"
        function noChangeOptions(selector) {
            return [$('<option>').val('').text('No change')[0]]
                .concat($(selector + ' option').toArray()
                    .filter(opt => opt.value && opt.value !== '0')
                    .map(opt => $('<option>').val(opt.value).text(opt.text)[0]));
        }

        function openBulkModal() {
            bulkRows = Array.from(bulkSelected.values()).map(emp => ({ emp: emp, increment: 0, dptId: '', dsgId: '', error: '' }));
            $('#bulkType, #bulkDate, #bulkIncrement').val('');
            $('#bulkIncrementMode').val('amount');
            $('#bulkDepartment').empty().append(noChangeOptions('#ddlDepartment'));
            $('#bulkDesignation').empty().append(noChangeOptions('#ddlDesignation'));
            $('#bulkGrade').empty().append(noChangeOptions('#ddlGrade'));
            GetGradeInfo().then(() => $('#bulkGrade').empty().append(noChangeOptions('#ddlGrade')));
            renderBulkRows();
            $('#bulkModal').modal('show');
        }

        function bulkHasIncrement() { return ['2', '4'].includes($('#bulkType').val()); }
        function bulkIsPromotion() { return ['3', '4'].includes($('#bulkType').val()); }

        function renderBulkRows() {
            const $body = $('#bulkRows').empty();
            bulkRows.forEach((row, index) => {
                const salary = row.emp.empPresentSalary ?? 0;
                const $name = $('<td>').append($('<strong>').text(row.emp.empName), $('<div>').text(row.emp.empCardNo),
                    $('<small class="text-muted">').text(`${row.emp.dsgName}, ${row.emp.dptName}`));
                if (row.error) $name.append($('<div class="text-danger bulk-error">').text(row.error));

                $('<tr>').attr('data-index', index).append(
                    $name,
                    $('<td>').text(salary),
                    $('<td class="bulk-increment">').append($('<input type="number" min="0" class="form-control bulk-row-increment" style="min-width: 110px">').val(row.increment || '')),
                    $('<td class="bulk-increment bulk-new-salary">').text(salary + row.increment),
                    $('<td class="bulk-promotion">').append($('<select class="form-control bulk-row-dpt" style="min-width: 150px">').append(noChangeOptions('#ddlDepartment')).val(row.dptId)),
                    $('<td class="bulk-promotion">').append($('<select class="form-control bulk-row-dsg" style="min-width: 150px">').append(noChangeOptions('#ddlDesignation')).val(row.dsgId)),
                    $('<td>').append($('<button type="button" class="btn btn-sm btn-danger bulk-remove" title="Remove">').html('<i class="fas fa-times"></i>'))
                ).appendTo($body);
            });
            toggleBulkFields();
        }

        function toggleBulkFields() {
            $('#bulkModal .bulk-increment').toggle(bulkHasIncrement());
            $('#bulkModal .bulk-promotion').toggle(bulkIsPromotion());
            $('#btnSaveBulk').prop('disabled', bulkRows.length === 0).text(`Save All (${bulkRows.length})`);
        }

        function fillBulkIncrement() {
            const value = parseFloat($('#bulkIncrement').val()) || 0;
            const isPercent = $('#bulkIncrementMode').val() === 'percent';
            bulkRows.forEach(row => row.increment = isPercent ? Math.round((row.emp.empPresentSalary ?? 0) * value / 100) : value);
            renderBulkRows();
        }

        function bulkRowOf(element) { return bulkRows[$(element).closest('tr').attr('data-index')]; }

        $('#bulkType').on('change', toggleBulkFields);
        $('#bulkIncrement').on('input', fillBulkIncrement);
        $('#bulkIncrementMode').on('change', fillBulkIncrement);
        $('#bulkDepartment').on('change', function () { bulkRows.forEach(row => row.dptId = this.value); renderBulkRows(); });
        $('#bulkDesignation').on('change', function () { bulkRows.forEach(row => row.dsgId = this.value); renderBulkRows(); });
        $('#bulkRows')
            .on('input', '.bulk-row-increment', function () {
                const row = bulkRowOf(this);
                row.increment = parseFloat(this.value) || 0;
                $(this).closest('tr').find('.bulk-new-salary').text((row.emp.empPresentSalary ?? 0) + row.increment);
            })
            .on('change', '.bulk-row-dpt', function () { bulkRowOf(this).dptId = this.value; })
            .on('change', '.bulk-row-dsg', function () { bulkRowOf(this).dsgId = this.value; })
            .on('click', '.bulk-remove', function () {
                const row = bulkRowOf(this);
                bulkRows.splice(bulkRows.indexOf(row), 1);
                bulkSelected.delete(row.emp.empId);
                renderBulkRows();
                bindTableData(allEmployeeData);
            });

        function SaveBulk() {
            const type = $('#bulkType').val();
            const date = $('#bulkDate').val();
            const warn = text => Swal.fire({ icon: 'warning', title: 'Warning', text: text });
            if (!type) return warn('Please select a Type.');
            if (!date) return warn('Please select an Effective Date.');

            const gradeId = parseInt($('#bulkGrade').val()) || 0;
            bulkRows.forEach(row => {
                row.error = '';
                if (bulkHasIncrement() && !(row.increment > 0)) row.error = 'Increment is required.';
                else if (bulkIsPromotion() && !row.dptId && !row.dsgId && !gradeId) row.error = 'Select a new department, designation or grade.';
            });
            renderBulkRows();
            const invalid = bulkRows.filter(row => row.error).length;
            if (invalid) return warn(`${invalid} employee(s) need correction. See the red text in the list.`);

            Swal.fire({
                icon: 'question',
                title: `Save ${bulkRows.length} employee(s)?`,
                text: `${$('#bulkType option:selected').text()}, effective from ${formatDateToDDMMYYYY(date)}`,
                showCancelButton: true,
                confirmButtonText: 'Yes, Save'
            }).then(answer => { if (answer.isConfirmed) postBulk(type, date, gradeId); });
        }

        function postBulk(type, date, gradeId) {
            $('#btnSaveBulk').prop('disabled', true).text('Saving...');
            $.ajax({
                url: PostBulkSaveURL,
                type: 'POST',
                dataType: 'json',
                contentType: 'application/json',
                headers: { 'Authorization': 'Bearer ' + token },
                data: JSON.stringify({
                    companyId: CompanyID,
                    updateType: parseInt(type),
                    updatedDate: date,
                    grdId: gradeId,
                    employees: bulkRows.map(row => ({
                        empId: row.emp.empId,
                        currentSalary: row.emp.empPresentSalary ?? 0,
                        incrementAmount: bulkHasIncrement() ? row.increment : 0,
                        dptId: bulkIsPromotion() ? row.dptId : '',
                        dsgId: bulkIsPromotion() ? row.dsgId : ''
                    }))
                })
            }).done(function (response) {
                // Saved employees leave the list; failed ones stay with the reason
                const results = new Map(response.data.map(x => [x.empId, x]));
                bulkRows.forEach(row => {
                    const result = results.get(row.emp.empId);
                    if (result && result.success) bulkSelected.delete(row.emp.empId);
                    else row.error = result ? result.message : 'Not saved.';
                });
                bulkRows = bulkRows.filter(row => row.error);
                renderBulkRows();
                if (!bulkRows.length) $('#bulkModal').modal('hide');
                Swal.fire({
                    icon: bulkRows.length ? 'warning' : 'success',
                    title: bulkRows.length ? 'Partially Saved' : 'Saved Successfully',
                    text: response.message + (bulkRows.length ? ' See the reason in the list.' : '')
                });
                updateBulkSelection();
                GetEmployees();
            }).fail(function (xhr) {
                let message = 'Something went wrong. Please search again and check the salaries before retrying.';
                if (xhr.status === 401) message = 'Your session has expired. Please log in again.';
                else if (xhr.responseJSON && xhr.responseJSON.message) message = xhr.responseJSON.message;
                Swal.fire({ icon: 'error', title: 'Not Saved', text: message });
                toggleBulkFields();
            });
        }

        // --- Employee form ---
        let currentEmployee = null;   // set only when the form is fully loaded
        let formRequestNo = 0;        // a late response of a previously opened employee is ignored
        let groupRequestNo = 0;

        $(document).on('click', '.delete-btn', function () {
            selectedEmpId = String($(this).attr('data-emp-id'));
            $('#empIdField').val(selectedEmpId);
            resetSalaryForm();
            $('#salaryModal').modal('show');
            loadSalaryForm(selectedEmpId);
        });

        function resetSalaryForm() {
            currentEmployee = null;
            selectedGidId = '0';
            $('#salaryModal input').not('#empIdField').val('');
            $('#ddlPromotionType, #ddlEmpType, #ddlPaymentMethod').val('');
            $('#ddlDepartment, #ddlDesignation').val('0');
            $('#ddlOvertTime').val('0');
            GroupPopulateDropdown([]);
            $('#salaryModal .text-danger').text('');
            $('#empName, #empDesignation, #empDepartment, #empCardNo, #empType, #grdName, #joiningDate, #empSalary').text('');
            $('#empImage').attr('src', '/hrms/user_img_default.jpg');
            $('#salaryFieldsContainer').empty();
            $('#saveSalaryBtn').prop('disabled', true);
            handleIncrementTypeChange();
        }

        // Bank and grade lists must be ready before the employee's values are selected in them
        function loadSalaryForm(empId) {
            const requestNo = ++formRequestNo;
            Promise.all([GetBankInfo(), GetGradeInfo(), ApiCall(`${GetEmployeeInfoByeIdURL}/${empId}`, token)])
                .then(function (results) {
                    if (requestNo !== formRequestNo) return;
                    const response = results[2];
                    if (response.statusCode !== 200) throw new Error(response.message);

                    currentEmployee = response.data;
                    fillEmployeeForm(currentEmployee);
                    $('#saveSalaryBtn').prop('disabled', false);
                })
                .catch(function (error) {
                    if (requestNo !== formRequestNo) return;
                    console.error('Error loading employee info:', error);
                    $('#salaryModal').modal('hide');
                    Swal.fire({
                        icon: 'error',
                        title: 'Unable to load employee',
                        text: (error && error.message) || 'Please try again.'
                    });
                });
        }

            function GetEmpType() {
                ApiCall(getEmpTypeUrl, token)
                    .then(function (response) {
                        if (response.statusCode === 200) {
                            var responseData = response.data;
                            console.log('Before table Data Bind', responseData);

                            bindEmpType(responseData);
                            EmpTypePopulateDropdown(responseData);

                            console.log('after Table Data Bind ', responseData);
                        } else {
                            console.error('Error occurred while fetching data:', response.message);
                        }
                    })
                    .catch(function (error) {
                        $('.loaderCosting').hide();
                        console.error('Error occurred while fetching data:', error);
                    });
            }
            // Function to bind EmpType list
            function bindEmpType(empTypeList) {
                const $list = $('#empTypeList');
                $list.empty();

                // Add "Select All" option
                const selectAllHTML = `
        <li>
            <div class="checkbox-theme-default custom-checkbox">
                <input type="checkbox" id="selectAllEmpTypes">
                <label for="selectAllEmpTypes">
                    <span class="checkbox-text" style="margin-left: 20px;">Select All</span>
                </label>
            </div>
        </li>
    `;
                $list.append(selectAllHTML);

                // Append each EmpType checkbox
                empTypeList.forEach((empType, index) => {
                    const checkboxId = `empType-check-${index}`;
                    const itemHTML = `
            <li>
                <div class="checkbox-theme-default custom-checkbox">
                    <input type="checkbox" class="empTypeCheckbox" id="${checkboxId}" value="${empType.id}">
                    <label for="${checkboxId}">
                        <span class="checkbox-text" style="margin-left: 20px;">${empType.name}</span>
                    </label>
                </div>
            </li>
        `;
                    $list.append(itemHTML);
                });
            }

            // "Select All" checkbox behavior
            $(document).on('change', '#selectAllEmpTypes', function () {
                const isChecked = $(this).is(':checked');
                $('.empTypeCheckbox').prop('checked', isChecked);
            });

            // Sync "Select All" checkbox based on individual checks
            $(document).on('change', '.empTypeCheckbox', function () {
                const total = $('.empTypeCheckbox').length;
                const checked = $('.empTypeCheckbox:checked').length;
                $('#selectAllEmpTypes').prop('checked', total === checked);
            });

            // Get selected EmpType query string
            function getSelectedEmpTypeQuery() {
                return $('.empTypeCheckbox:checked')
                    .map(function () {
                        return 'EmpTypeIds=' + $(this).val();
                    })
                    .get()
                    .join('&');
            }


            function GetUnit() {
                ApiCall(getUnitUrl, token)
                    .then(function (response) {
                        if (response.statusCode === 200) {
                            var responseData = response.data;
                            console.log('Before table Data Bind', responseData);

                            bindUnits(responseData);
                            if (responseData.length > 1) {
                                $('#unitSection').show();
                            } else {
                                $('#unitSection').hide();
                            }
                            console.log('after Table Data Bind ', responseData);
                        } else {
                            console.error('Error occurred while fetching data:', response.message);
                        }
                    })
                    .catch(function (error) {
                        $('.loaderCosting').hide();
                        console.error('Error occurred while fetching data:', error);
                    });
            }

            function bindUnits(units) {
                const $list = $('#UnitList');
                $list.empty();


                const selectAllItem = `
        <li>
            <div class="checkbox-theme-default custom-checkbox">
                <input type="checkbox" id="selectAllUnits">
                <label for="selectAllUnits">
                    <span class="checkbox-text" style="margin-left:20px">
                        Select All
                    </span>
                </label>
            </div>
        </li>
    `;
                $list.append(selectAllItem);

                units.forEach((unit, index) => {
                    const checkboxId = `unit-check-${index}`;
                    const listItem = `
            <li>
                <div class="checkbox-theme-default custom-checkbox">
                    <input type="checkbox" class="unitCheckbox" id="${checkboxId}" value="${unit.id}">
                    <label for="${checkboxId}">
                        <span class="checkbox-text" style="margin-left:20px">
                            ${unit.name}
                        </span>
                    </label>
                </div>
            </li>
        `;
                    $list.append(listItem);
                });
            }

            $(document).on('change', '#selectAllUnits', function () {
                const isChecked = $(this).is(':checked');
                $('.unitCheckbox').prop('checked', isChecked);
            });

            $(document).on('change', '.unitCheckbox', function () {
                const total = $('.unitCheckbox').length;
                const checked = $('.unitCheckbox:checked').length;
                $('#selectAllUnits').prop('checked', total === checked);
            });


            function getSelectedUnitQuery() {
                return $('.unitCheckbox:checked')
                    .map(function () {
                        return 'UnitIds=' + $(this).val();
                    })
                    .get()
                    .join('&');
            }



            function GetDepartment() {
                ApiCall(getDepartmentUrl, token)
                    .then(function (response) {
                        if (response.statusCode === 200) {
                            var responseData = response.data;
                            console.log('Before table Data Bind', responseData);

                            bindDepartments(responseData);
                            DepartmentPopulateDropdown(responseData);
                            console.log('after Table Data Bind ', responseData);
                        } else {
                            console.error('Error occurred while fetching data:', response.message);
                        }
                    })
                    .catch(function (error) {
                        $('.loaderCosting').hide();
                        console.error('Error occurred while fetching data:', error);
                    });
            }

            function GetDesignation() {
                ApiCall(getDesignationUrl, token)
                    .then(function (response) {
                        if (response.statusCode === 200) {
                            var responseData = response.data;
                            console.log('Before table Data Bind', responseData);
                            DesignationPopulateDropdown(responseData);
                            console.log('after Table Data Bind ', responseData);
                        } else {
                            console.error('Error occurred while fetching data:', response.message);
                        }
                    })
                    .catch(function (error) {
                        $('.loaderCosting').hide();
                        console.error('Error occurred while fetching data:', error);
                    });
            }

        function GetGroup(dptId, groupId) {
            const requestNo = ++groupRequestNo;
            GroupPopulateDropdown([]);   // never keep another department's groups
            if (!dptId || dptId === '0') return;

            ApiCall(`${getGroupUrl}&DptId=${dptId}`, token)
                .then(function (response) {
                    if (requestNo !== groupRequestNo || response.statusCode !== 200) return;
                    GroupPopulateDropdown(response.data);
                    const wanted = String(groupId ?? '0');
                    const exists = $('#ddlGroup option').toArray().some(opt => opt.value === wanted);
                    $('#ddlGroup').val(exists ? wanted : '0');
                })
                .catch(function (error) {
                    console.error('Error occurred while fetching data:', error);
                });
        }

            function GroupPopulateDropdown(data) {
                const dropdown = document.getElementById('ddlGroup');
                dropdown.innerHTML = '<option value="0">---Select---</option>'; // Clear existing options

                data.forEach(item => {
                    const option = document.createElement('option');
                    option.value = item.id;
                    option.textContent = item.name;
                    dropdown.appendChild(option);
                });
            }

            function DepartmentPopulateDropdown(data) {
                const dropdown = document.getElementById('ddlDepartment');
                dropdown.innerHTML = '<option value="0">---Select---</option>'; // Clear existing options

                data.forEach(item => {
                    const option = document.createElement('option');
                    option.value = item.dptId;
                    option.textContent = item.dptName;
                    dropdown.appendChild(option);
                });
            }
            function DesignationPopulateDropdown(data) {
                const dropdown = document.getElementById('ddlDesignation');
                dropdown.innerHTML = '<option value="0">---Select---</option>'; // Clear existing options

                data.forEach(item => {
                    const option = document.createElement('option');
                    option.value = item.id;
                    option.textContent = item.name;
                    dropdown.appendChild(option);
                });
            }
            function bindDepartments(departments) {
                const $list = $('#departmentList');
                $list.empty();
                const selectAllItem = `
                <li>
                    <div class="checkbox-theme-default custom-checkbox">
                        <input type="checkbox" id="selectAllRows">
                        <label for="selectAllRows">
                            <span class="checkbox-text" style="margin-left:20px">
                               Select All 
                            </span>
                        </label>
                    </div>
                </li>
            `;
                $list.append(selectAllItem);
                departments.forEach((dept, index) => {
                    const checkboxId = `dept-check-${index}`;
                    const listItem = `
                    <li>
                        <div class="checkbox-theme-default custom-checkbox">
                            <input type="checkbox" class="rowCheckbox" id="${checkboxId}" value="${dept.dptId}">
                            <label for="${checkboxId}">
                                <span class="checkbox-text" style="margin-left:20px">
                                    ${dept.dptName}
                                </span>
                            </label>
                        </div>
                    </li>
                `;
                    $list.append(listItem);
                });
            }
            $(document).on('change', '#selectAllRows', function () {
                const isChecked = $(this).is(':checked');
                $('.rowCheckbox').prop('checked', isChecked);
            });

            $(document).on('change', '.rowCheckbox', function () {
                const total = $('.rowCheckbox').length;
                const checked = $('.rowCheckbox:checked').length;
                $('#selectAllRows').prop('checked', total === checked);
            });





            function getSelectedDepartmentQuery() {
                return $('.rowCheckbox:checked')
                    .map(function () {
                        return 'DptIds=' + $(this).val();
                    })
                    .get()
                    .join('&');
            }

            var salaryStructureCache = {};

            function GetSalaryStracture() {
                ApiCall(GetSalaryStractureURL, token)
                    .then(function (response) {
                        if (response.statusCode === 200) {
                            var data = response.data;

                            for (var role in data) {
                                for (var key in data[role]) {
                                    var cleanKey = key.trim(); 
                                    var cacheKey = role + " " + cleanKey;
                                    salaryStructureCache[cacheKey] = data[role][key];
                                }
                            }

                            console.log("Salary structure cached:", salaryStructureCache);
                        }
                    })
                    .catch(function (error) {
                        console.error("Error loading employee info:", error);
                    });
            }


            let selectedGidId = '0';
        // Keeps the employee's value even when it is missing from the list (inactive, or the list failed to load)
        function selectCurrent(selector, value, label) {
            const wanted = String(value || '0');
            const $select = $(selector);
            if (wanted !== '0' && !$select.find('option').toArray().some(opt => opt.value === wanted)) {
                $select.append($('<option>').val(wanted).text(label || wanted));
            }
            $select.val(wanted);
        }

        function fillEmployeeForm(data) {
            $('#ddlOvertTime').val(data.isSingleRateOT ? '' : (data.isOverTime ? '1' : '0'));
            $('#ddlPaymentMethod').val(data.paymentMethod ?? '0');
            selectCurrent('#ddlSalaryBank', data.bankId, 'Current bank');
            selectCurrent('#ddlGrade', data.grdId, data.grdName);
            $('#txtAccountNo').val(data.empAccountNo ?? '');

            if (data.empTypeId) selectCurrent('#ddlEmpType', data.empTypeId, data.empType);
            selectCurrent('#ddlDesignation', data.dsgId, data.dsgName);
            selectCurrent('#ddlDepartment', data.dptId, data.dptName);
            selectedGidId = data.gId || '0';
            GetGroup(data.dptId, selectedGidId);

            $('#empName').text(data.empName ?? 'N/A');
            $('#empDesignation').text(data.dsgName ?? 'N/A');
            $('#empDepartment').text(data.dptName ?? 'N/A');
            $('#empCardNo').text(data.empCardNo ? data.empCardNo.slice(-6) : 'N/A');
            $('#empType').text(data.empType ?? 'N/A');
            $('#grdName').text(data.grdName ?? 'N/A');
            $('#joiningDate').text(formatDateToDDMMYYYY(data.empJoiningDate));
            $('#empSalary').text(data.empPresentSalary ?? 'N/A');
            $('#empImage').attr('src', data.empPicture && data.empPicture.trim() !== ''
                ? data.empPicture
                : '/hrms/user_img_default.jpg');

            refreshSalary();
        }

        // 2 = Special Increment, 4 = Promotion with Increment
        function hasIncrement() {
            return ['2', '4'].includes($('#ddlPromotionType').val());
        }

        // The salary structure is keyed by the lower case name of the Employee Type
        function getRoleKey() {
            return $('#ddlEmpType').val() ? $('#ddlEmpType option:selected').text().toLowerCase() : '';
        }

        function EmpTypePopulateDropdown(data) {
            const $select = $('#ddlEmpType');
            const current = $select.val();
            const currentText = $select.find('option:selected').text();

            $select.empty().append($('<option>').val('').text('--- Select ---'));
            data.forEach(item => $select.append($('<option>').val(item.id).text(item.name)));

            // The form may already be open when the list arrives
            if (current) selectCurrent('#ddlEmpType', current, currentText);
        }

        // The only place that sets gross and its breakdown: always current salary + increment (if this type has one)
        function refreshSalary() {
            if (!currentEmployee) return;

            const currentGross = currentEmployee.empPresentSalary ?? 0;
            const increment = hasIncrement() ? (parseFloat($('#txtIncrementAmount').val()) || 0) : 0;
            const typeChanged = $('#ddlEmpType').val() !== String(currentEmployee.empTypeId ?? '');
            const gross = currentGross + increment;

            renderDynamicSalaryFields(getRoleKey());
            $('#txtGross').val(gross.toFixed(2));

            if (increment !== 0 || typeChanged) {
                calculateSalary(gross);
                return;
            }

            $('#txtBasic').val((currentEmployee.basicSalary ?? 0).toFixed(2));
            $('#txtHouse_rent').val((currentEmployee.houseRent ?? 0).toFixed(2));
            $('#txtMedical').val((currentEmployee.medicalAllownce ?? 0).toFixed(2));
            $('#txtFood').val((currentEmployee.foodAllownce ?? 0).toFixed(2));
            $('#txtConveyance').val((currentEmployee.convenceAllownce ?? 0).toFixed(2));
            $('#txtTechnical').val((currentEmployee.technicalAllownce ?? 0).toFixed(2));
        }

        $('#ddlDepartment').on('change', function () {
            GetGroup($(this).val(), selectedGidId);
        });
        $('#ddlEmpType').on('change', refreshSalary);
        $('#txtIncrementAmount').on('input', refreshSalary);
        $('#ddlPromotionType').on('change', handleIncrementTypeChange);

        function handleIncrementTypeChange() {
            const selectedVal = $("#ddlPromotionType").val();

            // Hide all first
            $("#divDepartment, #divDesignation, #divGroup, #divGrade, #divIncrementAmount").hide();

            if (selectedVal === "2") {
                // Special Increment
                $("#divIncrementAmount, #divGrade").show();

            } else if (selectedVal === "3") {
                // Promotion
                $("#divDepartment, #divDesignation, #divGroup, #divGrade").show();

            } else if (selectedVal === "4") {
                // Promotion with Increment
                $("#divIncrementAmount, #divGrade, #divDepartment, #divDesignation, #divGroup").show();
            }

            if (!hasIncrement()) $('#txtIncrementAmount').val('');

            // Employee Type changes only with a promotion
            const isPromotion = selectedVal === '3' || selectedVal === '4';
            $('#ddlEmpType').prop('disabled', !isPromotion);
            if (!isPromotion && currentEmployee) $('#ddlEmpType').val(currentEmployee.empTypeId ?? '');

            refreshSalary();
        }

            function formatDateToDDMMYYYY(dateString) {
                if (!dateString) return 'N/A';

                const date = new Date(dateString);
                if (isNaN(date)) return 'N/A';

                const day = String(date.getDate()).padStart(2, '0');
                const month = String(date.getMonth() + 1).padStart(2, '0');
                const year = date.getFullYear();

                return `${day}-${month}-${year}`;
            }

            function GetBankInfo() {
                return ApiCall(GetBankInfoURL, token)
                    .then(function (response) {
                        if (response.statusCode === 200) {
                            var responseData = response.data;
                            EmployeePopulateDropdown(responseData);
                        } else {
                            console.error('Error occurred while fetching data:', response.message);
                            const dropdown = document.getElementById('ddlSalaryBank');
                            dropdown.innerHTML = '<option value="0">---Select---</option>';
                        }
                    })
                    .catch(function (error) {
                        $('.loaderCosting').hide();
                        console.error('Error occurred while fetching data:', error);
                        const dropdown = document.getElementById('ddlSalaryBank');
                        dropdown.innerHTML = '<option value="0">---Select---</option>';
                    });
            }

            function EmployeePopulateDropdown(data) {
                const dropdown = document.getElementById('ddlSalaryBank');
                if (!dropdown) {
                    console.warn('ddlSalaryBank not found in DOM when trying to bind data.');
                    return;
                }

                dropdown.innerHTML = '<option value="0">---Select---</option>';

                data.forEach(item => {
                    const option = document.createElement('option');
                    option.value = item.id;
                    option.textContent = item.name;
                    dropdown.appendChild(option);
                });
            }


            function GetGradeInfo() {
                return ApiCall(GeGradeInfoURL, token)
                    .then(function (response) {
                        if (response.statusCode === 200) {
                            var responseData = response.data;
                            GradePopulateDropdown(responseData);
                        } else {
                            console.error('Error occurred while fetching data:', response.message);
                            const dropdown = document.getElementById('ddlGrade');
                            dropdown.innerHTML = '<option value="0">---Select---</option>';
                        }
                    })
                    .catch(function (error) {
                        $('.loaderCosting').hide();
                        console.error('Error occurred while fetching data:', error);
                        const dropdown = document.getElementById('ddlGrade');
                        dropdown.innerHTML = '<option value="0">---Select---</option>';
                    });
            }

            function GradePopulateDropdown(data) {
                const dropdown = document.getElementById('ddlGrade');
                if (!dropdown) {
                    console.warn('ddlGrade not found in DOM when trying to bind data.');
                    return;
                }

                dropdown.innerHTML = '<option value="0">---Select---</option>';

                data.forEach(item => {
                    const option = document.createElement('option');
                    option.value = item.gradeId;
                    option.textContent = item.grdName;
                    dropdown.appendChild(option);
                });
            }

            function renderDynamicSalaryFields(roleKey) {
                const container = $('#salaryFieldsContainer');
                container.empty();

                let structure = salaryStructureCache[roleKey];

                if (!structure) {
                    structure = groupSalaryStructure(roleKey); // fallback
                }

                if (!structure || Object.keys(structure).length === 0) {
                    container.append(`<p class="text-danger">No salary structure found for "${roleKey}"</p>`);
                    return;
                }

                Object.entries(structure).forEach(([fieldKey, fieldData]) => {
                    const label = fieldData.label || fieldKey;
                    const value = fieldData.value || '';
                    const msg = fieldData.msg || '';
                    const calculationType = fieldData.calculationType || '';
                    const id = `txt${capitalize(fieldKey)}`;
                    const msgId = `${id}Msg`;
                    let msgHtml = '';
                    if (calculationType === 'formula') {
                        msgHtml = ` <small class="text-info fs-12" title="${msg}" style="font-size:10px; cursor: help; margin-left:5px;" >Formula </small> `;
                    } else {
                        msgHtml = `<small id="${msgId}" style="margin-left:5px;font-size:10px" class="text-primary fs-12">${msg}</small> `;
                    }

                            const fieldHtml = `
                <div class="col-lg-4" id="Section${capitalize(fieldKey)}">
                    <div class="form-group">
                        <label for="${id}" class="color-dark fs-14 fw-500 align-center">${label}
                            ${msgHtml}
                        </label>
                        <div class="with-icon">
                            <span class="las la-money-bill"></span>
                            <input type="number" 
                                class="form-control ih-medium ip-gray radius-xs b-light" 
                                id="${id}" 
                                name="${fieldKey}" 
                                data-calculation-type="${calculationType}"
                                data-formula="${calculationType === 'formula' ? value : ''}"
                                value="${calculationType === 'fixed' ? value : ''}" 
                                disabled>
                        </div>
                    </div>
                </div>
            `;
                    container.append(fieldHtml);
                });

            }

            function groupSalaryStructure(roleKey) {
                const grouped = {};
                Object.entries(salaryStructureCache).forEach(([fullKey, value]) => {
                    if (fullKey.startsWith(roleKey + " ")) {
                        const shortKey = fullKey.replace(roleKey + " ", "");
                        grouped[shortKey] = value;
                    }
                });
                return grouped;
            }


            function capitalize(str) {
                return str.charAt(0).toUpperCase() + str.slice(1);
            }
            $('#salaryFieldsContainer').on('input', '#txtGross', function () {
                const grossValue = parseFloat($(this).val()) || 0;
                const inputs = {};

                $('#salaryFieldsContainer input').each(function () {
                    const name = $(this).attr('name'); 
                    const val = parseFloat($(this).val()) || 0;
                    inputs[name] = val;
                });
                inputs.gross = grossValue;

                $('#salaryFieldsContainer input').each(function () {
                    const type = $(this).data('calculation-type');
                    const formula = $(this).data('formula');
                    if (type === 'formula' && formula) {
                        try {
                            const result = math.evaluate(formula, inputs);
                            $(this).val(result.toFixed(2));
                        } catch (err) {
                            console.warn(`Error evaluating formula for ${$(this).attr('name')}:`, err);
                        }
                    }
                });
            });


            function getDynamicFormulas() {
                const roleKey = getRoleKey();
                const formulas = {};

                if (!roleKey) return formulas;

                for (const key in salaryStructureCache) {
                    if (key.startsWith(roleKey + ' ')) {
                        const fieldName = key.replace(`${roleKey} `, '');
                        const item = salaryStructureCache[key];
                        formulas[fieldName] = item;
                    }
                }

                return formulas;
            }
            $(document).ready(function () {
                var $btn = $("#btnToggleDetails");
                var $container = $("#salaryFieldsContainer");
                var $icon = $btn.find("i"); // find the Font Awesome icon inside the button

                if ($btn.length === 0 || $container.length === 0) return; // safety check

                $btn.on("click", function () {
                    if ($container.is(":hidden")) {
                        $container.css("display", "flex"); // show container
                        $btn.contents().first()[0].nodeValue = "Hide Details "; // update text only
                        $icon.removeClass("fa-chevron-down").addClass("fa-chevron-up"); // rotate arrow
                    } else {
                        $container.hide(); // hide container
                        $btn.contents().first()[0].nodeValue = "Show Details "; // update text only
                        $icon.removeClass("fa-chevron-up").addClass("fa-chevron-down"); // rotate arrow
                    }
                });
            });



            function calculateSalary(grossValue) {
                const formulas = getDynamicFormulas();
                const scope = {
                    gross: grossValue
                };

                try {
                    for (const [key, formula] of Object.entries(formulas)) {
                        if (formula.calculationType === 'fixed') {
                            scope[key] = Math.round(formula.value);
                        }
                    }

         
                    for (const [key, formula] of Object.entries(formulas)) {
                        if (formula.calculationType === 'percentage') {
                           scope[key] = Math.round(math.evaluate(formula.value, scope));
                        }
                    }
                    for (const [key, formula] of Object.entries(formulas)) {
                        if (formula.calculationType === 'formula') {
                            scope[key] = Math.round(math.evaluate(formula.value, scope));
                        }
                    }

                    for (const key in formulas) {
                        if (key === 'house_rent')
                        {
                            console.log(key);
                        }
                        const htmlId = 'txt' + key.charAt(0).toUpperCase() + key.slice(1);

                        const element = document.getElementById(htmlId);
                        const value =  Math.round(scope[key]);

                        if (element) {
                            if (typeof value === 'number') {
                                element.value = value > 0 ? value.toFixed(2) : '';
                            } else {
                                element.value = value ?? '';
                            }
                        }
                    }

                } catch (err) {
                    console.error('Formula calculation error:', err);

                    // Reset all relevant fields on error
                    for (const key in formulas) {
                        const htmlId = 'txt' + key.replace(/(^\w|_\w)/g, match => match.replace('_', '').toUpperCase());
                        const element = document.getElementById(htmlId);
                        if (element) element.value = '';
                    }
                }
            }
            function SaveSalary() {
                // --- Get Dropdown and Input Values ---
                const empTypeVal = $('#ddlEmpType').val();
                const promotionType = $('#ddlPromotionType').val();
                const dptId = $('#ddlDepartment').val();
                const dsgId = $('#ddlDesignation').val();
                const grpId = $('#ddlGroup').val();
                const effectiveDate = $('#txtEffectiveDate').val();
                const incrementAmount = $('#txtIncrementAmount').val();

                // --- Reset all error messages ---
                $('#errorEmpType').text('');
                $('#errordlPromotionType').text('');
                $('#ddlDepartmentError').text('');
                $('#ddlDesignationError').text('');
                $('#ddlGroupError').text('');
                $('#errortxtEffectiveDate').text('');
                $('#txtIncrementAmountError').text('');

                let isValid = true;

                // --- Validation ---
                if (!empTypeVal || empTypeVal === '') {
                    $('#errorEmpType').text('Please select an Employee Type.');
                    isValid = false;
                }

                if (!promotionType || promotionType === '') {
                    $('#errordlPromotionType').text('Please select a Promotion Type.');
                    isValid = false;
                }

                // Increment amount validation for Special Increment (2) and Promotion with Increment (4)
                if (promotionType === '2' || promotionType === '4') {
                    if (!incrementAmount || parseFloat(incrementAmount) <= 0) {
                        $('#txtIncrementAmountError').text('Increment Amount is required.');
                        isValid = false;
                    }
                }

                // Only a promotion changes these; they are hidden for a Special Increment
                if (promotionType === '3' || promotionType === '4') {
                    if (!dptId || dptId === '0') {
                        $('#ddlDepartmentError').text('Please select a valid Department.');
                        isValid = false;
                    }
                    if (!dsgId || dsgId === '0') {
                        $('#ddlDesignationError').text('Please select a valid Designation.');
                        isValid = false;
                    }
                }

                // Effective Date validation
                if (!effectiveDate || effectiveDate.trim() === '') {
                    $('#errortxtEffectiveDate').text('Please select an Effective Date.');
                    isValid = false;
                }

                // --- Stop if any validation fails ---
                if (!isValid || !currentEmployee) return;

                const selectedDate = new Date(effectiveDate);
                const today = new Date();
                today.setHours(0, 0, 0, 0);

                const oneMonthAgo = new Date();
                oneMonthAgo.setMonth(today.getMonth() - 1);
                oneMonthAgo.setHours(0, 0, 0, 0);

                // --- Prepare Salary Data (before saving) ---
                const salaryData = {
                    empId: selectedEmpId,
                    empType: parseInt(empTypeVal),
                    updateType: parseInt(promotionType),
                    dptId: dptId,
                    dsgId: dsgId,
                    grpId: parseInt(grpId) || 0,
                    type: 'Increment',
                    paymentMethod: parseInt($('#ddlPaymentMethod').val()),
                    bankId: parseInt($('#ddlSalaryBank').val()),
                    empAccountNo: $('#txtAccountNo').val().trim(),
                    empPresentSalary: parseFloat($('#txtGross').val()),
                    basicSalary: parseFloat($('#txtBasic').val()) || 0,
                    overTime:
                        $('#ddlOvertTime').val() === '1'
                            ? true
                            : $('#ddlOvertTime').val() === '0'
                                ? false
                                : null,
                    isSingleRateOT: $('#ddlOvertTime').val() === '',
                    grdId: parseInt($('#ddlGrade').val()) || 0,
                    companyId: CompanyID,
                    updatedDate: effectiveDate
                };

                // Include increment amount if applicable
                if (promotionType === '2' || promotionType === '4') {
                    salaryData.incrementAmount = parseFloat(incrementAmount);
                }

                // Optional Allowances
                const txtMedical = document.getElementById('txtMedical');
                if (txtMedical) salaryData.medicalAllowance = parseFloat(txtMedical.value) || 0;

                const txtConveyance = document.getElementById('txtConveyance');
                if (txtConveyance) salaryData.conveyanceAllowance = parseFloat(txtConveyance.value) || 0;

                const txtHouseRent = document.getElementById('txtHouse_rent');
                if (txtHouseRent) salaryData.houseRent = parseFloat(txtHouseRent.value) || 0;

                const txtFood = document.getElementById('txtFood');
                if (txtFood) salaryData.foodAllowance = parseFloat(txtFood.value) || 0;

                // --- Function to call API ---
                const executeSave = () => {
                    $('#saveSalaryBtn').prop('disabled', true);
                    const empId = selectedEmpId;

                    $.ajax({
                        url: PostSalarySaveURL,
                        type: 'POST',
                        dataType: 'json',
                        contentType: 'application/json',
                        headers: { 'Authorization': 'Bearer ' + token },
                        data: JSON.stringify(salaryData)
                    }).done(function (response) {
                        // A future dated change is not the current salary yet
                        if (new Date(effectiveDate + 'T00:00:00') <= new Date()) {
                            const employee = allEmployeeData.find(emp => emp.empId == empId);
                            if (employee) employee.empPresentSalary = salaryData.empPresentSalary;

                            $('.adv-table tbody tr').filter(function () {
                                return $(this).find('a.user-name').attr('data-id') == empId;
                            }).find('td').eq(4).text(salaryData.empPresentSalary);
                        }

                        $('#salaryModal').modal('hide');
                        Swal.fire({ icon: 'success', title: 'Saved Successfully', text: response.message, confirmButtonText: 'OK' });
                    }).fail(function (xhr) {
                        console.error('Salary save failed:', xhr.status, xhr.responseText);
                        let message = 'Something went wrong while saving salary.';
                        if (xhr.status === 401) message = 'Your session has expired. Please log in again.';
                        else if (xhr.responseJSON && xhr.responseJSON.message) message = xhr.responseJSON.message;
                        Swal.fire({ icon: 'warning', title: 'Not Saved', text: message, confirmButtonText: 'OK' });
                        $('#saveSalaryBtn').prop('disabled', false);
                    });
                };

                // --- Date check logic ---
                if (selectedDate < oneMonthAgo) {
                    // SweetAlert confirmation for older dates
                    Swal.fire({
                        title: "Previous Month Selected",
                        html: `
                You’ve selected <b>${selectedDate.toLocaleDateString()}</b> as the effective date.<br><br>
                This date belongs to a <b>previous month</b> and may affect your <b>existing salary records</b>.<br><br>
                Are you sure you want to continue with this date?
            `,
                        icon: "warning",
                        showCancelButton: true,
                        confirmButtonText: "Yes, Continue",
                        cancelButtonText: "Cancel",
                        confirmButtonColor: "#3085d6",
                        cancelButtonColor: "#d33"
                    }).then((result) => {
                        if (result.isConfirmed) {
                            $('#errortxtEffectiveDate').text('');
                            executeSave(); // ✅ Save only after user confirms
                        } else {
                            $('#errortxtEffectiveDate').text('Please review your selected date.');
                        }
                    });

                    return; // ⛔ Stop further execution until SweetAlert resolves
                }

                // --- If date is within 1 month, save directly ---
                executeSave();
            }





            //function SaveSalary() {
            //    let empType = '';

            //    if (selectedEmpType === 'Worker') {
            //        empType = '1';
            //    } else if (selectedEmpType === 'Staff') {
            //        empType = '2';
            //    } else {
            //        empType = '3';
            //    }
            //    const salaryData = {
            //        empId: selectedEmpId,
            //        empType: empType,
            //        paymentMethod: parseInt($('#ddlPaymentMethod').val()),
            //        bankId: parseInt($('#ddlSalaryBank').val()),
            //        empAccountNo: $('#txtAccountNo').val().trim(),
            //        empPresentSalary: parseFloat($('#txtGross').val()),
            //        basicSalary: parseFloat($('#txtBasic').val()) || 0,
            //        overTime: $('#ddlOvertTime').val() === "1" ? true : $('#ddlOvertTime').val() === "0" ? false : null,
            //        grdId: $('#ddlGrade').val(),
            //        companyId: CompanyID
            //    };

            //    const txtMedical = document.getElementById('txtMedical');
            //    if (txtMedical) {
            //        salaryData.medicalAllowance = parseFloat(txtMedical.value) || 0;
            //    }
            //    const txtConveyance = document.getElementById('txtConveyance');
            //    if (txtConveyance) {
            //        salaryData.conveyanceAllowance = parseFloat(txtConveyance.value) || 0;
            //    }

            //    const txtHouseRent = document.getElementById('txtHouse_rent');
            //    if (txtHouseRent) {
            //        salaryData.houseRent = parseFloat(txtHouseRent.value) || 0;
            //    }
            //    const txtFood = document.getElementById('txtFood');
            //    if (txtFood) {
            //        salaryData.foodAllowance = parseFloat(txtFood.value) || 0;
            //    }

            //    ApiCallPost(PostSalarySaveURL, token, salaryData)
            //        .then(response => {
            //            if (response.statusCode === 200) {
            //                Swal.fire({
            //                    icon: 'success',
            //                    title: 'Salary Saved Successfully',
            //                    text: 'Thank you!',
            //                    confirmButtonText: 'OK'
            //                });
            //                const newSalary = parseInt($('#txtGross').val()) || 0;
            //                const empId = selectedEmpId; 

            //                const index = allEmployeeData.findIndex(emp => emp.empId == empId);
            //                if (index !== -1) {
            //                    allEmployeeData[index].empPresentSalary = newSalary;
            //                }
            //                const row = $(`.adv-table tbody tr`).filter(function () {
            //                    return $(this).find('a.user-name').data('id') == empId;
            //                });

            //                if (row.length) {
            //                    row.find('td').eq(4).text(newSalary);
            //                }
            //                    $('#salaryModal').modal('hide');
                            
            //            } else {
            //                Swal.fire({
            //                    icon: 'error',
            //                    title: 'API Error',
            //                    text: response.message || 'Unexpected response from server.',
            //                    confirmButtonText: 'OK'
            //                });
            //                console.error('API Error:', response.message);
            //            }
            //        })
            //        .catch(error => {
            //            console.error('Request failed:', error);
            //            Swal.fire({
            //                icon: 'error',
            //                title: 'Request Failed',
            //                text: 'Something went wrong while saving salary.',
            //                confirmButtonText: 'OK'
            //            });
            //        });
            //}





        </script>

    <script src="../assets/theme_assets/js/loadCompany.js"></script>
    <script src="../assets/theme_assets/js/apiHelper.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/mathjs/11.11.2/math.min.js"></script>
</asp:Content>
