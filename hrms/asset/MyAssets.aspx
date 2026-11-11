<%@ Page Title="" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="MyAssets.aspx.cs" Inherits="SigmaERP.hrms.asset.MyAssets" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .rcv-list { display: grid; gap: 12px; }
        .rcv-item { border: 1px solid #e7eaf3; border-radius: 12px; padding: 14px 16px; background: #fff; display: flex; flex-wrap: wrap; gap: 12px; align-items: center; justify-content: space-between; }
        .rcv-item.pending { border-color: #f5c46b; background: #fffaf0; }
        .rcv-item .ri-title { font-weight: 700; font-size: 15px; color: #1f2430; }
        .rcv-item .ri-meta { font-size: 12.5px; color: #7b8394; margin-top: 2px; }
        .rcv-item .ri-actions { display: flex; gap: 8px; }
        .rcv-item .ri-actions .btn-asset-primary, .rcv-item .ri-actions .btn-asset-outline { padding: 8px 16px; }
        .rcv-count { display: inline-block; min-width: 22px; padding: 0 7px; margin-left: 6px; border-radius: 11px; background: #f5c46b; color: #1f2430; font-size: 12px; text-align: center; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="asset-page mt-1">
        <div class="container-fluid">

            <div class="asset-hero">
                <div class="asset-hero__row">
                    <div class="asset-hero__left">
                        <div class="asset-hero__icon"><i class="fas fa-box-open"></i></div>
                        <div>
                            <h4 class="asset-hero__title">Asset Receive</h4>
                            <p class="asset-hero__subtitle">Accept the assets sent to you, and see what you have</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="asset-card">
                <div class="asset-card__header">
                    <h6><i class="fas fa-inbox"></i> Waiting for you <span class="rcv-count" id="pendingCount">0</span></h6>
                </div>
                <div class="asset-card__body"><div class="rcv-list" id="pendingList"></div></div>
            </div>

            <div class="asset-card">
                <div class="asset-card__header">
                    <h6><i class="fas fa-laptop"></i> My Assets</h6>
                </div>
                <div class="asset-card__body"><div class="rcv-list" id="mineList"></div></div>
            </div>

        </div>
    </div>

    <script>
        var rootUrl = '<%= Session["__RootUrl__"]%>';
        var CompanyID = '<%= Session["__GetCompanyId__"]%>';
        var token = '<%= Session["__UserToken__"] %>';
        var EmpId = '<%= Session["__GetEmpId__"] %>';

        var mineUrl = `${rootUrl}/api/AssetAssignment/mine?companyId=${CompanyID}&empId=${encodeURIComponent(EmpId)}`;
        var acceptUrl = `${rootUrl}/api/AssetAssignment/accept`;
        var rejectUrl = `${rootUrl}/api/AssetAssignment/reject`;

        function esc(s) { return $('<div>').text(s == null ? '' : s).html(); }
        function dOnly(s) { var m = /^(\d{4}-\d{2}-\d{2})/.exec(s || ''); return m ? m[1] : ''; }

        $(document).ready(function () {
            if (!EmpId || EmpId === '0') {
                $('#pendingList, #mineList').html('<div class="asset-empty"><i class="fas fa-user-slash"></i>Your user account is not linked to an employee. Please contact HR.</div>');
                return;
            }
            Load();
        });

        function Load() {
            ApiCall(mineUrl, token)
                .then(function (res) { render((res && res.data) || []); })
                .catch(function () { render([]); });
        }

        function card(a, pending) {
            var meta = [
                a.brand ? esc(a.brand) : '',
                a.serialNo ? 'SN: ' + esc(a.serialNo) : '',
                pending ? 'sent ' + dOnly(a.issueDate) : 'received ' + dOnly(a.receivedDate || a.issueDate),
                a.warrantyEndDate ? 'warranty till ' + dOnly(a.warrantyEndDate) : ''
            ].filter(Boolean).join(' · ');
            return `<div class="rcv-item${pending ? ' pending' : ''}">` +
                `<div><div class="ri-title">${esc(a.itemName)} × ${a.quantity} <span class="color-light" style="font-weight:500;">(${esc(a.assetCode)})</span></div>` +
                `<div class="ri-meta">${meta}</div>${a.remarks ? `<div class="ri-meta">${esc(a.remarks)}</div>` : ''}</div>` +
                (pending
                    ? `<div class="ri-actions"><button type="button" class="btn-asset-primary" onclick="Decide(${a.assignmentId}, true)"><i class="fas fa-check"></i> Accept</button>` +
                      `<button type="button" class="btn-asset-outline" onclick="Decide(${a.assignmentId}, false)"><i class="fas fa-times"></i> Reject</button></div>`
                    : `<span class="asset-badge asset-badge-active">Received</span>`) +
                `</div>`;
        }

        function render(rows) {
            var pending = rows.filter(function (r) { return r.status === 'Pending'; });
            var mine = rows.filter(function (r) { return r.status === 'Received'; });
            $('#pendingCount').text(pending.length);
            $('#pendingList').html(pending.length ? pending.map(function (a) { return card(a, true); }).join('')
                : '<div class="asset-empty"><i class="fas fa-check-circle"></i>Nothing is waiting for you.</div>');
            $('#mineList').html(mine.length ? mine.map(function (a) { return card(a, false); }).join('')
                : '<div class="asset-empty"><i class="fas fa-inbox"></i>You have no assets yet.</div>');
        }

        function Decide(assignmentId, accept) {
            Swal.fire({
                title: accept ? 'Did you receive it?' : 'Reject this asset?',
                text: accept ? 'Accept only after you have the item in hand.' : 'It goes back to the store.',
                input: 'text', inputPlaceholder: 'Remarks (optional)',
                icon: accept ? 'question' : 'warning', showCancelButton: true,
                confirmButtonText: accept ? 'Yes, I received it' : 'Yes, reject'
            }).then(function (r) {
                if (!r.isConfirmed) return;
                $.ajax({
                    url: accept ? acceptUrl : rejectUrl, type: 'PUT', dataType: 'json', contentType: 'application/json',
                    headers: { 'Authorization': 'Bearer ' + token },
                    data: JSON.stringify({ assignmentId: assignmentId, empId: EmpId, remarks: r.value || '' }),
                    success: function () {
                        Swal.fire({ icon: 'success', title: accept ? 'Received' : 'Rejected', timer: 1400, showConfirmButton: false });
                        Load();
                    },
                    error: function (xhr) {
                        var msg = 'Something went wrong.';
                        try { msg = JSON.parse(xhr.responseText).message || msg; } catch (e) { }
                        Swal.fire({ icon: 'warning', title: 'Warning', text: msg });
                        Load();
                    }
                });
            });
        }
    </script>

    <script src="../assets/theme_assets/js/apiHelper.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</asp:Content>
