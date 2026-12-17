<%@ Page Title="External Attendance Approval" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="ExternalAttendanceApproval.aspx.cs" Inherits="SigmaERP.hrms.attendance.AttendanceControlPanel.ExternalAttendanceApproval" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .ea-page { padding: 1.5rem; font-family: 'Segoe UI', sans-serif; background: #f5f6fa; min-height: 100vh; }
        .ea-page *, .ea-page *::before, .ea-page *::after { box-sizing: border-box; }

        /* Header */
        .ea-header { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 12px; margin-bottom: 1.25rem; }
        .ea-title { display: flex; align-items: center; gap: 12px; }
        .ea-title-icon {
            width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center;
            background: linear-gradient(135deg, #0ea5e9, #6366f1); color: #fff; font-size: 21px; box-shadow: 0 6px 14px rgba(99,102,241,.28);
        }
        .ea-title h1 { font-size: 19px; font-weight: 600; color: #1e293b; margin: 0; }
        .ea-title p { font-size: 12px; color: #94a3b8; margin: 2px 0 0; }
        .ea-links { display: flex; gap: 8px; flex-wrap: wrap; }
        .ea-link {
            display: inline-flex; align-items: center; gap: 6px; height: 34px; padding: 0 14px; border-radius: 8px; font-size: 12.5px; font-weight: 500;
            text-decoration: none !important; border: 1px solid; transition: all .15s;
        }
        .ea-link.ok { color: #15803d; background: #f0fdf4; border-color: #bbf7d0; }
        .ea-link.ok:hover { background: #dcfce7; }
        .ea-link.no { color: #b91c1c; background: #fef2f2; border-color: #fecaca; }
        .ea-link.no:hover { background: #fee2e2; }

        /* Stat tiles */
        .ea-stats { display: grid; grid-template-columns: repeat(5, 1fr); gap: 12px; margin-bottom: 1rem; }
        .ea-stat { background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: .85rem 1rem; box-shadow: 0 1px 3px rgba(0,0,0,.04); display: flex; align-items: center; gap: 12px; }
        .ea-stat i { width: 38px; height: 38px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-style: normal; font-size: 17px; flex-shrink: 0; }
        .ea-stat span { font-size: 11px; color: #64748b; text-transform: uppercase; letter-spacing: .05em; font-weight: 600; }
        .ea-stat strong { display: block; font-size: 20px; color: #1e293b; margin-top: 2px; font-weight: 600; line-height: 1.1; }
        .ea-stat.amber i { background: #fffbeb; color: #d97706; }
        .ea-stat.blue i { background: #eff6ff; color: #2563eb; }
        .ea-stat.violet i { background: #f5f3ff; color: #7c3aed; }
        .ea-stat.green i { background: #f0fdf4; color: #16a34a; }
        .ea-stat.red i { background: #fef2f2; color: #dc2626; }

        /* Cards / filter */
        .ea-card { background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; box-shadow: 0 1px 3px rgba(0,0,0,.04); }
        .ea-filter { padding: 1.1rem 1.25rem; margin-bottom: 1rem; }
        .ea-filter-head { font-size: 11px; font-weight: 600; color: #64748b; text-transform: uppercase; letter-spacing: .06em; margin-bottom: .9rem; }
        .ea-filter-row { display: grid; grid-template-columns: 1.4fr 1fr 1fr auto; gap: 12px; align-items: end; }
        .ea-field { display: flex; flex-direction: column; gap: 5px; }
        .ea-field label { font-size: 12px; color: #475569; font-weight: 500; margin: 0; }
        .ea-field input, .ea-field select {
            height: 38px; border: 1px solid #cbd5e1; border-radius: 8px; padding: 0 10px; font-size: 13px; color: #1e293b;
            outline: none; background: #fff; transition: border-color .15s, box-shadow .15s; width: 100%;
        }
        .ea-field input:focus, .ea-field select:focus { border-color: #6366f1; box-shadow: 0 0 0 3px rgba(99,102,241,.12); }
        .ea-btns { display: flex; gap: 8px; }
        .ea-btn {
            height: 38px; padding: 0 16px; border-radius: 8px; font-size: 13px; font-weight: 500; cursor: pointer; border: none;
            display: inline-flex; align-items: center; gap: 6px; white-space: nowrap; transition: all .15s;
        }
        .ea-btn:disabled { opacity: .6; cursor: not-allowed; }
        .ea-btn-primary { background: #4f46e5; color: #fff; }
        .ea-btn-primary:hover:not(:disabled) { background: #4338ca; }
        .ea-btn-light { background: #fff; border: 1px solid #cbd5e1; color: #475569; }
        .ea-btn-light:hover { background: #f8fafc; }
        .ea-btn-ok { background: #16a34a; color: #fff; }
        .ea-btn-ok:hover:not(:disabled) { background: #15803d; }
        .ea-btn-no { background: #dc2626; color: #fff; }
        .ea-btn-no:hover:not(:disabled) { background: #b91c1c; }

        .ea-hint { display: flex; gap: 8px; align-items: flex-start; font-size: 12px; color: #475569; background: #f8fafc; border: 1px dashed #cbd5e1; border-radius: 10px; padding: .6rem .9rem; margin-bottom: 1rem; }

        /* Toolbar */
        .ea-toolbar { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; padding: .9rem 1.25rem; border-bottom: 1px solid #e2e8f0; }
        .ea-toolbar-left, .ea-toolbar-right { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
        .ea-toolbar-title { font-size: 14px; font-weight: 600; color: #1e293b; }
        .ea-count { font-size: 12px; background: #f1f5f9; border: 1px solid #e2e8f0; border-radius: 20px; padding: 2px 10px; color: #475569; }
        .ea-bulk { display: none; align-items: center; gap: 8px; padding-left: 10px; border-left: 1px solid #e2e8f0; }
        .ea-bulk.show { display: flex; }
        .ea-bulk .ea-btn { height: 32px; padding: 0 12px; font-size: 12.5px; }
        .ea-bulk em { font-style: normal; font-size: 12px; color: #4f46e5; font-weight: 600; }
        .ea-search { position: relative; }
        .ea-search input { height: 36px; width: 260px; border: 1px solid #cbd5e1; border-radius: 8px; padding: 0 12px 0 32px; font-size: 13px; outline: none; }
        .ea-search input:focus { border-color: #6366f1; box-shadow: 0 0 0 3px rgba(99,102,241,.12); }
        .ea-search::before { content: '\1F50D'; position: absolute; left: 10px; top: 50%; transform: translateY(-50%); font-size: 12px; opacity: .55; }
        .ea-size { height: 36px; border: 1px solid #cbd5e1; border-radius: 8px; padding: 0 8px; font-size: 13px; background: #fff; }

        /* Table */
        .ea-table-wrap { position: relative; overflow-x: auto; min-height: 220px; }
        .ea-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .ea-table thead th {
            background: #f8fafc; color: #64748b; font-size: 11px; font-weight: 600; text-transform: uppercase; letter-spacing: .05em;
            padding: .7rem .75rem; border-bottom: 1px solid #e2e8f0; text-align: left; white-space: nowrap; position: sticky; top: 0; z-index: 1;
        }
        .ea-table tbody td { padding: .7rem .75rem; border-bottom: 1px solid #f1f5f9; color: #334155; vertical-align: middle; }
        .ea-table tbody tr.ea-row:hover td { background: #fafbff; }
        .ea-table tbody tr.ea-row.sel td { background: #eef2ff; }
        .ea-table input[type=checkbox] { width: 16px; height: 16px; cursor: pointer; accent-color: #4f46e5; vertical-align: middle; }
        .ea-emp { display: flex; align-items: center; gap: 10px; min-width: 190px; }
        .ea-avatar { width: 34px; height: 34px; border-radius: 50%; color: #fff; font-size: 12px; font-weight: 600; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
        .ea-emp b { display: block; font-weight: 600; color: #1e293b; font-size: 13px; }
        .ea-emp small { color: #94a3b8; font-size: 11.5px; }
        .ea-muted { color: #94a3b8; }
        .ea-prox { font-family: Consolas, monospace; background: #f1f5f9; border-radius: 6px; padding: 2px 8px; font-size: 12px; color: #334155; white-space: nowrap; }
        .ea-date { white-space: nowrap; color: #475569; }
        .ea-time { display: inline-flex; align-items: center; gap: 5px; font-family: Consolas, monospace; font-size: 12.5px; border-radius: 6px; padding: 3px 8px; white-space: nowrap; }
        .ea-time.in { background: #ecfdf5; color: #047857; }
        .ea-time.out { background: #fff7ed; color: #c2410c; }
        .ea-time.none { background: transparent; color: #cbd5e1; padding: 0; }
        .ea-loc { display: flex; flex-direction: column; gap: 4px; min-width: 170px; max-width: 260px; }
        .ea-loc div { display: flex; align-items: center; gap: 6px; font-size: 12px; color: #475569; }
        .ea-loc .tag { font-size: 10px; font-weight: 700; border-radius: 4px; padding: 1px 5px; flex-shrink: 0; }
        .ea-loc .tag.in { background: #d1fae5; color: #047857; }
        .ea-loc .tag.out { background: #ffedd5; color: #c2410c; }
        .ea-loc .name { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .ea-loc.wide { max-width: 420px; }
        .ea-geo { display: flex; flex-direction: column; min-width: 0; line-height: 1.25; }
        .ea-geo .name { color: #334155; }
        .ea-geo small { font-family: Consolas, monospace; font-size: 10.5px; color: #94a3b8; }
        .ea-geo-wait { color: #94a3b8 !important; font-style: italic; }
        .ea-map { text-decoration: none !important; font-size: 13px; flex-shrink: 0; opacity: .8; }
        .ea-map:hover { opacity: 1; }
        .ea-pcount { border: 1px solid #c7d2fe; background: #eef2ff; color: #4338ca; border-radius: 20px; font-size: 12px; padding: 2px 10px; cursor: pointer; white-space: nowrap; }
        .ea-pcount:hover { background: #e0e7ff; }
        .ea-actions { display: flex; gap: 6px; white-space: nowrap; }
        .ea-act { height: 30px; padding: 0 11px; border-radius: 7px; font-size: 12px; font-weight: 600; cursor: pointer; display: inline-flex; align-items: center; gap: 4px; border: 1px solid; transition: all .15s; }
        .ea-act.ok { color: #15803d; background: #f0fdf4; border-color: #86efac; }
        .ea-act.ok:hover:not(:disabled) { background: #16a34a; border-color: #16a34a; color: #fff; }
        .ea-act.no { color: #b91c1c; background: #fef2f2; border-color: #fca5a5; }
        .ea-act.no:hover:not(:disabled) { background: #dc2626; border-color: #dc2626; color: #fff; }
        .ea-act:disabled { opacity: .5; cursor: not-allowed; }

        /* punch details row */
        .ea-detail td { background: #fbfcfe !important; padding: 0 .75rem .8rem 3.2rem !important; }
        .ea-detail table { width: 100%; border-collapse: collapse; font-size: 12px; background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; }
        .ea-detail th { background: #f8fafc; color: #64748b; font-weight: 600; text-align: left; padding: .45rem .7rem; font-size: 11px; text-transform: uppercase; }
        .ea-detail td.c { padding: .45rem .7rem !important; border-top: 1px solid #f1f5f9; background: #fff !important; }

        .ea-empty { padding: 3.5rem 1rem; text-align: center; color: #94a3b8; }
        .ea-empty .icon { font-size: 36px; display: block; margin-bottom: .6rem; }
        .ea-empty p { font-size: 13px; margin: 0; }

        /* Loader */
        .ea-loader { position: absolute; inset: 0; background: rgba(255,255,255,.75); display: none; align-items: center; justify-content: center; flex-direction: column; gap: 10px; z-index: 5; }
        .ea-loader.show { display: flex; }
        .ea-spinner { width: 42px; height: 42px; border: 4px solid #e0e7ff; border-top-color: #4f46e5; border-radius: 50%; animation: easpin .7s linear infinite; }
        .ea-loader span { font-size: 13px; color: #475569; font-weight: 500; }
        @keyframes easpin { to { transform: rotate(360deg); } }

        /* Footer / pager */
        .ea-footer { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; padding: .8rem 1.25rem; border-top: 1px solid #e2e8f0; }
        .ea-info { font-size: 12px; color: #64748b; }
        .ea-pager { display: flex; gap: 4px; flex-wrap: wrap; }
        .ea-pager button { min-width: 32px; height: 32px; padding: 0 8px; border: 1px solid #e2e8f0; background: #fff; border-radius: 6px; font-size: 12px; color: #475569; cursor: pointer; }
        .ea-pager button:hover:not(:disabled) { background: #eef2ff; border-color: #c7d2fe; color: #4f46e5; }
        .ea-pager button.active { background: #4f46e5; border-color: #4f46e5; color: #fff; }
        .ea-pager button:disabled { opacity: .45; cursor: not-allowed; }
        .ea-pager .dots { padding: 0 4px; line-height: 32px; color: #94a3b8; }

        /* Confirm modal */
        .ea-modal-bg { position: fixed; inset: 0; background: rgba(15,23,42,.45); display: none; align-items: center; justify-content: center; z-index: 10000; padding: 1rem; }
        .ea-modal-bg.show { display: flex; }
        .ea-modal { background: #fff; border-radius: 14px; width: 100%; max-width: 420px; box-shadow: 0 20px 50px rgba(0,0,0,.25); overflow: hidden; animation: eapop .18s ease-out; }
        @keyframes eapop { from { transform: scale(.95); opacity: 0; } to { transform: scale(1); opacity: 1; } }
        .ea-modal-body { padding: 1.4rem 1.4rem 1rem; text-align: center; }
        .ea-modal-icon { width: 56px; height: 56px; border-radius: 50%; margin: 0 auto .8rem; display: flex; align-items: center; justify-content: center; font-size: 26px; }
        .ea-modal-icon.ok { background: #dcfce7; color: #16a34a; }
        .ea-modal-icon.no { background: #fee2e2; color: #dc2626; }
        .ea-modal h3 { font-size: 17px; margin: 0 0 .4rem; color: #1e293b; font-weight: 600; }
        .ea-modal p { font-size: 13px; color: #64748b; margin: 0; line-height: 1.5; }
        .ea-modal-foot { display: flex; gap: 10px; padding: 1rem 1.4rem 1.3rem; justify-content: center; }
        .ea-modal-foot .ea-btn { min-width: 120px; justify-content: center; }
        .ea-modal-prog { height: 8px; background: #e2e8f0; border-radius: 6px; overflow: hidden; margin: 1rem .5rem .4rem; }
        .ea-modal-prog div { height: 100%; width: 0; background: linear-gradient(90deg, #16a34a, #22c55e); transition: width .3s; }

        /* Toast */
        #eaToast {
            position: fixed; bottom: 1.5rem; right: 1.5rem; background: #fff; border-left: 4px solid #dc2626; border-radius: 8px;
            padding: .8rem 1rem; font-size: 13px; color: #1e293b; box-shadow: 0 6px 20px rgba(0,0,0,.12); z-index: 10001;
            transform: translateY(160%); transition: transform .25s ease; max-width: 380px;
        }
        #eaToast.ok { border-left-color: #16a34a; }
        #eaToast.show { transform: translateY(0); }

        @media (max-width: 1200px) { .ea-stats { grid-template-columns: repeat(3, 1fr); } }
        @media (max-width: 992px) { .ea-filter-row { grid-template-columns: 1fr 1fr; } .ea-search input { width: 200px; } }
        @media (max-width: 600px) {
            .ea-page { padding: 1rem; }
            .ea-filter-row, .ea-stats { grid-template-columns: 1fr; }
            .ea-search, .ea-search input { width: 100%; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
<div class="ea-page">

    <div class="ea-header">
        <div class="ea-title">
            <div class="ea-title-icon">&#x2714;</div>
            <div>
                <h1>External Attendance Approval</h1>
                <p>Review punches given from the mobile app, waiting for approval</p>
            </div>
        </div>
        <% if (CanSeeReport) { %>
        <div class="ea-links">
            <a class="ea-link ok" href="<%= ResolveUrl("~/hrms/attendance/external-attendance-report") %>?type=approved">&#x2705; Approval Report</a>
            <a class="ea-link no" href="<%= ResolveUrl("~/hrms/attendance/external-attendance-report") %>?type=rejected">&#x26D4; Rejection Report</a>
        </div>
        <% } %>
    </div>

    <div class="ea-stats">
        <div class="ea-stat amber"><i>&#x23F3;</i><div><span>Pending Days</span><strong id="stDays">0</strong></div></div>
        <div class="ea-stat blue"><i>&#x1F552;</i><div><span>Pending Punches</span><strong id="stPunches">0</strong></div></div>
        <div class="ea-stat violet"><i>&#x1F465;</i><div><span>Employees</span><strong id="stEmps">0</strong></div></div>
        <div class="ea-stat green"><i>&#x2714;</i><div><span>Approved Today</span><strong id="stApproved">0</strong></div></div>
        <div class="ea-stat red"><i>&#x2716;</i><div><span>Rejected Today</span><strong id="stRejected">0</strong></div></div>
    </div>

    <div class="ea-card ea-filter">
        <div class="ea-filter-head">&#x1F50E; Search Filters</div>
        <div class="ea-filter-row">
            <div class="ea-field">
                <label for="ddlDepartment">Department</label>
                <asp:DropDownList ID="ddlDepartment" runat="server" ClientIDMode="Static"></asp:DropDownList>
            </div>
            <div class="ea-field">
                <label for="txtFromDate">From Date</label>
                <asp:TextBox ID="txtFromDate" runat="server" ClientIDMode="Static" TextMode="Date"></asp:TextBox>
            </div>
            <div class="ea-field">
                <label for="txtToDate">To Date</label>
                <asp:TextBox ID="txtToDate" runat="server" ClientIDMode="Static" TextMode="Date"></asp:TextBox>
            </div>
            <div class="ea-btns">
                <button type="button" class="ea-btn ea-btn-primary" id="btnSearch" onclick="eaLoad(1)">&#x1F50D; Search</button>
                <button type="button" class="ea-btn ea-btn-light" onclick="eaReset()" title="Reset filters">&#x21BA; Reset</button>
            </div>
        </div>
    </div>

    <div class="ea-hint">&#x1F4A1;<span>Approve: the punch is marked approved and attendance is processed right away for that employee and date (same as Attendance Process). Reject: the punch is marked rejected and is never counted in attendance.</span></div>

    <div class="ea-card">
        <div class="ea-toolbar">
            <div class="ea-toolbar-left">
                <span class="ea-toolbar-title">Pending Attendance</span>
                <span class="ea-count" id="eaCount">0 records</span>
                <div class="ea-bulk" id="eaBulk">
                    <em id="eaSelInfo">0 selected</em>
                    <% if (CanApprove) { %><button type="button" class="ea-btn ea-btn-ok" onclick="eaAskSelected(1)">&#x2714; Approve Selected</button><% } %>
                    <% if (CanReject) { %><button type="button" class="ea-btn ea-btn-no" onclick="eaAskSelected(2)">&#x2716; Reject Selected</button><% } %>
                </div>
            </div>
            <div class="ea-toolbar-right">
                <div class="ea-search">
                    <input type="text" id="eaSearchAny" placeholder="Search name, card, department..." autocomplete="off" />
                </div>
                <select class="ea-size" id="eaPageSize" onchange="eaLoad(1)">
                    <option value="25">25</option>
                    <option value="50" selected="selected">50</option>
                    <option value="100">100</option>
                    <option value="200">200</option>
                </select>
            </div>
        </div>

        <div class="ea-table-wrap">
            <div class="ea-loader" id="eaLoader"><div class="ea-spinner"></div><span>Loading...</span></div>
            <table class="ea-table">
                <thead>
                    <tr>
                        <th style="width:36px"><input type="checkbox" id="eaAll" onclick="eaToggleAll(this.checked)" title="Select all on this page" /></th>
                        <th>SL</th>
                        <th>Employee</th>
                        <th>Proximity No</th>
                        <th>Department</th>
                        <th>Designation</th>
                        <th>Date</th>
                        <th>In Time</th>
                        <th>Out Time</th>
                        <th>Location</th>
                        <th>Punches</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody id="eaBody">
                    <tr><td colspan="12"><div class="ea-empty"><span class="icon">&#x1F4CB;</span><p>Loading pending attendance...</p></div></td></tr>
                </tbody>
            </table>
        </div>

        <div class="ea-footer">
            <div class="ea-info" id="eaInfo">Showing 0 of 0</div>
            <div class="ea-pager" id="eaPager"></div>
        </div>
    </div>
</div>

<div class="ea-modal-bg" id="eaModal">
    <div class="ea-modal">
        <div class="ea-modal-body">
            <div class="ea-modal-icon" id="eaModalIcon"></div>
            <h3 id="eaModalTitle"></h3>
            <p id="eaModalText"></p>
            <div class="ea-modal-prog" id="eaModalProg" style="display:none"><div id="eaModalBar"></div></div>
        </div>
        <div class="ea-modal-foot" id="eaModalFoot">
            <button type="button" class="ea-btn ea-btn-light" onclick="eaCloseModal()">Cancel</button>
            <button type="button" class="ea-btn" id="eaModalOk" onclick="eaConfirm()"></button>
        </div>
    </div>
</div>

<div id="eaToast"></div>

<script src="<%= ResolveUrl("~/hrms/attendance/AttendanceControlPanel/external-location.js") %>?v=1"></script>
<script>
    var eaUrl = '<%= ResolveUrl("~/hrms/attendance/AttendanceControlPanel/ExternalAttendanceApproval.aspx") %>';
    var eaCan = { approve: <%= CanApprove ? "true" : "false" %>, reject: <%= CanReject ? "true" : "false" %> };
    // same API / token / company that Attendance Process 2.0 uses
    var eaApi = {
        root: '<%= HttpUtility.JavaScriptStringEncode(Convert.ToString(Session["__RootUrl__"])) %>'.replace(/\/+$/, ''),
        token: '<%= HttpUtility.JavaScriptStringEncode(Convert.ToString(Session["__UserToken__"])) %>',
        companyId: '<%= HttpUtility.JavaScriptStringEncode(ApiCompanyId) %>'
    };
    var eaState = { page: 1, rows: [], request: null, timer: null, pending: null, busy: false };
    var eaColors = ['#4f46e5', '#0ea5e9', '#0d9488', '#ea580c', '#db2777', '#7c3aed', '#16a34a', '#ca8a04'];

    function eaEsc(s) {
        return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
            return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
        });
    }
    function eaInitials(name) {
        var p = String(name || '').trim().split(/\s+/);
        return ((p[0] || '').charAt(0) + (p.length > 1 ? p[p.length - 1].charAt(0) : '')).toUpperCase() || '?';
    }
    function eaColor(name) {
        var h = 0, s = String(name || '');
        for (var i = 0; i < s.length; i++) h = (h * 31 + s.charCodeAt(i)) >>> 0;
        return eaColors[h % eaColors.length];
    }
    function eaToast(msg, ok, ms) {
        var t = document.getElementById('eaToast');
        t.textContent = msg;
        t.className = ok ? 'ok show' : 'show';
        clearTimeout(window._eaToastTimer);
        window._eaToastTimer = setTimeout(function () { t.className = ok ? 'ok' : ''; }, ms || 3800);
    }
    function eaLoading(on) {
        document.getElementById('eaLoader').classList.toggle('show', on);
        document.getElementById('btnSearch').disabled = on;
    }
    function eaIso(d) { return d.getFullYear() + '-' + ('0' + (d.getMonth() + 1)).slice(-2) + '-' + ('0' + d.getDate()).slice(-2); }

    function eaReset() {
        var to = new Date(), from = new Date(); from.setDate(from.getDate() - 30);
        document.getElementById('ddlDepartment').selectedIndex = 0;
        document.getElementById('txtFromDate').value = eaIso(from);
        document.getElementById('txtToDate').value = eaIso(to);
        document.getElementById('eaSearchAny').value = '';
        eaLoad(1);
    }

    function eaLoad(page) {
        var from = document.getElementById('txtFromDate').value, to = document.getElementById('txtToDate').value;
        if (!from || !to) { eaToast('Please select From Date and To Date.'); return; }
        if (from > to) { eaToast('From Date can not be greater than To Date.'); return; }
        eaState.page = page;
        if (eaState.request) eaState.request.abort();
        eaLoading(true);
        eaState.request = $.ajax({
            type: 'POST', url: eaUrl + '/GetPending', contentType: 'application/json; charset=utf-8', dataType: 'json',
            data: JSON.stringify({
                dptId: document.getElementById('ddlDepartment').value || '0', fromDate: from, toDate: to,
                search: document.getElementById('eaSearchAny').value.trim(), page: page,
                pageSize: parseInt(document.getElementById('eaPageSize').value, 10) || 50
            }),
            success: function (res) {
                var d = res.d || res;
                if (!d.success) { eaToast(d.message || 'Could not load data.'); eaRender([], 0, 1, 50); return; }
                if (!d.rows.length && page > 1) { setTimeout(function () { eaLoad(page - 1); }, 0); return; }
                document.getElementById('stDays').textContent = d.total.toLocaleString();
                document.getElementById('stPunches').textContent = d.totalPunches.toLocaleString();
                document.getElementById('stEmps').textContent = d.totalEmployees.toLocaleString();
                document.getElementById('stApproved').textContent = d.approvedToday.toLocaleString();
                document.getElementById('stRejected').textContent = d.rejectedToday.toLocaleString();
                eaRender(d.rows, d.total, d.page, d.pageSize);
            },
            error: function (xhr, status) { if (status !== 'abort') eaToast('Could not load data. Please try again.'); },
            complete: function (xhr, status) { if (status !== 'abort') { eaLoading(false); eaState.request = null; } }
        });
    }

    function eaTime(v, cls) {
        return v ? '<span class="ea-time ' + cls + '">' + (cls === 'in' ? '&#x2192;' : '&#x2190;') + ' ' + eaEsc(v) + '</span>'
                 : '<span class="ea-time none">&mdash;</span>';
    }
    // location from latitude / longitude: external-location.js
    function eaLocLine(loc, tag) { return eaLocHtml(loc, tag); }

    function eaRender(rows, total, page, size) {
        eaState.rows = rows;
        document.getElementById('eaAll').checked = false;
        document.getElementById('eaCount').textContent = total.toLocaleString() + (total === 1 ? ' record' : ' records');
        var body = document.getElementById('eaBody');
        if (!rows.length) {
            body.innerHTML = '<tr><td colspan="12"><div class="ea-empty"><span class="icon">&#x1F389;</span><p>No pending attendance found for the selected filters.</p></div></td></tr>';
            document.getElementById('eaInfo').textContent = 'Showing 0 of 0';
            document.getElementById('eaPager').innerHTML = '';
            eaSelChanged();
            return;
        }
        var start = (page - 1) * size, html = [];
        for (var i = 0; i < rows.length; i++) {
            var r = rows[i], loc = eaLocLine(r.inLocation, 'in') + eaLocLine(r.outLocation, 'out');
            html.push('<tr class="ea-row" id="eaRow' + i + '">' +
                '<td><input type="checkbox" class="ea-chk" data-i="' + i + '" onclick="eaSelChanged()" /></td>' +
                '<td class="ea-muted">' + (start + i + 1) + '</td>' +
                '<td><div class="ea-emp"><div class="ea-avatar" style="background:' + eaColor(r.empName) + '">' + eaEsc(eaInitials(r.empName)) + '</div>' +
                    '<div><b>' + eaEsc(r.empName) + '</b>' + (r.cardNo ? '<small>Card: ' + eaEsc(r.cardNo) + '</small>' : '') + '</div></div></td>' +
                '<td><span class="ea-prox">' + eaEsc(r.proximityNo || '-') + '</span></td>' +
                '<td>' + eaEsc(r.dptName) + '</td>' +
                '<td class="ea-muted">' + eaEsc(r.dsgName) + '</td>' +
                '<td class="ea-date">' + eaEsc(r.punchDate) + '</td>' +
                '<td>' + eaTime(r.inTime, 'in') + '</td>' +
                '<td>' + eaTime(r.outTime, 'out') + '</td>' +
                '<td>' + (loc ? '<div class="ea-loc">' + loc + '</div>' : '<span class="ea-muted">&mdash;</span>') + '</td>' +
                '<td><button type="button" class="ea-pcount" onclick="eaDetail(' + i + ')" title="Show all punches">' + r.punches.length + ' &#x25BE;</button></td>' +
                '<td><div class="ea-actions">' +
                    (eaCan.approve ? '<button type="button" class="ea-act ok" onclick="eaAsk(1,[' + i + '])">&#x2714; Approve</button>' : '') +
                    (eaCan.reject ? '<button type="button" class="ea-act no" onclick="eaAsk(2,[' + i + '])">&#x2716; Reject</button>' : '') +
                    (!eaCan.approve && !eaCan.reject ? '<span class="ea-muted" title="No approve / reject permission">View only</span>' : '') +
                '</div></td></tr>');
        }
        body.innerHTML = html.join('');
        eaGeoFill();
        document.getElementById('eaInfo').textContent = 'Showing ' + (start + 1).toLocaleString() + ' - ' + (start + rows.length).toLocaleString() + ' of ' + total.toLocaleString();
        eaPager(page, Math.ceil(total / size));
        eaSelChanged();
    }

    function eaDetail(i) {
        var row = document.getElementById('eaRow' + i), next = row.nextElementSibling;
        if (next && next.classList.contains('ea-detail')) { next.parentNode.removeChild(next); return; }
        var r = eaState.rows[i], h = '<table><thead><tr><th>#</th><th>Time</th><th>State</th><th>Source</th><th>Location</th><th>Note</th></tr></thead><tbody>';
        for (var k = 0; k < r.punches.length; k++) {
            var p = r.punches[k], l = p.location, ln = l ? eaLocHtml(l, '') : '';
            h += '<tr><td class="c ea-muted">' + (k + 1) + '</td><td class="c"><b>' + eaEsc(p.time) + '</b></td>' +
                '<td class="c">' + (p.state ? '<span class="ea-time ' + (p.state === 'OUT' ? 'out' : 'in') + '">' + eaEsc(p.state) + '</span>' : '-') + '</td>' +
                '<td class="c">' + eaEsc(p.source || '-') + '</td>' +
                '<td class="c">' + (ln ? '<div class="ea-loc wide">' + ln + '</div>' : '<span class="ea-muted">-</span>') + '</td>' +
                '<td class="c">' + (p.note ? eaEsc(p.note) : '<span class="ea-muted">-</span>') + '</td></tr>';
        }
        var tr = document.createElement('tr');
        tr.className = 'ea-detail';
        tr.innerHTML = '<td colspan="12">' + h + '</tbody></table></td>';
        row.parentNode.insertBefore(tr, row.nextSibling);
        eaGeoFill();
    }

    function eaPager(page, pages) {
        var el = document.getElementById('eaPager');
        if (pages <= 1) { el.innerHTML = ''; return; }
        var h = '<button type="button" ' + (page === 1 ? 'disabled' : '') + ' onclick="eaLoad(' + (page - 1) + ')">&lsaquo; Prev</button>', last = 0;
        for (var p = 1; p <= pages; p++) {
            if (p === 1 || p === pages || Math.abs(p - page) <= 2) {
                if (last && p - last > 1) h += '<span class="dots">&hellip;</span>';
                h += '<button type="button" class="' + (p === page ? 'active' : '') + '" onclick="eaLoad(' + p + ')">' + p + '</button>';
                last = p;
            }
        }
        h += '<button type="button" ' + (page === pages ? 'disabled' : '') + ' onclick="eaLoad(' + (page + 1) + ')">Next &rsaquo;</button>';
        el.innerHTML = h;
    }

    /* selection */
    function eaSelected() {
        var list = [], boxes = document.querySelectorAll('.ea-chk');
        for (var i = 0; i < boxes.length; i++) if (boxes[i].checked) list.push(parseInt(boxes[i].getAttribute('data-i'), 10));
        return list;
    }
    function eaToggleAll(on) {
        var boxes = document.querySelectorAll('.ea-chk');
        for (var i = 0; i < boxes.length; i++) boxes[i].checked = on;
        eaSelChanged();
    }
    function eaSelChanged() {
        var sel = eaSelected(), boxes = document.querySelectorAll('.ea-chk');
        for (var i = 0; i < boxes.length; i++) document.getElementById('eaRow' + boxes[i].getAttribute('data-i')).classList.toggle('sel', boxes[i].checked);
        document.getElementById('eaAll').checked = boxes.length > 0 && sel.length === boxes.length;
        document.getElementById('eaSelInfo').textContent = sel.length + ' selected';
        document.getElementById('eaBulk').classList.toggle('show', sel.length > 0 && (eaCan.approve || eaCan.reject));
    }

    /* approve / reject */
    function eaAskSelected(action) {
        var sel = eaSelected();
        if (!sel.length) { eaToast('Please select at least one record.'); return; }
        eaAsk(action, sel);
    }
    function eaAsk(action, indexes) {
        var approve = action === 1, ids = [], punches = 0, name = '';
        for (var i = 0; i < indexes.length; i++) {
            var r = eaState.rows[indexes[i]];
            if (!r) continue;
            ids.push(r.ids); punches += r.punches.length; name = r.empName + ' (' + r.punchDate + ')';
        }
        if (!ids.length) return;
        eaState.pending = { action: action, ids: ids.join(',') };
        var icon = document.getElementById('eaModalIcon'), ok = document.getElementById('eaModalOk');
        icon.className = 'ea-modal-icon ' + (approve ? 'ok' : 'no');
        icon.innerHTML = approve ? '&#x2714;' : '&#x2716;';
        document.getElementById('eaModalTitle').textContent = approve ? 'Approve attendance?' : 'Reject attendance?';
        document.getElementById('eaModalText').textContent = (indexes.length === 1 ? name : indexes.length + ' records') + ' - ' +
            punches + ' punch' + (punches === 1 ? '' : 'es') + ' will be ' + (approve ? 'approved, and attendance will be processed for ' + (indexes.length === 1 ? 'that day.' : 'those days.') : 'rejected and never counted in attendance.');
        ok.className = 'ea-btn ' + (approve ? 'ea-btn-ok' : 'ea-btn-no');
        ok.innerHTML = approve ? '&#x2714; Yes, Approve' : '&#x2716; Yes, Reject';
        ok.disabled = false;
        document.getElementById('eaModal').classList.add('show');
    }
    function eaCloseModal() { if (!eaState.busy) document.getElementById('eaModal').classList.remove('show'); }
    function eaFinish(msg, ok, ms) {
        eaState.busy = false;
        document.getElementById('eaModalProg').style.display = 'none';
        document.getElementById('eaModalFoot').style.display = '';
        document.getElementById('eaModal').classList.remove('show');
        eaToast(msg, ok, ms);
        eaLoad(eaState.page);
    }
    function eaConfirm() {
        var p = eaState.pending;
        if (!p || eaState.busy) return;
        eaState.busy = true;
        var ok = document.getElementById('eaModalOk');
        ok.disabled = true; ok.textContent = 'Please wait...';
        $.ajax({
            type: 'POST', url: eaUrl + '/Decide', contentType: 'application/json; charset=utf-8', dataType: 'json',
            data: JSON.stringify({ ids: p.ids, action: p.action }),
            success: function (res) {
                var d = res.d || res;
                if (!d.success) { eaFinish(d.message || 'Failed.', false); return; }
                if (p.action === 1 && d.process && d.process.length) eaProcess(d.message, d.process);
                else eaFinish(d.message || 'Done.', true);
            },
            error: function () { eaFinish('Could not save. Please try again.', false); }
        });
    }

    /* after approval: attendance processing for the approved employees / days,
       the same call Attendance Process 2.0 makes (api/Attendance/attendance/process), one day at a time */
    async function eaProcess(savedMsg, days) {
        if (!eaApi.root || !eaApi.token) {
            eaFinish(savedMsg + ' Attendance could not be processed automatically (please login again), process these dates from Attendance Process.', false, 9000);
            return;
        }
        document.getElementById('eaModalFoot').style.display = 'none';
        document.getElementById('eaModalProg').style.display = '';
        document.getElementById('eaModalIcon').innerHTML = '&#x231B;';
        document.getElementById('eaModalTitle').textContent = 'Processing attendance...';
        var done = 0;
        for (var i = 0; i < days.length; i++) {
            var day = days[i];
            document.getElementById('eaModalText').textContent = 'Day ' + (i + 1) + ' of ' + days.length + ': ' + day.date +
                ' (' + day.empIds.length + ' employee' + (day.empIds.length === 1 ? '' : 's') + ')';
            document.getElementById('eaModalBar').style.width = Math.round(i * 100 / days.length) + '%';
            try {
                var res = await eaProcessDay(day);
                if (res && res.statusCode && res.statusCode !== 200) throw { message: res.message };
                done++;
            } catch (e) {
                eaFinish(savedMsg + ' Attendance processing stopped at ' + day.date + ' (' + done + ' of ' + days.length + ' day(s) processed). ' +
                    ((e && e.message) || 'The server did not respond.') + ' Please process from ' + day.date + ' in Attendance Process.', false, 12000);
                return;
            }
        }
        document.getElementById('eaModalBar').style.width = '100%';
        eaFinish(savedMsg + ' Attendance processed for ' + done + ' day(s).', true, 5000);
    }
    function eaProcessDay(day) {
        return new Promise(function (resolve, reject) {
            var fd = new FormData();
            fd.append('companyId', eaApi.companyId);
            fd.append('fromDate', day.date);
            fd.append('toDate', day.date);
            fd.append('empIds', JSON.stringify(day.empIds));
            $.ajax({
                url: eaApi.root + '/api/Attendance/attendance/process', type: 'POST',
                headers: { 'Authorization': 'Bearer ' + eaApi.token },
                data: fd, processData: false, contentType: false,
                success: resolve,
                error: function (xhr) {
                    var j = xhr.responseJSON;
                    reject({ message: (j && (j.message || j.Message)) || (typeof xhr.responseText === 'string' && xhr.responseText.length < 200 ? xhr.responseText : '') });
                }
            });
        });
    }

    $(function () {
        $('#eaSearchAny').on('input', function () {
            clearTimeout(eaState.timer);
            eaState.timer = setTimeout(function () { eaLoad(1); }, 450);
        }).on('keydown', function (e) {
            if (e.key === 'Enter') { e.preventDefault(); clearTimeout(eaState.timer); eaLoad(1); }
        });
        $('#txtFromDate, #txtToDate').on('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); eaLoad(1); } });
        $(document).on('keydown', function (e) { if (e.key === 'Escape') eaCloseModal(); });
        $('#eaModal').on('click', function (e) { if (e.target === this) eaCloseModal(); });
        eaLoad(1);
    });
</script>
</asp:Content>
