<%@ Page Title="" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="AssetService.aspx.cs" Inherits="SigmaERP.hrms.asset.AssetService" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* ---- status cards ---- */
        .svc-cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 12px; margin-bottom: 16px; }
        .svc-card { position: relative; border: 1px solid #e7eaf3; border-radius: 14px; padding: 14px 16px 14px 58px; background: #fff; cursor: pointer; transition: box-shadow .15s, border-color .15s; }
        .svc-card:hover { box-shadow: 0 8px 18px -12px rgba(31,36,48,.45); }
        .svc-card.active { border-color: #4f6df5; box-shadow: 0 0 0 2px rgba(79,109,245,.18); }
        .svc-card .ic { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); width: 34px; height: 34px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 15px; }
        .svc-card .lb { font-size: 12px; color: #7b8394; }
        .svc-card .vl { font-size: 22px; font-weight: 700; color: #1f2430; line-height: 1.25; }
        .svc-card.all .ic { background: #eef1ff; color: #4f6df5; }
        .svc-card.in .ic { background: #fff4e0; color: #d3811f; }
        .svc-card.done .ic { background: #e6f7f5; color: #0f9b8e; }
        .svc-card.store .ic { background: #e7f8ef; color: #17a869; }

        /* ---- list ---- */
        .svc-toolbar { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; justify-content: space-between; }
        .svc-search { max-width: 280px; }
        .svc-table { font-size: 13px; margin-bottom: 0; }
        .svc-table th { background: #f4f5f7; font-weight: 600; white-space: nowrap; padding: 9px 10px !important; }
        .svc-table td { padding: 9px 10px !important; vertical-align: middle; }
        .svc-table tbody tr { cursor: pointer; transition: background .12s; }
        .svc-table tbody tr:hover { background: #f7f8fe; }
        .svc-table .code { font-weight: 600; color: #4f6df5; }
        .svc-table .sub { font-size: 11.5px; color: #8a91a1; }
        .svc-table .overdue { color: #d9363e; font-weight: 600; }
        .svc-empty { text-align: center; color: #8a91a1; padding: 34px 10px !important; cursor: default; }
        .svc-pill { display: inline-flex; align-items: center; gap: 5px; padding: 3px 10px; border-radius: 20px; font-size: 11.5px; font-weight: 600; white-space: nowrap; }
        .svc-pill.in { background: #fff4e0; color: #c97614; }
        .svc-pill.done { background: #e6f7f5; color: #0f8b80; }
        .svc-pill.store { background: #e7f8ef; color: #148f59; }
        .svc-act { border: 0; border-radius: 8px; padding: 5px 10px; font-size: 12px; font-weight: 600; white-space: nowrap; }
        .svc-act.recv { background: #e6f7f5; color: #0f8b80; }
        .svc-act.recv:hover { background: #cdeee9; }
        .svc-act.store { background: #e7f8ef; color: #148f59; }
        .svc-act.store:hover { background: #cff0de; }
        .svc-act.view { background: #f1f3f9; color: #4b5263; }

        /* ---- voucher modal ---- */
        .vch-overlay { position: fixed; inset: 0; background: rgba(20,24,36,.55); z-index: 1060; display: none; align-items: flex-start; justify-content: center; padding: 30px 12px; overflow-y: auto; }
        .vch-overlay.open { display: flex; }
        .vch-shell { width: 100%; max-width: 760px; }
        .vch-bar { display: flex; justify-content: flex-end; gap: 8px; margin-bottom: 10px; }
        .vch-bar button { border: 0; border-radius: 8px; padding: 7px 14px; font-size: 13px; font-weight: 600; }
        .vch-bar .p { background: #4f6df5; color: #fff; }
        .vch-bar .c { background: #fff; color: #4b5263; }
        .voucher { background: #fff; border-radius: 16px; overflow: hidden; box-shadow: 0 24px 60px -20px rgba(0,0,0,.45); font-size: 13px; color: #1f2430; }
        .voucher .v-head { background: linear-gradient(120deg, #3f5be8, #6a7ff7); color: #fff; padding: 20px 24px; display: flex; justify-content: space-between; align-items: flex-start; gap: 12px; flex-wrap: wrap; }
        .voucher .v-head h3 { margin: 0; font-size: 20px; font-weight: 700; color: #fff; letter-spacing: .3px; }
        .voucher .v-head .v-sub { font-size: 12px; opacity: .85; margin-top: 3px; }
        .voucher .v-no { text-align: right; }
        .voucher .v-no .n { font-size: 17px; font-weight: 700; }
        .voucher .v-no .s { display: inline-block; margin-top: 6px; background: rgba(255,255,255,.2); border: 1px solid rgba(255,255,255,.45); padding: 3px 11px; border-radius: 20px; font-size: 11.5px; font-weight: 600; }
        .voucher .v-body { padding: 20px 24px 8px; }
        .v-steps { display: flex; align-items: flex-start; margin: 2px 0 22px; }
        .v-step { flex: 1; text-align: center; position: relative; }
        .v-step:not(:last-child)::after { content: ''; position: absolute; top: 14px; left: calc(50% + 18px); right: calc(-50% + 18px); height: 3px; border-radius: 2px; background: #e4e7ef; }
        .v-step.ok:not(:last-child)::after { background: #17a869; }
        .v-step .dot { width: 30px; height: 30px; border-radius: 50%; margin: 0 auto 6px; display: flex; align-items: center; justify-content: center; background: #eef0f5; color: #9aa1b1; font-size: 13px; }
        .v-step.ok .dot { background: #17a869; color: #fff; }
        .v-step .t { font-size: 12px; font-weight: 600; }
        .v-step .d { font-size: 11.5px; color: #8a91a1; }
        .v-sec { margin-bottom: 16px; }
        .v-sec h6 { font-size: 11.5px; text-transform: uppercase; letter-spacing: .6px; color: #6b7387; font-weight: 700; margin: 0 0 8px; padding-bottom: 6px; border-bottom: 1px dashed #dfe3ec; }
        .v-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 9px 22px; }
        .v-grid .k { font-size: 11.5px; color: #8a91a1; }
        .v-grid .v { font-weight: 600; word-break: break-word; }
        .v-grid .full { grid-column: 1 / -1; }
        .v-sign { display: grid; grid-template-columns: repeat(3, 1fr); gap: 18px; padding: 26px 24px 20px; }
        .v-sign div { border-top: 1px solid #c9cedb; padding-top: 6px; text-align: center; font-size: 11.5px; color: #6b7387; }
        .v-foot { background: #f7f8fb; padding: 9px 24px; font-size: 11px; color: #8a91a1; display: flex; justify-content: space-between; flex-wrap: wrap; gap: 6px; }
        @media (max-width: 575px) { .v-grid { grid-template-columns: 1fr; } .v-sign { grid-template-columns: 1fr; } }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="asset-page mt-1">
        <div class="container-fluid">

            <div class="asset-hero">
                <div class="asset-hero__row">
                    <div class="asset-hero__left">
                        <div class="asset-hero__icon"><i class="fas fa-tools"></i></div>
                        <div>
                            <h4 class="asset-hero__title">Asset Service / Repair</h4>
                            <p class="asset-hero__subtitle">Everything sent to a service center: receive it back, return it to the store, print the voucher</p>
                        </div>
                    </div>
                </div>
            </div>

            <ul class="nav asset-tabs" id="serviceTabs" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link active" id="tab-list-btn" data-bs-toggle="tab" data-bs-target="#tab-list" type="button" role="tab">
                        <i class="fas fa-clipboard-list"></i> Service Center List
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="tab-send-btn" data-bs-toggle="tab" data-bs-target="#tab-send" type="button" role="tab">
                        <i class="fas fa-truck-loading"></i> Send to Service
                    </button>
                </li>
            </ul>

            <div class="tab-content">

                <!-- Service center list -->
                <div class="tab-pane fade show active" id="tab-list" role="tabpanel">
                    <div class="svc-cards" id="svcCards"></div>
                    <div class="asset-card">
                        <div class="asset-card__header svc-toolbar">
                            <h6 id="svcListTitle"><i class="fas fa-clipboard-list"></i> All service records</h6>
                            <input type="search" id="svcSearch" class="form-control svc-search" placeholder="Search asset, item, service center..." />
                        </div>
                        <div class="asset-card__body">
                            <div style="overflow-x:auto;">
                                <table class="table svc-table">
                                    <thead>
                                        <tr>
                                            <th>Asset No</th>
                                            <th>Product</th>
                                            <th style="text-align:right;">Qty</th>
                                            <th>Service Center</th>
                                            <th>Sent On</th>
                                            <th>Received Back</th>
                                            <th>Status</th>
                                            <th style="text-align:right;">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody id="svcBody">
                                        <tr><td colspan="8" class="svc-empty">Loading...</td></tr>
                                    </tbody>
                                </table>
                            </div>
                            <p class="fs-12 color-light mt-10 mb-0"><i class="fas fa-info-circle"></i> Click a row to open its service voucher.</p>
                        </div>
                    </div>
                </div>

                <!-- Send to Service -->
                <div class="tab-pane fade" id="tab-send" role="tabpanel">
                    <div class="asset-card">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-truck-loading"></i> Send Asset to Service Center</h6>
                        </div>
                        <div class="asset-card__body">
                            <div class="row g-3">
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Asset (from stock) <span class="required-star">*</span></label>
                                    <select id="ddlServiceAsset" class="form-control" style="width:100%"></select>
                                    <span class="fs-12 color-light">Returned items are sent from the Return list (Report &rarr; Return Report).</span>
                                </div>
                                <div class="col-lg-2 col-md-6">
                                    <label class="form-label">Quantity <span class="required-star">*</span></label>
                                    <input type="number" min="1" step="1" id="txtServiceQty" class="form-control" value="1" />
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Employee</label>
                                    <select id="ddlServiceEmp" class="form-control" style="width:100%"></select>
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <div style="display:flex;justify-content:space-between;align-items:baseline;">
                                        <label class="form-label">Service Center <span class="required-star">*</span></label>
                                        <a style="font-size:12px;font-weight:600;color:#4f6df5;cursor:pointer;" onclick="QuickAddServiceCenter();"><i class="fas fa-plus"></i> New</a>
                                    </div>
                                    <select id="ddlServiceCenter" class="form-control" style="width:100%"></select>
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Service Date</label>
                                    <input type="date" id="txtServiceDate" class="form-control" />
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Expected Return Date</label>
                                    <input type="date" id="txtExpectedReturnDate" class="form-control" />
                                </div>
                                <div class="col-12">
                                    <label class="form-label">Problem <span class="required-star">*</span></label>
                                    <textarea id="txtProblem" class="form-control" rows="2" placeholder="Describe the problem"></textarea>
                                </div>
                                <div class="col-12">
                                    <label class="form-label">Remarks</label>
                                    <textarea id="txtSendRemarks" class="form-control" rows="2" placeholder="Optional remarks"></textarea>
                                </div>
                            </div>
                            <div class="mt-25">
                                <button type="button" class="btn-asset-primary" onclick="SendToService();">
                                    <i class="fas fa-paper-plane"></i> Send to Service
                                </button>
                            </div>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>

    <!-- service voucher -->
    <div class="vch-overlay" id="vchOverlay" onclick="if (event.target === this) CloseVoucher();">
        <div class="vch-shell">
            <div class="vch-bar">
                <button type="button" class="p" onclick="PrintVoucher();"><i class="fas fa-print"></i> Print</button>
                <button type="button" class="c" onclick="CloseVoucher();"><i class="fas fa-times"></i> Close</button>
            </div>
            <div id="vchContent"></div>
        </div>
    </div>

    <script>
        var rootUrl = '<%= Session["__RootUrl__"]%>';
        var CompanyID = '<%= Session["__GetCompanyId__"]%>';
        var token = '<%= Session["__UserToken__"] %>';
        var LoginUserId = '<%= Session["__GetUserId__"]%>';
        var MyEmpId = '<%= Session["__GetEmpId__"] %>';   // default "Received By"

        var api = `${rootUrl}/api`;
        var serviceCreateUrl = `${api}/AssetTransaction/service/create`;
        var assetListUrl = `${api}/Asset/list?companyId=${CompanyID}`;
        var empUrl = `${api}/Employee/EmployeeName?CompanyId=${CompanyID}`;
        var serviceCenterBasicInfoUrl = `${api}/ServiceCenter/basicInfo?companyId=${CompanyID}`;

        var ST = { IN: 'In Service', DONE: 'Service Done', STORE: 'Returned to Store' };
        var svcRows = [], svcFilter = 'all', employees = [], currentVoucher = null;

        function esc(s) { return s == null ? '' : String(s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
        function d10(v) { return v ? String(v).slice(0, 10) : ''; }
        function fmtDate(v) {
            if (!v) return '';
            var p = d10(v).split('-'); if (p.length !== 3) return d10(v);
            var m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][parseInt(p[1], 10) - 1];
            return `${p[2]} ${m} ${p[0]}`;
        }
        function localToday() { var n = new Date(); return new Date(n.getTime() - n.getTimezoneOffset() * 60000).toISOString().slice(0, 10); }
        function vno(id) { return 'SV-' + String(id).padStart(6, '0'); }
        function pillCls(s) { return s === ST.DONE ? 'done' : s === ST.STORE ? 'store' : 'in'; }
        function pillIcon(s) { return s === ST.DONE ? 'fa-check' : s === ST.STORE ? 'fa-warehouse' : 'fa-tools'; }

        // POST/PUT JSON, rejecting with the API message
        function sendJson(method, url, body) {
            return new Promise(function (resolve, reject) {
                $.ajax({
                    url: url, type: method, contentType: 'application/json', dataType: 'json', data: JSON.stringify(body),
                    headers: { 'Authorization': 'Bearer ' + token },
                    success: resolve,
                    error: function (xhr) {
                        var msg = 'Something went wrong.';
                        try { msg = JSON.parse(xhr.responseText).message || msg; } catch (e) { }
                        reject(msg);
                    }
                });
            });
        }

        $(document).ready(function () {
            $('#ddlServiceAsset').select2({ placeholder: 'Select Asset', width: '100%' });
            $('#ddlServiceEmp').select2({ placeholder: 'Select Employee', width: '100%' });
            $('#ddlServiceCenter').select2({ placeholder: 'Select a service center', width: '100%' });
            $('#txtServiceDate').val(localToday());

            LoadAssets();
            LoadEmployees();
            LoadServiceCenters();
            LoadServiceList();

            $('#svcSearch').on('input', RenderServiceList);
            $('#svcBody').on('click', 'tr[data-id]', function (e) {
                if ($(e.target).closest('button').length) return;
                OpenVoucher($(this).data('id'));
            });
            $('#svcBody').on('click', '.svc-act.recv', function () { ReceiveFromService($(this).closest('tr').data('id')); });
            $('#svcBody').on('click', '.svc-act.store', function () { ReturnToStore($(this).closest('tr').data('id')); });
            $('#svcBody').on('click', '.svc-act.view', function () { OpenVoucher($(this).closest('tr').data('id')); });
            $(document).on('keydown', function (e) { if (e.key === 'Escape') CloseVoucher(); });
        });

        // ---------- service center list ----------
        function LoadServiceList() {
            ApiCall(`${api}/AssetTransaction/service/list?companyId=${CompanyID}&status=all`, token)
                .then(function (r) { svcRows = (r && r.data) || []; RenderCards(); RenderServiceList(); })
                .catch(function () { $('#svcBody').html('<tr><td colspan="8" class="svc-empty">Could not load the service list.</td></tr>'); });
        }

        function RenderCards() {
            var count = function (s) { return svcRows.filter(function (r) { return r.status === s; }).length; };
            var cards = [
                { k: 'all', cls: 'all', ic: 'fa-layer-group', lb: 'All service records', v: svcRows.length },
                { k: ST.IN, cls: 'in', ic: 'fa-tools', lb: 'At service center', v: count(ST.IN) },
                { k: ST.DONE, cls: 'done', ic: 'fa-check-circle', lb: 'Service done', v: count(ST.DONE) },
                { k: ST.STORE, cls: 'store', ic: 'fa-warehouse', lb: 'Returned to store', v: count(ST.STORE) }
            ];
            $('#svcCards').html(cards.map(function (c) {
                return `<div class="svc-card ${c.cls} ${svcFilter === c.k ? 'active' : ''}" data-k="${esc(c.k)}">
                            <div class="ic"><i class="fas ${c.ic}"></i></div>
                            <div class="lb">${c.lb}</div><div class="vl">${c.v}</div></div>`;
            }).join(''));
            $('#svcCards .svc-card').off('click').on('click', function () {
                svcFilter = $(this).data('k'); RenderCards(); RenderServiceList();
            });
        }

        function RenderServiceList() {
            var term = ($('#svcSearch').val() || '').toLowerCase().trim();
            var today = localToday();
            var list = svcRows.filter(function (r) {
                if (svcFilter !== 'all' && r.status !== svcFilter) return false;
                if (!term) return true;
                return [r.assetCode, r.itemName, r.brand, r.model, r.serialNo, r.serviceCenterName, r.problem, r.receivedByName, vno(r.transactionId)]
                    .some(function (x) { return x && String(x).toLowerCase().indexOf(term) !== -1; });
            });
            var titles = { 'all': 'All service records' }; titles[ST.IN] = 'At the service center'; titles[ST.DONE] = 'Service done — waiting to go back to the store'; titles[ST.STORE] = 'Returned to the store';
            $('#svcListTitle').html(`<i class="fas fa-clipboard-list"></i> ${titles[svcFilter]} <span class="color-light" style="font-weight:500;">(${list.length})</span>`);

            if (!list.length) { $('#svcBody').html('<tr><td colspan="8" class="svc-empty"><i class="fas fa-inbox" style="font-size:22px;display:block;margin-bottom:6px;"></i>Nothing here.</td></tr>'); return; }

            $('#svcBody').html(list.map(function (r) {
                var overdue = r.status === ST.IN && r.expectedReturnDate && d10(r.expectedReturnDate) < today;
                var back = r.receivedDate
                    ? `${fmtDate(r.receivedDate)}<div class="sub">by ${esc(r.receivedByName || r.receivedByEmpId || '')}</div>`
                    : (r.expectedReturnDate ? `<span class="${overdue ? 'overdue' : 'sub'}">${overdue ? 'Overdue · ' : 'Expected '}${fmtDate(r.expectedReturnDate)}</span>` : '<span class="sub">—</span>');
                var act = r.status === ST.IN ? '<button type="button" class="svc-act recv"><i class="fas fa-hand-holding"></i> Receive</button>'
                    : r.status === ST.DONE ? '<button type="button" class="svc-act store"><i class="fas fa-warehouse"></i> Return to Store</button>'
                        : '<button type="button" class="svc-act view"><i class="fas fa-receipt"></i> Voucher</button>';
                return `<tr data-id="${r.transactionId}">
                    <td><span class="code">${esc(r.assetCode)}</span><div class="sub">${vno(r.transactionId)}</div></td>
                    <td>${esc(r.itemName)}<div class="sub">${esc([r.brand, r.model].filter(Boolean).join(' · ')) || '&nbsp;'}</div></td>
                    <td style="text-align:right;font-weight:600;">${r.quantity}</td>
                    <td>${esc(r.serviceCenterName || '—')}<div class="sub">${esc(r.problem || '')}</div></td>
                    <td>${fmtDate(r.serviceDate)}</td>
                    <td>${back}</td>
                    <td><span class="svc-pill ${pillCls(r.status)}"><i class="fas ${pillIcon(r.status)}"></i> ${esc(r.status)}</span></td>
                    <td style="text-align:right;">${act}</td></tr>`;
            }).join(''));
        }

        // ---------- receive back from the service center -> Service Done ----------
        function ReceiveFromService(id) {
            var r = svcRows.find(function (x) { return x.transactionId == id; }); if (!r) return;
            var empOpts = '<option value="">-- Select employee --</option>' + employees.map(function (e) {
                return `<option value="${esc(e.empId)}" ${e.empId === MyEmpId ? 'selected' : ''}>${esc(e.fullName)} (${esc(e.empId)})</option>`;
            }).join('');
            Swal.fire({
                title: 'Receive from service center',
                html: `<div style="text-align:left;font-size:13px;">
                        <div style="background:#f6f7fb;border-radius:10px;padding:10px 12px;margin-bottom:12px;">
                          <b>${esc(r.assetCode)}</b> — ${esc(r.itemName)} × ${r.quantity}<br><span style="color:#7b8394;">${esc(r.serviceCenterName || '')} · sent ${fmtDate(r.serviceDate)}</span></div>
                        <label style="font-weight:600;">Received date *</label>
                        <input type="date" id="mRecvDate" class="swal2-input" style="margin:4px 0 12px;width:100%;" value="${localToday()}">
                        <label style="font-weight:600;">Received by *</label>
                        <select id="mRecvBy" style="width:100%;">${empOpts}</select>
                        <label style="font-weight:600;margin-top:12px;display:block;">Service note</label>
                        <textarea id="mRecvRemarks" class="swal2-textarea" style="margin:4px 0 0;width:100%;" placeholder="What was fixed, cost, etc. (optional)"></textarea></div>`,
                showCancelButton: true, confirmButtonText: 'Mark Service Done', confirmButtonColor: '#0f9b8e',
                didOpen: function () { $('#mRecvBy').select2({ dropdownParent: $('.swal2-popup'), width: '100%' }); },
                preConfirm: function () {
                    var by = $('#mRecvBy').val(), dt = $('#mRecvDate').val();
                    if (!dt) { Swal.showValidationMessage('Please give the received date.'); return false; }
                    if (!by) { Swal.showValidationMessage('Please select who received it.'); return false; }
                    return sendJson('PUT', `${api}/AssetTransaction/service/complete`, {
                        transactionId: r.transactionId, actualReturnDate: dt + 'T00:00:00', receivedByEmpId: by,
                        handledBy: parseInt(LoginUserId, 10) || null, remarks: $('#mRecvRemarks').val().trim()
                    }).catch(function (msg) { Swal.showValidationMessage(msg); });
                }
            }).then(function (res) {
                if (!res.isConfirmed || !res.value) return;
                Swal.fire({ icon: 'success', title: 'Service Done', text: 'Now return it to the store to make it available.', timer: 1800, showConfirmButton: false });
                LoadServiceList();
            });
        }

        // ---------- Service Done -> back in the store (stock goes up) ----------
        function ReturnToStore(id) {
            var r = svcRows.find(function (x) { return x.transactionId == id; }); if (!r) return;
            Swal.fire({
                title: 'Return to store',
                html: `<div style="text-align:left;font-size:13px;">
                        <div style="background:#f6f7fb;border-radius:10px;padding:10px 12px;margin-bottom:12px;">
                          <b>${esc(r.assetCode)}</b> — ${esc(r.itemName)} × ${r.quantity}<br><span style="color:#7b8394;">received ${fmtDate(r.receivedDate)} by ${esc(r.receivedByName || r.receivedByEmpId || '')}</span></div>
                        <label style="font-weight:600;">Store return date *</label>
                        <input type="date" id="mStoreDate" class="swal2-input" style="margin:4px 0 12px;width:100%;" value="${localToday()}">
                        <label style="font-weight:600;">Kept at</label>
                        <input type="text" id="mStoreLoc" class="swal2-input" style="margin:4px 0 0;width:100%;" placeholder="e.g. IT Store, Rack 2"></div>`,
                showCancelButton: true, confirmButtonText: 'Return to Store', confirmButtonColor: '#17a869',
                preConfirm: function () {
                    var dt = $('#mStoreDate').val();
                    if (!dt) { Swal.showValidationMessage('Please give the date.'); return false; }
                    return sendJson('POST', `${api}/AssetTransaction/service/returnToStore`, {
                        transactionId: r.transactionId, storeReturnDate: dt + 'T00:00:00', location: $('#mStoreLoc').val().trim(),
                        handledBy: parseInt(LoginUserId, 10) || null
                    }).catch(function (msg) { Swal.showValidationMessage(msg); });
                }
            }).then(function (res) {
                if (!res.isConfirmed || !res.value) return;
                Swal.fire({ icon: 'success', title: 'Returned to Store', text: `${r.quantity} piece(s) of ${r.assetCode} are available again.`, timer: 1800, showConfirmButton: false });
                LoadServiceList();
                LoadAssets();
            });
        }

        // ---------- voucher ----------
        function VoucherHtml(r) {
            var f = function (k, v, full) { return `<div class="${full ? 'full' : ''}"><div class="k">${k}</div><div class="v">${v ? esc(v) : '—'}</div></div>`; };
            var step = function (ok, icon, t, d) { return `<div class="v-step ${ok ? 'ok' : ''}"><div class="dot"><i class="fas ${icon}"></i></div><div class="t">${t}</div><div class="d">${d || 'pending'}</div></div>`; };
            var sc = [r.serviceCenterName, r.serviceCenterPhone].filter(Boolean).join(' · ');
            return `<div class="voucher">
                <div class="v-head">
                    <div><h3><i class="fas fa-receipt"></i> Service Voucher</h3><div class="v-sub">Asset service / repair record</div></div>
                    <div class="v-no"><div class="n">${vno(r.transactionId)}</div><span class="s">${esc(r.status)}</span></div>
                </div>
                <div class="v-body">
                    <div class="v-steps">
                        ${step(true, 'fa-truck-loading', 'Sent to service', fmtDate(r.serviceDate))}
                        ${step(!!r.receivedDate, 'fa-hand-holding', 'Received back', fmtDate(r.receivedDate))}
                        ${step(r.status === ST.STORE, 'fa-warehouse', 'Returned to store', fmtDate(r.storeReturnDate))}
                    </div>
                    <div class="v-sec"><h6>Product</h6><div class="v-grid">
                        ${f('Product name', r.itemName)}${f('Asset number', r.assetCode)}
                        ${f('Brand', r.brand)}${f('Model', r.model)}
                        ${f('Serial no', r.serialNo)}${f('Quantity', String(r.quantity))}
                        ${f('Problem', r.problem, true)}
                    </div></div>
                    <div class="v-sec"><h6>Service</h6><div class="v-grid">
                        ${f('Service center', sc)}${f('Service center address', r.serviceCenterAddress)}
                        ${f('Sent to service on', fmtDate(r.serviceDate))}${f('Expected back', fmtDate(r.expectedReturnDate))}
                        ${f('Received back on', fmtDate(r.receivedDate))}${f('Received by (after service)', r.receivedByName ? r.receivedByName + ' (' + r.receivedByEmpId + ')' : r.receivedByEmpId)}
                        ${f('Returned to store on', fmtDate(r.storeReturnDate))}${f('Kept at', r.location)}
                        ${r.empName ? f('Employee', r.empName + ' (' + r.empId + ')') : ''}${f('Warranty till', fmtDate(r.warrantyEndDate))}
                        ${r.remarks ? f('Remarks', r.remarks, true) : ''}
                    </div></div>
                </div>
                <div class="v-sign"><div>Sent by</div><div>Received by</div><div>Store in-charge</div></div>
                <div class="v-foot"><span>${vno(r.transactionId)} · ${esc(r.assetCode)}</span><span>Printed ${fmtDate(localToday())}</span></div>
            </div>`;
        }

        function OpenVoucher(id) {
            var r = svcRows.find(function (x) { return x.transactionId == id; }); if (!r) return;
            currentVoucher = r;
            $('#vchContent').html(VoucherHtml(r));
            $('#vchOverlay').addClass('open');
        }
        function CloseVoucher() { $('#vchOverlay').removeClass('open'); currentVoucher = null; }

        function PrintVoucher() {
            if (!currentVoucher) return;
            var css = Array.prototype.map.call(document.querySelectorAll('style'), function (s) { return s.innerHTML; }).join('\n');
            var w = window.open('', '_blank', 'width=860,height=900');
            if (!w) { Swal.fire({ icon: 'info', text: 'Please allow pop-ups to print.' }); return; }
            w.document.write(`<!doctype html><html><head><meta charset="utf-8"><title>${vno(currentVoucher.transactionId)}</title>
                <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.3/css/all.min.css">
                <style>${css} body{font-family:Inter,Arial,sans-serif;margin:24px;background:#fff;}
                .voucher{box-shadow:none;border:1px solid #dfe3ec;max-width:760px;margin:0 auto;}
                *{-webkit-print-color-adjust:exact;print-color-adjust:exact;}</style></head>
                <body>${VoucherHtml(currentVoucher)}<script>window.onload=function(){setTimeout(function(){window.print();},300);};<\/script><\/body><\/html>`);
            w.document.close();
        }

        // ---------- send to service (from stock) ----------
        var serviceAssets = [];
        function LoadAssets() {
            ApiCall(assetListUrl, token)
                .then(function (response) {
                    var data = (response && response.data) ? response.data : [];
                    serviceAssets = data;
                    var options = '<option value="">-- Select Asset --</option>';
                    data.filter(function (a) { return a.availableQty > 0; }).forEach(function (a) {
                        options += `<option value="${a.assetId}">${esc(a.assetCode)} — ${esc(a.itemName || '')}${a.serialNo ? ' (' + esc(a.serialNo) + ')' : ''} · ${a.availableQty} available</option>`;
                    });
                    $('#ddlServiceAsset').html(options);
                })
                .catch(function (error) { console.error('Error loading assets:', error); });
        }

        function LoadEmployees() {
            ApiCall(empUrl, token)
                .then(function (response) {
                    employees = (response && response.data) ? response.data : [];
                    var options = '<option value="">-- Select Employee --</option>';
                    employees.forEach(function (e) { options += `<option value="${esc(e.empId)}">${esc(e.fullName)}</option>`; });
                    $('#ddlServiceEmp').html(options);
                })
                .catch(function (error) { console.error('Error loading employees:', error); });
        }

        // add a service center without leaving the form
        function QuickAddServiceCenter() {
            Swal.fire({
                title: 'New Service Center',
                html: '<input id="qscName" class="swal2-input" placeholder="Service center name *">' +
                    '<input id="qscPhone" class="swal2-input" placeholder="Phone">' +
                    '<input id="qscAddress" class="swal2-input" placeholder="Address">',
                showCancelButton: true, confirmButtonText: 'Save',
                preConfirm: function () {
                    var name = document.getElementById('qscName').value.trim();
                    if (!name) { Swal.showValidationMessage('Service center name is required'); return false; }
                    return { name: name, phone: document.getElementById('qscPhone').value.trim(), address: document.getElementById('qscAddress').value.trim() };
                }
            }).then(function (res) {
                if (!res.isConfirmed) return;
                ApiCallPost(`${api}/ServiceCenter/create`, token, {
                    companyId: CompanyID, serviceCenterName: res.value.name, phone: res.value.phone, address: res.value.address, isActive: true
                }).then(function (r) {
                    var id = r && r.data && r.data.serviceCenterId;
                    LoadServiceCenters().then(function () {
                        if (id) $('#ddlServiceCenter').val(String(id)).trigger('change');
                    });
                    Swal.fire({ icon: 'success', title: 'Service center added', timer: 1200, showConfirmButton: false });
                });
            });
        }

        function LoadServiceCenters() {
            return ApiCall(serviceCenterBasicInfoUrl, token)
                .then(function (response) {
                    var data = (response && response.data) ? response.data : [];
                    var $ddl = $('#ddlServiceCenter');
                    $ddl.empty().append('<option value="">-- Select Service Center --</option>');
                    data.forEach(function (s) { $ddl.append(`<option value="${s.id}">${esc(s.name)}</option>`); });
                })
                .catch(function (error) { console.error('Error loading service centers:', error); });
        }

        function SendToService() {
            var assetId = $('#ddlServiceAsset').val();
            var problem = $('#txtProblem').val().trim();
            var serviceCenterVal = $('#ddlServiceCenter').val();

            if (!assetId) { Swal.fire({ icon: 'warning', title: 'Warning', text: 'Please select an Asset.' }); return; }
            if (!serviceCenterVal) { Swal.fire({ icon: 'warning', title: 'Warning', text: 'Please select a service center.' }); return; }
            if (problem === '') { Swal.fire({ icon: 'warning', title: 'Warning', text: 'Please describe the problem.' }); return; }

            var qty = parseInt($('#txtServiceQty').val() || 0, 10);
            var stock = serviceAssets.find(function (a) { return a.assetId == assetId; });
            if (!qty || qty < 1) { Swal.fire({ icon: 'warning', title: 'Warning', text: 'Quantity must be at least 1.' }); return; }
            if (stock && qty > stock.availableQty) { Swal.fire({ icon: 'warning', title: 'Warning', text: 'Only ' + stock.availableQty + ' available.' }); return; }

            var empVal = $('#ddlServiceEmp').val();
            var payload = {
                companyId: CompanyID,
                assetId: parseInt(assetId, 10),
                quantity: qty,
                employeeId: empVal ? empVal : null,
                problem: problem,
                serviceCenterId: parseInt(serviceCenterVal, 10),
                serviceDate: ($('#txtServiceDate').val() || localToday()) + 'T00:00:00',
                expectedReturnDate: $('#txtExpectedReturnDate').val() ? $('#txtExpectedReturnDate').val() + 'T00:00:00' : null,
                remarks: $('#txtSendRemarks').val().trim()
            };

            sendJson('POST', serviceCreateUrl, payload)
                .then(function () {
                    Swal.fire({ icon: 'success', title: 'Sent', text: 'Sent to the service center. It is now in the Service Center List.' })
                        .then(function () {
                            $('#ddlServiceAsset, #ddlServiceEmp, #ddlServiceCenter').val('').trigger('change');
                            $('#txtProblem, #txtSendRemarks, #txtExpectedReturnDate').val('');
                            $('#txtServiceQty').val(1);
                            LoadAssets();
                            LoadServiceList();
                            svcFilter = ST.IN; RenderCards();
                            $('#tab-list-btn').trigger('click');
                        });
                })
                .catch(function (msg) { Swal.fire({ icon: 'error', title: 'Not sent', text: msg }); });
        }
    </script>

    <script src="../assets/theme_assets/js/apiHelper.js"></script>
    <script src="../assets/theme_assets/js/loadCompany.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</asp:Content>
