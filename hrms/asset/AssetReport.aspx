<%@ Page Title="" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="AssetReport.aspx.cs" Inherits="SigmaERP.hrms.asset.AssetReport" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .rpt-toolbar { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; margin-bottom: 12px; }
        .rpt-toolbar .rpt-search { max-width: 260px; }
        .rpt-toolbar select.form-control { width: auto; min-width: 150px; }
        .rpt-toolbar .rpt-spacer { flex: 1 1 auto; }
        .rpt-toolbar .btn-asset-outline { padding: 8px 14px; font-size: 13px; line-height: 1.4; }
        .rpt-table-wrap { overflow-x: auto; }
        .rpt-table { min-width: 760px; font-size: 13px; margin-bottom: 0; }
        .rpt-table th { background: #f4f5f7; white-space: nowrap; font-weight: 600; }
        .rpt-table td, .rpt-table th { padding: 8px 10px !important; vertical-align: middle; }
        .rpt-table .num { text-align: right; white-space: nowrap; }
        .rpt-table tfoot td { font-weight: 700; background: #f4f5f7; border-top: 2px solid #d9dbe3; }
        .rpt-table small { color: #8c90a4; }
        .rpt-count { font-size: 12px; color: #8c90a4; }
        .value-summary { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 12px; margin-bottom: 14px; }
        .value-summary .vs-box { border: 1px solid #e9e9e9; border-radius: 8px; padding: 12px 14px; background: #fafbfd; }
        .value-summary .vs-label { font-size: 12px; color: #8c90a4; margin-bottom: 4px; }
        .value-summary .vs-value { font-size: 18px; font-weight: 600; }
        .days-expired { color: #d9363e; font-weight: 600; }
        .days-soon { color: #d48806; font-weight: 600; }
        .hist-head { border: 1px solid #e9e9e9; border-radius: 8px; padding: 12px 14px; background: #fafbfd; margin-bottom: 14px; display: none; }
        .hist-head b { font-size: 15px; }
        .ev { display: inline-block; padding: 2px 8px; border-radius: 10px; font-size: 12px; font-weight: 600; background: #eef0f6; white-space: nowrap; }
        .ev-Purchase { background: #e6f4ff; color: #0958d9; }
        .ev-Assignment, .ev-Re-Assignment, .ev-Replacement { background: #f0f5ff; color: #2f54eb; }
        .ev-Received, .ev-Acknowledgement { background: #f6ffed; color: #389e0d; }
        .ev-Return { background: #fff7e6; color: #d46b08; }
        .ev-Service { background: #fff1f0; color: #cf1322; }
        .ev-Service-Completed { background: #e6fffb; color: #08979c; }
        .ev-Replaced { background: #f9f0ff; color: #722ed1; }
        @media (max-width: 575px) { .rpt-toolbar .rpt-search { max-width: none; flex: 1 1 100%; } }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="asset-page mt-1">
        <div class="container-fluid">

            <div class="asset-hero">
                <div class="asset-hero__row">
                    <div class="asset-hero__left">
                        <div class="asset-hero__icon"><i class="fas fa-chart-bar"></i></div>
                        <div>
                            <h4 class="asset-hero__title">Asset Reports</h4>
                            <p class="asset-hero__subtitle">Asset list, value, employee-wise, warranty, replacement, in-servicing &amp; asset history</p>
                        </div>
                    </div>
                </div>
            </div>

            <ul class="nav asset-tabs" id="reportTabs" role="tablist">
                <li class="nav-item"><button class="nav-link active" data-bs-toggle="tab" data-bs-target="#tab-list" data-key="list" type="button"><i class="fas fa-list"></i> Asset List</button></li>
                <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tab-value" data-key="value" type="button"><i class="fas fa-coins"></i> Asset Value</button></li>
                <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tab-employee" data-key="employee" type="button"><i class="fas fa-user-tag"></i> Employee Wise</button></li>
                <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tab-warranty" data-key="warranty" type="button"><i class="fas fa-shield-alt"></i> Warranty</button></li>
                <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tab-replace" data-key="replace" type="button"><i class="fas fa-random"></i> Replacement</button></li>
                <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tab-returns" data-key="returns" type="button"><i class="fas fa-undo"></i> Returns</button></li>
                <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tab-inservicing" data-key="inservicing" type="button"><i class="fas fa-tools"></i> In-Servicing</button></li>
                <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#tab-history" data-key="history" type="button"><i class="fas fa-history"></i> Asset History</button></li>
            </ul>

            <div class="tab-content">

                <!-- Asset List -->
                <div class="tab-pane fade show active" id="tab-list">
                    <div class="asset-card"><div class="asset-card__body">
                        <div class="rpt-toolbar">
                            <input type="search" class="form-control rpt-search" data-for="list" placeholder="Search asset, item, serial..." />
                            <select class="form-control" id="listStatus" onchange="Reports.load('list');">
                                <option value="">All Statuses</option>
                                <option>Available</option><option>Assigned</option><option>In Service</option><option>Replaced</option>
                            </select>
                            <span class="rpt-spacer"></span><span class="rpt-count" id="count-list"></span>
                            <button type="button" class="btn-asset-outline" onclick="Reports.load('list');"><i class="fas fa-sync-alt"></i></button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.excel('list');"><i class="fas fa-file-excel"></i> Excel</button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.print('list');"><i class="fas fa-print"></i> Print</button>
                        </div>
                        <div class="rpt-table-wrap" id="area-list"></div>
                    </div></div>
                </div>

                <!-- Asset Value -->
                <div class="tab-pane fade" id="tab-value">
                    <div class="asset-card"><div class="asset-card__body">
                        <div class="value-summary" id="valueSummary"></div>
                        <div class="rpt-toolbar">
                            <input type="search" class="form-control rpt-search" data-for="value" placeholder="Search asset, item..." />
                            <select class="form-control" id="valueView" onchange="Reports.load('value');">
                                <option value="asset">Asset-wise</option>
                                <option value="item">Item-wise summary</option>
                            </select>
                            <span class="rpt-spacer"></span><span class="rpt-count" id="count-value"></span>
                            <button type="button" class="btn-asset-outline" onclick="Reports.load('value');"><i class="fas fa-sync-alt"></i></button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.excel('value');"><i class="fas fa-file-excel"></i> Excel</button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.print('value');"><i class="fas fa-print"></i> Print</button>
                        </div>
                        <div class="rpt-table-wrap" id="area-value"></div>
                        <p class="fs-12 color-light mt-2 mb-0">Current value = purchase price &minus; (price &times; depreciation % per month &times; months since purchase), never below 0.</p>
                    </div></div>
                </div>

                <!-- Employee Wise -->
                <div class="tab-pane fade" id="tab-employee">
                    <div class="asset-card"><div class="asset-card__body">
                        <div class="rpt-toolbar">
                            <input type="search" class="form-control rpt-search" data-for="employee" placeholder="Search employee, department, asset..." />
                            <select class="form-control" id="employeeScope" onchange="Reports.render('employee');">
                                <option value="current">Received (assigned)</option>
                                <option value="pending">Waiting for the employee to accept</option>
                                <option value="all">All assignments (history)</option>
                            </select>
                            <span class="rpt-spacer"></span><span class="rpt-count" id="count-employee"></span>
                            <button type="button" class="btn-asset-outline" onclick="Reports.load('employee');"><i class="fas fa-sync-alt"></i></button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.excel('employee');"><i class="fas fa-file-excel"></i> Excel</button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.print('employee');"><i class="fas fa-print"></i> Print</button>
                        </div>
                        <div class="rpt-table-wrap" id="area-employee"></div>
                    </div></div>
                </div>

                <!-- Warranty -->
                <div class="tab-pane fade" id="tab-warranty">
                    <div class="asset-card"><div class="asset-card__body">
                        <div class="rpt-toolbar">
                            <input type="search" class="form-control rpt-search" data-for="warranty" placeholder="Search asset, item, employee..." />
                            <select class="form-control" id="warrantyWithin" onchange="Reports.load('warranty');">
                                <option value="">All assets with warranty</option>
                                <option value="0">Expired</option>
                                <option value="30">Expiring within 30 days</option>
                                <option value="60">Expiring within 60 days</option>
                                <option value="90">Expiring within 90 days</option>
                            </select>
                            <span class="rpt-spacer"></span><span class="rpt-count" id="count-warranty"></span>
                            <button type="button" class="btn-asset-outline" onclick="Reports.load('warranty');"><i class="fas fa-sync-alt"></i></button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.excel('warranty');"><i class="fas fa-file-excel"></i> Excel</button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.print('warranty');"><i class="fas fa-print"></i> Print</button>
                        </div>
                        <div class="rpt-table-wrap" id="area-warranty"></div>
                    </div></div>
                </div>

                <!-- Replacement -->
                <div class="tab-pane fade" id="tab-replace">
                    <div class="asset-card"><div class="asset-card__body">
                        <div class="rpt-toolbar">
                            <input type="search" class="form-control rpt-search" data-for="replace" placeholder="Search employee, asset, serial..." />
                            <span class="rpt-spacer"></span><span class="rpt-count" id="count-replace"></span>
                            <button type="button" class="btn-asset-outline" onclick="Reports.load('replace');"><i class="fas fa-sync-alt"></i></button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.excel('replace');"><i class="fas fa-file-excel"></i> Excel</button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.print('replace');"><i class="fas fa-print"></i> Print</button>
                        </div>
                        <div class="rpt-table-wrap" id="area-replace"></div>
                    </div></div>
                </div>

                <!-- Returns -->
                <div class="tab-pane fade" id="tab-returns">
                    <div class="asset-card"><div class="asset-card__body">
                        <div class="rpt-toolbar">
                            <input type="search" class="form-control rpt-search" data-for="returns" placeholder="Search asset, employee, problem..." />
                            <select class="form-control" id="returnsScope" onchange="Reports.load('returns');">
                                <option value="pending">Return list (waiting for a decision)</option>
                                <option value="problem">All with a problem (not Good)</option>
                                <option value="all">All returns</option>
                            </select>
                            <span class="rpt-spacer"></span><span class="rpt-count" id="count-returns"></span>
                            <button type="button" class="btn-asset-outline" onclick="Reports.load('returns');"><i class="fas fa-sync-alt"></i></button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.excel('returns');"><i class="fas fa-file-excel"></i> Excel</button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.print('returns');"><i class="fas fa-print"></i> Print</button>
                        </div>
                        <div class="rpt-table-wrap" id="area-returns"></div>
                    </div></div>
                </div>

                <!-- In-Servicing -->
                <div class="tab-pane fade" id="tab-inservicing">
                    <div class="asset-card"><div class="asset-card__body">
                        <p class="fs-12 color-light mb-2" id="inservicingNote"></p>
                        <div class="rpt-toolbar">
                            <input type="search" class="form-control rpt-search" data-for="inservicing" placeholder="Search asset, employee, service center..." />
                            <span class="rpt-spacer"></span><span class="rpt-count" id="count-inservicing"></span>
                            <button type="button" class="btn-asset-outline" onclick="Reports.load('inservicing');"><i class="fas fa-sync-alt"></i></button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.excel('inservicing');"><i class="fas fa-file-excel"></i> Excel</button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.print('inservicing');"><i class="fas fa-print"></i> Print</button>
                        </div>
                        <div class="rpt-table-wrap" id="area-inservicing"></div>
                    </div></div>
                </div>

                <!-- Asset History -->
                <div class="tab-pane fade" id="tab-history">
                    <div class="asset-card"><div class="asset-card__body">
                        <div class="rpt-toolbar">
                            <div style="min-width: 280px; flex: 1 1 320px; max-width: 520px;">
                                <select id="ddlHistoryAsset" class="form-control" style="width:100%"></select>
                            </div>
                            <span class="rpt-spacer"></span>
                            <button type="button" class="btn-asset-outline" onclick="Reports.excel('history');"><i class="fas fa-file-excel"></i> Excel</button>
                            <button type="button" class="btn-asset-outline" onclick="Reports.print('history');"><i class="fas fa-print"></i> Print</button>
                        </div>
                        <div class="hist-head" id="histHead"></div>
                        <div class="rpt-table-wrap" id="area-history">
                            <div class="asset-empty"><i class="fas fa-search"></i>Search an asset by Asset ID, Serial No or item name to see its full history.</div>
                        </div>
                    </div></div>
                </div>

            </div>
        </div>
    </div>

    <script>
        var rootUrl = '<%= Session["__RootUrl__"]%>';
        var CompanyID = '<%= Session["__GetCompanyId__"]%>';
        var token = '<%= Session["__UserToken__"] %>';
        var api = rootUrl + '/api';

        // ---------- small helpers ----------
        // API dates come as "yyyy-MM-ddTHH:mm:ss" - take the date part as-is (toISOString would shift it in UTC+6)
        function dOnly(s) { var m = /^(\d{4}-\d{2}-\d{2})/.exec(s || ''); return m ? m[1] : ''; }
        function money(n) { return Number(n || 0).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 }); }
        function esc(s) {
            return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
                return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
            });
        }
        function badge(status) {
            var cls = { 'Available': 'asset-badge-active', 'Assigned': 'asset-badge-assigned', 'In Service': 'asset-badge-inservice',
                'Replaced': 'asset-badge-replaced', 'Completed': 'asset-badge-completed', 'Service Done': 'asset-badge-completed', 'Returned to Store': 'asset-badge-active', 'Pending': 'asset-badge-pending',
                'Returned': 'asset-badge-retired', 'Awaiting Receive': 'asset-badge-pending', 'With Employee': 'asset-badge-assigned',
                'Expired': 'asset-badge-inactive', 'Out of Stock': 'asset-badge-inactive', 'In return list': 'asset-badge-pending',
                'Sent to Service': 'asset-badge-inservice', 'Restocked': 'asset-badge-active', 'Waiting for employee': 'asset-badge-pending',
                'Received': 'asset-badge-active', 'Rejected': 'asset-badge-inactive' }[status] || 'asset-badge-assigned';
            return status ? `<span class="asset-badge ${cls}">${esc(status)}</span>` : '';
        }
        function emp(name, id) { return name || id ? esc(name || '') + (id ? ` <small>${esc(id)}</small>` : '') : ''; }
        function getJson(url) {
            return new Promise(function (resolve, reject) {
                $.ajax({
                    url: url, type: 'GET', dataType: 'json', headers: { 'Authorization': 'Bearer ' + token },
                    success: function (r) { resolve((r && r.data) || []); },
                    error: function (xhr) {
                        var msg = 'Failed to load report.';
                        try { msg = JSON.parse(xhr.responseText).message || msg; } catch (e) { }
                        reject(msg);
                    }
                });
            });
        }

        // ---------- report definitions ----------
        // col: { k: field, t: title, num, money, html: row => html, x: row => excel value }
        var defs = {
            list: {
                title: 'Asset List',
                url: function () { var s = $('#listStatus').val(); return `${api}/Asset/report/assetList?companyId=${CompanyID}` + (s ? `&status=${encodeURIComponent(s)}` : ''); },
                cols: [
                    { k: 'assetCode', t: 'Asset ID' }, { k: 'itemName', t: 'Item Name' }, { k: 'serialNo', t: 'Serial No' },
                    { k: 'purchaseDate', t: 'Purchase Date', html: r => dOnly(r.purchaseDate), x: r => dOnly(r.purchaseDate) },
                    { k: 'quantity', t: 'Qty', num: true, sum: true },
                    { k: 'availableQty', t: 'Available', num: true, sum: true },
                    { k: 'purchasePrice', t: 'Purchase Price', money: true, sum: true },
                    { k: 'currentValue', t: 'Current Value', money: true, sum: true },
                    { k: 'warrantyEndDate', t: 'Warranty End', html: r => dOnly(r.warrantyEndDate), x: r => dOnly(r.warrantyEndDate) },
                    { k: 'status', t: 'Status', html: r => badge(r.status), x: r => r.status }
                ],
                empty: 'No assets found.'
            },
            valueAsset: {
                title: 'Asset Value (asset-wise)',
                url: function () { return `${api}/Asset/report/assetValue?companyId=${CompanyID}`; },
                cols: [
                    { k: 'assetCode', t: 'Asset ID' }, { k: 'itemName', t: 'Item Name' }, { k: 'serialNo', t: 'Serial No' },
                    { k: 'quantity', t: 'Qty', num: true, sum: true },
                    { k: 'purchasePrice', t: 'Purchase Price', money: true, sum: true },
                    { k: 'depreciation', t: 'Depreciation', money: true, sum: true },
                    { k: 'currentValue', t: 'Current Value', money: true, sum: true }
                ],
                empty: 'No assets found.'
            },
            valueItem: {
                title: 'Asset Value (item-wise summary)',
                url: function () { return `${api}/Asset/report/itemWiseValue?companyId=${CompanyID}`; },
                cols: [
                    { k: 'itemName', t: 'Item' },
                    { k: 'brand', t: 'Brand' },
                    { k: 'totalQty', t: 'Total Pcs', num: true, sum: true },
                    { k: 'availableQty', t: 'Available', num: true, sum: true },
                    { k: 'assignedQty', t: 'Assigned', num: true, sum: true },
                    { k: 'inServiceQty', t: 'In Service', num: true, sum: true },
                    { k: 'otherQty', t: 'In Return List', num: true, sum: true },
                    { k: 'avgUnitPrice', t: 'Avg Unit Price', money: true },
                    { k: 'totalPurchaseValue', t: 'Total Purchase Value', money: true, sum: true },
                    { k: 'totalDepreciation', t: 'Depreciation', money: true, sum: true },
                    { k: 'totalCurrentValue', t: 'Current Value', money: true, sum: true }
                ],
                empty: 'No asset items found.'
            },
            employee: {
                title: 'Employee Wise Asset',
                url: function () { return `${api}/AssetAssignment/report/employeeWiseAsset?companyId=${CompanyID}`; },
                // assign report: an assignment counts once the employee accepted it (Received)
                filter: function (rows) {
                    var sc = $('#employeeScope').val();
                    return sc === 'current' ? rows.filter(r => r.assignmentStatus === 'Received')
                        : sc === 'pending' ? rows.filter(r => r.assignmentStatus === 'Pending') : rows;
                },
                prepare: function (r) {
                    r.rowStatus = { Pending: 'Waiting for employee', Received: 'Received', Rejected: 'Rejected', Returned: 'Returned' }[r.assignmentStatus] || r.assignmentStatus;
                },
                cols: [
                    { k: 'empName', t: 'Employee', html: r => emp(r.empName, r.empId), x: r => (r.empName || '') + ' (' + r.empId + ')' },
                    { k: 'dptName', t: 'Department' },
                    { k: 'assetCode', t: 'Asset ID' }, { k: 'itemName', t: 'Item Name' }, { k: 'serialNo', t: 'Serial No' },
                    { k: 'quantity', t: 'Qty', num: true, sum: true },
                    { k: 'issueDate', t: 'Issue Date', html: r => dOnly(r.issueDate), x: r => dOnly(r.issueDate) },
                    { k: 'receivedDate', t: 'Received On', html: r => dOnly(r.receivedDate), x: r => dOnly(r.receivedDate) },
                    { k: 'rowStatus', t: 'Status', html: r => badge(r.rowStatus), x: r => r.rowStatus },
                    {
                        k: 'returnDate', t: 'Returned (received by / kept at)',
                        html: r => r.returnDate ? dOnly(r.returnDate) + `<br><small>${esc(r.returnReceivedByName || r.returnReceivedByEmpId || '-')}` +
                            (r.returnLocation ? ` · ${esc(r.returnLocation)}` : '') + '</small>' : '',
                        x: r => r.returnDate ? dOnly(r.returnDate) + ' - ' + (r.returnReceivedByName || r.returnReceivedByEmpId || '') + (r.returnLocation ? ' @ ' + r.returnLocation : '') : ''
                    }
                ],
                empty: 'No assignments found.'
            },
            warranty: {
                title: 'Warranty Report',
                url: function () {
                    var w = $('#warrantyWithin').val();
                    return `${api}/Asset/report/warranty?companyId=${CompanyID}` + (w ? `&withinDays=${w}` : '');
                },
                filter: function (rows) { return $('#warrantyWithin').val() === '0' ? rows.filter(r => r.remainingDays != null && r.remainingDays < 0) : rows; },
                cols: [
                    { k: 'assetCode', t: 'Asset ID' }, { k: 'itemName', t: 'Item Name' }, { k: 'serialNo', t: 'Serial No' },
                    { k: 'empName', t: 'Employee', html: r => emp(r.empName, r.empId), x: r => r.empName ? r.empName + ' (' + r.empId + ')' : '' },
                    { k: 'warrantyEndDate', t: 'Warranty End', html: r => dOnly(r.warrantyEndDate), x: r => dOnly(r.warrantyEndDate) },
                    {
                        k: 'remainingDays', t: 'Remaining Days', num: true,
                        html: r => r.remainingDays == null ? '' : r.remainingDays < 0
                            ? `<span class="days-expired">Expired ${-r.remainingDays}d ago</span>`
                            : `<span class="${r.remainingDays <= 30 ? 'days-soon' : ''}">${r.remainingDays}</span>`,
                        x: r => r.remainingDays
                    },
                    { k: 'status', t: 'Status', html: r => badge(r.status), x: r => r.status }
                ],
                empty: 'No assets with a warranty date in this range.'
            },
            replace: {
                title: 'Replacement Report',
                url: function () { return `${api}/AssetTransaction/report/replace?companyId=${CompanyID}`; },
                cols: [
                    { k: 'empName', t: 'Employee', html: r => emp(r.empName, r.empId), x: r => r.empName ? r.empName + ' (' + r.empId + ')' : '' },
                    { k: 'oldAssetCode', t: 'Old Asset' }, { k: 'oldSerialNo', t: 'Old Serial No' },
                    { k: 'newAssetCode', t: 'New Asset' }, { k: 'newSerialNo', t: 'New Serial No' },
                    { k: 'replacementDate', t: 'Date', html: r => dOnly(r.replacementDate), x: r => dOnly(r.replacementDate) },
                    { k: 'reason', t: 'Reason' },
                    { k: 'status', t: 'Status', html: r => badge(r.status), x: r => r.status }
                ],
                empty: 'No asset replacement records found.'
            },
            returns: {
                title: 'Asset Return Report',
                url: function () { return `${api}/AssetTransaction/report/returns?companyId=${CompanyID}&scope=${$('#returnsScope').val()}`; },
                cols: [
                    { k: 'returnDate', t: 'Return Date', html: r => dOnly(r.returnDate), x: r => dOnly(r.returnDate) },
                    { k: 'assetCode', t: 'Asset ID' }, { k: 'itemName', t: 'Item Name' }, { k: 'serialNo', t: 'Serial No' },
                    { k: 'quantity', t: 'Qty', num: true },
                    { k: 'returnedByName', t: 'Returned By', html: r => emp(r.returnedByName, r.returnedByEmpId), x: r => (r.returnedByName || '') + (r.returnedByEmpId ? ' (' + r.returnedByEmpId + ')' : '') },
                    {
                        k: 'condition', t: 'Condition / Problem',
                        html: r => r.hasProblem ? `<span class="days-expired">${esc(r.condition)}</span>` : `<span style="color:#17a869;font-weight:600;">OK</span>`,
                        x: r => r.hasProblem ? r.condition : 'OK'
                    },
                    { k: 'remarks', t: 'Remarks' },
                    { k: 'receivedByName', t: 'Received By', html: r => emp(r.receivedByName, r.receivedByEmpId), x: r => (r.receivedByName || '') + (r.receivedByEmpId ? ' (' + r.receivedByEmpId + ')' : '') },
                    { k: 'location', t: 'Kept At' },
                    {
                        k: 'warrantyEndDate', t: 'Warranty',
                        html: r => !r.warrantyEndDate ? '<small class="color-light">No warranty</small>'
                            : r.underWarranty ? `<span style="color:#17a869;font-weight:600;">Till ${dOnly(r.warrantyEndDate)}</span><br><small>${r.warrantyRemainingDays} days left</small>`
                            : `<span class="days-expired">Expired ${dOnly(r.warrantyEndDate)}</span>`,
                        x: r => r.warrantyEndDate ? dOnly(r.warrantyEndDate) + (r.underWarranty ? '' : ' (expired)') : ''
                    },
                    { k: 'returnStatus', t: 'Status', html: r => badge(r.returnStatus === 'Pending' ? 'In return list' : r.returnStatus), x: r => r.returnStatus },
                    {
                        k: 'action', t: 'Action',
                        html: r => r.returnStatus !== 'Pending' ? '' :
                            (r.underWarranty ? `<button type="button" class="btn-asset-primary rt-service" style="padding:6px 10px;font-size:12px;white-space:nowrap;" data-id="${r.transactionId}"><i class="fas fa-tools"></i> Send to Service Center</button><br>` : '') +
                            `<button type="button" class="btn-asset-outline rt-restock" style="padding:5px 10px;font-size:12px;margin-top:4px;white-space:nowrap;" data-id="${r.transactionId}"><i class="fas fa-box"></i> Back to Stock</button>`,
                        x: r => ''
                    }
                ],
                empty: 'Nothing in the return list.'
            },
            inservicing: {
                title: 'In-Servicing Report',
                url: function () { return `${api}/AssetTransaction/report/inServicing?companyId=${CompanyID}`; },
                cols: [
                    { k: 'assetCode', t: 'Asset ID' }, { k: 'itemName', t: 'Item Name' }, { k: 'serialNo', t: 'Serial No' },
                    { k: 'quantity', t: 'Qty', num: true, sum: true },
                    { k: 'empName', t: 'Employee', html: r => emp(r.empName, r.empId), x: r => r.empName ? r.empName + ' (' + r.empId + ')' : '' },
                    { k: 'problem', t: 'Problem' }, { k: 'serviceCenterName', t: 'Service Center' },
                    { k: 'serviceDate', t: 'Service Date', html: r => dOnly(r.serviceDate), x: r => dOnly(r.serviceDate) },
                    { k: 'expectedReturnDate', t: 'Expected Return', html: r => dOnly(r.expectedReturnDate), x: r => dOnly(r.expectedReturnDate) },
                    { k: 'status', t: 'Status', html: r => badge(r.status), x: r => r.status }
                ],
                empty: 'No assets are currently in servicing.'
            },
            history: {
                title: 'Asset History',
                cols: [
                    { k: 'eventDate', t: 'Date', html: r => dOnly(r.eventDate), x: r => dOnly(r.eventDate) },
                    { k: 'eventType', t: 'Event', html: r => `<span class="ev ev-${esc(r.eventType).replace(/ /g, '-')}">${esc(r.eventType)}</span>`, x: r => r.eventType },
                    { k: 'empName', t: 'Employee', html: r => emp(r.empName, r.empId), x: r => r.empName ? r.empName + ' (' + r.empId + ')' : '' },
                    { k: 'details', t: 'Details' },
                    { k: 'status', t: 'Status', html: r => r.status ? badge(r.status) : '', x: r => r.status }
                ],
                empty: 'No history found for this asset.'
            }
        };

        // ---------- engine ----------
        var Reports = (function () {
            var data = {}, loaded = {};

            function defKey(key) { return key === 'value' ? ($('#valueView').val() === 'item' ? 'valueItem' : 'valueAsset') : key; }

            function load(key) {
                var d = defs[defKey(key)];
                if (!d.url) return;
                $('#area-' + key).html('<div class="asset-empty"><i class="fas fa-spinner fa-spin"></i>Loading...</div>');
                getJson(d.url())
                    .then(function (rows) { data[key] = rows; loaded[key] = true; render(key); })
                    .catch(function (msg) { data[key] = []; $('#area-' + key).html(`<div class="asset-empty"><i class="fas fa-exclamation-triangle"></i>${esc(msg)}</div>`); });
            }

            function visibleRows(key) {
                var d = defs[defKey(key)];
                var rows = (data[key] || []).slice();
                rows.forEach(function (r) { if (d.prepare) d.prepare(r); });
                if (d.filter) rows = d.filter(rows);
                var q = ($('.rpt-search[data-for="' + key + '"]').val() || '').toLowerCase().trim();
                if (q) {
                    rows = rows.filter(function (r) {
                        return d.cols.some(function (c) {
                            var v = c.x ? c.x(r) : r[c.k];
                            return v != null && String(v).toLowerCase().indexOf(q) !== -1;
                        });
                    });
                }
                return rows;
            }

            function cell(c, r) {
                if (c.html) return c.html(r);
                if (c.money) return money(r[c.k]);
                return esc(r[c.k]);
            }

            function render(key) {
                var d = defs[defKey(key)], rows = visibleRows(key);
                $('#count-' + key).text(rows.length + ' record' + (rows.length === 1 ? '' : 's'));
                if (key === 'value') summary(rows);
                if (key === 'inservicing') {
                    var n = (data[key] || []).length;
                    $('#inservicingNote').text(n
                        ? `${n} asset${n === 1 ? ' is' : 's are'} at the service center — not counted as Available until the service is completed.`
                        : 'No asset is at the service center right now.');
                }
                if (!rows.length) {
                    $('#area-' + key).html(`<div class="asset-empty"><i class="fas fa-inbox"></i>${d.empty}</div>`);
                    return;
                }
                var cls = function (c) { return (c.num || c.money) ? ' class="num"' : ''; };
                var head = '<thead><tr><th>#</th>' + d.cols.map(c => `<th${cls(c)}>${c.t}</th>`).join('') + '</tr></thead>';
                var body = '<tbody>' + rows.map(function (r, i) {
                    return '<tr><td>' + (i + 1) + '</td>' + d.cols.map(c => `<td${cls(c)}>${cell(c, r) == null ? '' : cell(c, r)}</td>`).join('') + '</tr>';
                }).join('') + '</tbody>';
                var foot = '';
                if (d.cols.some(c => c.sum)) {
                    foot = '<tfoot><tr><td></td>' + d.cols.map(function (c, i) {
                        if (i === 0) return '<td>Total</td>';
                        if (!c.sum) return '<td></td>';
                        var s = rows.reduce((a, r) => a + Number(r[c.k] || 0), 0);
                        return `<td class="num">${c.money ? money(s) : s}</td>`;
                    }).join('') + '</tr></tfoot>';
                }
                $('#area-' + key).html('<table class="table rpt-table">' + head + body + foot + '</table>');
            }

            function summary(rows) {
                var item = defKey('value') === 'valueItem';
                var t = rows.reduce(function (a, r) {
                    a.pcs += item ? r.totalQty : 1;
                    a.purchase += Number(item ? r.totalPurchaseValue : r.purchasePrice) || 0;
                    a.dep += Number(item ? r.totalDepreciation : r.depreciation) || 0;
                    a.cur += Number(item ? r.totalCurrentValue : r.currentValue) || 0;
                    return a;
                }, { pcs: 0, purchase: 0, dep: 0, cur: 0 });
                var box = (l, v) => `<div class="vs-box"><div class="vs-label">${l}</div><div class="vs-value">${v}</div></div>`;
                $('#valueSummary').html(box('Total Assets (pcs)', t.pcs) + box('Total Purchase Value', money(t.purchase)) +
                    box('Total Depreciation', money(t.dep)) + box('Total Current Value', money(t.cur)));
            }

            function excel(key) {
                var d = defs[defKey(key)], rows = visibleRows(key);
                if (!rows.length) { Swal.fire({ icon: 'info', title: 'No data', text: 'There is nothing to export.' }); return; }
                if (typeof XLSX === 'undefined') { Swal.fire({ icon: 'error', title: 'Error', text: 'Excel library is not loaded.' }); return; }
                var out = rows.map(function (r, i) {
                    var o = { 'SL': i + 1 };
                    d.cols.forEach(function (c) { o[c.t] = c.x ? c.x(r) : (r[c.k] == null ? '' : r[c.k]); });
                    return o;
                });
                if (d.cols.some(c => c.sum)) {
                    var tot = { 'SL': '' };
                    d.cols.forEach(function (c, i) { tot[c.t] = i === 0 ? 'Total' : c.sum ? rows.reduce((a, r) => a + Number(r[c.k] || 0), 0) : ''; });
                    out.push(tot);
                }
                var wb = XLSX.utils.book_new();
                XLSX.utils.book_append_sheet(wb, XLSX.utils.json_to_sheet(out), d.title.slice(0, 31));
                XLSX.writeFile(wb, d.title.replace(/[^A-Za-z0-9]+/g, '_') + '_' + dOnly(new Date().toISOString()) + '.xlsx');
            }

            function print(key) {
                var d = defs[defKey(key)], rows = visibleRows(key);
                if (!rows.length) { Swal.fire({ icon: 'info', title: 'No data', text: 'There is nothing to print.' }); return; }
                var extra = key === 'history' ? $('#histHead').html() : key === 'value' ? $('#valueSummary').text().replace(/\s+/g, ' ') : '';
                var w = window.open('', '_blank');
                w.document.write('<html><head><title>' + d.title + '</title><style>' +
                    'body{font-family:Arial,sans-serif;font-size:12px;margin:20px}h3{margin:0 0 4px}' +
                    'table{width:100%;border-collapse:collapse;margin-top:8px}th,td{border:1px solid #999;padding:5px 6px;text-align:left}' +
                    'th{background:#eee}.num{text-align:right}tfoot td{font-weight:bold;background:#eee}small{color:#777}' +
                    '.asset-badge,.ev{font-weight:bold}</style></head><body><h3>' + d.title + '</h3><div>Date: ' +
                    new Date().toLocaleDateString() + '</div><div>' + extra + '</div>' + printableHtml(key) + '</body></html>');
                w.document.close(); w.focus(); w.print();
            }

            // the table without its action buttons
            function printableHtml(key) {
                var $c = $('<div>').html($('#area-' + key).html());
                $c.find('button').remove();
                return $c.html();
            }

            function ensureLoaded(key) { if (key && key !== 'history' && !loaded[key]) load(key); }

            return { load: load, render: render, excel: excel, print: print, ensureLoaded: ensureLoaded, data: data };
        })();

        // ---------- Asset History ----------
        function loadHistory(asset) {
            if (!asset) return;
            $('#histHead').html(`<b>${esc(asset.assetCode)}</b> &nbsp;${esc(asset.itemName || '')}` +
                (asset.serialNo ? ` &nbsp;<small>SN: ${esc(asset.serialNo)}</small>` : '') + ` &nbsp;${badge(asset.status)}`).show();
            $('#area-history').html('<div class="asset-empty"><i class="fas fa-spinner fa-spin"></i>Loading...</div>');
            getJson(`${api}/Asset/history/${asset.assetId}?companyId=${CompanyID}`)
                .then(function (rows) { Reports.data.history = rows; Reports.render('history'); })
                .catch(function (msg) { $('#area-history').html(`<div class="asset-empty">${esc(msg)}</div>`); });
        }

        function initHistoryPicker() {
            var $dd = $('#ddlHistoryAsset');
            $dd.select2({
                placeholder: 'Search by Asset ID, Serial No or item...',
                width: '100%', allowClear: true, minimumInputLength: 0,
                ajax: {
                    delay: 250,
                    transport: function (params, success, failure) {
                        var term = (params.data && params.data.term) || '';
                        return $.ajax({
                            url: `${api}/Asset/lookup?companyId=${CompanyID}&term=${encodeURIComponent(term)}`,
                            headers: { 'Authorization': 'Bearer ' + token }, success: success, error: failure
                        });
                    },
                    processResults: function (res) {
                        return {
                            results: ((res && res.data) || []).map(function (a) {
                                return { id: a.assetId, text: `${a.assetCode} — ${a.itemName}${a.serialNo ? ' (SN ' + a.serialNo + ')' : ''} [${a.status}]`, asset: a };
                            })
                        };
                    }
                }
            });
            $dd.on('select2:select', function (e) { loadHistory(e.params.data.asset); });
            $dd.on('select2:clear', function () {
                $('#histHead').hide();
                Reports.data.history = [];
                $('#area-history').html('<div class="asset-empty"><i class="fas fa-search"></i>Search an asset by Asset ID, Serial No or item name to see its full history.</div>');
            });

            // opened from Asset List: /hrms/asset/report?asset=<id>#history
            var id = new URLSearchParams(window.location.search).get('asset');
            if (id) {
                $.ajax({
                    url: `${api}/Asset/${encodeURIComponent(id)}`, headers: { 'Authorization': 'Bearer ' + token }, dataType: 'json',
                    success: function (res) {
                        var a = res && res.data;
                        if (!a) return;
                        var item = { assetId: a.assetId, assetCode: a.assetCode, serialNo: a.serialNo, status: a.status, itemName: '' };
                        // item name for the header
                        getJson(`${api}/Asset/lookup?companyId=${CompanyID}&term=${encodeURIComponent(a.assetCode)}`).then(function (list) {
                            var hit = list.find(x => x.assetId === a.assetId);
                            if (hit) item = hit;
                            var opt = new Option(`${item.assetCode} — ${item.itemName}${item.serialNo ? ' (SN ' + item.serialNo + ')' : ''}`, item.assetId, true, true);
                            $dd.append(opt).trigger('change');
                            loadHistory(item);
                        });
                    }
                });
            }
        }

        // ---------- Return list actions ----------
        var LoginUserId = '<%= Session["__GetUserId__"]%>';
        var serviceCenters = null;

        function loadServiceCenters() {
            if (serviceCenters) return Promise.resolve(serviceCenters);
            return getJson(`${api}/ServiceCenter/basicInfo?companyId=${CompanyID}`).then(function (list) { serviceCenters = list; return list; });
        }

        function postJson(url, body) {
            return new Promise(function (resolve, reject) {
                $.ajax({
                    url: url, type: 'POST', dataType: 'json', contentType: 'application/json',
                    headers: { 'Authorization': 'Bearer ' + token }, data: JSON.stringify(body),
                    success: resolve,
                    error: function (xhr) {
                        var msg = 'Something went wrong.';
                        try { msg = JSON.parse(xhr.responseText).message || msg; } catch (e) { }
                        reject(msg);
                    }
                });
            });
        }

        function returnRow(id) { return (Reports.data.returns || []).find(function (r) { return String(r.transactionId) === String(id); }); }

        // modal: pick the service center and the date, then the row leaves the return list
        function SendToService(id) {
            var r = returnRow(id);
            if (!r) return;
            loadServiceCenters().then(function (list) {
                if (!list.length) {
                    Swal.fire({ icon: 'info', title: 'No service center', text: 'Add a service center first (Asset → Supplier & Service Center, or "+ New" on the Asset Service form).' });
                    return;
                }
                var now = new Date(), today = new Date(now.getTime() - now.getTimezoneOffset() * 60000).toISOString().slice(0, 10);
                Swal.fire({
                    title: 'Send to Service Center',
                    html: `<div style="text-align:left;font-size:14px;">` +
                        `<p style="margin:0 0 10px;"><b>${esc(r.assetCode)} — ${esc(r.itemName)} × ${r.quantity}</b><br>` +
                        `<small>Warranty till ${dOnly(r.warrantyEndDate)} · ${esc(r.condition)}${r.remarks ? ' · ' + esc(r.remarks) : ''}</small></p>` +
                        `<label style="font-weight:600;">Service Center *</label>` +
                        `<select id="mSc" class="swal2-select" style="display:block;width:100%;margin:4px 0 10px;"><option value="">-- Select --</option>` +
                        list.map(function (c) { return `<option value="${c.id}">${esc(c.name)}</option>`; }).join('') + `</select>` +
                        `<label style="font-weight:600;">Sending date *</label><input id="mDate" type="date" class="swal2-input" style="width:100%;margin:4px 0 10px;" value="${today}">` +
                        `<label style="font-weight:600;">Expected back</label><input id="mBack" type="date" class="swal2-input" style="width:100%;margin:4px 0 10px;">` +
                        `<label style="font-weight:600;">Remarks</label><input id="mRemarks" class="swal2-input" style="width:100%;margin:4px 0 0;" placeholder="Optional">` +
                        `</div>`,
                    showCancelButton: true, confirmButtonText: 'Send',
                    preConfirm: function () {
                        var sc = document.getElementById('mSc').value, d = document.getElementById('mDate').value;
                        if (!sc) { Swal.showValidationMessage('Please select a service center'); return false; }
                        if (!d) { Swal.showValidationMessage('Please give the sending date'); return false; }
                        var back = document.getElementById('mBack').value;
                        return postJson(`${api}/AssetTransaction/return/sendToService`, {
                            transactionId: r.transactionId, serviceCenterId: parseInt(sc, 10),
                            serviceDate: new Date(d).toISOString(), expectedReturnDate: back ? new Date(back).toISOString() : null,
                            remarks: document.getElementById('mRemarks').value.trim(), handledBy: parseInt(LoginUserId, 10) || null
                        }).catch(function (msg) { Swal.showValidationMessage(msg); return false; });
                    }
                }).then(function (res) {
                    if (!res.isConfirmed) return;
                    Swal.fire({ icon: 'success', title: 'Sent', text: 'Moved to the In-Servicing list.', timer: 1500, showConfirmButton: false });
                    Reports.load('returns');
                    if (Reports.data.inservicing) Reports.load('inservicing');
                });
            });
        }

        function BackToStock(id) {
            var r = returnRow(id);
            if (!r) return;
            Swal.fire({
                title: 'Put back in stock?', icon: 'question', showCancelButton: true, confirmButtonText: 'Yes, back to stock',
                html: `<b>${esc(r.assetCode)} — ${esc(r.itemName)} × ${r.quantity}</b><br><small>It becomes available to assign again.</small>`
            }).then(function (res) {
                if (!res.isConfirmed) return;
                postJson(`${api}/AssetTransaction/return/restock`, { transactionId: r.transactionId, handledBy: parseInt(LoginUserId, 10) || null })
                    .then(function () {
                        Swal.fire({ icon: 'success', title: 'Back in stock', timer: 1300, showConfirmButton: false });
                        Reports.load('returns');
                    })
                    .catch(function (msg) { Swal.fire({ icon: 'warning', title: 'Warning', text: msg }); });
            });
        }

        // ---------- tabs ----------
        function openTabFromHash() {
            var key = (window.location.hash || '#list').slice(1);
            var $btn = $('#reportTabs button[data-key="' + key + '"]');
            if (!$btn.length) $btn = $('#reportTabs button[data-key="list"]');
            if (window.bootstrap && bootstrap.Tab) bootstrap.Tab.getOrCreateInstance($btn[0]).show(); else $btn.trigger('click');
            Reports.ensureLoaded($btn.data('key'));
        }

        $(document).ready(function () {
            $('#reportTabs button').on('shown.bs.tab', function () {
                var key = $(this).data('key');
                Reports.ensureLoaded(key);
                if (history.replaceState) history.replaceState(null, '', window.location.pathname + window.location.search + '#' + key);
            });
            $('.rpt-search').on('input', function () { Reports.render($(this).data('for')); });
            $('#area-returns').on('click', '.rt-service', function () { SendToService($(this).data('id')); });
            $('#area-returns').on('click', '.rt-restock', function () { BackToStock($(this).data('id')); });

            initHistoryPicker();
            openTabFromHash();
            $(window).on('hashchange', openTabFromHash);
        });
    </script>

    <script src="../assets/theme_assets/js/apiHelper.js"></script>
    <script src="../assets/theme_assets/js/loadCompany.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</asp:Content>
