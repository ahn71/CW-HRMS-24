<%@ Page Title="External Attendance Report" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="ExternalAttendanceReport.aspx.cs" Inherits="SigmaERP.hrms.attendance.AttendanceControlPanel.ExternalAttendanceReport" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .ea-page { --acc: #16a34a; --acc-dark: #15803d; --acc-soft: #f0fdf4; --acc-line: #bbf7d0;
                   padding: 1.5rem; font-family: 'Segoe UI', sans-serif; background: #f5f6fa; min-height: 100vh; }
        .ea-page.rejected { --acc: #dc2626; --acc-dark: #b91c1c; --acc-soft: #fef2f2; --acc-line: #fecaca; }
        .ea-page *, .ea-page *::before, .ea-page *::after { box-sizing: border-box; }

        .ea-header { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 12px; margin-bottom: 1.1rem; }
        .ea-title { display: flex; align-items: center; gap: 12px; }
        .ea-title-icon { width: 44px; height: 44px; border-radius: 12px; display: flex; align-items: center; justify-content: center;
            background: var(--acc); color: #fff; font-size: 21px; box-shadow: 0 6px 14px rgba(0,0,0,.15); transition: background .2s; }
        .ea-title h1 { font-size: 19px; font-weight: 600; color: #1e293b; margin: 0; }
        .ea-title p { font-size: 12px; color: #94a3b8; margin: 2px 0 0; }
        .ea-head-right { display: flex; gap: 10px; align-items: center; flex-wrap: wrap; }
        .ea-tabs { display: inline-flex; background: #e2e8f0; border-radius: 10px; padding: 3px; }
        .ea-tab { border: none; background: transparent; height: 32px; padding: 0 16px; border-radius: 8px; font-size: 13px; font-weight: 600; color: #475569; cursor: pointer; transition: all .15s; }
        .ea-tab.active.ok { background: #fff; color: #15803d; box-shadow: 0 1px 3px rgba(0,0,0,.12); }
        .ea-tab.active.no { background: #fff; color: #b91c1c; box-shadow: 0 1px 3px rgba(0,0,0,.12); }
        .ea-back { display: inline-flex; align-items: center; gap: 6px; height: 34px; padding: 0 14px; border-radius: 8px; font-size: 12.5px; font-weight: 500;
            color: #4f46e5; background: #eef2ff; border: 1px solid #c7d2fe; text-decoration: none !important; }
        .ea-back:hover { background: #e0e7ff; }

        .ea-stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 1rem; }
        .ea-stat { background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: .85rem 1rem; box-shadow: 0 1px 3px rgba(0,0,0,.04); display: flex; align-items: center; gap: 12px; }
        .ea-stat i { width: 38px; height: 38px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-style: normal; font-size: 17px; flex-shrink: 0; background: var(--acc-soft); color: var(--acc); }
        .ea-stat span { font-size: 11px; color: #64748b; text-transform: uppercase; letter-spacing: .05em; font-weight: 600; }
        .ea-stat strong { display: block; font-size: 20px; color: #1e293b; margin-top: 2px; font-weight: 600; line-height: 1.1; }

        .ea-card { background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; box-shadow: 0 1px 3px rgba(0,0,0,.04); }
        .ea-filter { padding: 1.1rem 1.25rem; margin-bottom: 1rem; }
        .ea-filter-head { font-size: 11px; font-weight: 600; color: #64748b; text-transform: uppercase; letter-spacing: .06em; margin-bottom: .9rem; }
        .ea-filter-row { display: grid; grid-template-columns: 1.3fr 1fr 1fr 1fr auto; gap: 12px; align-items: end; }
        .ea-field { display: flex; flex-direction: column; gap: 5px; }
        .ea-field label { font-size: 12px; color: #475569; font-weight: 500; margin: 0; }
        .ea-field input, .ea-field select { height: 38px; border: 1px solid #cbd5e1; border-radius: 8px; padding: 0 10px; font-size: 13px; color: #1e293b; outline: none; background: #fff; width: 100%; }
        .ea-field input:focus, .ea-field select:focus { border-color: var(--acc); box-shadow: 0 0 0 3px rgba(100,116,139,.12); }
        .ea-btns { display: flex; gap: 8px; }
        .ea-btn { height: 38px; padding: 0 16px; border-radius: 8px; font-size: 13px; font-weight: 500; cursor: pointer; border: none; display: inline-flex; align-items: center; gap: 6px; white-space: nowrap; transition: all .15s; }
        .ea-btn:disabled { opacity: .6; cursor: not-allowed; }
        .ea-btn-primary { background: var(--acc); color: #fff; }
        .ea-btn-primary:hover:not(:disabled) { background: var(--acc-dark); }
        .ea-btn-light { background: #fff; border: 1px solid #cbd5e1; color: #475569; }
        .ea-btn-light:hover:not(:disabled) { background: #f8fafc; }
        .ea-btn-sm { height: 34px; padding: 0 12px; font-size: 12.5px; }

        .ea-toolbar { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; padding: .9rem 1.25rem; border-bottom: 1px solid #e2e8f0; }
        .ea-toolbar-left, .ea-toolbar-right { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
        .ea-toolbar-title { font-size: 14px; font-weight: 600; color: #1e293b; }
        .ea-count { font-size: 12px; background: var(--acc-soft); border: 1px solid var(--acc-line); border-radius: 20px; padding: 2px 10px; color: var(--acc-dark); }
        .ea-search { position: relative; }
        .ea-search input { height: 34px; width: 240px; border: 1px solid #cbd5e1; border-radius: 8px; padding: 0 12px 0 32px; font-size: 13px; outline: none; }
        .ea-search input:focus { border-color: var(--acc); }
        .ea-search::before { content: '\1F50D'; position: absolute; left: 10px; top: 50%; transform: translateY(-50%); font-size: 12px; opacity: .55; }
        .ea-size { height: 34px; border: 1px solid #cbd5e1; border-radius: 8px; padding: 0 8px; font-size: 13px; background: #fff; }

        .ea-table-wrap { position: relative; overflow-x: auto; min-height: 220px; }
        .ea-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .ea-table thead th { background: #f8fafc; color: #64748b; font-size: 11px; font-weight: 600; text-transform: uppercase; letter-spacing: .05em;
            padding: .7rem .75rem; border-bottom: 1px solid #e2e8f0; text-align: left; white-space: nowrap; }
        .ea-table tbody td { padding: .7rem .75rem; border-bottom: 1px solid #f1f5f9; color: #334155; vertical-align: middle; }
        .ea-table tbody tr.ea-row:hover td { background: #fafbff; }
        .ea-emp { display: flex; align-items: center; gap: 10px; min-width: 180px; }
        .ea-avatar { width: 34px; height: 34px; border-radius: 50%; color: #fff; font-size: 12px; font-weight: 600; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
        .ea-emp b { display: block; font-weight: 600; color: #1e293b; font-size: 13px; }
        .ea-emp small { color: #94a3b8; font-size: 11.5px; }
        .ea-muted { color: #94a3b8; }
        .ea-prox { font-family: Consolas, monospace; background: #f1f5f9; border-radius: 6px; padding: 2px 8px; font-size: 12px; white-space: nowrap; }
        .ea-date { white-space: nowrap; color: #475569; }
        .ea-time { display: inline-flex; align-items: center; gap: 5px; font-family: Consolas, monospace; font-size: 12.5px; border-radius: 6px; padding: 3px 8px; white-space: nowrap; }
        .ea-time.in { background: #ecfdf5; color: #047857; }
        .ea-time.out { background: #fff7ed; color: #c2410c; }
        .ea-time.none { color: #cbd5e1; padding: 0; }
        .ea-loc { display: flex; flex-direction: column; gap: 4px; min-width: 160px; max-width: 240px; }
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
        .ea-pcount { border: 1px solid #e2e8f0; background: #f8fafc; color: #475569; border-radius: 20px; font-size: 12px; padding: 2px 10px; cursor: pointer; white-space: nowrap; }
        .ea-pcount:hover { background: #f1f5f9; }
        .ea-by { display: flex; flex-direction: column; min-width: 140px; }
        .ea-by b { font-weight: 600; color: var(--acc-dark); font-size: 12.5px; }
        .ea-by small { color: #94a3b8; font-size: 11px; }
        .ea-at { white-space: nowrap; font-size: 12px; color: #334155; }

        .ea-detail td { background: #fbfcfe !important; padding: 0 .75rem .8rem 3rem !important; }
        .ea-detail table { width: 100%; border-collapse: collapse; font-size: 12px; background: #fff; border: 1px solid #e2e8f0; }
        .ea-detail th { background: #f8fafc; color: #64748b; font-weight: 600; text-align: left; padding: .45rem .7rem; font-size: 11px; text-transform: uppercase; }
        .ea-detail td.c { padding: .45rem .7rem !important; border-top: 1px solid #f1f5f9; background: #fff !important; }

        .ea-empty { padding: 3.5rem 1rem; text-align: center; color: #94a3b8; }
        .ea-empty .icon { font-size: 36px; display: block; margin-bottom: .6rem; }
        .ea-empty p { font-size: 13px; margin: 0; }
        .ea-loader { position: absolute; inset: 0; background: rgba(255,255,255,.75); display: none; align-items: center; justify-content: center; flex-direction: column; gap: 10px; z-index: 5; }
        .ea-loader.show { display: flex; }
        .ea-spinner { width: 42px; height: 42px; border: 4px solid #e2e8f0; border-top-color: var(--acc); border-radius: 50%; animation: easpin .7s linear infinite; }
        .ea-loader span { font-size: 13px; color: #475569; font-weight: 500; }
        @keyframes easpin { to { transform: rotate(360deg); } }

        .ea-footer { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; padding: .8rem 1.25rem; border-top: 1px solid #e2e8f0; }
        .ea-info { font-size: 12px; color: #64748b; }
        .ea-pager { display: flex; gap: 4px; flex-wrap: wrap; }
        .ea-pager button { min-width: 32px; height: 32px; padding: 0 8px; border: 1px solid #e2e8f0; background: #fff; border-radius: 6px; font-size: 12px; color: #475569; cursor: pointer; }
        .ea-pager button:hover:not(:disabled) { background: var(--acc-soft); border-color: var(--acc-line); color: var(--acc-dark); }
        .ea-pager button.active { background: var(--acc); border-color: var(--acc); color: #fff; }
        .ea-pager button:disabled { opacity: .45; cursor: not-allowed; }
        .ea-pager .dots { padding: 0 4px; line-height: 32px; color: #94a3b8; }

        #eaToast { position: fixed; bottom: 1.5rem; right: 1.5rem; background: #fff; border-left: 4px solid #dc2626; border-radius: 8px; padding: .8rem 1rem;
            font-size: 13px; color: #1e293b; box-shadow: 0 6px 20px rgba(0,0,0,.12); z-index: 10001; transform: translateY(160%); transition: transform .25s ease; max-width: 380px; }
        #eaToast.show { transform: translateY(0); }

        @media (max-width: 1100px) { .ea-filter-row { grid-template-columns: 1fr 1fr; } .ea-stats { grid-template-columns: repeat(2, 1fr); } }
        @media (max-width: 600px) { .ea-page { padding: 1rem; } .ea-filter-row, .ea-stats { grid-template-columns: 1fr; } .ea-search, .ea-search input { width: 100%; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
<div class="ea-page <%= ReportType %>" id="eaPage">

    <div class="ea-header">
        <div class="ea-title">
            <div class="ea-title-icon" id="eaIcon"></div>
            <div>
                <h1 id="eaTitle"></h1>
                <p id="eaSub"></p>
            </div>
        </div>
        <div class="ea-head-right">
            <div class="ea-tabs">
                <button type="button" class="ea-tab ok" id="tabApproved" onclick="eaSwitch('approved')">&#x2705; Approval Report</button>
                <button type="button" class="ea-tab no" id="tabRejected" onclick="eaSwitch('rejected')">&#x26D4; Rejection Report</button>
            </div>
            <% if (CanSeeApproval) { %>
            <a class="ea-back" href="<%= ResolveUrl("~/hrms/attendance/external-attendance-approval") %>">&#x2190; Pending Approval</a>
            <% } %>
        </div>
    </div>

    <div class="ea-stats">
        <div class="ea-stat"><i>&#x1F4C4;</i><div><span>Records</span><strong id="stRecords">0</strong></div></div>
        <div class="ea-stat"><i>&#x1F552;</i><div><span>Punches</span><strong id="stPunches">0</strong></div></div>
        <div class="ea-stat"><i>&#x1F465;</i><div><span>Employees</span><strong id="stEmps">0</strong></div></div>
        <div class="ea-stat"><i>&#x1F464;</i><div><span id="stByLabel">Approvers</span><strong id="stBy">0</strong></div></div>
    </div>

    <div class="ea-card ea-filter">
        <div class="ea-filter-head">&#x1F50E; Report Filters</div>
        <div class="ea-filter-row">
            <div class="ea-field">
                <label for="ddlDepartment">Department</label>
                <asp:DropDownList ID="ddlDepartment" runat="server" ClientIDMode="Static"></asp:DropDownList>
            </div>
            <div class="ea-field">
                <label for="ddlDateBy">Date By</label>
                <select id="ddlDateBy">
                    <option value="punch">Punch Date</option>
                    <option value="action" id="optAction">Approve Date</option>
                </select>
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
                <button type="button" class="ea-btn ea-btn-light" onclick="eaReset()" title="Reset filters">&#x21BA;</button>
            </div>
        </div>
    </div>

    <div class="ea-card">
        <div class="ea-toolbar">
            <div class="ea-toolbar-left">
                <span class="ea-toolbar-title" id="eaListTitle"></span>
                <span class="ea-count" id="eaCount">0 records</span>
            </div>
            <div class="ea-toolbar-right">
                <div class="ea-search"><input type="text" id="eaSearchAny" placeholder="Search name, card, dept, user..." autocomplete="off" /></div>
                <select class="ea-size" id="eaPageSize" onchange="eaLoad(1)">
                    <option value="25">25</option>
                    <option value="50" selected="selected">50</option>
                    <option value="100">100</option>
                    <option value="500">500</option>
                </select>
                <button type="button" class="ea-btn ea-btn-light ea-btn-sm" id="btnExcel" onclick="eaExport('excel')">&#x1F4CA; Excel</button>
                <button type="button" class="ea-btn ea-btn-light ea-btn-sm" id="btnPrint" onclick="eaExport('print')">&#x1F5A8; Print</button>
            </div>
        </div>

        <div class="ea-table-wrap">
            <div class="ea-loader" id="eaLoader"><div class="ea-spinner"></div><span id="eaLoaderText">Loading...</span></div>
            <table class="ea-table">
                <thead>
                    <tr>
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
                        <th id="thBy">Approved By</th>
                        <th id="thAt">Approved At</th>
                    </tr>
                </thead>
                <tbody id="eaBody">
                    <tr><td colspan="12"><div class="ea-empty"><span class="icon">&#x1F4CB;</span><p>Loading report...</p></div></td></tr>
                </tbody>
            </table>
        </div>

        <div class="ea-footer">
            <div class="ea-info" id="eaInfo">Showing 0 of 0</div>
            <div class="ea-pager" id="eaPager"></div>
        </div>
    </div>
</div>

<div id="eaToast"></div>

<script src="<%= ResolveUrl("~/hrms/attendance/AttendanceControlPanel/external-location.js") %>?v=1"></script>
<script>
    var eaUrl = '<%= ResolveUrl("~/hrms/attendance/AttendanceControlPanel/ExternalAttendanceReport.aspx") %>';
    var eaCompany = '<%= HttpUtility.JavaScriptStringEncode(CompanyName) %>';
    var eaState = { type: '<%= ReportType %>', page: 1, rows: [], request: null, timer: null };
    var eaColors = ['#4f46e5', '#0ea5e9', '#0d9488', '#ea580c', '#db2777', '#7c3aed', '#16a34a', '#ca8a04'];

    function eaEsc(s) {
        return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
            return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
        });
    }
    function eaInitials(n) { var p = String(n || '').trim().split(/\s+/); return ((p[0] || '').charAt(0) + (p.length > 1 ? p[p.length - 1].charAt(0) : '')).toUpperCase() || '?'; }
    function eaColor(n) { var h = 0, s = String(n || ''); for (var i = 0; i < s.length; i++) h = (h * 31 + s.charCodeAt(i)) >>> 0; return eaColors[h % eaColors.length]; }
    function eaToast(msg) {
        var t = document.getElementById('eaToast'); t.textContent = msg; t.classList.add('show');
        clearTimeout(window._eaT); window._eaT = setTimeout(function () { t.classList.remove('show'); }, 3800);
    }
    function eaIso(d) { return d.getFullYear() + '-' + ('0' + (d.getMonth() + 1)).slice(-2) + '-' + ('0' + d.getDate()).slice(-2); }
    function eaWord() { return eaState.type === 'rejected' ? 'Rejected' : 'Approved'; }
    function eaLoading(on, text) {
        document.getElementById('eaLoaderText').textContent = text || 'Loading...';
        document.getElementById('eaLoader').classList.toggle('show', on);
        document.getElementById('btnSearch').disabled = on;
        document.getElementById('btnExcel').disabled = on;
        document.getElementById('btnPrint').disabled = on;
    }

    function eaApplyType() {
        var rej = eaState.type === 'rejected', w = eaWord();
        document.getElementById('eaPage').className = 'ea-page ' + eaState.type;
        document.getElementById('tabApproved').classList.toggle('active', !rej);
        document.getElementById('tabRejected').classList.toggle('active', rej);
        document.getElementById('eaIcon').innerHTML = rej ? '&#x2716;' : '&#x2714;';
        document.getElementById('eaTitle').textContent = 'External Attendance ' + (rej ? 'Rejection' : 'Approval') + ' Report';
        document.getElementById('eaSub').textContent = 'External punches ' + w.toLowerCase() + ', with who ' + w.toLowerCase() + ' them and when';
        document.getElementById('eaListTitle').textContent = w + ' Attendance';
        document.getElementById('thBy').textContent = w + ' By';
        document.getElementById('thAt').textContent = w + ' At';
        document.getElementById('stByLabel').textContent = rej ? 'Rejected By (Users)' : 'Approved By (Users)';
        document.getElementById('optAction').textContent = (rej ? 'Reject' : 'Approve') + ' Date';
        document.title = document.getElementById('eaTitle').textContent;
    }
    function eaSwitch(type) {
        if (type === eaState.type) return;
        eaState.type = type;
        if (window.history && history.replaceState) {
            var u = new URL(window.location.href); u.searchParams.set('type', type); history.replaceState(null, '', u.toString());
        }
        eaApplyType();
        eaLoad(1);
    }
    function eaReset() {
        var t = new Date();
        document.getElementById('ddlDepartment').selectedIndex = 0;
        document.getElementById('ddlDateBy').value = 'punch';
        document.getElementById('txtFromDate').value = eaIso(new Date(t.getFullYear(), t.getMonth(), 1));
        document.getElementById('txtToDate').value = eaIso(t);
        document.getElementById('eaSearchAny').value = '';
        eaLoad(1);
    }

    function eaParams(page, pageSize) {
        var from = document.getElementById('txtFromDate').value, to = document.getElementById('txtToDate').value;
        if (!from || !to) { eaToast('Please select From Date and To Date.'); return null; }
        if (from > to) { eaToast('From Date can not be greater than To Date.'); return null; }
        return {
            type: eaState.type, dateBy: document.getElementById('ddlDateBy').value,
            dptId: document.getElementById('ddlDepartment').value || '0', fromDate: from, toDate: to,
            search: document.getElementById('eaSearchAny').value.trim(), page: page, pageSize: pageSize
        };
    }
    function eaCall(params, done) {
        return $.ajax({
            type: 'POST', url: eaUrl + '/GetReport', contentType: 'application/json; charset=utf-8', dataType: 'json',
            data: JSON.stringify(params),
            success: function (res) { var d = res.d || res; if (!d.success) eaToast(d.message || 'Could not load report.'); else done(d); },
            error: function (xhr, status) { if (status !== 'abort') eaToast('Could not load report. Please try again.'); },
            complete: function (xhr, status) { if (status !== 'abort') eaLoading(false); }
        });
    }

    function eaLoad(page) {
        var params = eaParams(page, parseInt(document.getElementById('eaPageSize').value, 10) || 50);
        if (!params) return;
        eaState.page = page;
        if (eaState.request) eaState.request.abort();
        eaLoading(true);
        eaState.request = eaCall(params, function (d) {
            document.getElementById('stRecords').textContent = d.total.toLocaleString();
            document.getElementById('stPunches').textContent = d.totalPunches.toLocaleString();
            document.getElementById('stEmps').textContent = d.totalEmployees.toLocaleString();
            document.getElementById('stBy').textContent = d.totalApprovers.toLocaleString();
            eaRender(d.rows, d.total, d.page, d.pageSize);
        });
    }

    function eaTime(v, cls) {
        return v ? '<span class="ea-time ' + cls + '">' + (cls === 'in' ? '&#x2192;' : '&#x2190;') + ' ' + eaEsc(v) + '</span>' : '<span class="ea-time none">&mdash;</span>';
    }
    // location from latitude / longitude: external-location.js
    function eaLocName(loc) { return eaGeoText(loc); }
    function eaLocLine(loc, tag) { return eaLocHtml(loc, tag); }

    function eaRender(rows, total, page, size) {
        eaState.rows = rows;
        document.getElementById('eaCount').textContent = total.toLocaleString() + (total === 1 ? ' record' : ' records');
        var body = document.getElementById('eaBody');
        if (!rows.length) {
            body.innerHTML = '<tr><td colspan="12"><div class="ea-empty"><span class="icon">&#x1F4ED;</span><p>No ' + eaWord().toLowerCase() + ' attendance found for the selected filters.</p></div></td></tr>';
            document.getElementById('eaInfo').textContent = 'Showing 0 of 0';
            document.getElementById('eaPager').innerHTML = '';
            return;
        }
        var start = (page - 1) * size, html = [];
        for (var i = 0; i < rows.length; i++) {
            var r = rows[i], loc = eaLocLine(r.inLocation, 'in') + eaLocLine(r.outLocation, 'out');
            html.push('<tr class="ea-row" id="eaRow' + i + '">' +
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
                '<td><button type="button" class="ea-pcount" onclick="eaDetail(' + i + ')" title="Show all punches">' + r.punchCount + ' &#x25BE;</button></td>' +
                '<td><div class="ea-by"><b>' + eaEsc(r.actionBy || '-') + '</b>' + (r.actionByUser && r.actionByUser !== r.actionBy ? '<small>@' + eaEsc(r.actionByUser) + '</small>' : '') + '</div></td>' +
                '<td class="ea-at">' + eaEsc(r.actionAt) + '</td></tr>');
        }
        body.innerHTML = html.join('');
        eaGeoFill();
        document.getElementById('eaInfo').textContent = 'Showing ' + (start + 1).toLocaleString() + ' - ' + (start + rows.length).toLocaleString() + ' of ' + total.toLocaleString();
        eaPager(page, Math.ceil(total / size));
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

    /* Excel / Print: every row of the current filter */
    function eaExport(kind) {
        var params = eaParams(1, 0);
        if (!params) return;
        eaLoading(true, kind === 'excel' ? 'Preparing Excel...' : 'Preparing print...');
        eaCall(params, function (d) {
            if (!d.rows.length) { eaToast('There is nothing to ' + (kind === 'excel' ? 'export' : 'print') + '.'); return; }
            var w = eaWord(), title = document.getElementById('eaTitle').textContent;
            var ddl = document.getElementById('ddlDepartment'), dept = ddl.options[ddl.selectedIndex] ? ddl.options[ddl.selectedIndex].text : 'All';
            var dateBy = document.getElementById('ddlDateBy');
            var filter = dateBy.options[dateBy.selectedIndex].text + ': ' + params.fromDate + ' to ' + params.toDate + '  |  Department: ' + dept +
                (params.search ? '  |  Search: ' + params.search : '') + '  |  Records: ' + d.total + ', Punches: ' + d.totalPunches;
            var head = ['SL', 'Employee', 'Card No', 'Proximity No', 'Department', 'Designation', 'Date', 'In Time', 'Out Time', 'In Location', 'Out Location', 'Punches', w + ' By', w + ' At'];
            var t = '<table border="1" cellspacing="0" cellpadding="4"><thead><tr>';
            for (var h = 0; h < head.length; h++) t += '<th>' + eaEsc(head[h]) + '</th>';
            t += '</tr></thead><tbody>';
            for (var i = 0; i < d.rows.length; i++) {
                var r = d.rows[i];
                var cells = [i + 1, r.empName, r.cardNo, r.proximityNo, r.dptName, r.dsgName, r.punchDate, r.inTime, r.outTime,
                    eaLocName(r.inLocation), eaLocName(r.outLocation), r.punchCount, r.actionBy, r.actionAt];
                t += '<tr>';
                for (var c = 0; c < cells.length; c++) t += '<td' + (c === 2 || c === 3 ? ' style="mso-number-format:\'\\@\'"' : '') + '>' + eaEsc(cells[c]) + '</td>';
                t += '</tr>';
            }
            t += '</tbody></table>';
            var top = '<h2 style="margin:0">' + eaEsc(eaCompany) + '</h2><h3 style="margin:4px 0">' + eaEsc(title) + '</h3><p style="margin:0 0 10px;font-size:12px">' + eaEsc(filter) + '</p>';

            if (kind === 'excel') {
                var html = '<html xmlns:o="urn:schemas-microsoft-com:office:office" xmlns:x="urn:schemas-microsoft-com:office:excel"><head><meta charset="utf-8"></head><body>' + top + t + '</body></html>';
                var blob = new Blob(['\ufeff' + html], { type: 'application/vnd.ms-excel' });
                var a = document.createElement('a');
                a.href = URL.createObjectURL(blob);
                a.download = 'External_Attendance_' + w + '_' + params.fromDate + '_to_' + params.toDate + '.xls';
                document.body.appendChild(a); a.click(); document.body.removeChild(a);
                setTimeout(function () { URL.revokeObjectURL(a.href); }, 2000);
            } else {
                var win = window.open('', '_blank');
                if (!win) { eaToast('Please allow pop-ups to print.'); return; }
                win.document.write('<html><head><title>' + eaEsc(title) + '</title><style>' +
                    'body{font-family:Segoe UI,Arial,sans-serif;padding:16px;color:#111}h2,h3{text-align:center}p{text-align:center;color:#555}' +
                    'table{width:100%;border-collapse:collapse;font-size:11px}th{background:#f1f5f9}th,td{border:1px solid #cbd5e1;padding:4px 6px;text-align:left}' +
                    '.foot{margin-top:10px;font-size:10px;color:#777;text-align:right}@page{size:landscape;margin:10mm}' +
                    '</style></head><body>' + top + t + '<div class="foot">Printed: ' + new Date().toLocaleString() + '</div></body></html>');
                win.document.close();
                win.focus();
                setTimeout(function () { win.print(); }, 300);
            }
        });
    }

    $(function () {
        eaApplyType();
        $('#eaSearchAny').on('input', function () {
            clearTimeout(eaState.timer);
            eaState.timer = setTimeout(function () { eaLoad(1); }, 450);
        }).on('keydown', function (e) {
            if (e.key === 'Enter') { e.preventDefault(); clearTimeout(eaState.timer); eaLoad(1); }
        });
        $('#txtFromDate, #txtToDate').on('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); eaLoad(1); } });
        eaLoad(1);
    });
</script>
</asp:Content>
