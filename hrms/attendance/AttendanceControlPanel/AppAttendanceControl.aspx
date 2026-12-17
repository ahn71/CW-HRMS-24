<%@ Page Title="App Attendance Control" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="AppAttendanceControl.aspx.cs" Inherits="SigmaERP.hrms.attendance.AttendanceControlPanel.AppAttendanceControl" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* ---------- App Attendance Control (acp-) - builds on style/asset.css ---------- */
        .acp-hidden { display: none !important; }

        .acp-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 14px; margin-bottom: 20px; }
        .acp-stat { background: #fff; border: 1px solid var(--asset-border); border-radius: 14px; padding: 16px 18px; display: flex; align-items: center; gap: 14px; cursor: pointer; transition: transform .15s, box-shadow .15s, border-color .15s; }
        .acp-stat:hover { transform: translateY(-2px); box-shadow: 0 10px 24px -14px rgba(31, 36, 48, .35); }
        .acp-stat.is-active { border-color: var(--asset-primary); box-shadow: 0 0 0 3px rgba(79, 109, 245, .12); }
        .acp-stat__icon { width: 44px; height: 44px; min-width: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 18px; }
        .acp-stat__value { font-size: 22px; font-weight: 700; color: var(--asset-ink); line-height: 1.1; }
        .acp-stat__label { font-size: 12.5px; color: var(--asset-muted); margin-top: 2px; }
        .acp-ic-blue { background: rgba(79, 109, 245, .12); color: #4f6df5; }
        .acp-ic-green { background: rgba(32, 178, 120, .13); color: #17a06b; }
        .acp-ic-amber { background: rgba(245, 158, 11, .14); color: #d48806; }
        .acp-ic-grey { background: rgba(123, 131, 148, .14); color: #69707f; }
        .acp-ic-teal { background: rgba(34, 193, 195, .14); color: #139fa1; }

        .acp-toolbar { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; }
        .acp-toolbar .form-control, .acp-toolbar .form-select { height: 40px; border-radius: 10px; font-size: 13.5px; }
        .acp-search { position: relative; flex: 1 1 240px; min-width: 200px; }
        .acp-search > i { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: var(--asset-muted); z-index: 2; pointer-events: none; font-size: 13px; }
        /* the theme's .form-control padding would otherwise put the text under the icon */
        .asset-page .acp-search > input.form-control { padding-left: 38px !important; }

        /* searchable dropdown (department filter) - always opens downward.
           Do NOT use the class "is-open": hrms/style.css has a global .is-open:after full-screen
           overlay (z-index 9998) that blocks every click on the page. */
        .acp-dd { position: relative; flex: 0 1 220px; min-width: 170px; }
        .acp-dd__btn { width: 100%; height: 40px; border: 1px solid #dee2e6; border-radius: 10px; background: #fff; padding: 0 34px 0 13px; font-size: 13.5px; color: var(--asset-ink); text-align: left; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; position: relative; cursor: pointer; }
        .acp-dd__btn::after { content: "\f107"; font-family: "Font Awesome 5 Free", "Font Awesome 6 Free", FontAwesome; font-weight: 900; position: absolute; right: 13px; top: 50%; transform: translateY(-50%); color: var(--asset-muted); transition: transform .15s; }
        .acp-dd.acp-dd--open .acp-dd__btn { border-color: var(--asset-primary); box-shadow: 0 0 0 3px rgba(79, 109, 245, .12); }
        .acp-dd.acp-dd--open .acp-dd__btn::after { transform: translateY(-50%) rotate(180deg); }
        /* the menu is moved to <body> and placed under the button with position:fixed,
           because .asset-card has overflow:hidden and would cut it off */
        .acp-dd__menu { display: none; position: fixed; width: max-content; max-width: 320px; background: #fff; border: 1px solid var(--asset-border, #e7eaf3); border-radius: 12px; box-shadow: 0 16px 34px -14px rgba(31, 36, 48, .35); z-index: 2000; padding: 8px; }
        .acp-dd__menu.is-shown { display: block; }
        .acp-dd__menu .acp-search { min-width: 0; margin-bottom: 6px; }
        .acp-dd__menu .acp-search input.form-control { height: 36px; border-radius: 9px; font-size: 13px; }
        .acp-dd__list { max-height: 260px; overflow-y: auto; }
        .acp-dd__opt { padding: 8px 10px; border-radius: 8px; font-size: 13.5px; cursor: pointer; display: flex; justify-content: space-between; gap: 12px; color: var(--asset-ink); }
        .acp-dd__opt:hover, .acp-dd__opt.is-hover { background: var(--asset-bg-soft); }
        .acp-dd__opt.is-selected { color: var(--asset-primary); font-weight: 600; }
        .acp-dd__opt small { color: var(--asset-muted); font-weight: 400; }
        .acp-dd__empty { padding: 10px; font-size: 13px; color: var(--asset-muted); text-align: center; }
        .acp-toolbar .form-select { flex: 0 1 190px; min-width: 150px; }

        .acp-bulk { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; background: linear-gradient(90deg, rgba(79, 109, 245, .09), rgba(34, 193, 195, .07)); border: 1px solid rgba(79, 109, 245, .25); border-radius: 12px; padding: 10px 14px; margin-bottom: 14px; }
        .acp-bulk__count { font-weight: 600; color: var(--asset-ink); margin-right: auto; }
        .acp-btn { display: inline-flex; align-items: center; gap: 7px; border: 1px solid transparent; border-radius: 10px; padding: 8px 14px; font-size: 13px; font-weight: 600; cursor: pointer; transition: filter .15s, background .15s; white-space: nowrap; }
        .acp-btn:disabled { opacity: .55; cursor: not-allowed; }
        .acp-btn-primary { background: var(--asset-primary); color: #fff; }
        .acp-btn-primary:hover { filter: brightness(1.07); }
        .acp-btn-success { background: #17a06b; color: #fff; }
        .acp-btn-warning { background: #fff7e6; color: #b26b00; border-color: #ffd591; }
        .acp-btn-danger { background: #fff1f0; color: #cf1322; border-color: #ffa39e; }
        .acp-btn-light { background: #fff; color: var(--asset-ink); border-color: var(--asset-border); }
        .acp-btn-light:hover { background: var(--asset-bg-soft); }

        .acp-table-wrap { overflow-x: auto; }
        table.acp-table { width: 100%; border-collapse: separate; border-spacing: 0; font-size: 13.5px; }
        .acp-table thead th { background: var(--asset-bg-soft); color: var(--asset-muted); font-weight: 600; font-size: 12px; text-transform: uppercase; letter-spacing: .03em; padding: 11px 12px; border-bottom: 1px solid var(--asset-border); white-space: nowrap; }
        .acp-table thead th:first-child { border-top-left-radius: 10px; }
        .acp-table thead th:last-child { border-top-right-radius: 10px; }
        .acp-table tbody td { padding: 12px; border-bottom: 1px solid var(--asset-border); vertical-align: middle; color: var(--asset-ink); }
        .acp-table tbody tr:hover td { background: #fafbff; }
        .acp-table tbody tr.is-selected td { background: rgba(79, 109, 245, .06); }
        .acp-table .form-check-input { width: 17px; height: 17px; cursor: pointer; margin: 0; }
        .acp-emp { display: flex; align-items: center; gap: 11px; min-width: 200px; }
        .acp-avatar { width: 36px; height: 36px; min-width: 36px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: 13px; color: #fff; }
        .acp-emp__name { font-weight: 600; line-height: 1.2; }
        .acp-emp__meta { font-size: 12px; color: var(--asset-muted); }
        .acp-sub { font-size: 12px; color: var(--asset-muted); }
        .acp-prox { display: inline-flex; align-items: center; gap: 6px; padding: 3px 9px; border-radius: 8px; background: var(--asset-bg-soft); border: 1px solid var(--asset-border); font-family: Consolas, "Courier New", monospace; font-size: 12.5px; color: var(--asset-ink); white-space: nowrap; }
        .acp-prox i { color: var(--asset-muted); font-size: 11px; }
        .acp-chips { display: flex; flex-wrap: wrap; gap: 5px; max-width: 340px; }
        .acp-chip { display: inline-flex; align-items: center; gap: 5px; padding: 3px 9px; border-radius: 20px; font-size: 12px; background: rgba(79, 109, 245, .09); color: #3c53d6; white-space: nowrap; }
        .acp-chip.is-off { background: #f2f3f5; color: #8c8c8c; text-decoration: line-through; }
        .acp-status { display: inline-flex; align-items: center; gap: 6px; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; white-space: nowrap; }
        .acp-status::before { content: ""; width: 7px; height: 7px; border-radius: 50%; background: currentColor; }
        .acp-status-on { background: rgba(32, 178, 120, .12); color: #17a06b; }
        .acp-status-off { background: rgba(245, 158, 11, .13); color: #c27c00; }
        .acp-status-none { background: #f2f3f5; color: #8c8c8c; }
        .acp-icon-btn { width: 32px; height: 32px; border-radius: 9px; border: 1px solid var(--asset-border); background: #fff; color: var(--asset-primary); display: inline-flex; align-items: center; justify-content: center; cursor: pointer; }
        .acp-icon-btn:hover { background: var(--asset-bg-soft); }
        .acp-icon-btn.is-danger { color: #cf1322; }

        .acp-pager { display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 10px; padding-top: 14px; font-size: 13px; color: var(--asset-muted); }
        .acp-pager__btns { display: flex; gap: 4px; flex-wrap: wrap; }
        .acp-pager__btns button { min-width: 34px; height: 34px; border-radius: 9px; border: 1px solid var(--asset-border); background: #fff; color: var(--asset-ink); font-size: 13px; }
        .acp-pager__btns button.is-current { background: var(--asset-primary); border-color: var(--asset-primary); color: #fff; }
        .acp-pager__btns button:disabled { opacity: .45; }

        /* ---------- Areas ---------- */
        .acp-map { width: 100%; height: 460px; border-radius: 14px; border: 1px solid var(--asset-border); z-index: 1; }
        .acp-map--sm { height: 330px; }
        .acp-map-hint { font-size: 12.5px; color: var(--asset-muted); margin-top: 8px; display: flex; gap: 6px; align-items: center; }
        .acp-radius { display: flex; align-items: center; gap: 12px; }
        .acp-radius input[type=range] { flex: 1; accent-color: var(--asset-primary); }
        .acp-radius input[type=number] { width: 110px; }
        .acp-coords { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
        .acp-area-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(270px, 1fr)); gap: 14px; }
        .acp-area { border: 1px solid var(--asset-border); border-radius: 14px; padding: 15px 16px; background: #fff; display: flex; flex-direction: column; gap: 8px; transition: box-shadow .15s, border-color .15s; }
        .acp-area:hover { box-shadow: 0 10px 22px -16px rgba(31, 36, 48, .45); border-color: #d5dbf0; }
        .acp-area.is-editing { border-color: var(--asset-primary); box-shadow: 0 0 0 3px rgba(79, 109, 245, .12); }
        .acp-area__top { display: flex; justify-content: space-between; align-items: flex-start; gap: 8px; }
        .acp-area__name { font-weight: 700; color: var(--asset-ink); font-size: 14.5px; display: flex; gap: 8px; align-items: center; }
        .acp-area__name i { color: var(--asset-primary); }
        .acp-area__addr { font-size: 12.5px; color: var(--asset-muted); min-height: 18px; }
        .acp-area__facts { display: flex; flex-wrap: wrap; gap: 12px; font-size: 12.5px; color: #4a5160; }
        .acp-area__facts span { display: inline-flex; gap: 5px; align-items: center; }
        .acp-area__actions { display: flex; gap: 6px; margin-top: auto; padding-top: 6px; border-top: 1px dashed var(--asset-border); }

        .acp-pin { width: 26px; height: 26px; border-radius: 50% 50% 50% 0; background: var(--asset-primary, #4f6df5); transform: rotate(-45deg); border: 3px solid #fff; box-shadow: 0 3px 8px rgba(0, 0, 0, .35); }
        .acp-pin-wrap { background: none; border: none; }

        /* ---------- Assign modal ---------- */
        /* the modal sits outside .asset-page, so it needs the theme colours itself
           (without them the Save button had no background: white text on white) */
        .acp-modal {
            --asset-primary: #4f6df5; --asset-primary-dark: #3c53d6; --asset-accent: #22c1c3;
            --asset-ink: #1f2430; --asset-muted: #7b8394; --asset-bg-soft: #f4f6fb;
            --asset-border: #e7eaf3; --asset-radius: 16px;
        }
        .acp-modal .modal-content { border-radius: 16px; border: none; overflow: hidden; }
        .acp-modal .modal-header { background: linear-gradient(120deg, #4f6df5, #6d5ff7 60%, #22c1c3); color: #fff; border: none; padding: 18px 22px; }
        .acp-modal .modal-header .btn-close { filter: invert(1) grayscale(1) brightness(2); }
        .acp-modal .modal-title { font-weight: 700; font-size: 17px; }
        .acp-modal .modal-body { padding: 20px 22px; }
        .acp-modal .modal-footer { border-top: 1px solid var(--asset-border); padding: 14px 22px; }
        .acp-picked { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 16px; }
        .acp-picked .acp-chip { background: var(--asset-bg-soft); color: var(--asset-ink); }
        .acp-switch-card { display: flex; justify-content: space-between; align-items: center; gap: 12px; border: 1px solid var(--asset-border); border-radius: 12px; padding: 12px 14px; margin-bottom: 14px; }
        .acp-switch-card .form-check-input { width: 44px; height: 23px; cursor: pointer; }
        .acp-mode { display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 14px; }
        .acp-mode label { flex: 1 1 200px; border: 1px solid var(--asset-border); border-radius: 12px; padding: 10px 12px; cursor: pointer; display: flex; gap: 10px; align-items: flex-start; font-size: 13px; }
        .acp-mode label:has(input:checked) { border-color: var(--asset-primary); background: rgba(79, 109, 245, .05); }
        .acp-mode small { display: block; color: var(--asset-muted); }
        .acp-area-pick { border: 1px solid var(--asset-border); border-radius: 12px; max-height: 330px; overflow-y: auto; }
        .acp-area-pick__item { display: flex; gap: 11px; align-items: flex-start; padding: 10px 13px; border-bottom: 1px solid var(--asset-border); cursor: pointer; }
        .acp-area-pick__item:last-child { border-bottom: none; }
        .acp-area-pick__item:hover { background: #fafbff; }
        .acp-area-pick__item.is-checked { background: rgba(79, 109, 245, .06); }
        .acp-area-pick__item .form-check-input { margin-top: 3px; width: 17px; height: 17px; }
        .acp-area-pick__name { font-weight: 600; font-size: 13.5px; }
        .acp-area-pick__meta { font-size: 12px; color: var(--asset-muted); }
        .acp-label { font-size: 12.5px; font-weight: 600; color: var(--asset-muted); text-transform: uppercase; letter-spacing: .03em; margin-bottom: 8px; display: flex; justify-content: space-between; align-items: center; }

        .acp-noaccess { text-align: center; padding: 70px 20px; color: var(--asset-muted); }
        .acp-noaccess i { font-size: 46px; color: #c5cbe0; display: block; margin-bottom: 14px; }

        @media (max-width: 767px) {
            .acp-map { height: 330px; }
            .acp-toolbar .form-select { flex: 1 1 140px; }
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="asset-page mt-1">
        <div class="container-fluid">

            <div class="asset-hero">
                <div class="asset-hero__row">
                    <div class="asset-hero__left">
                        <div class="asset-hero__icon"><i class="fas fa-map-marked-alt"></i></div>
                        <div>
                            <h4 class="asset-hero__title">App Attendance Control</h4>
                            <p class="asset-hero__subtitle">Choose who can use the mobile app, and the areas they must be inside to check in / check out</p>
                        </div>
                    </div>
                </div>
            </div>

            <div id="acp-loading" class="asset-card">
                <div class="asset-card__body text-center py-5 text-muted">
                    <div class="spinner-border spinner-border-sm me-2"></div> Loading...
                </div>
            </div>

            <div id="acp-noaccess" class="asset-card acp-hidden">
                <div class="acp-noaccess">
                    <i class="fas fa-lock"></i>
                    <h5>You do not have permission to view this page</h5>
                    <p>Ask your administrator for the <b>App Attendance Control</b> permission.</p>
                </div>
            </div>

            <div id="acp-main" class="acp-hidden">

                <!-- stats (click to filter) -->
                <div class="acp-stats">
                    <div class="acp-stat" data-status="">
                        <div class="acp-stat__icon acp-ic-blue"><i class="fas fa-users"></i></div>
                        <div><div class="acp-stat__value" id="stat-total">0</div><div class="acp-stat__label">Employees</div></div>
                    </div>
                    <div class="acp-stat" data-status="enabled">
                        <div class="acp-stat__icon acp-ic-green"><i class="fas fa-mobile-alt"></i></div>
                        <div><div class="acp-stat__value" id="stat-enabled">0</div><div class="acp-stat__label">App enabled</div></div>
                    </div>
                    <div class="acp-stat" data-status="disabled">
                        <div class="acp-stat__icon acp-ic-amber"><i class="fas fa-pause-circle"></i></div>
                        <div><div class="acp-stat__value" id="stat-disabled">0</div><div class="acp-stat__label">Disabled</div></div>
                    </div>
                    <div class="acp-stat" data-status="notset">
                        <div class="acp-stat__icon acp-ic-grey"><i class="fas fa-user-slash"></i></div>
                        <div><div class="acp-stat__value" id="stat-notset">0</div><div class="acp-stat__label">Not set up</div></div>
                    </div>
                    <div class="acp-stat" data-tab="areas">
                        <div class="acp-stat__icon acp-ic-teal"><i class="fas fa-draw-polygon"></i></div>
                        <div><div class="acp-stat__value" id="stat-areas">0</div><div class="acp-stat__label">Active areas</div></div>
                    </div>
                </div>

                <ul class="nav asset-tabs" role="tablist">
                    <li class="nav-item" role="presentation">
                        <button class="nav-link active" id="tab-emp-btn" data-bs-toggle="tab" data-bs-target="#tab-emp" type="button" role="tab">
                            <i class="fas fa-user-check"></i> Employees &amp; Access
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link" id="tab-areas-btn" data-bs-toggle="tab" data-bs-target="#tab-areas" type="button" role="tab">
                            <i class="fas fa-map-marker-alt"></i> Attendance Areas
                        </button>
                    </li>
                </ul>

                <div class="tab-content">

                    <!-- ================= Employees ================= -->
                    <div class="tab-pane fade show active" id="tab-emp" role="tabpanel">
                        <div class="asset-card">
                            <div class="asset-card__header">
                                <h6><i class="fas fa-user-check"></i> Employees</h6>
                                <span class="acp-sub" id="emp-scope"></span>
                            </div>
                            <div class="asset-card__body">
                                <div class="acp-toolbar mb-3">
                                    <div class="acp-search">
                                        <i class="fas fa-search"></i>
                                        <input type="text" id="f-search" class="form-control" placeholder="Search name, card no, proximity no..." />
                                    </div>
                                    <div class="acp-dd" id="dept-dd">
                                        <input type="hidden" id="f-dept" value="" />
                                        <button type="button" class="acp-dd__btn" id="dept-dd-btn">All departments</button>
                                        <div class="acp-dd__menu asset-page" id="dept-dd-menu">
                                            <div class="acp-search">
                                                <i class="fas fa-search"></i>
                                                <input type="text" id="dept-dd-search" class="form-control" placeholder="Search department..." autocomplete="off" />
                                            </div>
                                            <div class="acp-dd__list" id="dept-dd-list"></div>
                                        </div>
                                    </div>
                                    <select id="f-status" class="form-select">
                                        <option value="">All status</option>
                                        <option value="enabled">App enabled</option>
                                        <option value="disabled">Disabled</option>
                                        <option value="notset">Not set up</option>
                                    </select>
                                    <select id="f-area" class="form-select"><option value="">All areas</option></select>
                                </div>

                                <div class="acp-sub mb-2" id="bulk-hint" data-perm="assign">
                                    <i class="fas fa-info-circle text-primary"></i>
                                    Tick employees in the list to <b>Set areas &amp; access</b>, <b>Enable</b> or <b>Disable</b> them together,
                                    or click <i class="fas fa-pen"></i> on a row for one employee.
                                </div>

                                <div class="acp-bulk acp-hidden" id="bulk-bar">
                                    <span class="acp-bulk__count"><i class="fas fa-check-square text-primary"></i> <span id="bulk-count">0</span> selected</span>
                                    <button type="button" class="acp-btn acp-btn-primary" data-perm="assign" onclick="ACP.openAssign()"><i class="fas fa-map-pin"></i> Set areas &amp; access</button>
                                    <button type="button" class="acp-btn acp-btn-success" data-perm="update" onclick="ACP.bulkEnable(true)"><i class="fas fa-toggle-on"></i> Enable</button>
                                    <button type="button" class="acp-btn acp-btn-warning" data-perm="update" onclick="ACP.bulkEnable(false)"><i class="fas fa-toggle-off"></i> Disable</button>
                                    <button type="button" class="acp-btn acp-btn-danger" data-perm="delete" onclick="ACP.bulkRemove()"><i class="fas fa-user-times"></i> Remove setup</button>
                                    <button type="button" class="acp-btn acp-btn-light" onclick="ACP.clearSelection()"><i class="fas fa-times"></i> Clear</button>
                                </div>

                                <div class="acp-table-wrap">
                                    <table class="acp-table">
                                        <thead>
                                            <tr>
                                                <th style="width: 40px;"><input type="checkbox" class="form-check-input" id="chk-all" title="Select all in this list" /></th>
                                                <th>Employee</th>
                                                <th>Proximity No</th>
                                                <th>Department</th>
                                                <th>App Attendance</th>
                                                <th>Allowed Areas</th>
                                                <th>Updated</th>
                                                <th style="width: 60px;" data-perm="assign"></th>
                                            </tr>
                                        </thead>
                                        <tbody id="emp-body"></tbody>
                                    </table>
                                </div>
                                <div class="acp-pager" id="emp-pager"></div>
                            </div>
                        </div>
                    </div>

                    <!-- ================= Areas ================= -->
                    <div class="tab-pane fade" id="tab-areas" role="tabpanel">
                        <div class="row g-3">
                            <div class="col-xl-4 col-lg-5" id="area-form-col">
                                <div class="asset-card h-100">
                                    <div class="asset-card__header">
                                        <h6><i class="fas fa-map-pin"></i> <span id="area-formTitle">Add Area</span></h6>
                                    </div>
                                    <div class="asset-card__body">
                                        <input type="hidden" id="area-id" />
                                        <div class="mb-3">
                                            <label class="form-label">Area Name <span class="required-star">*</span></label>
                                            <input type="text" id="area-name" class="form-control" maxlength="150" placeholder="e.g. Head Office, Factory Gate 2" />
                                        </div>
                                        <div class="mb-3">
                                            <label class="form-label">Address / Note</label>
                                            <input type="text" id="area-address" class="form-control" maxlength="500" placeholder="Optional" />
                                        </div>
                                        <div class="mb-3">
                                            <label class="form-label">Location <span class="required-star">*</span></label>
                                            <div class="acp-coords mb-2">
                                                <input type="number" step="0.0000001" id="area-lat" class="form-control" placeholder="Latitude" />
                                                <input type="number" step="0.0000001" id="area-lng" class="form-control" placeholder="Longitude" />
                                            </div>
                                            <div class="d-flex gap-2">
                                                <input type="text" id="area-paste" class="form-control" placeholder="Paste &quot;23.8103, 90.4125&quot; from Google Maps" />
                                                <button type="button" class="acp-btn acp-btn-light" onclick="ACP.useMyLocation()" title="Use my current location"><i class="fas fa-location-arrow"></i></button>
                                            </div>
                                            <div class="acp-sub mt-1">Or click on the map. Drag the pin to adjust.</div>
                                        </div>
                                        <div class="mb-3">
                                            <label class="form-label">Allowed Radius (meters) <span class="required-star">*</span></label>
                                            <div class="acp-radius">
                                                <input type="range" id="area-radius" min="10" max="2000" step="10" value="100" />
                                                <input type="number" id="area-radiusNum" class="form-control" min="10" max="50000" value="100" />
                                            </div>
                                            <div class="acp-sub mt-1">Attendance is accepted only within this distance of the pin.</div>
                                        </div>
                                        <div class="mb-3">
                                            <div class="form-check form-switch">
                                                <input class="form-check-input" type="checkbox" role="switch" id="area-active" checked />
                                                <label class="form-check-label" for="area-active">Active</label>
                                            </div>
                                        </div>
                                        <div class="d-flex gap-2 flex-wrap">
                                            <button type="button" class="acp-btn acp-btn-primary" id="area-saveBtn" onclick="ACP.saveArea()">
                                                <i class="fas fa-save"></i> <span id="area-saveText">Save Area</span>
                                            </button>
                                            <button type="button" class="acp-btn acp-btn-light" onclick="ACP.clearArea()"><i class="fas fa-undo"></i> Reset</button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="col" id="area-map-col">
                                <div class="asset-card h-100">
                                    <div class="asset-card__header">
                                        <h6><i class="fas fa-globe-asia"></i> Map</h6>
                                        <button type="button" class="acp-btn acp-btn-light" onclick="ACP.fitAll()"><i class="fas fa-expand"></i> Show all areas</button>
                                    </div>
                                    <div class="asset-card__body">
                                        <div id="area-map" class="acp-map"></div>
                                        <div class="acp-map-hint"><i class="fas fa-info-circle"></i> Blue circle = area being edited. Grey circles = other saved areas.</div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="asset-card mt-3">
                            <div class="asset-card__header">
                                <h6><i class="fas fa-list-ul"></i> Saved Areas</h6>
                                <div class="acp-search" style="max-width: 280px;">
                                    <i class="fas fa-search"></i>
                                    <input type="text" id="area-search" class="form-control" placeholder="Search areas..." />
                                </div>
                            </div>
                            <div class="asset-card__body">
                                <div class="acp-area-grid" id="area-grid"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- ================= Assign modal ================= -->
    <div class="modal fade acp-modal" id="assignModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-map-pin me-2"></i><span id="assign-title">Set areas &amp; access</span></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="acp-picked" id="assign-picked"></div>
                    <div class="row g-3">
                        <div class="col-lg-6">
                            <div class="acp-switch-card">
                                <div>
                                    <div class="fw-semibold">Allow mobile app</div>
                                    <div class="acp-sub">Off = the setup is kept but the employee cannot log in to the app.</div>
                                </div>
                                <div class="form-check form-switch m-0">
                                    <input class="form-check-input" type="checkbox" role="switch" id="assign-enabled" checked />
                                </div>
                            </div>

                            <div class="acp-mode" id="assign-modeWrap">
                                <label>
                                    <input type="radio" name="assign-mode" value="add" class="form-check-input mt-1" checked />
                                    <span>Add to their areas<small>Keep the areas they already have</small></span>
                                </label>
                                <label>
                                    <input type="radio" name="assign-mode" value="replace" class="form-check-input mt-1" />
                                    <span>Replace their areas<small>They get exactly the areas below</small></span>
                                </label>
                            </div>

                            <div class="acp-label">
                                <span>Allowed areas - optional (<span id="assign-areaCount">0</span> selected)</span>
                                <a href="javascript:void(0)" class="text-primary text-capitalize" onclick="ACP.goToAreas()">+ New area</a>
                            </div>
                            <div class="acp-search mb-2">
                                <i class="fas fa-search"></i>
                                <input type="text" id="assign-areaSearch" class="form-control" placeholder="Search areas..." />
                            </div>
                            <div class="acp-area-pick" id="assign-areas"></div>

                            <div class="mt-3">
                                <label class="form-label">Remarks</label>
                                <input type="text" id="assign-remarks" class="form-control" maxlength="500" placeholder="Optional" />
                            </div>
                        </div>
                        <div class="col-lg-6">
                            <div class="acp-label"><span>Selected areas on map</span></div>
                            <div id="assign-map" class="acp-map acp-map--sm"></div>
                            <div class="acp-map-hint"><i class="fas fa-info-circle"></i> The employee can check in / check out only inside one of these circles. With no area they can use the app, but cannot check in / check out.</div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="acp-btn acp-btn-light" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="acp-btn acp-btn-success" id="assign-saveBtn" onclick="ACP.saveAssign()" style="background:#17a06b;color:#fff;border-color:#17a06b;"><i class="fas fa-save"></i> Save</button>
                </div>
            </div>
        </div>
    </div>

    <script>
        var rootUrl = '<%= Session["__RootUrl__"]%>';
        var CompanyID = '<%= Session["__GetCompanyId__"]%>';
        var token = '<%= Session["__UserToken__"] %>';

        var ACP = (function () {
            var API = rootUrl + '/api/AttendanceControlPanel';
            var DEFAULT_CENTER = [23.8103, 90.4125];   // Dhaka, used when there are no areas yet
            var PAGE_SIZE = 20;
            var AVATAR_COLORS = ['#4f6df5', '#17a06b', '#d48806', '#8e5cf7', '#139fa1', '#e8590c', '#c2255c', '#2f9e44'];

            var perm = { canView: false, canAdd: false, canUpdate: false, canDelete: false };
            var employees = [], areas = [];
            var selected = new Set();
            var page = 1;
            var assignEmpIds = [], assignAreaIds = new Set();

            // maps (created when their tab / modal is first shown)
            var areaMap = null, areaLayer = null, editMarker = null, editCircle = null;
            var assignMap = null, assignLayer = null;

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

            function fmtDate(s) {
                if (!s) return '';
                // stored in UTC without a zone -> add Z so it shows in local time
                var d = new Date(String(s).slice(0, 19) + 'Z');
                if (isNaN(d)) return '';
                return d.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' });
            }

            function fmtRadius(m) { return m >= 1000 ? (m / 1000).toFixed(m % 1000 ? 1 : 0) + ' km' : m + ' m'; }

            function initials(name) {
                var p = String(name || '?').trim().split(/\s+/);
                return ((p[0] || '?')[0] + (p.length > 1 ? p[p.length - 1][0] : '')).toUpperCase();
            }

            function statusOf(e) { return e.isAppEnabled === true ? 'enabled' : e.isAppEnabled === false ? 'disabled' : 'notset'; }

            function canAssign() { return perm.canAdd || perm.canUpdate; }

            function tiles(map) {
                L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                    maxZoom: 19, attribution: '&copy; OpenStreetMap contributors'
                }).addTo(map);
            }

            function pinIcon() {
                return L.divIcon({ className: 'acp-pin-wrap', html: '<div class="acp-pin"></div>', iconSize: [26, 26], iconAnchor: [13, 26] });
            }

            // ---------- permissions ----------
            function applyPermissions() {
                $('[data-perm="assign"]').toggleClass('acp-hidden', !canAssign());
                $('[data-perm="update"]').toggleClass('acp-hidden', !perm.canUpdate);
                $('[data-perm="delete"]').toggleClass('acp-hidden', !perm.canDelete);
                // area form: only for users who can add or edit areas
                var canEditAreas = perm.canAdd || perm.canUpdate;
                $('#area-form-col').toggleClass('acp-hidden', !canEditAreas);
                if (!perm.canAdd) $('#area-formTitle').text('Edit Area');
            }

            // ---------- load ----------
            function init() {
                send('GET', API + '/permissions').then(function (res) {
                    perm = (res && res.data) || perm;
                    $('#acp-loading').addClass('acp-hidden');
                    if (!perm.canView) { $('#acp-noaccess').removeClass('acp-hidden'); return; }
                    $('#acp-main').removeClass('acp-hidden');
                    applyPermissions();
                    bindEvents();
                    reload();
                }).catch(function (msg) {
                    $('#acp-loading .asset-card__body').html('<i class="fas fa-exclamation-triangle text-warning me-2"></i>' + esc(msg));
                });
            }

            function reload() {
                return Promise.all([
                    send('GET', API + '/employees?companyId=' + encodeURIComponent(CompanyID)),
                    send('GET', API + '/area/list?companyId=' + encodeURIComponent(CompanyID))
                ]).then(function (r) {
                    employees = (r[0] && r[0].data) || [];
                    areas = (r[1] && r[1].data) || [];
                    // drop selections the user can no longer see
                    var ids = new Set(employees.map(function (e) { return e.empId; }));
                    selected.forEach(function (id) { if (!ids.has(id)) selected.delete(id); });
                    fillFilters();
                    renderStats();
                    renderEmployees();
                    renderAreas();
                }).catch(function (msg) { toast('warning', msg); });
            }

            function fillFilters() {
                // departments of the employees the user can see (so it follows the data access level)
                var depts = {};
                employees.forEach(function (e) {
                    if (!e.dptId) return;
                    if (!depts[e.dptId]) depts[e.dptId] = { id: e.dptId, name: e.dptName || e.dptId, count: 0 };
                    depts[e.dptId].count++;
                });
                deptOptions = Object.keys(depts).map(function (k) { return depts[k]; })
                    .sort(function (a, b) { return String(a.name).localeCompare(b.name); });
                if ($('#f-dept').val() && !depts[$('#f-dept').val()]) $('#f-dept').val('');
                renderDeptDD();

                var $a = $('#f-area'), av = $a.val();
                $a.html('<option value="">All areas</option><option value="none">No area</option>' + areas.map(function (a) {
                    return '<option value="' + a.areaId + '">' + esc(a.areaName) + (a.isActive ? '' : ' (inactive)') + '</option>';
                }).join(''));
                $a.val(av);

                $('#emp-scope').text(employees.length + ' active employee(s) in your access');
            }

            // ---------- department dropdown (searchable, opens downward) ----------
            var deptOptions = [];

            function renderDeptDD() {
                var cur = $('#f-dept').val();
                var q = ($('#dept-dd-search').val() || '').trim().toLowerCase();
                var sel = deptOptions.find(function (d) { return d.id === cur; });
                $('#dept-dd-btn').text(sel ? sel.name : 'All departments').attr('title', sel ? sel.name : '');

                var list = deptOptions.filter(function (d) { return !q || String(d.name).toLowerCase().indexOf(q) >= 0; });
                var html = q ? '' : '<div class="acp-dd__opt' + (cur ? '' : ' is-selected') + '" data-id=""><span>All departments</span><small>' + employees.length + '</small></div>';
                html += list.map(function (d) {
                    return '<div class="acp-dd__opt' + (d.id === cur ? ' is-selected' : '') + '" data-id="' + esc(d.id) + '"><span>' + esc(d.name) + '</span><small>' + d.count + '</small></div>';
                }).join('');
                $('#dept-dd-list').html(html || '<div class="acp-dd__empty">No department found</div>');
            }

            function placeDeptMenu() {
                var r = document.getElementById('dept-dd-btn').getBoundingClientRect();
                $('#dept-dd-menu').css({ top: (r.bottom + 6) + 'px', left: r.left + 'px', minWidth: r.width + 'px' });
            }

            function deptOpen() { return $('#dept-dd-menu').hasClass('is-shown'); }

            function openDeptDD(open) {
                $('#dept-dd').toggleClass('acp-dd--open', open);
                $('#dept-dd-menu').toggleClass('is-shown', open);
                if (open) {
                    $('#dept-dd-search').val('');
                    renderDeptDD();
                    placeDeptMenu();
                    setTimeout(function () { $('#dept-dd-search').trigger('focus'); }, 0);
                }
            }

            function pickDept(id) {
                $('#f-dept').val(id).trigger('change');
                openDeptDD(false);
                renderDeptDD();
            }

            function renderStats() {
                var c = { enabled: 0, disabled: 0, notset: 0 };
                employees.forEach(function (e) { c[statusOf(e)]++; });
                $('#stat-total').text(employees.length);
                $('#stat-enabled').text(c.enabled);
                $('#stat-disabled').text(c.disabled);
                $('#stat-notset').text(c.notset);
                $('#stat-areas').text(areas.filter(function (a) { return a.isActive; }).length);
                var st = $('#f-status').val();
                $('.acp-stat[data-status]').each(function () { $(this).toggleClass('is-active', $(this).data('status') === st); });
            }

            // ---------- employees ----------
            function filtered() {
                var q = $('#f-search').val().trim().toLowerCase();
                var dpt = $('#f-dept').val(), st = $('#f-status').val(), ar = $('#f-area').val();
                return employees.filter(function (e) {
                    if (dpt && e.dptId !== dpt) return false;
                    if (st && statusOf(e) !== st) return false;
                    if (ar === 'none' && e.areas.length) return false;
                    if (ar && ar !== 'none' && !e.areas.some(function (a) { return String(a.areaId) === ar; })) return false;
                    if (q && [e.empName, e.empCardNo, e.empId, e.empProximityNo, e.dsgName].join(' ').toLowerCase().indexOf(q) < 0) return false;
                    return true;
                });
            }

            function renderEmployees() {
                var list = filtered();
                var pages = Math.max(1, Math.ceil(list.length / PAGE_SIZE));
                if (page > pages) page = pages;
                var rows = list.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE);
                var showAction = canAssign();

                if (!rows.length) {
                    $('#emp-body').html('<tr><td colspan="8"><div class="asset-empty"><i class="fas fa-inbox"></i>No employees match the filters.</div></td></tr>');
                } else {
                    $('#emp-body').html(rows.map(function (e, i) {
                        var st = statusOf(e);
                        var badge = st === 'enabled' ? '<span class="acp-status acp-status-on">Enabled</span>'
                            : st === 'disabled' ? '<span class="acp-status acp-status-off">Disabled</span>'
                            : '<span class="acp-status acp-status-none">Not set up</span>';
                        var chips = e.areas.length
                            ? '<div class="acp-chips">' + e.areas.map(function (a) {
                                return '<span class="acp-chip' + (a.isActive ? '' : ' is-off') + '" title="' + (a.isActive ? '' : 'Inactive area') + '"><i class="fas fa-map-marker-alt"></i>' + esc(a.areaName) + '</span>';
                            }).join('') + '</div>'
                            : '<span class="acp-sub">&mdash;</span>';
                        // app enabled without an active area: everything works except check in / check out
                        if (st === 'enabled' && !e.areas.some(function (a) { return a.isActive; }))
                            chips = (e.areas.length ? chips : '') + '<span class="acp-sub"><i class="fas fa-exclamation-triangle text-warning"></i> No location: cannot check in / out</span>';
                        var color = AVATAR_COLORS[(e.empId || '').split('').reduce(function (s, ch) { return s + ch.charCodeAt(0); }, 0) % AVATAR_COLORS.length];
                        var sel = selected.has(e.empId);
                        return '<tr class="' + (sel ? 'is-selected' : '') + '" data-id="' + esc(e.empId) + '">' +
                            '<td><input type="checkbox" class="form-check-input row-chk" ' + (sel ? 'checked' : '') + ' /></td>' +
                            '<td><div class="acp-emp"><div class="acp-avatar" style="background:' + color + '">' + esc(initials(e.empName)) + '</div>' +
                            '<div><div class="acp-emp__name">' + esc(e.empName || '-') + '</div><div class="acp-emp__meta">' + esc(e.empCardNo || e.empId) + (e.dsgName ? ' &middot; ' + esc(e.dsgName) : '') + '</div></div></div></td>' +
                            '<td>' + (e.empProximityNo ? '<span class="acp-prox"><i class="fas fa-id-badge"></i>' + esc(e.empProximityNo) + '</span>' : '<span class="acp-sub">-</span>') + '</td>' +
                            '<td>' + esc(e.dptName || '-') + '</td>' +
                            '<td>' + badge + '</td>' +
                            '<td>' + chips + (e.remarks ? '<div class="acp-sub mt-1"><i class="far fa-comment-dots"></i> ' + esc(e.remarks) + '</div>' : '') + '</td>' +
                            '<td class="acp-sub">' + esc(fmtDate(e.updatedAt)) + '</td>' +
                            (showAction ? '<td><button type="button" class="acp-icon-btn edit-emp" title="Set areas & access"><i class="fas fa-pen"></i></button></td>' : '') +
                            '</tr>';
                    }).join(''));
                }

                var allOnList = list.length > 0 && list.every(function (e) { return selected.has(e.empId); });
                var someOnList = list.some(function (e) { return selected.has(e.empId); });
                $('#chk-all').prop('checked', allOnList).prop('indeterminate', someOnList && !allOnList);

                renderPager(list.length, pages);
                renderBulk();
            }

            function renderPager(total, pages) {
                if (!total) { $('#emp-pager').html(''); return; }
                var from = (page - 1) * PAGE_SIZE + 1, to = Math.min(total, page * PAGE_SIZE);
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
                $('#emp-pager').html('<span>Showing ' + from + '&ndash;' + to + ' of ' + total + '</span><div class="acp-pager__btns">' + btns.join('') + '</div>');
            }

            function renderBulk() {
                $('#bulk-count').text(selected.size);
                $('#bulk-bar').toggleClass('acp-hidden', selected.size === 0);
                $('#bulk-hint').toggleClass('acp-hidden', selected.size > 0 || !canAssign());
            }

            function clearSelection() { selected.clear(); renderEmployees(); }

            function selectedIds() { return Array.from(selected); }

            function bulkEnable(enable) {
                var ids = selectedIds();
                if (!ids.length) return;
                Swal.fire({
                    title: (enable ? 'Enable' : 'Disable') + ' mobile app?',
                    text: ids.length + ' employee(s) will ' + (enable ? 'be able to use the app. Those without an area cannot check in / check out.' : 'no longer be able to use the app.'),
                    icon: 'question', showCancelButton: true, confirmButtonText: 'Yes, ' + (enable ? 'enable' : 'disable')
                }).then(function (r) {
                    if (!r.isConfirmed) return;
                    send('PUT', API + '/employees/' + (enable ? 'enable' : 'disable'), { companyId: CompanyID, empIds: ids })
                        .then(function (res) { toast('success', res.message); reload(); })
                        .catch(function (msg) { toast('warning', msg); });
                });
            }

            function bulkRemove() {
                var ids = selectedIds();
                if (!ids.length) return;
                Swal.fire({
                    title: 'Remove app attendance setup?',
                    text: 'The app access and all allowed areas of ' + ids.length + ' employee(s) will be removed.',
                    icon: 'warning', showCancelButton: true, confirmButtonColor: '#d33', confirmButtonText: 'Yes, remove'
                }).then(function (r) {
                    if (!r.isConfirmed) return;
                    send('POST', API + '/employees/remove', { companyId: CompanyID, empIds: ids })
                        .then(function (res) { toast('success', res.message); selected.clear(); reload(); })
                        .catch(function (msg) { toast('warning', msg); });
                });
            }

            // ---------- assign modal ----------
            function openAssign(empIds) {
                assignEmpIds = empIds && empIds.length ? empIds : selectedIds();
                if (!assignEmpIds.length) return;
                var emps = employees.filter(function (e) { return assignEmpIds.indexOf(e.empId) >= 0; });
                var single = emps.length === 1 ? emps[0] : null;

                $('#assign-title').text(single ? 'Set areas & access ' + String.fromCharCode(8212) + ' ' + (single.empName || single.empId) : 'Set areas & access for ' + emps.length + ' employees');
                var shown = emps.slice(0, 8).map(function (e) { return '<span class="acp-chip"><i class="fas fa-user"></i>' + esc(e.empName || e.empId) + ' <span class="acp-sub">' + esc(e.empCardNo || '') + '</span></span>'; }).join('');
                if (emps.length > 8) shown += '<span class="acp-chip">+' + (emps.length - 8) + ' more</span>';
                $('#assign-picked').html(shown);

                assignAreaIds = new Set();
                if (single) single.areas.forEach(function (a) { if (a.isActive) assignAreaIds.add(a.areaId); });
                $('#assign-enabled').prop('checked', single ? single.isAppEnabled !== false : true);
                $('#assign-remarks').val(single ? (single.remarks || '') : '');
                // single employee: the list shows exactly their areas -> replace. Several: add by default.
                $('#assign-modeWrap').toggleClass('acp-hidden', !!single);
                $('input[name="assign-mode"][value="' + (single ? 'replace' : 'add') + '"]').prop('checked', true);
                $('#assign-areaSearch').val('');
                renderAssignAreas();

                bootstrap.Modal.getOrCreateInstance(document.getElementById('assignModal')).show();
            }

            function renderAssignAreas() {
                var q = $('#assign-areaSearch').val().trim().toLowerCase();
                var list = areas.filter(function (a) { return a.isActive && (!q || (a.areaName + ' ' + (a.address || '')).toLowerCase().indexOf(q) >= 0); });
                $('#assign-areas').html(list.length ? list.map(function (a) {
                    var on = assignAreaIds.has(a.areaId);
                    return '<div class="acp-area-pick__item' + (on ? ' is-checked' : '') + '" data-id="' + a.areaId + '">' +
                        '<input type="checkbox" class="form-check-input" ' + (on ? 'checked' : '') + ' />' +
                        '<div><div class="acp-area-pick__name">' + esc(a.areaName) + '</div>' +
                        '<div class="acp-area-pick__meta"><i class="fas fa-bullseye"></i> ' + fmtRadius(a.radiusMeters) + (a.address ? ' &middot; ' + esc(a.address) : '') + '</div></div></div>';
                }).join('') : '<div class="asset-empty py-4"><i class="fas fa-map"></i>No active area found.</div>');
                $('#assign-areaCount').text(assignAreaIds.size);
                drawAssignMap();
            }

            function drawAssignMap() {
                if (!assignMap) return;
                assignLayer.clearLayers();
                var bounds = [];
                areas.forEach(function (a) {
                    if (!a.isActive) return;
                    var on = assignAreaIds.has(a.areaId);
                    var c = L.circle([a.latitude, a.longitude], {
                        radius: a.radiusMeters, color: on ? '#4f6df5' : '#9aa1b2', weight: on ? 2 : 1,
                        fillOpacity: on ? .22 : .06, dashArray: on ? null : '4 4'
                    }).bindTooltip(esc(a.areaName)).addTo(assignLayer);
                    c.on('click', function () { toggleAssignArea(a.areaId); });
                    if (on) bounds.push(areaBounds(a));
                });
                if (bounds.length) {
                    var b = bounds[0]; bounds.forEach(function (x) { b.extend(x); });
                    assignMap.fitBounds(b, { padding: [30, 30], maxZoom: 17 });
                } else {
                    fitAllOn(assignMap);
                }
            }

            function toggleAssignArea(id) {
                if (assignAreaIds.has(id)) assignAreaIds.delete(id); else assignAreaIds.add(id);
                renderAssignAreas();
            }

            function saveAssign() {
                var enabled = $('#assign-enabled').is(':checked');
                var mode = $('input[name="assign-mode"]:checked').val() || 'replace';
                var body = {
                    companyId: CompanyID, empIds: assignEmpIds, isAppEnabled: enabled,
                    areaIds: Array.from(assignAreaIds), mode: mode, remarks: $('#assign-remarks').val()
                };
                var $b = $('#assign-saveBtn').prop('disabled', true);
                send('POST', API + '/employees/assign', body)
                    .then(function (res) {
                        bootstrap.Modal.getOrCreateInstance(document.getElementById('assignModal')).hide();
                        toast('success', res.message);
                        reload();
                    })
                    .catch(function (msg) { toast('warning', msg); })
                    .then(function () { $b.prop('disabled', false); });
            }

            // ---------- areas ----------
            function renderAreas() {
                var q = ($('#area-search').val() || '').trim().toLowerCase();
                var list = areas.filter(function (a) { return !q || (a.areaName + ' ' + (a.address || '')).toLowerCase().indexOf(q) >= 0; });
                var editing = $('#area-id').val();
                $('#area-grid').html(list.length ? list.map(function (a) {
                    return '<div class="acp-area' + (String(a.areaId) === editing ? ' is-editing' : '') + '" data-id="' + a.areaId + '">' +
                        '<div class="acp-area__top"><div class="acp-area__name"><i class="fas fa-map-marker-alt"></i>' + esc(a.areaName) + '</div>' +
                        (a.isActive ? '<span class="asset-badge asset-badge-active">Active</span>' : '<span class="asset-badge asset-badge-inactive">Inactive</span>') + '</div>' +
                        '<div class="acp-area__addr">' + esc(a.address || '') + '</div>' +
                        '<div class="acp-area__facts">' +
                        '<span><i class="fas fa-bullseye text-primary"></i>' + fmtRadius(a.radiusMeters) + '</span>' +
                        '<span><i class="fas fa-users text-success"></i>' + a.employeeCount + ' employee(s)</span>' +
                        '<span class="acp-sub"><i class="fas fa-crosshairs"></i>' + Number(a.latitude).toFixed(5) + ', ' + Number(a.longitude).toFixed(5) + '</span>' +
                        '</div>' +
                        '<div class="acp-area__actions">' +
                        '<button type="button" class="acp-icon-btn area-view" title="Show on map"><i class="fas fa-eye"></i></button>' +
                        (perm.canUpdate ? '<button type="button" class="acp-icon-btn area-edit" title="Edit"><i class="fas fa-pen"></i></button>' : '') +
                        (perm.canDelete ? '<button type="button" class="acp-icon-btn is-danger area-delete" title="Delete"><i class="fas fa-trash-alt"></i></button>' : '') +
                        '<a class="acp-icon-btn ms-auto" target="_blank" rel="noopener" title="Open in Google Maps" href="https://www.google.com/maps?q=' + a.latitude + ',' + a.longitude + '"><i class="fas fa-external-link-alt"></i></a>' +
                        '</div></div>';
                }).join('') : '<div class="asset-empty" style="grid-column:1/-1"><i class="fas fa-map"></i>' +
                    (areas.length ? 'No area matches the search.' : 'No area yet.' + (perm.canAdd ? ' Click on the map to place the first one.' : '')) + '</div>');
                drawAreaMap();
            }

            function initAreaMap() {
                if (areaMap) { areaMap.invalidateSize(); return; }
                areaMap = L.map('area-map', { zoomControl: true }).setView(DEFAULT_CENTER, 12);
                tiles(areaMap);
                areaLayer = L.layerGroup().addTo(areaMap);
                areaMap.on('click', function (ev) {
                    if (!formEditable()) return;
                    setPoint(ev.latlng.lat, ev.latlng.lng, false);
                });
                drawAreaMap();
                fitAll();
            }

            function formEditable() {
                // adding needs Add, editing an existing area needs Update
                return $('#area-id').val() ? perm.canUpdate : perm.canAdd;
            }

            function drawAreaMap() {
                if (!areaMap) return;
                areaLayer.clearLayers();
                var editing = $('#area-id').val();
                areas.forEach(function (a) {
                    if (String(a.areaId) === editing) return;   // drawn by the edit circle
                    L.circle([a.latitude, a.longitude], {
                        radius: a.radiusMeters, color: a.isActive ? '#7b8394' : '#c0c4cc', weight: 1,
                        fillOpacity: .08, dashArray: a.isActive ? null : '4 4'
                    }).bindTooltip(esc(a.areaName) + ' &middot; ' + fmtRadius(a.radiusMeters)).addTo(areaLayer);
                });
            }

            function areaBounds(a) { return L.latLng(a.latitude, a.longitude).toBounds(a.radiusMeters * 2); }

            function fitAllOn(map) {
                if (!areas.length) { map.setView(DEFAULT_CENTER, 12); return; }
                var b = areaBounds(areas[0]);
                areas.forEach(function (a) { b.extend(areaBounds(a)); });
                map.fitBounds(b, { padding: [30, 30], maxZoom: 17 });
            }

            function fitAll() { if (areaMap) fitAllOn(areaMap); }

            function radius() {
                var r = parseInt($('#area-radiusNum').val(), 10);
                return isNaN(r) ? 0 : r;
            }

            function setPoint(lat, lng, pan) {
                lat = Math.round(lat * 1e7) / 1e7; lng = Math.round(lng * 1e7) / 1e7;
                $('#area-lat').val(lat); $('#area-lng').val(lng);
                drawEdit(pan);
            }

            function drawEdit(pan) {
                if (!areaMap) return;
                var lat = parseFloat($('#area-lat').val()), lng = parseFloat($('#area-lng').val());
                if (isNaN(lat) || isNaN(lng)) {
                    if (editMarker) { areaMap.removeLayer(editMarker); editMarker = null; }
                    if (editCircle) { areaMap.removeLayer(editCircle); editCircle = null; }
                    return;
                }
                var r = Math.max(radius(), 1);
                if (!editMarker) {
                    editMarker = L.marker([lat, lng], { icon: pinIcon(), draggable: formEditable() }).addTo(areaMap);
                    editMarker.on('drag', function (ev) {
                        var p = ev.target.getLatLng();
                        $('#area-lat').val(Math.round(p.lat * 1e7) / 1e7); $('#area-lng').val(Math.round(p.lng * 1e7) / 1e7);
                        if (editCircle) editCircle.setLatLng(p);
                    });
                    editCircle = L.circle([lat, lng], { radius: r, color: '#4f6df5', weight: 2, fillOpacity: .2 }).addTo(areaMap);
                } else {
                    editMarker.setLatLng([lat, lng]);
                    editCircle.setLatLng([lat, lng]).setRadius(r);
                }
                if (editMarker.dragging) { formEditable() ? editMarker.dragging.enable() : editMarker.dragging.disable(); }
                if (pan) areaMap.fitBounds(L.latLng(lat, lng).toBounds(r * 2), { padding: [40, 40], maxZoom: 18 });
            }

            function setRadius(v, from) {
                v = parseInt(v, 10);
                if (isNaN(v)) return;
                if (from !== 'num') $('#area-radiusNum').val(v);
                if (from !== 'range') $('#area-radius').val(Math.min(Math.max(v, 10), 2000));
                if (editCircle) editCircle.setRadius(Math.max(v, 1));
            }

            function clearArea() {
                $('#area-id, #area-name, #area-address, #area-lat, #area-lng, #area-paste').val('');
                $('#area-active').prop('checked', true);
                setRadius(100);
                $('#area-formTitle').text(perm.canAdd ? 'Add Area' : 'Edit Area');
                $('#area-saveText').text('Save Area');
                $('#area-saveBtn').prop('disabled', !perm.canAdd);
                drawEdit(false);
                renderAreas();
            }

            function editArea(id) {
                var a = areas.find(function (x) { return x.areaId === id; });
                if (!a) return;
                $('#area-id').val(a.areaId);
                $('#area-name').val(a.areaName);
                $('#area-address').val(a.address || '');
                $('#area-active').prop('checked', !!a.isActive);
                $('#area-paste').val('');
                setRadius(a.radiusMeters);
                $('#area-formTitle').text('Edit Area');
                $('#area-saveText').text('Update Area');
                $('#area-saveBtn').prop('disabled', !perm.canUpdate);
                setPoint(a.latitude, a.longitude, true);
                renderAreas();
                $('html, body').animate({ scrollTop: $('#tab-areas').offset().top - 90 }, 250);
            }

            function viewArea(id) {
                var a = areas.find(function (x) { return x.areaId === id; });
                if (!a || !areaMap) return;
                areaMap.fitBounds(areaBounds(a), { padding: [40, 40], maxZoom: 18 });
                $('html, body').animate({ scrollTop: $('#area-map').offset().top - 110 }, 250);
            }

            function saveArea() {
                var id = $('#area-id').val();
                var body = {
                    companyId: CompanyID,
                    areaName: $('#area-name').val().trim(),
                    address: $('#area-address').val().trim(),
                    latitude: parseFloat($('#area-lat').val()),
                    longitude: parseFloat($('#area-lng').val()),
                    radiusMeters: radius(),
                    isActive: $('#area-active').is(':checked')
                };
                if (!body.areaName) { toast('warning', 'Area name is required.'); $('#area-name').focus(); return; }
                if (isNaN(body.latitude) || isNaN(body.longitude)) { toast('warning', 'Pick the location on the map, or enter latitude and longitude.'); return; }
                if (body.radiusMeters < 10 || body.radiusMeters > 50000) { toast('warning', 'Radius must be between 10 and 50000 meters.'); return; }

                var $b = $('#area-saveBtn').prop('disabled', true);
                (id ? send('PUT', API + '/area/update/' + id, body) : send('POST', API + '/area/create', body))
                    .then(function () {
                        toast('success', 'Area ' + (id ? 'updated' : 'created') + ' successfully.');
                        clearArea();
                        return reload();
                    })
                    .catch(function (msg) { toast('warning', msg); })
                    .then(function () { $b.prop('disabled', $('#area-id').val() ? !perm.canUpdate : !perm.canAdd); });
            }

            function deleteArea(id) {
                var a = areas.find(function (x) { return x.areaId === id; });
                if (!a) return;
                Swal.fire({
                    title: 'Delete area?', text: 'Delete "' + a.areaName + '"?', icon: 'warning',
                    showCancelButton: true, confirmButtonColor: '#d33', confirmButtonText: 'Yes, delete'
                }).then(function (r) {
                    if (!r.isConfirmed) return;
                    send('DELETE', API + '/area/delete/' + id + '?companyId=' + encodeURIComponent(CompanyID))
                        .then(function () {
                            toast('success', 'Area deleted.');
                            if ($('#area-id').val() === String(id)) clearArea();
                            reload();
                        })
                        .catch(function (msg) { Swal.fire({ icon: 'warning', title: 'Cannot delete', text: msg }); });
                });
            }

            function useMyLocation() {
                if (!formEditable()) return;
                if (!navigator.geolocation) { toast('warning', 'This browser cannot share its location.'); return; }
                navigator.geolocation.getCurrentPosition(function (pos) {
                    setPoint(pos.coords.latitude, pos.coords.longitude, true);
                }, function (err) {
                    toast('warning', err.code === 1
                        ? 'Location permission was denied. Allow location for this site, or click on the map.'
                        : 'Could not get your location (the site must be opened over HTTPS). Click on the map instead.');
                }, { enableHighAccuracy: true, timeout: 10000 });
            }

            function goToAreas() {
                var m = bootstrap.Modal.getInstance(document.getElementById('assignModal'));
                if (m) m.hide();
                $('#tab-areas-btn').trigger('click');
            }

            // ---------- events ----------
            function bindEvents() {
                $('#f-search').on('input', function () { page = 1; renderEmployees(); });
                $('#f-dept, #f-status, #f-area').on('change', function () { page = 1; renderEmployees(); renderStats(); });

                // Enter in a text box would submit the page's ASP.NET form (postback)
                $('.asset-page, #assignModal').on('keydown', 'input[type=text], input[type=number]', function (ev) {
                    if (ev.key === 'Enter') ev.preventDefault();
                });

                // move the menu out of the card (overflow:hidden) so nothing can cut it off
                $('#dept-dd-menu').appendTo(document.body);
                $('#dept-dd-btn').on('click', function (ev) {
                    ev.preventDefault();
                    openDeptDD(!deptOpen());
                });
                // keep it under the button while the page scrolls / resizes
                window.addEventListener('scroll', function () { if (deptOpen()) placeDeptMenu(); }, true);
                window.addEventListener('resize', function () { if (deptOpen()) placeDeptMenu(); });
                $('#dept-dd-search').on('input', renderDeptDD);
                $('#dept-dd-search').on('keydown', function (ev) {
                    if (ev.key === 'Escape') { openDeptDD(false); $('#dept-dd-btn').trigger('focus'); }
                    if (ev.key === 'Enter') {
                        ev.preventDefault();   // inside the ASP.NET form: do not post back
                        var first = $('#dept-dd-list .acp-dd__opt').first();
                        if (first.length) pickDept(String(first.attr('data-id')));
                    }
                });
                $('#dept-dd-list').on('click', '.acp-dd__opt', function () { pickDept(String($(this).attr('data-id'))); });
                $(document).on('mousedown', function (ev) {
                    if (deptOpen() && !$(ev.target).closest('#dept-dd, #dept-dd-menu').length) openDeptDD(false);
                });

                $('.acp-stat[data-status]').on('click', function () {
                    $('#tab-emp-btn').trigger('click');
                    $('#f-status').val($(this).data('status')).trigger('change');
                });
                $('.acp-stat[data-tab="areas"]').on('click', function () { $('#tab-areas-btn').trigger('click'); });

                $('#emp-body').on('change', '.row-chk', function () {
                    var id = $(this).closest('tr').data('id') + '';
                    if (this.checked) selected.add(id); else selected.delete(id);
                    $(this).closest('tr').toggleClass('is-selected', this.checked);
                    renderEmployees();
                });
                $('#emp-body').on('click', '.edit-emp', function () { openAssign([$(this).closest('tr').data('id') + '']); });
                $('#chk-all').on('change', function () {
                    var on = this.checked;
                    filtered().forEach(function (e) { if (on) selected.add(e.empId); else selected.delete(e.empId); });
                    renderEmployees();
                });
                $('#emp-pager').on('click', 'button[data-p]', function () { page = parseInt($(this).data('p'), 10); renderEmployees(); });

                $('#assign-areas').on('click', '.acp-area-pick__item', function (ev) {
                    ev.preventDefault();
                    toggleAssignArea(parseInt($(this).data('id'), 10));
                });
                $('#assign-areaSearch').on('input', renderAssignAreas);
                document.getElementById('assignModal').addEventListener('shown.bs.modal', function () {
                    if (!assignMap) {
                        assignMap = L.map('assign-map').setView(DEFAULT_CENTER, 12);
                        tiles(assignMap);
                        assignLayer = L.layerGroup().addTo(assignMap);
                    }
                    assignMap.invalidateSize();
                    drawAssignMap();
                });

                document.getElementById('tab-areas-btn').addEventListener('shown.bs.tab', initAreaMap);
                $('#area-search').on('input', renderAreas);
                $('#area-grid').on('click', '.area-edit', function () { editArea(parseInt($(this).closest('.acp-area').data('id'), 10)); });
                $('#area-grid').on('click', '.area-view', function () { viewArea(parseInt($(this).closest('.acp-area').data('id'), 10)); });
                $('#area-grid').on('click', '.area-delete', function () { deleteArea(parseInt($(this).closest('.acp-area').data('id'), 10)); });
                $('#area-radius').on('input', function () { setRadius(this.value, 'range'); });
                $('#area-radiusNum').on('input', function () { setRadius(this.value, 'num'); });
                $('#area-lat, #area-lng').on('change', function () { drawEdit(true); });
                $('#area-paste').on('input', function () {
                    // accepts "23.8103, 90.4125" or "23.8103 90.4125"
                    var m = this.value.match(/(-?\d{1,2}(?:\.\d+)?)\s*[, ]\s*(-?\d{1,3}(?:\.\d+)?)/);
                    if (m && formEditable()) setPoint(parseFloat(m[1]), parseFloat(m[2]), true);
                });
                $('#area-saveBtn').prop('disabled', !perm.canAdd);
            }

            return {
                init: init, openAssign: openAssign, saveAssign: saveAssign, bulkEnable: bulkEnable, bulkRemove: bulkRemove,
                clearSelection: clearSelection, saveArea: saveArea, clearArea: clearArea, useMyLocation: useMyLocation,
                fitAll: fitAll, goToAreas: goToAreas
            };
        })();

        // Leaflet, Bootstrap and SweetAlert are loaded at the end of the master page
        window.addEventListener('load', ACP.init);
    </script>
</asp:Content>
