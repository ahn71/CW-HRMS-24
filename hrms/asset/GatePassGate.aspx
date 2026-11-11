<%@ Page Title="" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="GatePassGate.aspx.cs" Inherits="SigmaERP.hrms.asset.GatePassGate" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .gate-count { display: inline-block; min-width: 22px; padding: 0 6px; margin-left: 4px; border-radius: 11px; background: #eef0f6; font-size: 12px; text-align: center; }
        .gate-person small { display: block; color: #8c90a4; }
        .gate-actions .btn-asset-primary { white-space: nowrap; padding: 6px 12px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="asset-page mt-1">
        <div class="container-fluid">

            <div class="asset-hero">
                <div class="asset-hero__row">
                    <div class="asset-hero__left">
                        <div class="asset-hero__icon"><i class="fas fa-door-open"></i></div>
                        <div>
                            <h4 class="asset-hero__title">Gate Desk</h4>
                            <p class="asset-hero__subtitle">Record items leaving (Gate Out) and returnable items coming back (Gate In)</p>
                        </div>
                    </div>
                    <button type="button" class="btn-asset-toggle" onclick="LoadGateLists();">
                        <i class="fas fa-sync-alt"></i> <span>Refresh</span>
                    </button>
                </div>
            </div>

            <ul class="nav asset-tabs" id="gateTabs" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link active" id="tab-out-btn" data-bs-toggle="tab" data-bs-target="#tab-out" type="button" role="tab">
                        <i class="fas fa-sign-out-alt"></i> Ready for Gate Out <span class="gate-count" id="countOut">0</span>
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="tab-in-btn" data-bs-toggle="tab" data-bs-target="#tab-in" type="button" role="tab">
                        <i class="fas fa-sign-in-alt"></i> Out &ndash; Awaiting Return <span class="gate-count" id="countIn">0</span>
                    </button>
                </li>
            </ul>

            <div class="tab-content">
                <div class="tab-pane fade show active" id="tab-out" role="tabpanel">
                    <div class="asset-card">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-sign-out-alt"></i> Approved gate passes &mdash; check the item and press Gate Out</h6>
                            <div id="outFilter"></div>
                        </div>
                        <div class="asset-card__body">
                            <table class="table mb-0 packagesTable table-borderless adv-table" id="tblOut"></table>
                            <p class="fs-12 color-light mt-2 mb-0">Delivery / Non-Returnable passes are completed at Gate Out. Return passes move to "Awaiting Return".</p>
                        </div>
                    </div>
                </div>

                <div class="tab-pane fade" id="tab-in" role="tabpanel">
                    <div class="asset-card">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-sign-in-alt"></i> Returnable items that went out &mdash; press Gate In when they come back</h6>
                            <div id="inFilter"></div>
                        </div>
                        <div class="asset-card__body">
                            <table class="table mb-0 packagesTable table-borderless adv-table" id="tblIn"></table>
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

        var historyUrl = `${rootUrl}/api/GatePass/history?companyId=${CompanyID}`;
        var gateOutUrl = `${rootUrl}/api/GatePass/gateOut`;
        var gateInUrl = `${rootUrl}/api/GatePass/gateIn`;

        $(document).ready(function () {
            LoadGateLists();
            $('#gateTabs button').on('shown.bs.tab', function () { $(window).trigger('resize'); });
        });

        // API times are saved in UTC but sent without a zone; add 'Z' so the browser shows local time
        function toDateTimeDisplay(dateStr) {
            if (!dateStr) return '';
            var d = new Date(/[zZ]|[+-]\d{2}:?\d{2}$/.test(dateStr) ? dateStr : dateStr + 'Z');
            if (isNaN(d.getTime())) return '';
            return d.toLocaleString();
        }

        function escHtml(s) {
            return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
                return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
            });
        }

        function sendPut(url, body) {
            return new Promise(function (resolve, reject) {
                $.ajax({
                    url: url, type: 'PUT', dataType: 'json', contentType: 'application/json',
                    headers: { 'Authorization': 'Bearer ' + token },
                    data: JSON.stringify(body),
                    success: resolve,
                    error: function (xhr) {
                        var msg = 'Something went wrong.';
                        try { msg = JSON.parse(xhr.responseText).message || msg; } catch (e) { }
                        reject(msg);
                    }
                });
            });
        }

        function LoadGateLists() {
            loadStatus('Approved', '#tblOut', '#outFilter', '#countOut', 'out');
            loadStatus('GateOut', '#tblIn', '#inFilter', '#countIn', 'in');
        }

        function loadStatus(status, table, filter, counter, mode) {
            ApiCall(`${historyUrl}&status=${status}`, token)
                .then(function (res) { render((res && res.data) || [], table, filter, counter, mode); })
                .catch(function (err) { console.error('Gate list load error:', err); render([], table, filter, counter, mode); });
        }

        function render(data, table, filter, counter, mode) {
            var $t = $(table);
            if ($t.data('footable')) $t.data('footable').destroy();
            $t.html('');
            $(filter).empty();
            $t.closest('.asset-card__body').find('.asset-empty').remove();
            $(counter).text(data.length);

            if (!data.length) {
                $t.after(`<div class="asset-empty"><i class="fas fa-check-circle"></i>${mode === 'out' ? 'No approved gate passes waiting.' : 'Nothing is out awaiting return.'}</div>`);
                return;
            }

            data.forEach(function (r) {
                var who = r.empName ? escHtml(r.empName) + (r.empId ? ' <small>' + escHtml(r.empId) + '</small>' : '')
                    : escHtml(r.visitorName || '-') + ' <small>Visitor' + (r.visitorContact ? ' · ' + escHtml(r.visitorContact) : '') + '</small>';
                r.person = '<div class="gate-person">' + who + '</div>';
                r.itemDisplay = escHtml(r.itemName) + ' × ' + r.quantity + (r.serialNo ? '<br><small class="color-light">SN: ' + escHtml(r.serialNo) + '</small>' : '');
                r.dateDisplay = toDateTimeDisplay(r.gatePassDateTime);
                r.gateOutDisplay = toDateTimeDisplay(r.gateOutTime) + (r.gateOutByName ? '<br><small class="color-light">by ' + escHtml(r.gateOutByName) + '</small>' : '');
                r.typeBadge = `<span class="asset-badge ${r.deliveryReturnType === 'Return' ? 'asset-badge-pending' : 'asset-badge-assigned'}">${escHtml(r.deliveryReturnType)}</span>`;
                r.action = mode === 'out'
                    ? `<div class="gate-actions"><button type="button" class="btn-asset-primary gate-out-btn" data-id="${r.gatePassId}" data-no="${escHtml(r.gatePassNo)}" data-type="${escHtml(r.deliveryReturnType)}"><i class="fas fa-sign-out-alt"></i> Gate Out</button></div>`
                    : `<div class="gate-actions"><button type="button" class="btn-asset-primary gate-in-btn" data-id="${r.gatePassId}" data-no="${escHtml(r.gatePassNo)}"><i class="fas fa-sign-in-alt"></i> Gate In</button></div>`;
            });

            var cols = [
                { name: 'gatePassNo', title: 'Gate Pass No', className: 'userDatatable-content' },
                { name: 'person', title: 'Employee / Visitor', type: 'html', className: 'userDatatable-content' },
                { name: 'itemDisplay', title: 'Item', type: 'html', className: 'userDatatable-content' },
                { name: 'destination', title: 'Destination', breakpoints: 'xs', className: 'userDatatable-content' },
                { name: 'vehicleNo', title: 'Vehicle', breakpoints: 'xs sm', className: 'userDatatable-content' },
                { name: 'typeBadge', title: 'Type', type: 'html', className: 'userDatatable-content' }
            ];
            if (mode === 'out') {
                cols.push({ name: 'purpose', title: 'Purpose', breakpoints: 'xs sm md', className: 'userDatatable-content' });
                cols.push({ name: 'approvedByName', title: 'Approved By', breakpoints: 'xs sm md', className: 'userDatatable-content' });
            } else {
                cols.push({ name: 'gateOutDisplay', title: 'Went Out', type: 'html', className: 'userDatatable-content' });
            }
            cols.push({ name: 'action', title: 'Action', type: 'html', sortable: false, filterable: false, className: 'userDatatable-content' });

            try {
                $t.footable({
                    columns: cols, rows: data, sorting: true,
                    filtering: { enabled: true, placeholder: 'Search pass no, name, item...', containers: filter },
                    paging: { enabled: true, size: 10 }
                });
            } catch (e) { console.error('Footable init error:', e); }

            $t.off('click', '.gate-out-btn').on('click', '.gate-out-btn', function () {
                var $b = $(this);
                var finalNote = $b.data('type') === 'Return'
                    ? 'It will wait for Gate In when it comes back.'
                    : 'This pass will be completed (item is not coming back).';
                confirmAndSend('Gate Out ' + $b.data('no') + '?', finalNote, gateOutUrl,
                    { gatePassId: $b.data('id'), gateOutBy: parseInt(LoginUserId, 10) || 0 }, 'Gate out recorded.');
            });
            $t.off('click', '.gate-in-btn').on('click', '.gate-in-btn', function () {
                var $b = $(this);
                confirmAndSend('Gate In ' + $b.data('no') + '?', 'Confirm the item has come back.', gateInUrl,
                    { gatePassId: $b.data('id'), gateInBy: parseInt(LoginUserId, 10) || 0 }, 'Gate in recorded. Gate pass completed.');
            });
        }

        function confirmAndSend(title, text, url, body, okText) {
            Swal.fire({ title: title, text: text, icon: 'question', showCancelButton: true, confirmButtonText: 'Yes, confirm' })
                .then(function (result) {
                    if (!result.isConfirmed) return;
                    sendPut(url, body)
                        .then(function () {
                            Swal.fire({ icon: 'success', title: 'Done', text: okText, timer: 1500, showConfirmButton: false });
                            LoadGateLists();
                        })
                        .catch(function (msg) {
                            Swal.fire({ icon: 'warning', title: 'Warning', text: msg });
                            LoadGateLists();
                        });
                });
        }
    </script>

    <script src="../assets/theme_assets/js/apiHelper.js"></script>
    <script src="../assets/theme_assets/js/loadCompany.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</asp:Content>
