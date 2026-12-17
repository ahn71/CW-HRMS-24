<%@ Page Title="Manually Monthly Attendance" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="manual_attendance_monthly.aspx.cs" Inherits="SigmaERP.attendance.manual_attendance_monthly" %>
<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="asp" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <%-- jQuery is loaded by HRMS.Master --%>
    <style type="text/css">
        .mam {
            --mam-primary: #27235C;
            --mam-primary-soft: #ECEBF7;
            --mam-accent: #4C46B6;
            --mam-success: #13875B;
            --mam-success-soft: #E3F5EC;
            --mam-danger: #C0392B;
            --mam-danger-soft: #FBE9E7;
            --mam-warn: #B7791F;
            --mam-warn-soft: #FFF5DB;
            --mam-info: #2563A8;
            --mam-info-soft: #E3EEFA;
            --mam-text: #1F2333;
            --mam-muted: #6B7085;
            --mam-border: #E3E5EE;
            --mam-surface: #FFFFFF;
            --mam-bg: #F5F6FA;
            color: var(--mam-text);
            padding: 4px 0 24px;
        }
        .mam * { box-sizing: border-box; }

        /* hide the raw "type->message" text, it is rendered in #mamAlert */
        #lblMessage { display: none; }

        /* ===== cards ===== */
        .mam-card {
            background: var(--mam-surface);
            border: 1px solid var(--mam-border);
            border-radius: 12px;
            box-shadow: 0 1px 3px rgba(20, 22, 50, .06);
            margin-bottom: 16px;
        }
        .mam-card-body { padding: 18px 20px; }

        /* ===== page header ===== */
        .mam-head {
            display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between;
            gap: 12px; padding: 18px 20px;
            background: linear-gradient(120deg, var(--mam-primary) 0%, var(--mam-accent) 100%);
            border-radius: 12px; color: #fff; margin-bottom: 16px;
        }
        .mam-head h2 { margin: 0; font-size: 21px; font-weight: 600; color: #fff; }
        .mam-head p { margin: 4px 0 0; font-size: 13px; color: rgba(255,255,255,.8); }
        .mam-head-icon {
            width: 44px; height: 44px; border-radius: 10px; background: rgba(255,255,255,.15);
            display: inline-flex; align-items: center; justify-content: center; font-size: 20px; margin-right: 14px;
        }
        .mam-head-title { display: flex; align-items: center; }

        /* ===== alert ===== */
        .mam-alert {
            display: none; align-items: flex-start; gap: 10px;
            padding: 12px 16px; border-radius: 10px; margin-bottom: 16px;
            font-size: 14px; border: 1px solid transparent;
        }
        .mam-alert i { margin-top: 2px; }
        .mam-alert-success { background: var(--mam-success-soft); color: var(--mam-success); border-color: #BFE6D2; }
        .mam-alert-error   { background: var(--mam-danger-soft);  color: var(--mam-danger);  border-color: #F3C5BF; }
        .mam-alert-warning { background: var(--mam-warn-soft);    color: var(--mam-warn);    border-color: #F2DFA9; }
        .mam-alert-close { margin-left: auto; cursor: pointer; opacity: .6; background: none; border: 0; color: inherit; font-size: 16px; line-height: 1; }
        .mam-alert-close:hover { opacity: 1; }

        /* ===== filter ===== */
        .mam-filter {
            display: grid; gap: 14px 16px; align-items: end;
            grid-template-columns: minmax(200px, 2fr) minmax(140px, 1fr) minmax(160px, 1.3fr) auto;
        }
        .mam-field label {
            display: block; margin: 0 0 6px; font-size: 12px; font-weight: 600;
            color: var(--mam-muted); text-transform: uppercase; letter-spacing: .04em;
        }
        .mam-field label .req { color: var(--mam-danger); }
        .mam .mam-input {
            width: 100% !important; height: 40px; padding: 0 12px; margin: 0;
            border: 1px solid var(--mam-border); border-radius: 8px; background: #fff;
            font-size: 14px; color: var(--mam-text); transition: border-color .15s, box-shadow .15s;
        }
        .mam .mam-input:focus { outline: none; border-color: var(--mam-accent); box-shadow: 0 0 0 3px rgba(76,70,182,.15); }
        .mam .mam-input:disabled { background: #F1F2F6; color: #A3A7B7; cursor: not-allowed; }
        /* searchable employee dropdown (select2) aligned to .mam-input look */
        .mam .select2-container { width: 100% !important; }
        .mam .select2-container--default .select2-selection--single {
            height: 40px; border: 1px solid var(--mam-border); border-radius: 8px; background: #fff;
            display: flex; align-items: center;
        }
        .mam .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 38px; padding-left: 12px; font-size: 14px; color: var(--mam-text);
        }
        .mam .select2-container--default .select2-selection--single .select2-selection__arrow { height: 38px; }
        .mam .select2-container--default.select2-container--focus .select2-selection--single {
            border-color: var(--mam-accent); box-shadow: 0 0 0 3px rgba(76,70,182,.15);
        }

        /* ===== buttons ===== */
        .mam .mam-btn {
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            height: 40px; padding: 0 18px; margin: 0; border-radius: 8px; border: 1px solid transparent;
            font-size: 14px; font-weight: 600; cursor: pointer; text-decoration: none; white-space: nowrap;
            transition: background .15s, box-shadow .15s, transform .05s;
        }
        .mam .mam-btn:active { transform: translateY(1px); }
        .mam .mam-btn-primary { background: var(--mam-primary); color: #fff; }
        .mam .mam-btn-primary:hover { background: var(--mam-accent); color: #fff; }
        .mam .mam-btn-success { background: var(--mam-success); color: #fff; }
        .mam .mam-btn-success:hover { background: #0F6E4A; color: #fff; }
        .mam .mam-btn-light { background: #fff; color: var(--mam-text); border-color: var(--mam-border); }
        .mam .mam-btn-light:hover { background: var(--mam-bg); color: var(--mam-text); }
        .mam .mam-btn-ghost { background: rgba(255,255,255,.15); color: #fff; border-color: rgba(255,255,255,.3); }
        .mam .mam-btn-ghost:hover { background: rgba(255,255,255,.25); color: #fff; }

        /* ===== employee strip ===== */
        .mam-emp { display: flex; align-items: center; gap: 14px; }
        .mam-emp:empty { display: none; }
        .mam-emp-avatar {
            flex: 0 0 auto; width: 48px; height: 48px; border-radius: 50%;
            background: var(--mam-primary-soft); color: var(--mam-primary);
            display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: 17px;
        }
        .mam-emp-name { font-size: 17px; font-weight: 600; }
        .mam-emp-meta { display: flex; flex-wrap: wrap; gap: 6px 8px; margin-top: 6px; }
        .mam-chip {
            display: inline-flex; align-items: center; gap: 5px; padding: 3px 10px; border-radius: 999px;
            background: var(--mam-bg); border: 1px solid var(--mam-border); font-size: 12px; color: var(--mam-muted);
        }
        .mam-chip b { color: var(--mam-text); font-weight: 600; }

        /* ===== stats ===== */
        .mam-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(120px, 1fr)); gap: 12px; margin-bottom: 16px; }
        .mam-stat {
            background: var(--mam-surface); border: 1px solid var(--mam-border); border-radius: 10px;
            padding: 12px 14px; border-left: 4px solid var(--mam-border);
        }
        .mam-stat-label { font-size: 12px; color: var(--mam-muted); }
        .mam-stat-value { font-size: 22px; font-weight: 700; line-height: 1.2; margin-top: 2px; font-variant-numeric: tabular-nums; }
        .mam-stat.total  { border-left-color: var(--mam-primary); }
        .mam-stat.work   { border-left-color: var(--mam-success); }
        .mam-stat.wh     { border-left-color: #E0A526; }
        .mam-stat.lv     { border-left-color: var(--mam-info); }
        .mam-stat.filled { border-left-color: var(--mam-accent); }

        /* ===== toolbar ===== */
        .mam-toolbar {
            display: flex; flex-wrap: wrap; align-items: flex-end; justify-content: space-between; gap: 12px;
            padding: 14px 20px; border-bottom: 1px solid var(--mam-border);
        }
        .mam-toolbar-group { display: flex; flex-wrap: wrap; align-items: flex-end; gap: 10px; }
        .mam-toolbar .mam-field { width: 140px; }
        .mam-legend { display: flex; flex-wrap: wrap; gap: 8px; font-size: 12px; color: var(--mam-muted); }
        .mam-legend span { display: inline-flex; align-items: center; gap: 6px; }
        .mam-legend i { width: 12px; height: 12px; border-radius: 3px; display: inline-block; }

        /* ===== table ===== */
        .mam-table-wrap { overflow-x: auto; max-height: 620px; overflow-y: auto; }
        .mam-table { width: 100%; border-collapse: separate !important; border-spacing: 0; font-size: 13px; border: 0 !important; }
        .mam-table th {
            position: sticky; top: 0; z-index: 1;
            background: #F7F7FB; color: var(--mam-muted); font-size: 11px; font-weight: 700;
            text-transform: uppercase; letter-spacing: .05em; text-align: left;
            padding: 11px 12px; border-bottom: 1px solid var(--mam-border); white-space: nowrap;
        }
        .mam-table td { padding: 8px 12px; border-bottom: 1px solid #EFF0F5; vertical-align: middle; background: #fff; }
        .mam-table tr:hover td { background: #FAFAFD; }
        .mam-table td.c, .mam-table th.c { text-align: center; }
        .mam-table td.sl { color: var(--mam-muted); font-variant-numeric: tabular-nums; width: 50px; }
        .mam-table td.emp { color: var(--mam-muted); white-space: nowrap; }
        .mam-table td.date { font-weight: 600; white-space: nowrap; font-variant-numeric: tabular-nums; }
        .mam-table td.day { color: var(--mam-muted); white-space: nowrap; }
        .mam-table td.shift { white-space: nowrap; }
        .mam-shift { display: inline-flex; align-items: center; gap: 5px; padding: 2px 9px; border-radius: 6px;
            background: var(--mam-primary-soft); color: var(--mam-primary); font-size: 12px; font-weight: 600; font-variant-numeric: tabular-nums; }
        .mam-shift i { opacity: .7; }
        .mam-table tr td:first-child { border-left: 3px solid transparent; }

        .mam-table tr.row-wh td { background: #FFFBEF; }
        .mam-table tr.row-wh td:first-child { border-left-color: #E0A526; }
        .mam-table tr.row-lv td { background: #F3F8FE; }
        .mam-table tr.row-lv td:first-child { border-left-color: var(--mam-info); }
        .mam-table tr.row-locked td { background: #F6F7F9; color: #A3A7B7; }
        .mam-table tr.row-locked td:first-child { border-left-color: #C9CCD6; }
        .mam-table tr.row-today td.date::after {
            content: "Today"; margin-left: 6px; padding: 1px 6px; border-radius: 4px;
            background: var(--mam-primary); color: #fff; font-size: 10px; font-weight: 600;
        }

        .mam .mam-time {
            width: 130px !important; height: 34px; padding: 0 8px; margin: 0 auto; display: block;
            border: 1px solid var(--mam-border); border-radius: 6px; background: #fff;
            font-size: 13px; text-align: center; font-variant-numeric: tabular-nums;
        }
        .mam .mam-time:focus { outline: none; border-color: var(--mam-accent); box-shadow: 0 0 0 3px rgba(76,70,182,.15); }
        .mam .mam-time.has-value { border-color: #B9B5E6; background: #FAFAFF; font-weight: 600; }
        .mam .mam-time.is-changed { border-color: var(--mam-accent); background: #F1F0FF; }
        .mam .mam-time:disabled { background: transparent; border-style: dashed; color: #B5B8C5; cursor: not-allowed; }

        /* status badges */
        .mam-badge {
            display: inline-block; padding: 3px 10px; border-radius: 999px; font-size: 12px; font-weight: 600;
            white-space: nowrap; background: #F0F1F5; color: var(--mam-muted);
        }
        .mam-badge.b-p   { background: var(--mam-success-soft); color: var(--mam-success); }
        .mam-badge.b-l   { background: #FFF0E0; color: #B5651D; }
        .mam-badge.b-a   { background: var(--mam-danger-soft);  color: var(--mam-danger); }
        .mam-badge.b-wh  { background: var(--mam-warn-soft);    color: var(--mam-warn); }
        .mam-badge.b-lv  { background: var(--mam-info-soft);    color: var(--mam-info); }
        .mam-badge.b-exp { background: transparent; color: var(--mam-warn); border: 1px dashed #E8C46A; }

        /* ===== footer bar ===== */
        .mam-footer {
            display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px;
            padding: 14px 20px; border-top: 1px solid var(--mam-border); background: #FBFBFD;
            border-radius: 0 0 12px 12px;
        }
        .mam-footer-note { font-size: 12px; color: var(--mam-muted); max-width: 640px; }
        .mam-footer-actions { display: flex; gap: 10px; }

        /* empty state */
        .mam-empty { text-align: center; padding: 48px 20px; color: var(--mam-muted); }
        .mam-empty i { font-size: 36px; color: #C9CCD6; margin-bottom: 12px; display: block; }
        .mam-empty h4 { margin: 0 0 6px; font-size: 16px; color: var(--mam-text); font-weight: 600; }
        .mam-empty p { margin: 0; font-size: 13px; }

        @media (max-width: 900px) {
            .mam-filter { grid-template-columns: 1fr 1fr; }
        }
        @media (max-width: 560px) {
            .mam-filter { grid-template-columns: 1fr; }
            .mam-toolbar .mam-field { width: 100%; }
            .mam-footer-actions { width: 100%; }
            .mam-footer-actions .mam-btn { flex: 1; }
        }
    </style>
    <script type="text/javascript">
        // ---------- message: render "type->text" from #lblMessage ----------
        function mamRenderMessage() {
            var raw = $.trim($('#lblMessage').text());
            var $box = $('#mamAlert');
            if (raw === '') { $box.hide(); return; }
            var type = 'success', text = raw, idx = raw.indexOf('->');
            if (idx > -1) {
                type = $.trim(raw.substring(0, idx)).toLowerCase();
                text = $.trim(raw.substring(idx + 2));
            }
            if (type !== 'success' && type !== 'warning') type = 'error';
            var icon = type === 'success' ? 'fa-check-circle' : (type === 'warning' ? 'fa-exclamation-triangle' : 'fa-times-circle');
            $box.attr('class', 'mam-alert mam-alert-' + type).css('display', 'flex');
            $box.find('i.mam-alert-icon').attr('class', 'fas ' + icon + ' mam-alert-icon');
            $box.find('.mam-alert-text').text(text);
        }

        // ---------- grid helpers ----------
        function mamUpdateStats() {
            var $rows = $('#gvDays tr[data-daytype]');
            if ($rows.length === 0) return;
            var work = 0, wh = 0, lv = 0, filled = 0;
            $rows.each(function () {
                var type = $(this).attr('data-daytype');
                var locked = $(this).hasClass('row-locked');
                if (type === 'WH') wh++;
                else if (type === 'LV') lv++;
                else if (!locked) work++;
                var $in = $(this).find('input.bulk-in'), $out = $(this).find('input.bulk-out');
                if ($in.val() !== '' && $out.val() !== '') filled++;
            });
            $('#mamStatTotal').text($rows.length);
            $('#mamStatWork').text(work);
            $('#mamStatWH').text(wh);
            $('#mamStatLV').text(lv);
            $('#mamStatFilled').text(filled);
        }

        function mamMarkInput(el) {
            var $el = $(el);
            $el.toggleClass('has-value', $el.val() !== '');
            $el.toggleClass('is-changed', $el.val() !== ($el.attr('data-orig') || ''));
        }

        function mamInitGrid() {
            $('#gvDays input.mam-time').each(function () {
                if ($(this).attr('data-orig') === undefined) $(this).attr('data-orig', $(this).val());
                mamMarkInput(this);
            });
            mamUpdateStats();
        }

        $(document).on('input change', '#gvDays input.mam-time', function () {
            mamMarkInput(this);
            mamUpdateStats();
        });

        $(document).on('click', '#mamAlert .mam-alert-close', function () {
            $('#mamAlert').hide();
        });

        // Fill the default In/Out into empty rows of working days only.
        // Weekend / Holiday / Leave rows stay empty (a punch there would be counted as OT).
        function fillWorkingDays() {
            var inVal = $('#txtDefaultIn').val();
            var outVal = $('#txtDefaultOut').val();
            if (inVal == '' || outVal == '') {
                alert('Please give default In and Out time');
                return;
            }
            $('#gvDays tr[data-daytype]').each(function () {
                var type = $(this).attr('data-daytype');
                if (type == 'WH' || type == 'LV') return;
                var $in = $(this).find('input.bulk-in');
                var $out = $(this).find('input.bulk-out');
                if ($in.is(':disabled')) return;
                if ($in.val() == '' && $out.val() == '') {
                    $in.val(inVal);
                    $out.val(outVal);
                    mamMarkInput($in[0]);
                    mamMarkInput($out[0]);
                }
            });
            mamUpdateStats();
        }

        function clearAllTimes() {
            $('#gvDays input.bulk-in:enabled, #gvDays input.bulk-out:enabled').val('').each(function () { mamMarkInput(this); });
            mamUpdateStats();
        }

        function confirmBulkSave() {
            return confirm('Only changed days and days without any attendance record will be processed.\n' +
                           'Existing machine/manual attendance of those days will be replaced.\n\n' +
                           'Empty day = Weekend / Holiday / Leave / Absent (by roster & setup).\n' +
                           'Punch on Weekend/Holiday = OT.\n\nContinue?');
        }

        // Searchable employee dropdown (name / proximity id). Re-init after each
        // UpdatePanel postback because the panel re-renders a fresh <select>.
        function mamInitEmpSelect() {
            var $el = $('#ddlEmployee');
            if (!$el.length || !$.fn.select2) return;
            if ($el.hasClass('select2-hidden-accessible')) {
                try { $el.select2('destroy'); } catch (e) { }
            }
            $el.select2({
                width: '100%',
                placeholder: 'Search employee by name or id...',
                allowClear: true
            });
        }

        // runs on first load and after every UpdatePanel postback
        function mamOnLoad() {
            mamRenderMessage();
            mamInitEmpSelect();
            mamInitGrid();
        }
        // ScriptManager's scripts load inside the form, so hook in after DOM ready
        $(function () {
            mamOnLoad();
            if (window.Sys && Sys.Application) Sys.Application.add_load(mamOnLoad);
        });
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <asp:ScriptManager ID="ScriptManager1" runat="server" AsyncPostBackTimeout="900"></asp:ScriptManager>
    <asp:UpdatePanel ID="uplMessage" runat="server">
        <ContentTemplate><p class="message" id="lblMessage" clientidmode="Static" runat="server"></p></ContentTemplate>
    </asp:UpdatePanel>

    <div class="mam">
        <!-- header -->
        <div class="mam-head">
            <div class="mam-head-title">
                <span class="mam-head-icon"><i class="fas fa-calendar-alt"></i></span>
                <div>
                    <h2>Manually Monthly Attendance</h2>
                    <p>Set In / Out time date-wise for one employee for a whole month</p>
                </div>
            </div>
            <a class="mam-btn mam-btn-ghost" href="/attendance/attendance.aspx"><i class="fas fa-user-clock"></i> Single Attendance</a>
        </div>

        <!-- message -->
        <div id="mamAlert" class="mam-alert">
            <i class="fas fa-check-circle mam-alert-icon"></i>
            <span class="mam-alert-text"></span>
            <button type="button" class="mam-alert-close" title="Close">&times;</button>
        </div>

        <asp:UpdatePanel ID="UpdatePanel1" runat="server">
            <ContentTemplate>
                <!-- filter -->
                <div class="mam-card">
                    <div class="mam-card-body">
                        <div class="mam-filter">
                            <div class="mam-field">
                                <label>Company <span class="req">*</span></label>
                                <asp:DropDownList ID="ddlCompanyList" runat="server" ClientIDMode="Static" CssClass="mam-input" AutoPostBack="true" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged"></asp:DropDownList>
                            </div>
                            <div class="mam-field">
                                <label>Month <span class="req">*</span></label>
                                <asp:TextBox ID="txtMonth" runat="server" ClientIDMode="Static" autocomplete="off" CssClass="mam-input" placeholder="MM-yyyy"></asp:TextBox>
                                <asp:CalendarExtender ID="txtMonth_CalendarExtender" Format="MM-yyyy" runat="server" TargetControlID="txtMonth"></asp:CalendarExtender>
                            </div>
                            <div class="mam-field">
                                <label>Employee <span class="req">*</span></label>
                                <asp:DropDownList ID="ddlEmployee" runat="server" ClientIDMode="Static" CssClass="mam-input mam-emp-select"></asp:DropDownList>
                            </div>
                            <div class="mam-field">
                                <asp:LinkButton ID="btnLoad" runat="server" CssClass="mam-btn mam-btn-primary" OnClick="btnLoad_Click">
                                    <i class="fas fa-search"></i> Load Month
                                </asp:LinkButton>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- empty state (before load) -->
                <div id="divEmpty" runat="server" class="mam-card">
                    <div class="mam-empty">
                        <i class="far fa-calendar-check"></i>
                        <h4>Select a month and an employee</h4>
                        <p>Every day of the month will open in a grid. Put the In / Out time date-wise.<br />
                           Keep Weekend / Holiday empty &mdash; a punch on those days is counted as OT.</p>
                    </div>
                </div>

                <div id="divGridArea" runat="server" visible="false">
                    <!-- employee -->
                    <div class="mam-card">
                        <div class="mam-card-body">
                            <div id="divEmpInfo" runat="server" class="mam-emp"></div>
                        </div>
                    </div>

                    <!-- stats -->
                    <div class="mam-stats">
                        <div class="mam-stat total"><div class="mam-stat-label">Total Days</div><div class="mam-stat-value" id="mamStatTotal">0</div></div>
                        <div class="mam-stat work"><div class="mam-stat-label">Working Days</div><div class="mam-stat-value" id="mamStatWork">0</div></div>
                        <div class="mam-stat wh"><div class="mam-stat-label">Weekend / Holiday</div><div class="mam-stat-value" id="mamStatWH">0</div></div>
                        <div class="mam-stat lv"><div class="mam-stat-label">Leave</div><div class="mam-stat-value" id="mamStatLV">0</div></div>
                        <div class="mam-stat filled"><div class="mam-stat-label">Time Given</div><div class="mam-stat-value" id="mamStatFilled">0</div></div>
                    </div>

                    <!-- grid -->
                    <div class="mam-card">
                        <div class="mam-toolbar">
                            <div class="mam-toolbar-group">
                                <div class="mam-field">
                                    <label>Default In</label>
                                    <input type="time" id="txtDefaultIn" class="mam-input" />
                                </div>
                                <div class="mam-field">
                                    <label>Default Out</label>
                                    <input type="time" id="txtDefaultOut" class="mam-input" />
                                </div>
                                <button type="button" class="mam-btn mam-btn-primary" onclick="fillWorkingDays();"><i class="fas fa-magic"></i> Fill Working Days</button>
                                <button type="button" class="mam-btn mam-btn-light" onclick="clearAllTimes();"><i class="fas fa-eraser"></i> Clear All</button>
                            </div>
                            <div class="mam-legend">
                                <span><i style="background:#E0A526"></i> Weekend / Holiday</span>
                                <span><i style="background:#2563A8"></i> Leave</span>
                                <span><i style="background:#C9CCD6"></i> Locked</span>
                                <span><i style="background:#4C46B6"></i> Changed</span>
                            </div>
                        </div>

                        <div class="mam-table-wrap">
                            <asp:GridView ID="gvDays" runat="server" ClientIDMode="Static" AutoGenerateColumns="False" DataKeyNames="AttDate,Editable"
                                CssClass="mam-table" GridLines="None" OnRowDataBound="gvDays_RowDataBound">
                                <Columns>
                                    <asp:TemplateField HeaderText="#" HeaderStyle-CssClass="c" ItemStyle-CssClass="sl c">
                                        <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:BoundField DataField="DateText" HeaderText="Date" ItemStyle-CssClass="date" />
                                    <asp:BoundField DataField="DayName" HeaderText="Day" ItemStyle-CssClass="day" />
                                    <asp:TemplateField HeaderText="Shift (Start - End)" HeaderStyle-CssClass="c" ItemStyle-CssClass="c shift">
                                        <ItemTemplate>
                                            <span class="mam-shift"><i class="far fa-clock"></i> <%# HttpUtility.HtmlEncode(Eval("ShiftText")) %></span>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Current Status">
                                        <ItemTemplate>
                                            <span class='mam-badge <%# Eval("BadgeClass") %>'><%# HttpUtility.HtmlEncode(Eval("StatusText")) %></span>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="In Time" HeaderStyle-CssClass="c" ItemStyle-CssClass="c">
                                        <ItemTemplate>
                                            <asp:TextBox ID="txtInTime" runat="server" TextMode="Time" CssClass="mam-time bulk-in" Text='<%# Eval("InTime") %>'></asp:TextBox>
                                            <asp:HiddenField ID="hfOrigIn" runat="server" Value='<%# Eval("InTime") %>' />
                                            <asp:HiddenField ID="hfHasRecord" runat="server" Value='<%# Eval("HasRecord") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Out Time" HeaderStyle-CssClass="c" ItemStyle-CssClass="c">
                                        <ItemTemplate>
                                            <asp:TextBox ID="txtOutTime" runat="server" TextMode="Time" CssClass="mam-time bulk-out" Text='<%# Eval("OutTime") %>'></asp:TextBox>
                                            <asp:HiddenField ID="hfOrigOut" runat="server" Value='<%# Eval("OutTime") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>

                        <div class="mam-footer">
                            <div class="mam-footer-note">
                                <i class="fas fa-info-circle"></i>
                                Only changed days and days without any attendance record are saved.
                                Empty day = Weekend / Holiday / Leave / Absent by roster &amp; setup. Punch on Weekend / Holiday = OT.
                            </div>
                            <div class="mam-footer-actions">
                                <asp:Button ID="btnClose" runat="server" Text="Close" PostBackUrl="~/attendance_default.aspx" CssClass="mam-btn mam-btn-light" />
                                <asp:Button ID="btnSave" runat="server" CssClass="mam-btn mam-btn-success" Text="Save Month" Visible="false" OnClientClick="return confirmBulkSave();" OnClick="btnSave_Click" />
                            </div>
                        </div>
                    </div>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>
