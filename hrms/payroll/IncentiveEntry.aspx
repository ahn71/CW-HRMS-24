<%@ Page Title="Incentive Entry" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="IncentiveEntry.aspx.cs" Inherits="SigmaERP.hrms.payroll.IncentiveEntry" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <!-- SheetJS: client-side Excel reader / writer -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>
    <style>
        /* ---------- Incentive Entry (inc-) - builds on style/asset.css ---------- */
        .inc-hidden { display: none !important; }

        .inc-hero-actions { display: flex; flex-wrap: wrap; gap: 8px; }
        .inc-hero-actions .inc-btn { background: rgba(255, 255, 255, .16); color: #fff; border-color: rgba(255, 255, 255, .35); }
        .inc-hero-actions .inc-btn:hover { background: rgba(255, 255, 255, .26); }
        .inc-hero-actions .inc-btn.inc-btn-solid { background: #fff; color: var(--asset-primary); border-color: #fff; }

        .inc-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); gap: 14px; margin-bottom: 20px; }
        .inc-stat { background: #fff; border: 1px solid var(--asset-border); border-radius: 14px; padding: 16px 18px; display: flex; align-items: center; gap: 14px; }
        .inc-stat__icon { width: 46px; height: 46px; min-width: 46px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 18px; }
        .inc-stat__value { font-size: 21px; font-weight: 700; color: var(--asset-ink); line-height: 1.15; }
        .inc-stat__label { font-size: 12.5px; color: var(--asset-muted); margin-top: 2px; }
        .inc-ic-blue { background: rgba(79, 109, 245, .12); color: #4f6df5; }
        .inc-ic-green { background: rgba(32, 178, 120, .13); color: #17a06b; }
        .inc-ic-amber { background: rgba(245, 158, 11, .14); color: #d48806; }
        .inc-ic-violet { background: rgba(142, 92, 247, .13); color: #7b4fe8; }
        .inc-ic-red { background: rgba(245, 34, 45, .1); color: #cf1322; }

        .inc-toolbar { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; }
        .inc-toolbar .form-control, .inc-toolbar .form-select { height: 40px; border-radius: 10px; font-size: 13.5px; }
        .inc-toolbar .form-select { flex: 0 1 160px; min-width: 140px; }
        .inc-toolbar input[type=date] { flex: 0 1 165px; min-width: 145px; }
        .inc-search { position: relative; flex: 1 1 260px; min-width: 200px; }
        .inc-search > i { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: var(--asset-muted); z-index: 2; pointer-events: none; font-size: 13px; }
        .asset-page .inc-search > input.form-control, .inc-modal .inc-search > input.form-control { padding-left: 38px !important; }
        .inc-range-sep { color: var(--asset-muted); font-size: 13px; }

        .inc-bulk { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; background: linear-gradient(90deg, rgba(79, 109, 245, .09), rgba(34, 193, 195, .07)); border: 1px solid rgba(79, 109, 245, .25); border-radius: 12px; padding: 10px 14px; margin-bottom: 14px; }
        .inc-bulk__count { font-weight: 600; color: var(--asset-ink); margin-right: auto; }
        .inc-bulk__count small { color: var(--asset-muted); font-weight: 500; margin-left: 6px; }

        .inc-btn { display: inline-flex; align-items: center; gap: 7px; border: 1px solid transparent; border-radius: 10px; padding: 8px 14px; font-size: 13px; font-weight: 600; cursor: pointer; transition: filter .15s, background .15s; white-space: nowrap; text-decoration: none; }
        .inc-btn:disabled { opacity: .55; cursor: not-allowed; }
        .inc-btn-primary { background: var(--asset-primary); color: #fff; }
        .inc-btn-primary:hover { filter: brightness(1.07); color: #fff; }
        .inc-btn-success { background: #17a06b; color: #fff; }
        .inc-btn-success:hover { filter: brightness(1.07); color: #fff; }
        .inc-btn-warning { background: #fff7e6; color: #b26b00; border-color: #ffd591; }
        .inc-btn-danger { background: #fff1f0; color: #cf1322; border-color: #ffa39e; }
        .inc-btn-light { background: #fff; color: var(--asset-ink); border-color: var(--asset-border); }
        .inc-btn-light:hover { background: var(--asset-bg-soft); }

        .inc-table-wrap { overflow-x: auto; }
        table.inc-table { width: 100%; border-collapse: separate; border-spacing: 0; font-size: 13.5px; }
        .inc-table thead th { background: var(--asset-bg-soft); color: var(--asset-muted); font-weight: 600; font-size: 12px; text-transform: uppercase; letter-spacing: .03em; padding: 11px 12px; border-bottom: 1px solid var(--asset-border); white-space: nowrap; position: sticky; top: 0; z-index: 1; }
        .inc-table thead th:first-child { border-top-left-radius: 10px; }
        .inc-table thead th:last-child { border-top-right-radius: 10px; }
        .inc-table thead th[data-sort] { cursor: pointer; user-select: none; }
        .inc-table thead th[data-sort]:hover { color: var(--asset-ink); }
        .inc-table thead th .inc-sort { margin-left: 5px; font-size: 10px; opacity: .45; }
        .inc-table thead th.is-sorted .inc-sort { opacity: 1; color: var(--asset-primary); }
        .inc-table tbody td { padding: 11px 12px; border-bottom: 1px solid var(--asset-border); vertical-align: middle; color: var(--asset-ink); }
        .inc-table tbody tr:hover td { background: #fafbff; }
        .inc-table tbody tr.is-selected td { background: rgba(79, 109, 245, .06); }
        .inc-table .form-check-input { width: 17px; height: 17px; cursor: pointer; margin: 0; }
        .inc-table td.inc-num, .inc-table th.inc-num { text-align: right; }
        .inc-sl-cell { display: flex; align-items: center; gap: 10px; white-space: nowrap; }
        .inc-sl { color: var(--asset-muted); font-size: 12.5px; min-width: 22px; }
        .inc-emp { display: flex; align-items: center; gap: 11px; min-width: 190px; }
        .inc-avatar { width: 34px; height: 34px; min-width: 34px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: 12.5px; color: #fff; }
        .inc-emp__name { font-weight: 600; line-height: 1.2; }
        .inc-emp__meta { font-size: 12px; color: var(--asset-muted); }
        .inc-sub { font-size: 12px; color: var(--asset-muted); }
        .inc-prox { display: inline-flex; align-items: center; gap: 6px; padding: 3px 9px; border-radius: 8px; background: var(--asset-bg-soft); border: 1px solid var(--asset-border); font-family: Consolas, "Courier New", monospace; font-size: 12.5px; color: var(--asset-ink); white-space: nowrap; }
        .inc-prox i { color: var(--asset-muted); font-size: 11px; }
        .inc-pill { display: inline-block; padding: 3px 9px; border-radius: 20px; font-size: 12px; background: #f2f3f5; color: #4a5160; white-space: nowrap; }
        .inc-date { white-space: nowrap; font-weight: 500; }
        .inc-amount { font-weight: 700; white-space: nowrap; font-variant-numeric: tabular-nums; }
        .inc-amount--old { color: var(--asset-muted); text-decoration: line-through; font-weight: 500; font-size: 12px; margin-right: 6px; }
        .inc-actions { display: flex; gap: 6px; justify-content: flex-end; }
        .inc-icon-btn { width: 32px; height: 32px; border-radius: 9px; border: 1px solid var(--asset-border); background: #fff; color: var(--asset-primary); display: inline-flex; align-items: center; justify-content: center; cursor: pointer; }
        .inc-icon-btn:hover { background: var(--asset-bg-soft); }
        .inc-icon-btn.is-danger { color: #cf1322; }
        .inc-table tfoot td { padding: 12px; font-weight: 700; background: var(--asset-bg-soft); border-top: 2px solid var(--asset-border); }

        .inc-pager { display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 10px; padding-top: 14px; font-size: 13px; color: var(--asset-muted); }
        .inc-pager__left { display: flex; align-items: center; gap: 10px; }
        .inc-pager__left select { height: 32px; border-radius: 8px; font-size: 13px; width: auto; padding-top: 0; padding-bottom: 0; }
        .inc-pager__btns { display: flex; gap: 4px; flex-wrap: wrap; }
        .inc-pager__btns button { min-width: 34px; height: 34px; border-radius: 9px; border: 1px solid var(--asset-border); background: #fff; color: var(--asset-ink); font-size: 13px; }
        .inc-pager__btns button.is-current { background: var(--asset-primary); border-color: var(--asset-primary); color: #fff; }
        .inc-pager__btns button:disabled { opacity: .45; }

        /* ---------- modals ---------- */
        /* theme modals sit at z-index 9999, above SweetAlert's default 1060 */
        .swal2-container { z-index: 99999 !important; }
        .inc-modal .modal-content { border-radius: 16px; border: none; overflow: hidden; }
        .inc-modal .modal-header { background: linear-gradient(120deg, #4f6df5, #6d5ff7 60%, #22c1c3); color: #fff; border: none; padding: 18px 22px; }
        .inc-modal .modal-header .btn-close { filter: invert(1) grayscale(1) brightness(2); }
        .inc-modal .modal-title { font-weight: 700; font-size: 17px; }
        .inc-modal .modal-title small { display: block; font-weight: 400; font-size: 12.5px; opacity: .85; margin-top: 2px; }
        .inc-modal .modal-body { padding: 20px 22px; }
        .inc-modal .modal-footer { border-top: 1px solid var(--asset-border); padding: 14px 22px; }
        .inc-modal .form-label { font-size: 12.5px; font-weight: 600; color: var(--asset-muted); text-transform: uppercase; letter-spacing: .03em; }
        .inc-modal .form-control { border-radius: 10px; height: 42px; }
        .inc-modal textarea.form-control { height: auto; }

        .inc-drop { border: 2px dashed #c9d2f5; border-radius: 16px; padding: 38px 20px; text-align: center; background: linear-gradient(180deg, #fafbff, #f4f6ff); cursor: pointer; transition: border-color .15s, background .15s; }
        .inc-drop:hover, .inc-drop.is-over { border-color: var(--asset-primary); background: rgba(79, 109, 245, .06); }
        .inc-drop__icon { width: 64px; height: 64px; border-radius: 18px; margin: 0 auto 12px; background: rgba(23, 160, 107, .12); color: #17a06b; display: flex; align-items: center; justify-content: center; font-size: 28px; }
        .inc-drop__title { font-weight: 700; font-size: 16px; color: var(--asset-ink); }
        .inc-drop__hint { font-size: 13px; color: var(--asset-muted); margin-top: 4px; }
        .inc-cols { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 10px; margin-top: 18px; }
        .inc-col { border: 1px solid var(--asset-border); border-radius: 12px; padding: 10px 12px; background: #fff; }
        .inc-col b { display: block; font-family: Consolas, "Courier New", monospace; color: var(--asset-primary); font-size: 13.5px; }
        .inc-col span { font-size: 12px; color: var(--asset-muted); }
        .inc-col .inc-req { color: #cf1322; font-weight: 700; }

        .inc-sum { display: flex; flex-wrap: wrap; gap: 10px; margin-bottom: 14px; }
        .inc-sum__item { flex: 1 1 140px; border: 1px solid var(--asset-border); border-radius: 12px; padding: 10px 14px; cursor: pointer; background: #fff; transition: border-color .15s, box-shadow .15s; }
        .inc-sum__item:hover { border-color: #cfd6f3; }
        .inc-sum__item.is-active { border-color: var(--asset-primary); box-shadow: 0 0 0 3px rgba(79, 109, 245, .12); }
        .inc-sum__item.is-static { cursor: default; }
        .inc-sum__value { font-size: 19px; font-weight: 700; color: var(--asset-ink); }
        .inc-sum__label { font-size: 12px; color: var(--asset-muted); display: flex; align-items: center; gap: 6px; }
        .inc-dot { width: 8px; height: 8px; border-radius: 50%; display: inline-block; }
        .inc-file { display: flex; align-items: center; gap: 10px; font-size: 13px; color: var(--asset-muted); margin-bottom: 12px; }
        .inc-file i { color: #17a06b; font-size: 18px; }
        .inc-file b { color: var(--asset-ink); }
        .inc-preview-wrap { max-height: 52vh; overflow: auto; border: 1px solid var(--asset-border); border-radius: 12px; }
        .inc-preview-wrap .inc-table thead th:first-child, .inc-preview-wrap .inc-table thead th:last-child { border-radius: 0; }
        .inc-status { display: inline-flex; align-items: center; gap: 6px; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; white-space: nowrap; }
        .inc-status::before { content: ""; width: 7px; height: 7px; border-radius: 50%; background: currentColor; }
        .inc-status-new { background: rgba(32, 178, 120, .12); color: #17a06b; }
        .inc-status-update { background: rgba(245, 158, 11, .13); color: #c27c00; }
        .inc-status-error { background: rgba(245, 34, 45, .09); color: #cf1322; }
        .inc-table tr.is-error td { background: #fffafa; }
        .inc-msg { font-size: 12px; color: #cf1322; max-width: 280px; }
        .inc-msg.is-warn { color: #b26b00; }

        /* employee picker (single entry) */
        .inc-picker { position: relative; }
        .inc-picker__list { display: none; position: absolute; left: 0; right: 0; top: calc(100% + 6px); background: #fff; border: 1px solid var(--asset-border); border-radius: 12px; box-shadow: 0 16px 34px -14px rgba(31, 36, 48, .35); z-index: 30; max-height: 280px; overflow-y: auto; padding: 6px; }
        .inc-picker__list.is-shown { display: block; }
        .inc-picker__opt { display: flex; gap: 10px; align-items: center; padding: 8px 10px; border-radius: 9px; cursor: pointer; }
        .inc-picker__opt:hover, .inc-picker__opt.is-hover { background: var(--asset-bg-soft); }
        .inc-picker__opt .inc-avatar { width: 30px; height: 30px; min-width: 30px; font-size: 11.5px; }
        .inc-picker__empty { padding: 12px; text-align: center; font-size: 13px; color: var(--asset-muted); }
        .inc-empcard { border: 1px solid var(--asset-border); border-radius: 14px; padding: 14px 16px; background: linear-gradient(180deg, #fff, #fafbff); }
        .inc-empcard__top { display: flex; gap: 12px; align-items: center; margin-bottom: 12px; }
        .inc-empcard__top .inc-avatar { width: 44px; height: 44px; min-width: 44px; font-size: 15px; }
        .inc-empcard__grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(140px, 1fr)); gap: 10px 14px; }
        .inc-empcard__grid div { font-size: 13px; color: var(--asset-ink); }
        .inc-empcard__grid small { display: block; font-size: 11px; color: var(--asset-muted); text-transform: uppercase; letter-spacing: .03em; }
        .inc-empcard--empty { text-align: center; color: var(--asset-muted); font-size: 13px; padding: 26px 16px; border-style: dashed; }
        .inc-input-amount { position: relative; }
        .inc-input-amount span { position: absolute; left: 13px; top: 50%; transform: translateY(-50%); color: var(--asset-muted); font-weight: 600; }
        .inc-modal .inc-input-amount input.form-control { padding-left: 32px !important; }

        .inc-field-toggle { border: 1px solid var(--asset-border); border-radius: 12px; padding: 12px 14px; margin-bottom: 12px; }
        .inc-field-toggle.is-on { border-color: var(--asset-primary); background: rgba(79, 109, 245, .03); }
        .inc-field-toggle .form-check-label { font-weight: 600; font-size: 13.5px; }
        .inc-field-toggle .inc-field-body { margin-top: 10px; }

        .inc-noaccess { text-align: center; padding: 70px 20px; color: var(--asset-muted); }
        .inc-noaccess i { font-size: 46px; color: #c5cbe0; display: block; margin-bottom: 14px; }

        @media (max-width: 767px) {
            .inc-toolbar .form-select, .inc-toolbar input[type=date] { flex: 1 1 140px; }
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="asset-page mt-1">
        <div class="container-fluid">

            <div class="asset-hero">
                <div class="asset-hero__row">
                    <div class="asset-hero__left">
                        <div class="asset-hero__icon"><i class="fas fa-hand-holding-usd"></i></div>
                        <div>
                            <h4 class="asset-hero__title">Incentive Entry</h4>
                            <p class="asset-hero__subtitle">Import employee incentives from Excel or add them one by one, then review, update or delete them in bulk</p>
                        </div>
                    </div>
                    <div class="inc-hero-actions inc-hidden" id="hero-actions">
                        <button type="button" class="inc-btn" onclick="INC.downloadTemplate()"><i class="fas fa-file-download"></i> Excel Template</button>
                        <button type="button" class="inc-btn" data-perm="add" onclick="INC.openSingle()"><i class="fas fa-plus"></i> Add Incentive</button>
                        <button type="button" class="inc-btn inc-btn-solid" data-perm="add" onclick="INC.openImport()"><i class="fas fa-file-excel"></i> Import Excel</button>
                    </div>
                </div>
            </div>

            <div id="inc-loading" class="asset-card">
                <div class="asset-card__body text-center py-5 text-muted">
                    <div class="spinner-border spinner-border-sm me-2"></div> Loading...
                </div>
            </div>

            <div id="inc-noaccess" class="asset-card inc-hidden">
                <div class="inc-noaccess">
                    <i class="fas fa-lock"></i>
                    <h5>You do not have permission to view this page</h5>
                    <p>Ask your administrator for the <b>Incentive Entry</b> permission.</p>
                </div>
            </div>

            <div id="inc-main" class="inc-hidden">

                <div class="inc-stats">
                    <div class="inc-stat">
                        <div class="inc-stat__icon inc-ic-blue"><i class="fas fa-list-ol"></i></div>
                        <div><div class="inc-stat__value" id="stat-records">0</div><div class="inc-stat__label">Records</div></div>
                    </div>
                    <div class="inc-stat">
                        <div class="inc-stat__icon inc-ic-violet"><i class="fas fa-users"></i></div>
                        <div><div class="inc-stat__value" id="stat-emps">0</div><div class="inc-stat__label">Employees</div></div>
                    </div>
                    <div class="inc-stat">
                        <div class="inc-stat__icon inc-ic-green"><i class="fas fa-coins"></i></div>
                        <div><div class="inc-stat__value" id="stat-amount">0.00</div><div class="inc-stat__label">Total amount</div></div>
                    </div>
                    <div class="inc-stat">
                        <div class="inc-stat__icon inc-ic-amber"><i class="fas fa-chart-line"></i></div>
                        <div><div class="inc-stat__value" id="stat-avg">0.00</div><div class="inc-stat__label">Average per employee</div></div>
                    </div>
                </div>

                <div class="asset-card">
                    <div class="asset-card__header">
                        <h6><i class="fas fa-hand-holding-usd"></i> Incentive List</h6>
                        <div class="d-flex gap-2 align-items-center">
                            <span class="inc-sub" id="list-scope"></span>
                            <button type="button" class="inc-btn inc-btn-light" onclick="INC.exportList()" title="Download the list below as Excel"><i class="fas fa-file-export"></i> Export</button>
                        </div>
                    </div>
                    <div class="asset-card__body">
                        <div class="inc-toolbar mb-3">
                            <div class="inc-search">
                                <i class="fas fa-search"></i>
                                <input type="text" id="f-search" class="form-control" placeholder="Search anything: name, EmpId, department, unit, shift, date, amount..." autocomplete="off" />
                            </div>
                            <select id="f-period" class="form-select" title="Period">
                                <option value="this-month">This month</option>
                                <option value="last-month">Last month</option>
                                <option value="this-year">This year</option>
                                <option value="all">All dates</option>
                                <option value="custom">Custom range</option>
                            </select>
                            <input type="date" id="f-from" class="form-control" title="From date" />
                            <span class="inc-range-sep">to</span>
                            <input type="date" id="f-to" class="form-control" title="To date" />
                        </div>

                        <div class="inc-bulk inc-hidden" id="bulk-bar">
                            <span class="inc-bulk__count"><i class="fas fa-check-square text-primary"></i> <span id="bulk-count">0</span> selected <small id="bulk-amount"></small></span>
                            <button type="button" class="inc-btn inc-btn-primary" data-perm="update" onclick="INC.openBulkUpdate()"><i class="fas fa-edit"></i> Bulk Update</button>
                            <button type="button" class="inc-btn inc-btn-danger" data-perm="delete" onclick="INC.bulkDelete()"><i class="fas fa-trash-alt"></i> Delete</button>
                            <button type="button" class="inc-btn inc-btn-light" onclick="INC.clearSelection()"><i class="fas fa-times"></i> Clear</button>
                        </div>

                        <div class="inc-table-wrap">
                            <table class="inc-table">
                                <thead>
                                    <tr>
                                        <th style="width: 70px;">
                                            <div class="inc-sl-cell"><input type="checkbox" class="form-check-input" id="chk-all" title="Select all in this list" /> SL</div>
                                        </th>
                                        <th data-sort="empName">Name<i class="fas fa-sort inc-sort"></i></th>
                                        <th data-sort="empProximityNo">EmpId<i class="fas fa-sort inc-sort"></i></th>
                                        <th data-sort="dptName">Department<i class="fas fa-sort inc-sort"></i></th>
                                        <th data-sort="dsgName">Designation<i class="fas fa-sort inc-sort"></i></th>
                                        <th data-sort="unitName">Unit<i class="fas fa-sort inc-sort"></i></th>
                                        <th data-sort="groupName">Group<i class="fas fa-sort inc-sort"></i></th>
                                        <th data-sort="shiftName">Shift<i class="fas fa-sort inc-sort"></i></th>
                                        <th data-sort="incentiveDate">Date<i class="fas fa-sort inc-sort"></i></th>
                                        <th data-sort="amount" class="inc-num">Amount<i class="fas fa-sort inc-sort"></i></th>
                                        <th style="width: 84px;" data-perm="edit"></th>
                                    </tr>
                                </thead>
                                <tbody id="list-body"></tbody>
                                <tfoot id="list-foot"></tfoot>
                            </table>
                        </div>
                        <div class="inc-pager" id="list-pager"></div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- ================= Import modal ================= -->
    <div class="modal fade inc-modal" id="importModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
        <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable" style="max-width: 1320px;">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-file-excel me-2"></i>Import Incentives from Excel
                        <small id="import-subtitle">Step 1 of 2 &mdash; choose the file</small>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <!-- step 1: file -->
                    <div id="import-step1">
                        <input type="file" id="import-file" accept=".xlsx,.xls,.csv" class="d-none" />
                        <div class="inc-drop" id="import-drop">
                            <div class="inc-drop__icon"><i class="fas fa-cloud-upload-alt"></i></div>
                            <div class="inc-drop__title">Drop the Excel file here, or click to choose</div>
                            <div class="inc-drop__hint">.xlsx, .xls or .csv &middot; first sheet is read &middot; first row must be the column names</div>
                        </div>
                        <div class="inc-cols">
                            <div class="inc-col"><b>EmpId <span class="inc-req">*</span></b><span>The employee's proximity number</span></div>
                            <div class="inc-col"><b>Date <span class="inc-req">*</span></b><span>Excel date, or dd/MM/yyyy or yyyy-MM-dd</span></div>
                            <div class="inc-col"><b>Amount <span class="inc-req">*</span></b><span>Incentive amount, more than 0</span></div>
                            <div class="inc-col"><b>Remarks</b><span>Optional note</span></div>
                        </div>
                        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mt-3">
                            <span class="inc-sub"><i class="fas fa-info-circle"></i> One incentive per employee per date. If the employee already has one on that date, the amount is replaced.</span>
                            <button type="button" class="inc-btn inc-btn-light" onclick="INC.downloadTemplate()"><i class="fas fa-file-download"></i> Download template</button>
                        </div>
                    </div>

                    <!-- step 2: preview -->
                    <div id="import-step2" class="inc-hidden">
                        <div class="inc-file"><i class="fas fa-file-excel"></i><span>File: <b id="import-fileName"></b></span>
                            <a href="javascript:void(0)" class="ms-2" onclick="INC.importBack()"><i class="fas fa-exchange-alt"></i> choose another file</a></div>
                        <div class="inc-sum" id="import-sum">
                            <div class="inc-sum__item is-active" data-filter="">
                                <div class="inc-sum__value" id="sum-total">0</div><div class="inc-sum__label"><span class="inc-dot" style="background:#4f6df5"></span>Rows in file</div>
                            </div>
                            <div class="inc-sum__item" data-filter="New">
                                <div class="inc-sum__value" id="sum-new">0</div><div class="inc-sum__label"><span class="inc-dot" style="background:#17a06b"></span>New</div>
                            </div>
                            <div class="inc-sum__item" data-filter="Update">
                                <div class="inc-sum__value" id="sum-update">0</div><div class="inc-sum__label"><span class="inc-dot" style="background:#d48806"></span>Will replace saved amount</div>
                            </div>
                            <div class="inc-sum__item" data-filter="Error">
                                <div class="inc-sum__value" id="sum-error">0</div><div class="inc-sum__label"><span class="inc-dot" style="background:#cf1322"></span>Errors (skipped)</div>
                            </div>
                            <div class="inc-sum__item is-static">
                                <div class="inc-sum__value" id="sum-amount">0.00</div><div class="inc-sum__label"><i class="fas fa-coins text-success"></i>Amount to save</div>
                            </div>
                        </div>
                        <div class="inc-toolbar mb-2">
                            <div class="inc-search">
                                <i class="fas fa-search"></i>
                                <input type="text" id="import-search" class="form-control" placeholder="Search the preview..." autocomplete="off" />
                            </div>
                        </div>
                        <div class="inc-preview-wrap">
                            <table class="inc-table">
                                <thead>
                                    <tr>
                                        <th>SL</th>
                                        <th>Status</th>
                                        <th>Name</th>
                                        <th>EmpId</th>
                                        <th>Department</th>
                                        <th>Designation</th>
                                        <th>Unit</th>
                                        <th>Group</th>
                                        <th>Shift</th>
                                        <th>Date</th>
                                        <th class="inc-num">Amount</th>
                                        <th>Note</th>
                                    </tr>
                                </thead>
                                <tbody id="import-body"></tbody>
                            </table>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="inc-btn inc-btn-light me-auto inc-hidden" id="import-errBtn" onclick="INC.downloadErrors()"><i class="fas fa-file-download"></i> Download error rows</button>
                    <button type="button" class="inc-btn inc-btn-light" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="inc-btn inc-btn-success inc-hidden" id="import-saveBtn" onclick="INC.importSave()"><i class="fas fa-save"></i> <span id="import-saveText">Save</span></button>
                </div>
            </div>
        </div>
    </div>

    <!-- ================= Single add / edit modal ================= -->
    <div class="modal fade inc-modal" id="singleModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-hand-holding-usd me-2"></i><span id="single-title">Add Incentive</span></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" id="single-id" />
                    <input type="hidden" id="single-empId" />
                    <div class="mb-3" id="single-pickerWrap">
                        <label class="form-label">Employee <span class="required-star">*</span></label>
                        <div class="inc-picker">
                            <div class="inc-search">
                                <i class="fas fa-search"></i>
                                <input type="text" id="single-empSearch" class="form-control" placeholder="Type name, EmpId (proximity no) or card no..." autocomplete="off" />
                            </div>
                            <div class="inc-picker__list" id="single-empList"></div>
                        </div>
                    </div>
                    <div class="mb-3" id="single-empCard"></div>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">Date <span class="required-star">*</span></label>
                            <input type="date" id="single-date" class="form-control" />
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Amount <span class="required-star">*</span></label>
                            <div class="inc-input-amount">
                                <span>&#2547;</span>
                                <input type="number" id="single-amount" class="form-control" min="0" step="0.01" placeholder="0.00" />
                            </div>
                        </div>
                        <div class="col-12">
                            <label class="form-label">Remarks</label>
                            <input type="text" id="single-remarks" class="form-control" maxlength="500" placeholder="Optional" />
                        </div>
                    </div>
                    <div class="inc-sub mt-3 inc-hidden" id="single-audit"></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="inc-btn inc-btn-light" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="inc-btn inc-btn-primary" id="single-saveBtn" onclick="INC.saveSingle()"><i class="fas fa-save"></i> Save</button>
                </div>
            </div>
        </div>
    </div>

    <!-- ================= Bulk update modal ================= -->
    <div class="modal fade inc-modal" id="bulkModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-edit me-2"></i>Bulk Update
                        <small id="bulk-subtitle"></small>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <p class="inc-sub mb-3">Tick what to change. Only the ticked fields are changed on every selected record.</p>
                    <div class="inc-field-toggle" id="bu-amountWrap">
                        <div class="form-check form-switch">
                            <input class="form-check-input" type="checkbox" role="switch" id="bu-amountOn" />
                            <label class="form-check-label" for="bu-amountOn">Set amount</label>
                        </div>
                        <div class="inc-field-body inc-hidden">
                            <div class="inc-input-amount">
                                <span>&#2547;</span>
                                <input type="number" id="bu-amount" class="form-control" min="0" step="0.01" placeholder="New amount for all selected" />
                            </div>
                        </div>
                    </div>
                    <div class="inc-field-toggle" id="bu-dateWrap">
                        <div class="form-check form-switch">
                            <input class="form-check-input" type="checkbox" role="switch" id="bu-dateOn" />
                            <label class="form-check-label" for="bu-dateOn">Set date</label>
                        </div>
                        <div class="inc-field-body inc-hidden">
                            <input type="date" id="bu-date" class="form-control" />
                        </div>
                    </div>
                    <div class="inc-field-toggle" id="bu-remarksWrap">
                        <div class="form-check form-switch">
                            <input class="form-check-input" type="checkbox" role="switch" id="bu-remarksOn" />
                            <label class="form-check-label" for="bu-remarksOn">Set remarks</label>
                        </div>
                        <div class="inc-field-body inc-hidden">
                            <input type="text" id="bu-remarks" class="form-control" maxlength="500" placeholder="Leave empty to clear the remarks" />
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="inc-btn inc-btn-light" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="inc-btn inc-btn-primary" id="bu-saveBtn" onclick="INC.saveBulkUpdate()"><i class="fas fa-save"></i> Update</button>
                </div>
            </div>
        </div>
    </div>

    <script>
        var rootUrl = '<%= Session["__RootUrl__"]%>';
        var CompanyID = '<%= Session["__GetCompanyId__"]%>';
        var token = '<%= Session["__UserToken__"] %>';

        var INC = (function () {
            var API = rootUrl + '/api/Incentive';
            var AVATAR_COLORS = ['#4f6df5', '#17a06b', '#d48806', '#8e5cf7', '#139fa1', '#e8590c', '#c2255c', '#2f9e44'];
            var MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

            var perm = { canView: false, canAdd: false, canUpdate: false, canDelete: false };
            var items = [];                 // list from the API
            var selected = new Set();       // ids
            var page = 1, pageSize = 20;
            var sort = { key: 'incentiveDate', dir: -1 };

            var employees = null;           // single-entry picker (loaded on first use)
            var importRows = [], preview = [], previewFilter = '', importFileName = '';

            // ---------- helpers ----------
            function esc(s) {
                return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
                    return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
                });
            }

            function send(method, url, body) {
                return new Promise(function (resolve, reject) {
                    $.ajax({
                        url: url, type: method, dataType: 'json', contentType: 'application/json',
                        headers: { 'Authorization': 'Bearer ' + token },
                        data: body ? JSON.stringify(body) : undefined,
                        success: resolve,
                        error: function (xhr) {
                            var msg = xhr.status === 401 ? 'Your session has expired. Please log in again.' : 'Something went wrong.';
                            try { msg = JSON.parse(xhr.responseText).message || msg; } catch (e) { }
                            reject(msg);
                        }
                    });
                });
            }

            function toast(icon, text) {
                Swal.fire({ icon: icon, title: icon === 'success' ? 'Done' : 'Warning', text: text, timer: icon === 'success' ? 1800 : undefined, showConfirmButton: icon !== 'success' });
            }

            function modal(id) { return bootstrap.Modal.getOrCreateInstance(document.getElementById(id)); }

            function money(n) {
                return Number(n || 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
            }

            function pad(n) { return (n < 10 ? '0' : '') + n; }
            function iso(d) { return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()); }

            // "2026-11-25" -> "25-Nov-2026"
            function fmtDate(s) {
                if (!s) return '';
                var p = String(s).slice(0, 10).split('-');
                if (p.length !== 3) return s;
                return p[2] + '-' + MONTHS[parseInt(p[1], 10) - 1] + '-' + p[0];
            }

            function fmtStamp(s) {
                if (!s) return '';
                var d = new Date(String(s).slice(0, 19) + 'Z');   // stored in UTC
                return isNaN(d) ? '' : d.toLocaleString('en-GB', { day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' });
            }

            function initials(name) {
                var p = String(name || '?').trim().split(/\s+/);
                return ((p[0] || '?')[0] + (p.length > 1 ? p[p.length - 1][0] : '')).toUpperCase();
            }

            function avatar(e) {
                var color = AVATAR_COLORS[String(e.empId || '').split('').reduce(function (s, ch) { return s + ch.charCodeAt(0); }, 0) % AVATAR_COLORS.length];
                return '<div class="inc-avatar" style="background:' + color + '">' + esc(initials(e.empName)) + '</div>';
            }

            function prox(v) {
                return v ? '<span class="inc-prox"><i class="fas fa-id-badge"></i>' + esc(v) + '</span>' : '<span class="inc-sub">-</span>';
            }

            function txt(v) { return v ? esc(v) : '<span class="inc-sub">-</span>'; }

            // ---------- permissions ----------
            function applyPermissions() {
                $('[data-perm="add"]').toggleClass('inc-hidden', !perm.canAdd);
                $('[data-perm="update"]').toggleClass('inc-hidden', !perm.canUpdate);
                $('[data-perm="delete"]').toggleClass('inc-hidden', !perm.canDelete);
                $('[data-perm="edit"]').toggleClass('inc-hidden', !perm.canUpdate && !perm.canDelete);
                $('#hero-actions').removeClass('inc-hidden');
            }

            // ---------- load ----------
            function init() {
                send('GET', API + '/permissions').then(function (res) {
                    perm = (res && res.data) || perm;
                    $('#inc-loading').addClass('inc-hidden');
                    if (!perm.canView) { $('#inc-noaccess').removeClass('inc-hidden'); return; }
                    $('#inc-main').removeClass('inc-hidden');
                    applyPermissions();
                    bindEvents();
                    setPeriod('this-month');
                    reload();
                }).catch(function (msg) {
                    $('#inc-loading .asset-card__body').html('<i class="fas fa-exclamation-triangle text-warning me-2"></i>' + esc(msg));
                });
            }

            function setPeriod(p) {
                var now = new Date(), from = '', to = '';
                if (p === 'this-month') { from = iso(new Date(now.getFullYear(), now.getMonth(), 1)); to = iso(new Date(now.getFullYear(), now.getMonth() + 1, 0)); }
                else if (p === 'last-month') { from = iso(new Date(now.getFullYear(), now.getMonth() - 1, 1)); to = iso(new Date(now.getFullYear(), now.getMonth(), 0)); }
                else if (p === 'this-year') { from = now.getFullYear() + '-01-01'; to = now.getFullYear() + '-12-31'; }
                if (p !== 'custom') { $('#f-from').val(from); $('#f-to').val(to); }
                $('#f-period').val(p);
            }

            function reload() {
                var q = '?companyId=' + encodeURIComponent(CompanyID);
                if ($('#f-from').val()) q += '&fromDate=' + $('#f-from').val();
                if ($('#f-to').val()) q += '&toDate=' + $('#f-to').val();
                $('#list-body').html('<tr><td colspan="11" class="text-center text-muted py-4"><div class="spinner-border spinner-border-sm me-2"></div>Loading...</td></tr>');
                return send('GET', API + '/list' + q).then(function (res) {
                    items = (res && res.data) || [];
                    var ids = new Set(items.map(function (x) { return x.id; }));
                    selected.forEach(function (id) { if (!ids.has(id)) selected.delete(id); });
                    render();
                }).catch(function (msg) {
                    items = [];
                    render();
                    toast('warning', msg);
                });
            }

            // ---------- list ----------
            function searchText(x) {
                return [x.empName, x.empProximityNo, x.empCardNo, x.empId, x.dptName, x.dsgName, x.unitName, x.groupName, x.shiftName,
                    x.incentiveDate, fmtDate(x.incentiveDate), x.amount, money(x.amount), x.remarks, x.createdByName, x.updatedByName].join(' ').toLowerCase();
            }

            function filtered() {
                var words = $('#f-search').val().trim().toLowerCase().split(/\s+/).filter(Boolean);
                var list = !words.length ? items.slice() : items.filter(function (x) {
                    var t = searchText(x);
                    return words.every(function (w) { return t.indexOf(w) >= 0; });
                });
                var k = sort.key, d = sort.dir;
                list.sort(function (a, b) {
                    var va = a[k], vb = b[k];
                    if (k === 'amount') return (va - vb) * d;
                    va = String(va || ''); vb = String(vb || '');
                    var c = va.localeCompare(vb, undefined, { numeric: true, sensitivity: 'base' });
                    if (c === 0 && k !== 'empName') c = String(a.empName || '').localeCompare(String(b.empName || ''));
                    return c * d;
                });
                return list;
            }

            function render() {
                var list = filtered();
                renderStats(list);

                var pages = Math.max(1, Math.ceil(list.length / pageSize));
                if (page > pages) page = pages;
                var start = (page - 1) * pageSize;
                var rows = list.slice(start, start + pageSize);
                var showActions = perm.canUpdate || perm.canDelete;

                if (!rows.length) {
                    $('#list-body').html('<tr><td colspan="11"><div class="asset-empty"><i class="fas fa-inbox"></i>' +
                        (items.length ? 'Nothing matches the search.' : 'No incentive in this period.' + (perm.canAdd ? ' Import an Excel file or add one.' : '')) + '</div></td></tr>');
                    $('#list-foot').html('');
                } else {
                    $('#list-body').html(rows.map(function (x, i) {
                        var sel = selected.has(x.id);
                        return '<tr class="' + (sel ? 'is-selected' : '') + '" data-id="' + x.id + '">' +
                            '<td><div class="inc-sl-cell"><input type="checkbox" class="form-check-input row-chk" ' + (sel ? 'checked' : '') + ' /><span class="inc-sl">' + (start + i + 1) + '</span></div></td>' +
                            '<td><div class="inc-emp">' + avatar(x) + '<div><div class="inc-emp__name">' + esc(x.empName || x.empId) + '</div>' +
                            '<div class="inc-emp__meta">' + esc(x.empCardNo || x.empId) + '</div></div></div></td>' +
                            '<td>' + prox(x.empProximityNo) + '</td>' +
                            '<td>' + txt(x.dptName) + '</td>' +
                            '<td>' + txt(x.dsgName) + '</td>' +
                            '<td>' + txt(x.unitName) + '</td>' +
                            '<td>' + (x.groupName ? '<span class="inc-pill">' + esc(x.groupName) + '</span>' : '<span class="inc-sub">-</span>') + '</td>' +
                            '<td>' + txt(x.shiftName) + '</td>' +
                            '<td><span class="inc-date">' + esc(fmtDate(x.incentiveDate)) + '</span></td>' +
                            '<td class="inc-num"><span class="inc-amount">' + money(x.amount) + '</span>' +
                            (x.remarks ? '<div class="inc-sub" title="' + esc(x.remarks) + '"><i class="far fa-comment-dots"></i> ' + esc(x.remarks.length > 28 ? x.remarks.slice(0, 28) + '...' : x.remarks) + '</div>' : '') + '</td>' +
                            (showActions ? '<td><div class="inc-actions">' +
                                (perm.canUpdate ? '<button type="button" class="inc-icon-btn row-edit" title="Edit"><i class="fas fa-pen"></i></button>' : '') +
                                (perm.canDelete ? '<button type="button" class="inc-icon-btn is-danger row-del" title="Delete"><i class="fas fa-trash-alt"></i></button>' : '') +
                                '</div></td>' : '') +
                            '</tr>';
                    }).join(''));
                    var total = list.reduce(function (s, x) { return s + Number(x.amount || 0); }, 0);
                    $('#list-foot').html('<tr><td colspan="9" class="text-end">Total (' + list.length + ' record' + (list.length === 1 ? '' : 's') + ')</td>' +
                        '<td class="inc-num">' + money(total) + '</td>' + (showActions ? '<td></td>' : '') + '</tr>');
                }

                var allOn = list.length > 0 && list.every(function (x) { return selected.has(x.id); });
                var someOn = list.some(function (x) { return selected.has(x.id); });
                $('#chk-all').prop('checked', allOn).prop('indeterminate', someOn && !allOn);

                $('.inc-table thead th[data-sort]').each(function () {
                    var on = $(this).data('sort') === sort.key;
                    $(this).toggleClass('is-sorted', on).find('.inc-sort')
                        .attr('class', 'fas inc-sort ' + (on ? (sort.dir > 0 ? 'fa-sort-up' : 'fa-sort-down') : 'fa-sort'));
                });

                renderPager(list.length, pages);
                renderBulk();
            }

            function renderStats(list) {
                var total = list.reduce(function (s, x) { return s + Number(x.amount || 0); }, 0);
                var emps = new Set(list.map(function (x) { return x.empId; })).size;
                $('#stat-records').text(list.length);
                $('#stat-emps').text(emps);
                $('#stat-amount').text(money(total));
                $('#stat-avg').text(money(emps ? total / emps : 0));
                var f = $('#f-from').val(), t = $('#f-to').val();
                $('#list-scope').text(f || t ? (f ? fmtDate(f) : 'start') + ' to ' + (t ? fmtDate(t) : 'today') : 'All dates');
            }

            function renderPager(total, pages) {
                if (!total) { $('#list-pager').html(''); return; }
                var from = (page - 1) * pageSize + 1, to = Math.min(total, page * pageSize);
                var btns = [];
                btns.push('<button type="button" data-p="' + (page - 1) + '" ' + (page === 1 ? 'disabled' : '') + '><i class="fas fa-chevron-left"></i></button>');
                for (var p = 1; p <= pages; p++) {
                    if (p === 1 || p === pages || Math.abs(p - page) <= 1) {
                        btns.push('<button type="button" data-p="' + p + '" class="' + (p === page ? 'is-current' : '') + '">' + p + '</button>');
                    } else if (Math.abs(p - page) === 2) {
                        btns.push('<button type="button" disabled>&hellip;</button>');
                    }
                }
                btns.push('<button type="button" data-p="' + (page + 1) + '" ' + (page === pages ? 'disabled' : '') + '><i class="fas fa-chevron-right"></i></button>');
                var sizes = [20, 50, 100, 500].map(function (n) { return '<option value="' + n + '"' + (n === pageSize ? ' selected' : '') + '>' + n + '</option>'; }).join('');
                $('#list-pager').html('<div class="inc-pager__left"><span>Showing ' + from + '&ndash;' + to + ' of ' + total + '</span>' +
                    '<select class="form-select" id="page-size">' + sizes + '</select><span>per page</span></div>' +
                    '<div class="inc-pager__btns">' + btns.join('') + '</div>');
            }

            function renderBulk() {
                var sum = items.reduce(function (s, x) { return s + (selected.has(x.id) ? Number(x.amount || 0) : 0); }, 0);
                $('#bulk-count').text(selected.size);
                $('#bulk-amount').text(selected.size ? '(' + money(sum) + ')' : '');
                $('#bulk-bar').toggleClass('inc-hidden', selected.size === 0 || (!perm.canUpdate && !perm.canDelete));
            }

            function clearSelection() { selected.clear(); render(); }

            function exportList() {
                var list = filtered();
                if (!list.length) { toast('warning', 'There is nothing to export.'); return; }
                var data = list.map(function (x, i) {
                    return {
                        'SL': i + 1, 'Name': x.empName || '', 'EmpId': x.empProximityNo || '', 'Card No': x.empCardNo || '',
                        'Department': x.dptName || '', 'Designation': x.dsgName || '', 'Unit': x.unitName || '', 'Group': x.groupName || '',
                        'Shift': x.shiftName || '', 'Date': fmtDate(x.incentiveDate), 'Amount': Number(x.amount || 0), 'Remarks': x.remarks || '',
                        'Created By': x.createdByName || '', 'Created At': fmtStamp(x.createdAt), 'Updated By': x.updatedByName || '', 'Updated At': fmtStamp(x.updatedAt)
                    };
                });
                var ws = XLSX.utils.json_to_sheet(data);
                ws['!cols'] = [{ wch: 5 }, { wch: 26 }, { wch: 12 }, { wch: 12 }, { wch: 20 }, { wch: 20 }, { wch: 14 }, { wch: 12 }, { wch: 14 }, { wch: 13 }, { wch: 12 }, { wch: 24 }, { wch: 16 }, { wch: 20 }, { wch: 16 }, { wch: 20 }];
                var wb = XLSX.utils.book_new();
                XLSX.utils.book_append_sheet(wb, ws, 'Incentives');
                XLSX.writeFile(wb, 'Incentives_' + ($('#f-from').val() || 'all') + '_' + ($('#f-to').val() || 'all') + '.xlsx');
            }

            // ---------- Excel template ----------
            function downloadTemplate() {
                var today = iso(new Date());
                var ws = XLSX.utils.aoa_to_sheet([
                    ['EmpId', 'Date', 'Amount', 'Remarks'],
                    ['1001', today, 500, 'Production target'],
                    ['1002', today, 750, '']
                ]);
                ws['!cols'] = [{ wch: 14 }, { wch: 14 }, { wch: 12 }, { wch: 30 }];
                var wb = XLSX.utils.book_new();
                XLSX.utils.book_append_sheet(wb, ws, 'Incentive');
                XLSX.writeFile(wb, 'Incentive_Import_Template.xlsx');
            }

            // ---------- import ----------
            function openImport() {
                importBack();
                modal('importModal').show();
            }

            function importBack() {
                importRows = []; preview = []; previewFilter = '';
                $('#import-file').val('');
                $('#import-step1').removeClass('inc-hidden');
                $('#import-step2').addClass('inc-hidden');
                $('#import-saveBtn, #import-errBtn').addClass('inc-hidden');
                $('#import-subtitle').text('Step 1 of 2 — choose the file');
            }

            // header name -> field. Accepts "EmpId", "Emp ID", "Proximity No", "Date", "Amount", "Remarks"...
            function headerField(h) {
                var k = String(h || '').toLowerCase().replace(/[^a-z]/g, '');
                if (['empid', 'employeeid', 'proximity', 'proximityno', 'proximitynumber', 'proxno', 'proximityid'].indexOf(k) >= 0) return 'prox';
                if (['date', 'incentivedate', 'entrydate'].indexOf(k) >= 0) return 'date';
                if (['amount', 'incentive', 'incentiveamount', 'amounttk', 'tk', 'taka'].indexOf(k) >= 0) return 'amount';
                if (['remarks', 'remark', 'note', 'notes', 'comment', 'comments'].indexOf(k) >= 0) return 'remarks';
                return null;
            }

            function cellDate(v) {
                if (v === null || v === undefined || v === '') return '';
                if (typeof v === 'number') {
                    var d = XLSX.SSF.parse_date_code(v);
                    return d ? d.y + '-' + pad(d.m) + '-' + pad(d.d) : String(v);
                }
                if (v instanceof Date) return iso(v);
                return String(v).trim();
            }

            function readFile(file) {
                if (!file) return;
                if (!/\.(xlsx|xls|csv)$/i.test(file.name)) { toast('warning', 'Choose an Excel file (.xlsx, .xls or .csv).'); return; }
                importFileName = file.name;
                var reader = new FileReader();
                reader.onload = function (ev) {
                    var aoa;
                    try {
                        var wb = XLSX.read(new Uint8Array(ev.target.result), { type: 'array' });
                        var ws = wb.Sheets[wb.SheetNames[0]];
                        aoa = XLSX.utils.sheet_to_json(ws, { header: 1, raw: true, defval: '', blankrows: false });
                    } catch (e) {
                        toast('warning', 'The file could not be read. Make sure it is a valid Excel file.');
                        return;
                    }
                    if (!aoa || aoa.length < 2) { toast('warning', 'The file has no data rows.'); return; }

                    var cols = {};
                    aoa[0].forEach(function (h, i) { var f = headerField(h); if (f && cols[f] === undefined) cols[f] = i; });
                    var missing = ['prox', 'date', 'amount'].filter(function (f) { return cols[f] === undefined; })
                        .map(function (f) { return { prox: 'EmpId', date: 'Date', amount: 'Amount' }[f]; });
                    if (missing.length) {
                        toast('warning', 'Column(s) not found in the first row: ' + missing.join(', ') + '. Download the template to see the format.');
                        return;
                    }

                    importRows = [];
                    for (var r = 1; r < aoa.length; r++) {
                        var row = aoa[r];
                        var p = String(row[cols.prox] == null ? '' : row[cols.prox]).trim();
                        var d = cellDate(row[cols.date]);
                        var a = String(row[cols.amount] == null ? '' : row[cols.amount]).trim();
                        var m = cols.remarks !== undefined ? String(row[cols.remarks] == null ? '' : row[cols.remarks]).trim() : '';
                        if (!p && !d && !a) continue;   // empty line
                        importRows.push({ rowNo: r + 1, proximityNo: p, date: d, amount: a, remarks: m });
                    }
                    if (!importRows.length) { toast('warning', 'The file has no data rows.'); return; }
                    runPreview();
                };
                reader.readAsArrayBuffer(file);
            }

            function runPreview() {
                $('#import-drop .inc-drop__title').html('<span class="spinner-border spinner-border-sm me-2"></span>Checking ' + importRows.length + ' row(s)...');
                send('POST', API + '/import/preview', { companyId: CompanyID, rows: importRows })
                    .then(function (res) {
                        var d = res.data || {};
                        preview = d.rows || [];
                        previewFilter = '';
                        $('#import-fileName').text(importFileName);
                        $('#sum-total').text(d.total || 0);
                        $('#sum-new').text(d.newCount || 0);
                        $('#sum-update').text(d.updateCount || 0);
                        $('#sum-error').text(d.errorCount || 0);
                        $('#sum-amount').text(money(d.totalAmount));
                        var ok = (d.newCount || 0) + (d.updateCount || 0);
                        $('#import-saveText').text(ok ? 'Save ' + ok + ' row' + (ok === 1 ? '' : 's') : 'Nothing to save');
                        $('#import-saveBtn').removeClass('inc-hidden').prop('disabled', !ok);
                        $('#import-errBtn').toggleClass('inc-hidden', !d.errorCount);
                        $('#import-search').val('');
                        $('#import-step1').addClass('inc-hidden');
                        $('#import-step2').removeClass('inc-hidden');
                        $('#import-subtitle').text('Step 2 of 2 — check the rows, then save');
                        renderPreview();
                    })
                    .catch(function (msg) { toast('warning', msg); })
                    .then(function () { $('#import-drop .inc-drop__title').text('Drop the Excel file here, or click to choose'); });
            }

            function renderPreview() {
                var words = ($('#import-search').val() || '').trim().toLowerCase().split(/\s+/).filter(Boolean);
                var list = preview.filter(function (r) {
                    if (previewFilter && r.status !== previewFilter) return false;
                    if (!words.length) return true;
                    var t = [r.empName, r.proximityInput, r.empProximityNo, r.empCardNo, r.dptName, r.dsgName, r.unitName, r.groupName, r.shiftName,
                        r.incentiveDate, fmtDate(r.incentiveDate), r.amount, r.message, r.status].join(' ').toLowerCase();
                    return words.every(function (w) { return t.indexOf(w) >= 0; });
                });
                $('#import-sum .inc-sum__item[data-filter]').each(function () { $(this).toggleClass('is-active', $(this).data('filter') === previewFilter); });

                if (!list.length) {
                    $('#import-body').html('<tr><td colspan="12"><div class="asset-empty py-4"><i class="fas fa-inbox"></i>No rows.</div></td></tr>');
                    return;
                }
                $('#import-body').html(list.map(function (r, i) {
                    var st = r.status === 'New' ? '<span class="inc-status inc-status-new">New</span>'
                        : r.status === 'Update' ? '<span class="inc-status inc-status-update">Update</span>'
                        : '<span class="inc-status inc-status-error">Error</span>';
                    var matched = !!r.empId;
                    return '<tr class="' + (r.status === 'Error' ? 'is-error' : '') + '">' +
                        '<td><span class="inc-sl">' + (i + 1) + '</span><div class="inc-sub">row ' + r.rowNo + '</div></td>' +
                        '<td>' + st + '</td>' +
                        '<td>' + (matched ? '<div class="inc-emp">' + avatar(r) + '<div><div class="inc-emp__name">' + esc(r.empName || r.empId) + '</div><div class="inc-emp__meta">' + esc(r.empCardNo || r.empId) + '</div></div></div>' : '<span class="inc-sub">Not matched</span>') + '</td>' +
                        '<td>' + prox(matched ? r.empProximityNo : r.proximityInput) + '</td>' +
                        '<td>' + txt(r.dptName) + '</td>' +
                        '<td>' + txt(r.dsgName) + '</td>' +
                        '<td>' + txt(r.unitName) + '</td>' +
                        '<td>' + (r.groupName ? '<span class="inc-pill">' + esc(r.groupName) + '</span>' : '<span class="inc-sub">-</span>') + '</td>' +
                        '<td>' + txt(r.shiftName) + '</td>' +
                        '<td><span class="inc-date">' + (r.incentiveDate ? esc(fmtDate(r.incentiveDate)) : '<span class="inc-sub">-</span>') + '</span></td>' +
                        '<td class="inc-num">' + (r.oldAmount != null ? '<span class="inc-amount--old">' + money(r.oldAmount) + '</span>' : '') +
                        (r.amount != null ? '<span class="inc-amount">' + money(r.amount) + '</span>' : '<span class="inc-sub">-</span>') + '</td>' +
                        '<td>' + (r.message ? '<div class="inc-msg' + (r.status === 'Update' ? ' is-warn' : '') + '">' + esc(r.message) + '</div>' : (r.remarks ? '<span class="inc-sub">' + esc(r.remarks) + '</span>' : '')) + '</td>' +
                        '</tr>';
                }).join(''));
            }

            function importSave() {
                var ok = preview.filter(function (r) { return r.status !== 'Error'; }).length;
                var errs = preview.length - ok;
                var upd = preview.filter(function (r) { return r.status === 'Update'; }).length;
                Swal.fire({
                    title: 'Save ' + ok + ' incentive(s)?',
                    html: (upd ? '<b>' + upd + '</b> saved amount(s) will be replaced.<br/>' : '') + (errs ? '<b>' + errs + '</b> row(s) with errors will be skipped.' : ''),
                    icon: 'question', showCancelButton: true, confirmButtonText: 'Yes, save'
                }).then(function (r) {
                    if (!r.isConfirmed) return;
                    var $b = $('#import-saveBtn').prop('disabled', true);
                    send('POST', API + '/import/save', { companyId: CompanyID, rows: importRows })
                        .then(function (res) {
                            modal('importModal').hide();
                            toast('success', res.message);
                            reload();
                        })
                        .catch(function (msg) { toast('warning', msg); })
                        .then(function () { $b.prop('disabled', false); });
                });
            }

            function downloadErrors() {
                var errs = preview.filter(function (r) { return r.status === 'Error'; });
                if (!errs.length) return;
                var src = {};
                importRows.forEach(function (r) { src[r.rowNo] = r; });
                var data = errs.map(function (r) {
                    var s = src[r.rowNo] || {};
                    return { 'Row': r.rowNo, 'EmpId': s.proximityNo || '', 'Date': s.date || '', 'Amount': s.amount || '', 'Remarks': s.remarks || '', 'Error': r.message || '' };
                });
                var ws = XLSX.utils.json_to_sheet(data);
                ws['!cols'] = [{ wch: 6 }, { wch: 14 }, { wch: 14 }, { wch: 12 }, { wch: 24 }, { wch: 60 }];
                var wb = XLSX.utils.book_new();
                XLSX.utils.book_append_sheet(wb, ws, 'Errors');
                XLSX.writeFile(wb, 'Incentive_Import_Errors.xlsx');
            }

            // ---------- single add / edit ----------
            function loadEmployees() {
                if (employees) return Promise.resolve(employees);
                return send('GET', API + '/employees?companyId=' + encodeURIComponent(CompanyID)).then(function (res) {
                    employees = (res && res.data) || [];
                    return employees;
                });
            }

            function empCard(e) {
                if (!e) return '<div class="inc-empcard inc-empcard--empty"><i class="fas fa-user-plus fa-lg d-block mb-2"></i>Search and pick an employee</div>';
                function f(label, v) { return '<div><small>' + label + '</small>' + (v ? esc(v) : '-') + '</div>'; }
                return '<div class="inc-empcard"><div class="inc-empcard__top">' + avatar(e) +
                    '<div><div class="inc-emp__name">' + esc(e.empName || e.empId) + '</div><div class="inc-emp__meta">Card ' + esc(e.empCardNo || '-') + '</div></div>' +
                    '<div class="ms-auto">' + prox(e.empProximityNo) + '</div></div>' +
                    '<div class="inc-empcard__grid">' + f('Department', e.dptName) + f('Designation', e.dsgName) + f('Unit', e.unitName) + f('Group', e.groupName) + f('Shift', e.shiftName) + '</div></div>';
            }

            function openSingle(item) {
                var editing = !!item;
                $('#single-id').val(editing ? item.id : '');
                $('#single-empId').val(editing ? item.empId : '');
                $('#single-title').text(editing ? 'Edit Incentive' : 'Add Incentive');
                $('#single-pickerWrap').toggleClass('inc-hidden', editing);
                $('#single-empSearch').val('');
                $('#single-empList').removeClass('is-shown');
                $('#single-empCard').html(empCard(editing ? item : null));
                $('#single-date').val(editing ? String(item.incentiveDate).slice(0, 10) : iso(new Date()));
                $('#single-amount').val(editing ? item.amount : '');
                $('#single-remarks').val(editing ? (item.remarks || '') : '');
                var audit = '';
                if (editing) {
                    audit = '<i class="fas fa-history"></i> Created ' + esc(fmtStamp(item.createdAt)) + (item.createdByName ? ' by ' + esc(item.createdByName) : '');
                    if (item.updatedAt) audit += ' &middot; Updated ' + esc(fmtStamp(item.updatedAt)) + (item.updatedByName ? ' by ' + esc(item.updatedByName) : '');
                }
                $('#single-audit').html(audit).toggleClass('inc-hidden', !editing);
                modal('singleModal').show();
                if (!editing) {
                    loadEmployees().catch(function (msg) { toast('warning', msg); });
                    setTimeout(function () { $('#single-empSearch').trigger('focus'); }, 350);
                }
            }

            function renderPicker() {
                if (!employees) { $('#single-empList').html('<div class="inc-picker__empty"><span class="spinner-border spinner-border-sm me-2"></span>Loading employees...</div>').addClass('is-shown'); return; }
                var words = $('#single-empSearch').val().trim().toLowerCase().split(/\s+/).filter(Boolean);
                var list = employees.filter(function (e) {
                    if (!words.length) return true;
                    var t = [e.empName, e.empProximityNo, e.empCardNo, e.empId, e.dptName, e.dsgName].join(' ').toLowerCase();
                    return words.every(function (w) { return t.indexOf(w) >= 0; });
                }).slice(0, 50);
                $('#single-empList').html(list.length ? list.map(function (e, i) {
                    return '<div class="inc-picker__opt' + (i === 0 ? ' is-hover' : '') + '" data-id="' + esc(e.empId) + '">' + avatar(e) +
                        '<div class="flex-grow-1"><div class="inc-emp__name">' + esc(e.empName || e.empId) + '</div><div class="inc-emp__meta">' + esc(e.empCardNo || '') + (e.dptName ? ' &middot; ' + esc(e.dptName) : '') + (e.dsgName ? ' &middot; ' + esc(e.dsgName) : '') + '</div></div>' +
                        prox(e.empProximityNo) + '</div>';
                }).join('') : '<div class="inc-picker__empty">No active employee found</div>').addClass('is-shown');
            }

            function pickEmployee(empId) {
                var e = (employees || []).find(function (x) { return x.empId === empId; });
                if (!e) return;
                $('#single-empId').val(e.empId);
                $('#single-empSearch').val((e.empName || '') + ' (' + (e.empProximityNo || e.empCardNo || e.empId) + ')');
                $('#single-empList').removeClass('is-shown');
                $('#single-empCard').html(empCard(e));
                $('#single-amount').trigger('focus');
            }

            function saveSingle() {
                var id = $('#single-id').val();
                var body = {
                    companyId: CompanyID,
                    empId: $('#single-empId').val(),
                    incentiveDate: $('#single-date').val() || null,
                    amount: $('#single-amount').val() === '' ? null : parseFloat($('#single-amount').val()),
                    remarks: $('#single-remarks').val()
                };
                if (!id && !body.empId) { toast('warning', 'Select an employee.'); return; }
                if (!body.incentiveDate) { toast('warning', 'Date is required.'); return; }
                if (!(body.amount > 0)) { toast('warning', 'Amount must be more than 0.'); return; }

                var $b = $('#single-saveBtn').prop('disabled', true);
                (id ? send('PUT', API + '/update/' + id, body) : send('POST', API + '/create', body))
                    .then(function (res) {
                        modal('singleModal').hide();
                        toast('success', res.message);
                        reload();
                    })
                    .catch(function (msg) { toast('warning', msg); })
                    .then(function () { $b.prop('disabled', false); });
            }

            function deleteIds(ids, what) {
                Swal.fire({
                    title: 'Delete ' + what + '?', text: 'This cannot be undone.',
                    icon: 'warning', showCancelButton: true, confirmButtonColor: '#d33', confirmButtonText: 'Yes, delete'
                }).then(function (r) {
                    if (!r.isConfirmed) return;
                    send('POST', API + '/delete', { companyId: CompanyID, ids: ids })
                        .then(function (res) {
                            ids.forEach(function (id) { selected.delete(id); });
                            toast('success', res.message);
                            reload();
                        })
                        .catch(function (msg) { toast('warning', msg); });
                });
            }

            // ---------- bulk ----------
            function bulkDelete() {
                var ids = Array.from(selected);
                if (ids.length) deleteIds(ids, ids.length + ' selected incentive(s)');
            }

            function openBulkUpdate() {
                if (!selected.size) return;
                var sum = items.reduce(function (s, x) { return s + (selected.has(x.id) ? Number(x.amount || 0) : 0); }, 0);
                $('#bulk-subtitle').text(selected.size + ' record(s) selected · current total ' + money(sum));
                ['amount', 'date', 'remarks'].forEach(function (f) {
                    $('#bu-' + f + 'On').prop('checked', false);
                    $('#bu-' + f).val('');
                    $('#bu-' + f + 'Wrap').removeClass('is-on').find('.inc-field-body').addClass('inc-hidden');
                });
                modal('bulkModal').show();
            }

            function saveBulkUpdate() {
                var body = { companyId: CompanyID, ids: Array.from(selected) };
                var any = false;
                if ($('#bu-amountOn').is(':checked')) {
                    var a = parseFloat($('#bu-amount').val());
                    if (!(a > 0)) { toast('warning', 'Amount must be more than 0.'); return; }
                    body.amount = a; any = true;
                }
                if ($('#bu-dateOn').is(':checked')) {
                    if (!$('#bu-date').val()) { toast('warning', 'Pick the new date.'); return; }
                    body.incentiveDate = $('#bu-date').val(); any = true;
                }
                if ($('#bu-remarksOn').is(':checked')) { body.remarks = $('#bu-remarks').val(); any = true; }
                if (!any) { toast('warning', 'Tick at least one field to change.'); return; }

                var $b = $('#bu-saveBtn').prop('disabled', true);
                send('PUT', API + '/bulk-update', body)
                    .then(function (res) {
                        modal('bulkModal').hide();
                        toast('success', res.message);
                        reload();
                    })
                    .catch(function (msg) { toast('warning', msg); })
                    .then(function () { $b.prop('disabled', false); });
            }

            // ---------- events ----------
            function bindEvents() {
                var searchTimer;
                $('#f-search').on('input', function () {
                    clearTimeout(searchTimer);
                    searchTimer = setTimeout(function () { page = 1; render(); }, 150);
                });
                $('#f-period').on('change', function () { setPeriod(this.value); page = 1; reload(); });
                $('#f-from, #f-to').on('change', function () { $('#f-period').val('custom'); page = 1; reload(); });

                $('.inc-table thead').on('click', 'th[data-sort]', function () {
                    var k = $(this).data('sort');
                    sort = { key: k, dir: sort.key === k ? -sort.dir : (k === 'incentiveDate' || k === 'amount' ? -1 : 1) };
                    render();
                });

                $('#chk-all').on('change', function () {
                    var on = this.checked;
                    filtered().forEach(function (x) { if (on) selected.add(x.id); else selected.delete(x.id); });
                    render();
                });
                $('#list-body').on('change', '.row-chk', function () {
                    var id = parseInt($(this).closest('tr').data('id'), 10);
                    if (this.checked) selected.add(id); else selected.delete(id);
                    $(this).closest('tr').toggleClass('is-selected', this.checked);
                    var list = filtered();
                    var allOn = list.length > 0 && list.every(function (x) { return selected.has(x.id); });
                    var someOn = list.some(function (x) { return selected.has(x.id); });
                    $('#chk-all').prop('checked', allOn).prop('indeterminate', someOn && !allOn);
                    renderBulk();
                });
                $('#list-body').on('click', '.row-edit', function () {
                    var id = parseInt($(this).closest('tr').data('id'), 10);
                    var it = items.find(function (x) { return x.id === id; });
                    if (it) openSingle(it);
                });
                $('#list-body').on('click', '.row-del', function () {
                    var id = parseInt($(this).closest('tr').data('id'), 10);
                    var it = items.find(function (x) { return x.id === id; });
                    if (it) deleteIds([id], 'the incentive of ' + (it.empName || it.empId) + ' on ' + fmtDate(it.incentiveDate));
                });
                $('#list-pager').on('click', 'button[data-p]', function () {
                    page = parseInt($(this).data('p'), 10);
                    render();
                });
                $('#list-pager').on('change', '#page-size', function () { pageSize = parseInt(this.value, 10); page = 1; render(); });

                // import: drop zone + file input
                var drop = document.getElementById('import-drop');
                drop.addEventListener('click', function () { $('#import-file').trigger('click'); });
                drop.addEventListener('dragover', function (e) { e.preventDefault(); drop.classList.add('is-over'); });
                drop.addEventListener('dragleave', function () { drop.classList.remove('is-over'); });
                drop.addEventListener('drop', function (e) {
                    e.preventDefault(); drop.classList.remove('is-over');
                    if (e.dataTransfer.files && e.dataTransfer.files[0]) readFile(e.dataTransfer.files[0]);
                });
                $('#import-file').on('change', function () { readFile(this.files[0]); });
                $('#import-sum').on('click', '.inc-sum__item[data-filter]', function () { previewFilter = $(this).data('filter') || ''; renderPreview(); });
                $('#import-search').on('input', renderPreview);

                // single: employee picker
                $('#single-empSearch').on('focus', function () {
                    if ($('#single-empId').val()) return;   // already picked: typing changes it
                    loadEmployees().then(renderPicker).catch(function () { });
                    renderPicker();
                });
                $('#single-empSearch').on('input', function () {
                    // typing again means a new search: drop the employee picked before
                    if ($('#single-empId').val()) { $('#single-empId').val(''); $('#single-empCard').html(empCard(null)); }
                    loadEmployees().then(renderPicker).catch(function () { });
                    renderPicker();
                });
                $('#single-empSearch').on('keydown', function (e) {
                    var $opts = $('#single-empList .inc-picker__opt');
                    if (!$opts.length) return;
                    var i = $opts.index($opts.filter('.is-hover'));
                    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
                        e.preventDefault();
                        i = e.key === 'ArrowDown' ? Math.min($opts.length - 1, i + 1) : Math.max(0, i - 1);
                        $opts.removeClass('is-hover').eq(i).addClass('is-hover')[0].scrollIntoView({ block: 'nearest' });
                    } else if (e.key === 'Enter') {
                        e.preventDefault();
                        pickEmployee(String($opts.eq(Math.max(0, i)).data('id')));
                    } else if (e.key === 'Escape') {
                        $('#single-empList').removeClass('is-shown');
                    }
                });
                $('#single-empList').on('mousedown', '.inc-picker__opt', function (e) { e.preventDefault(); pickEmployee(String($(this).data('id'))); });
                $('#single-empSearch').on('blur', function () { setTimeout(function () { $('#single-empList').removeClass('is-shown'); }, 150); });
                $('#single-amount, #single-remarks, #single-date').on('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); saveSingle(); } });

                // bulk update toggles
                $('#bulkModal').on('change', '.inc-field-toggle .form-check-input', function () {
                    var $w = $(this).closest('.inc-field-toggle').toggleClass('is-on', this.checked);
                    $w.find('.inc-field-body').toggleClass('inc-hidden', !this.checked);
                    if (this.checked) $w.find('.inc-field-body .form-control').trigger('focus');
                });

                // keep the form from posting back when Enter is pressed in a field
                $('#inc-main, .inc-modal').on('keydown', 'input', function (e) { if (e.key === 'Enter') e.preventDefault(); });
            }

            return {
                init: init, openImport: openImport, importBack: importBack, importSave: importSave, downloadErrors: downloadErrors,
                downloadTemplate: downloadTemplate, openSingle: function () { openSingle(null); }, saveSingle: saveSingle,
                openBulkUpdate: openBulkUpdate, saveBulkUpdate: saveBulkUpdate, bulkDelete: bulkDelete,
                clearSelection: clearSelection, exportList: exportList
            };
        })();

        // Bootstrap, jQuery and SweetAlert are loaded at the end of the master page
        window.addEventListener('load', INC.init);
    </script>
</asp:Content>
