<%@ Page Title="" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="AssetAssignment.aspx.cs" Inherits="SigmaERP.hrms.asset.AssetAssignment" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .stock-cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 12px; margin-bottom: 18px; }
        .stock-card { border: 1px solid #e7eaf3; border-radius: 12px; padding: 12px 14px; background: #fff; }
        .stock-card .sc-label { font-size: 12px; color: #7b8394; }
        .stock-card .sc-value { font-size: 22px; font-weight: 700; color: #1f2430; line-height: 1.3; }
        .stock-card.good .sc-value { color: #17a869; }
        .stock-table { font-size: 13px; margin-bottom: 0; }
        .stock-table th { background: #f4f5f7; font-weight: 600; white-space: nowrap; }
        .stock-table td, .stock-table th { padding: 7px 10px !important; }
        .stock-table .num { text-align: right; }
        .stock-table .zero { color: #d9363e; font-weight: 700; }
        .stock-table .avail { color: #17a869; font-weight: 700; }
        .item-stock-hint { margin-top: 6px; font-size: 12.5px; font-weight: 600; color: #7b8394; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="asset-page mt-1">
        <div class="container-fluid">

            <div class="asset-hero">
                <div class="asset-hero__row">
                    <div class="asset-hero__left">
                        <div class="asset-hero__icon"><i class="fas fa-exchange-alt"></i></div>
                        <div>
                            <h4 class="asset-hero__title">Asset Assignment</h4>
                            <p class="asset-hero__subtitle">Send assets to employees (they accept in Asset Receive) &amp; take them back</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- stock in pieces: with employees / in service / in the return list = not available -->
            <div class="stock-cards" id="stockCards"></div>

            <ul class="nav asset-tabs" id="assignTabs" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link active" id="tab-assign-btn" data-bs-toggle="tab" data-bs-target="#tab-assign" type="button" role="tab">
                        <i class="fas fa-hand-holding"></i> Assign Asset
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="tab-return-btn" data-bs-toggle="tab" data-bs-target="#tab-return" type="button" role="tab">
                        <i class="fas fa-undo"></i> Return Asset
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="tab-history-btn" data-bs-toggle="tab" data-bs-target="#tab-history" type="button" role="tab">
                        <i class="fas fa-list-ul"></i> Assigned List
                    </button>
                </li>
            </ul>

            <div class="tab-content">

                <!-- Assign -->
                <div class="tab-pane fade show active" id="tab-assign" role="tabpanel">
                    <div class="asset-card">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-hand-holding"></i> Assign Asset to Employee</h6>
                        </div>
                        <div class="asset-card__body">
                            <div class="row g-3">
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Asset <span class="required-star">*</span></label>
                                    <select id="ddlAssignAsset" class="form-control" style="width:100%"></select>
                                    <div class="item-stock-hint" id="assignStockHint"></div>
                                </div>
                                <div class="col-lg-2 col-md-6">
                                    <label class="form-label">Quantity <span class="required-star">*</span></label>
                                    <input type="number" min="1" step="1" id="txtAssignQty" class="form-control" value="1" />
                                </div>
                                <div class="col-lg-3 col-md-6">
                                    <label class="form-label">Employee <span class="required-star">*</span></label>
                                    <select id="ddlAssignEmp" class="form-control" style="width:100%"></select>
                                </div>
                                <div class="col-lg-3 col-md-6">
                                    <label class="form-label">Issue Date</label>
                                    <input type="date" id="txtIssueDate" class="form-control" />
                                </div>
                                <div class="col-12">
                                    <label class="form-label">Remarks</label>
                                    <textarea id="txtAssignRemarks" class="form-control" rows="2" placeholder="Optional remarks"></textarea>
                                </div>
                            </div>
                            <p class="fs-12 color-light mt-2 mb-0">The employee gets it in <b>Asset Receive</b> (user dashboard). It shows in the assign report once they accept.</p>
                            <div class="mt-25">
                                <button type="button" class="btn-asset-primary" onclick="AssignAsset();">
                                    <i class="fas fa-paper-plane"></i> Assign Asset
                                </button>
                            </div>
                        </div>
                    </div>

                    <div class="asset-card">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-boxes"></i> Available Stock by Item</h6>
                        </div>
                        <div class="asset-card__body">
                            <div style="overflow-x:auto;"><table class="table stock-table" id="tblItemStock"></table></div>
                        </div>
                    </div>
                </div>

                <!-- Return -->
                <div class="tab-pane fade" id="tab-return" role="tabpanel">
                    <div class="asset-card">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-undo"></i> Return Asset</h6>
                        </div>
                        <div class="asset-card__body">
                            <div class="row g-3">
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Returned By (employee) <span class="required-star">*</span></label>
                                    <select id="ddlReturnEmp" class="form-control" style="width:100%"></select>
                                </div>
                                <div class="col-lg-5 col-md-6">
                                    <label class="form-label">Asset being returned <span class="required-star">*</span></label>
                                    <select id="ddlReturnAssignment" class="form-control" style="width:100%"></select>
                                    <span class="fs-12 color-light">Only what this employee has now.</span>
                                </div>
                                <div class="col-lg-3 col-md-6">
                                    <label class="form-label">Return Date</label>
                                    <input type="date" id="txtReturnDate" class="form-control" />
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Received By <span class="required-star">*</span></label>
                                    <select id="ddlReturnReceivedBy" class="form-control" style="width:100%"></select>
                                    <span class="fs-12 color-light">Who took the asset back (e.g. store keeper / IT admin).</span>
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Kept At (Store / Location)</label>
                                    <input type="text" id="txtReturnLocation" class="form-control" list="dlReturnLocation" placeholder="e.g. IT Store" />
                                    <datalist id="dlReturnLocation">
                                        <option value="IT Store"></option>
                                        <option value="Main Store"></option>
                                        <option value="Admin Office"></option>
                                    </datalist>
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Asset Condition</label>
                                    <select id="ddlAssetCondition" class="form-control">
                                        <option value="Good">Good</option>
                                        <option value="Minor Damage">Minor Damage</option>
                                        <option value="Major Damage">Major Damage</option>
                                        <option value="Not Working">Not Working</option>
                                    </select>
                                </div>
                                <div class="col-12">
                                    <label class="form-label">Remarks / Problem</label>
                                    <textarea id="txtReturnRemarks" class="form-control" rows="2" placeholder="What is wrong with it, if anything"></textarea>
                                </div>
                            </div>
                            <p class="fs-12 color-light mt-2 mb-0">Returned assets go to the <b>Return list</b> (Report &rarr; Return Report), where you send them to a service center or back to stock.</p>
                            <div class="mt-25">
                                <button type="button" class="btn-asset-primary" onclick="ReturnAsset();">
                                    <i class="fas fa-undo"></i> Return Asset
                                </button>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Assigned List -->
                <div class="tab-pane fade" id="tab-history" role="tabpanel">
                    <div class="asset-card">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-list-ul"></i> Assigned List</h6>
                            <div class="d-flex align-items-center gap-2 flex-wrap">
                                <select id="historyScope" class="form-control" style="width:auto;min-width:220px;" onchange="GetAssignmentHistory();">
                                    <option value="current">With employees now</option>
                                    <option value="pending">Waiting for the employee to accept</option>
                                    <option value="all">All assignments (history)</option>
                                </select>
                                <div id="filter-form-container"></div>
                            </div>
                        </div>
                        <div class="asset-card__body">
                            <table class="table mb-0 packagesTable table-borderless adv-table"
                                data-sorting="true" data-filtering="true" data-filter-container="#filter-form-container" data-paging="true" data-paging-size="10">
                            </table>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>

    <script>
        var rootUrl = '<%= Session["__RootUrl__"]%>';
        var CompanyID = '<%= Session["__GetCompanyId__"]%>';
        var token = '<%= Session["__UserToken__"] %>';
        var LoginUserId = '<%= Session["__GetUserId__"]%>';
        var MyEmpId = '<%= Session["__GetEmpId__"] %>';   // default "Received By" on returns

        var assignUrl = `${rootUrl}/api/AssetAssignment/assign`;
        var returnUrl = `${rootUrl}/api/AssetAssignment/return`;
        var assetListUrl = `${rootUrl}/api/Asset/list?companyId=${CompanyID}`;
        var empUrl = `${rootUrl}/api/Employee/EmployeeName?CompanyId=${CompanyID}`;
        var historyUrl = `${rootUrl}/api/AssetAssignment/report/employeeWiseAsset?companyId=${CompanyID}`;

        var employees = [];
        var allAssets = [];

        function esc(s) { return $('<div>').text(s == null ? '' : s).html(); }
        // API dates are "yyyy-MM-ddTHH:mm:ss" - keep the date part (toISOString would shift it a day back in UTC+6)
        function toDateInputValue(dateStr) {
            var m = /^(\d{4}-\d{2}-\d{2})/.exec(dateStr || '');
            return m ? m[1] : '';
        }

        $(document).ready(function () {
            $('#ddlAssignAsset, #ddlReturnAssignment').select2({ placeholder: 'Select Asset', width: '100%' });
            $('#ddlAssignEmp, #ddlReturnEmp, #ddlReturnReceivedBy').select2({ placeholder: 'Select Employee', width: '100%' });

            var now = new Date();
            var today = new Date(now.getTime() - now.getTimezoneOffset() * 60000).toISOString().slice(0, 10);
            $('#txtIssueDate, #txtReturnDate').val(today);

            LoadAssets();
            LoadEmployees();

            $('#ddlAssignAsset').on('change', function () {
                var a = allAssets.find(function (x) { return x.assetId == $('#ddlAssignAsset').val(); });
                $('#assignStockHint').text(a ? `${a.availableQty} of ${a.quantity} available` : '');
                $('#txtAssignQty').attr('max', a ? a.availableQty : null).val(1);
            });
            $('#ddlReturnEmp').on('change', function () { LoadReturnableFor($(this).val()); });
            $('#tab-history-btn').on('shown.bs.tab', function () { GetAssignmentHistory(); });
        });

        // ---------- stock ----------
        function LoadAssets() {
            return ApiCall(assetListUrl, token)
                .then(function (response) {
                    allAssets = (response && response.data) ? response.data : [];
                    var opts = '<option value="">-- Select Asset --</option>';
                    allAssets.filter(function (a) { return a.availableQty > 0; }).forEach(function (a) {
                        opts += `<option value="${a.assetId}">${esc(a.assetCode)} — ${esc(a.itemName || '')}${a.serialNo ? ' (' + esc(a.serialNo) + ')' : ''} · ${a.availableQty} available</option>`;
                    });
                    $('#ddlAssignAsset').html(opts);
                    $('#assignStockHint').text('');
                    RenderStock();
                })
                .catch(function (error) { console.error('Error loading assets:', error); });
        }

        function stockByItem() {
            var map = {};
            allAssets.forEach(function (a) {
                var s = map[a.itemId] || (map[a.itemId] = { itemId: a.itemId, itemName: a.itemName || ('Item ' + a.itemId), total: 0, available: 0, assigned: 0, inService: 0, returned: 0 });
                s.total += a.quantity || 0;
                s.available += a.availableQty || 0;
                s.assigned += a.assignedQty || 0;
                s.inService += a.inServiceQty || 0;
                s.returned += a.returnedQty || 0;
            });
            return Object.keys(map).map(function (k) { return map[k]; }).sort(function (x, y) { return x.itemName.localeCompare(y.itemName); });
        }

        function RenderStock() {
            var t = stockByItem().reduce(function (a, s) {
                a.total += s.total; a.available += s.available; a.assigned += s.assigned; a.inService += s.inService; a.returned += s.returned; return a;
            }, { total: 0, available: 0, assigned: 0, inService: 0, returned: 0 });
            var card = function (label, value, cls) { return `<div class="stock-card ${cls || ''}"><div class="sc-label">${label}</div><div class="sc-value">${value}</div></div>`; };
            $('#stockCards').html(card('Total Pieces', t.total) + card('Available (in store)', t.available, 'good') +
                card('With employees', t.assigned) + card('In Service', t.inService) + card('In return list', t.returned));

            var rows = stockByItem();
            if (!rows.length) { $('#tblItemStock').html('<tbody><tr><td class="color-light">No assets yet.</td></tr></tbody>'); return; }
            $('#tblItemStock').html(
                '<thead><tr><th>Item</th><th class="num">Total</th><th class="num">Available</th><th class="num">With Employees</th><th class="num">In Service</th><th class="num">In Return List</th></tr></thead><tbody>' +
                rows.map(function (s) {
                    return `<tr><td>${esc(s.itemName)}</td><td class="num">${s.total}</td>` +
                        `<td class="num ${s.available ? 'avail' : 'zero'}">${s.available}</td>` +
                        `<td class="num">${s.assigned}</td><td class="num">${s.inService}</td><td class="num">${s.returned}</td></tr>`;
                }).join('') + '</tbody>');
        }

        // ---------- employees ----------
        function LoadEmployees() {
            ApiCall(empUrl, token)
                .then(function (response) {
                    employees = (response && response.data) ? response.data : [];
                    var options = '<option value="">-- Select Employee --</option>';
                    employees.forEach(function (e) { options += `<option value="${e.empId}">${esc(e.fullName)}</option>`; });
                    $('#ddlAssignEmp, #ddlReturnEmp, #ddlReturnReceivedBy').html(options);
                    setDefaultReceiver();
                })
                .catch(function (error) { console.error('Error loading employees:', error); });
        }

        function getEmployeeName(empId) {
            var found = employees.find(function (e) { return e.empId == empId; });
            return found ? found.fullName : empId;
        }

        function setDefaultReceiver() {
            if (MyEmpId && MyEmpId !== '0' && employees.some(function (e) { return e.empId == MyEmpId; })) {
                $('#ddlReturnReceivedBy').val(MyEmpId).trigger('change.select2');
            }
        }

        // ---------- assign ----------
        function AssignAsset() {
            var assetId = $('#ddlAssignAsset').val();
            var empId = $('#ddlAssignEmp').val();
            var qty = parseInt($('#txtAssignQty').val() || 0, 10);
            var asset = allAssets.find(function (x) { return x.assetId == assetId; });

            if (!assetId || !empId) { Swal.fire({ icon: 'warning', title: 'Warning', text: 'Please select both Asset and Employee.' }); return; }
            if (!qty || qty < 1) { Swal.fire({ icon: 'warning', title: 'Warning', text: 'Quantity must be at least 1.' }); return; }
            if (asset && qty > asset.availableQty) { Swal.fire({ icon: 'warning', title: 'Warning', text: `Only ${asset.availableQty} available.` }); return; }

            var payload = {
                companyId: CompanyID,
                assetId: parseInt(assetId, 10),
                empId: empId,
                quantity: qty,
                issueDate: $('#txtIssueDate').val() ? new Date($('#txtIssueDate').val()).toISOString() : null,
                remarks: $('#txtAssignRemarks').val().trim()
            };

            ApiCallPost(assignUrl, token, payload)
                .then(function (response) {
                    if (response && response.statusCode && response.statusCode !== 200) { return; }
                    LoadAssets().then(function () {
                        var a = allAssets.find(function (x) { return x.assetId == assetId; });
                        Swal.fire({
                            icon: 'success', title: 'Sent',
                            html: `<b>${qty} × ${esc(asset ? asset.assetCode + ' — ' + asset.itemName : '')}</b><br>sent to <b>${esc(getEmployeeName(empId))}</b>.<br>` +
                                `It is assigned once they accept it in <b>Asset Receive</b>.` +
                                (a ? `<br><br>Left in stock: <b>${a.availableQty}</b> of ${a.quantity}` : '')
                        }).then(function () {
                            $('#ddlAssignAsset, #ddlAssignEmp').val('').trigger('change');
                            $('#txtAssignRemarks').val('');
                            $('#txtAssignQty').val(1);
                        });
                    });
                });
        }

        // ---------- return ----------
        var returnable = [];
        function LoadReturnableFor(empId) {
            var $dd = $('#ddlReturnAssignment');
            $dd.html('<option value="">-- Select Asset --</option>').trigger('change.select2');
            returnable = [];
            if (!empId) return;
            ApiCall(`${historyUrl}&empId=${encodeURIComponent(empId)}`, token)
                .then(function (response) {
                    returnable = ((response && response.data) || []).filter(function (r) { return r.isCurrent; });
                    var opts = returnable.length ? '<option value="">-- Select Asset --</option>' : '<option value="">This employee has no asset now</option>';
                    returnable.forEach(function (r) {
                        opts += `<option value="${r.assignmentId}">${esc(r.assetCode)} — ${esc(r.itemName)} × ${r.quantity}` +
                            ` (${r.assignmentStatus === 'Pending' ? 'not accepted yet' : 'since ' + toDateInputValue(r.issueDate)})</option>`;
                    });
                    $dd.html(opts).trigger('change.select2');
                })
                .catch(function () { $dd.html('<option value="">Could not load</option>'); });
        }

        function ReturnAsset() {
            var empId = $('#ddlReturnEmp').val();
            var assignmentId = $('#ddlReturnAssignment').val();
            var receivedBy = $('#ddlReturnReceivedBy').val();
            if (!empId || !assignmentId) { Swal.fire({ icon: 'warning', title: 'Warning', text: 'Please select the employee and the asset being returned.' }); return; }
            if (!receivedBy) { Swal.fire({ icon: 'warning', title: 'Warning', text: 'Please select who received the asset back.' }); return; }

            var row = returnable.find(function (r) { return String(r.assignmentId) === String(assignmentId); });
            var location = $('#txtReturnLocation').val().trim();
            var payload = {
                companyId: CompanyID,
                assignmentId: parseInt(assignmentId, 10),
                assetId: row ? row.assetId : 0,
                employeeId: empId,
                returnDate: $('#txtReturnDate').val() ? new Date($('#txtReturnDate').val()).toISOString() : null,
                assetCondition: $('#ddlAssetCondition').val(),
                remarks: $('#txtReturnRemarks').val().trim(),
                receivedByEmpId: receivedBy,
                location: location,
                handledBy: parseInt(LoginUserId, 10) || null
            };

            ApiCallPost(returnUrl, token, payload)
                .then(function (response) {
                    if (response && response.statusCode && response.statusCode !== 200) { return; }
                    Swal.fire({
                        icon: 'success', title: 'Returned',
                        html: `<b>${esc(row ? row.assetCode + ' — ' + row.itemName + ' × ' + row.quantity : '')}</b><br>Returned by <b>${esc(getEmployeeName(empId))}</b><br>` +
                            `Received by <b>${esc(getEmployeeName(receivedBy))}</b>` + (location ? ` &rarr; kept at <b>${esc(location)}</b>` : '') +
                            '<br><small>It is now in the Return list (Report &rarr; Return Report).</small>'
                    }).then(function () {
                        $('#txtReturnRemarks').val('');
                        $('#ddlAssetCondition').val('Good');
                        LoadReturnableFor(empId);
                        LoadAssets();
                    });
                });
        }

        // ---------- assigned list ----------
        function GetAssignmentHistory() {
            ApiCall(historyUrl, token)
                .then(function (response) {
                    var data = (response && response.data) ? response.data : [];
                    var scope = $('#historyScope').val();
                    if (scope === 'current') data = data.filter(function (r) { return r.assignmentStatus === 'Received'; });
                    else if (scope === 'pending') data = data.filter(function (r) { return r.assignmentStatus === 'Pending'; });
                    bindHistoryTable(data);
                })
                .catch(function (error) {
                    console.error('Error loading assignment history:', error);
                    bindHistoryTable([]);
                });
        }

        function bindHistoryTable(data) {
            var $table = $('#tab-history .adv-table');
            if ($table.data('footable')) $table.data('footable').destroy();
            $table.html('');
            $('#tab-history .asset-empty').remove();
            $('#tab-history #filter-form-container').empty();

            if (!data.length) {
                var msg = { current: 'No asset is with an employee right now.', pending: 'Nothing is waiting for an employee to accept.', all: 'No assignment history found.' }[$('#historyScope').val()];
                $table.after(`<div class="asset-empty"><i class="fas fa-inbox"></i>${msg}</div>`);
                return;
            }

            var label = { Pending: 'Waiting for employee', Received: 'Received', Rejected: 'Rejected', Returned: 'Returned' };
            var cls = { Pending: 'asset-badge-pending', Received: 'asset-badge-active', Rejected: 'asset-badge-inactive', Returned: 'asset-badge-retired' };
            data.forEach(function (row) {
                row.issueDateDisplay = toDateInputValue(row.issueDate);
                row.receivedDisplay = row.receivedDate ? toDateInputValue(row.receivedDate) : '';
                row.statusBadge = `<span class="asset-badge ${cls[row.assignmentStatus] || 'asset-badge-assigned'}">${label[row.assignmentStatus] || esc(row.assignmentStatus)}</span>`;
                row.returnDisplay = row.returnDate
                    ? `${toDateInputValue(row.returnDate)}<br><small>Received by: ${esc(row.returnReceivedByName || row.returnReceivedByEmpId || '-')}` +
                      (row.returnLocation ? `<br>Kept at: ${esc(row.returnLocation)}` : '') +
                      (row.returnCondition ? `<br>Condition: ${esc(row.returnCondition)}` : '') + '</small>'
                    : '';
            });

            var columns = [
                { name: 'empId', title: 'Employee ID', className: 'userDatatable-content' },
                { name: 'empName', title: 'Employee Name', className: 'userDatatable-content' },
                { name: 'dptName', title: 'Department', breakpoints: 'xs sm', className: 'userDatatable-content' },
                { name: 'assetCode', title: 'Asset ID', className: 'userDatatable-content' },
                { name: 'itemName', title: 'Item', className: 'userDatatable-content' },
                { name: 'quantity', title: 'Qty', className: 'userDatatable-content' },
                { name: 'issueDateDisplay', title: 'Issue Date', className: 'userDatatable-content' },
                { name: 'receivedDisplay', title: 'Received On', className: 'userDatatable-content' },
                { name: 'statusBadge', title: 'Status', type: 'html', className: 'userDatatable-content' },
                { name: 'returnDisplay', title: 'Return (received by / kept at)', type: 'html', breakpoints: 'xs sm md', className: 'userDatatable-content' }
            ];

            try {
                $table.footable({
                    columns: columns, rows: data, sorting: true,
                    filtering: { enabled: true, placeholder: 'Search employee, item...', containers: '#tab-history #filter-form-container' },
                    paging: { enabled: true, size: 10 }
                });
            } catch (e) { console.error('Footable init error:', e); }
        }
    </script>

    <script src="../assets/theme_assets/js/apiHelper.js"></script>
    <script src="../assets/theme_assets/js/loadCompany.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</asp:Content>
