<%@ Page Title="Leave Type & Policy" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="leaveTypeEntry.aspx.cs" Inherits="SigmaERP.hrms.Leave.leaveTypeEntry" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .lt-page { padding: 1.5rem; background: #f5f6fa; min-height: 100vh; }
        .lt-page h1 { font-size: 19px; font-weight: 600; color: #1e293b; margin: 0 0 1rem; }
        .lt-tabs { display: flex; gap: 8px; margin-bottom: 1rem; }
        .lt-tabs button { height: 38px; padding: 0 18px; border-radius: 8px; border: 1px solid #cbd5e1; background: #fff; color: #475569; font-size: 13px; font-weight: 500; }
        .lt-tabs button.active { background: #4f46e5; border-color: #4f46e5; color: #fff; }
        .lt-card { background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 1.1rem 1.25rem; margin-bottom: 1rem; }
        .lt-card h2 { font-size: 14px; font-weight: 600; color: #1e293b; margin: 0 0 .9rem; }
        .lt-form { display: grid; grid-template-columns: 2fr 1fr 1fr 1fr auto auto; gap: 12px; align-items: end; }
        .lt-form.policy { grid-template-columns: minmax(220px, 360px); margin-bottom: 1rem; }
        .lt-page label { font-size: 12px; color: #475569; font-weight: 500; margin: 0 0 5px; display: block; }
        .lt-page input[type=text], .lt-page input[type=number], .lt-page select { height: 38px; width: 100%; border: 1px solid #cbd5e1; border-radius: 8px; padding: 0 10px; font-size: 13px; color: #1e293b; background: #fff; }
        .lt-page input:disabled, .lt-page select:disabled { background: #f1f5f9; }
        .lt-page .lt-bad { border-color: #dc2626 !important; background: #fef2f2 !important; }
        .lt-check { display: flex !important; align-items: center; gap: 6px; height: 38px; margin: 0 !important; }
        .lt-btns { display: flex; gap: 8px; }
        .lt-btn { height: 38px; padding: 0 16px; border-radius: 8px; border: 1px solid #cbd5e1; background: #fff; color: #475569; font-size: 13px; font-weight: 500; white-space: nowrap; }
        .lt-btn.primary { background: #4f46e5; border-color: #4f46e5; color: #fff; }
        .lt-btn.small { height: 30px; padding: 0 11px; font-size: 12px; }
        .lt-btn.danger { color: #b91c1c; border-color: #fca5a5; }
        .lt-btn:disabled { opacity: .5; cursor: not-allowed; }
        .lt-scroll { overflow-x: auto; }
        .lt-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .lt-table th { background: #f8fafc; color: #64748b; font-size: 12px; font-weight: 600; padding: .6rem .75rem; border-bottom: 1px solid #e2e8f0; text-align: left; white-space: nowrap; }
        .lt-table td { padding: .55rem .75rem; border-bottom: 1px solid #f1f5f9; color: #334155; vertical-align: middle; }
        .lt-slabs { max-width: 760px; margin-bottom: .8rem; }
        .lt-date { display: flex; gap: 6px; }
        .lt-badge { font-size: 11.5px; border-radius: 20px; padding: 2px 10px; background: #f1f5f9; color: #64748b; white-space: nowrap; }
        .lt-badge.on { background: #dcfce7; color: #15803d; }
        .lt-chip { display: inline-block; font-size: 12px; background: #f1f5f9; border-radius: 6px; padding: 2px 8px; margin: 2px; white-space: nowrap; }
        .lt-chip.bad { background: #fee2e2; color: #b91c1c; }
        .lt-note { font-size: 12px; color: #64748b; margin: 0 0 .9rem; }
        @media (max-width: 992px) { .lt-form { grid-template-columns: 1fr 1fr; } }
        @media (max-width: 600px) { .lt-form { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
<div class="lt-page" id="ltPage">
    <h1>Leave Type &amp; Policy</h1>

    <div class="lt-tabs">
        <button type="button" id="tabType" class="active" onclick="ltTab('Type')">Leave Type</button>
        <button type="button" id="tabPolicy" onclick="ltTab('Policy')">Leave Policy</button>
    </div>

    <div id="paneType">
        <div class="lt-card" id="typeForm">
            <h2 id="typeTitle">Add Leave Type</h2>
            <div class="lt-form">
                <div><label for="tName">Leave Name *</label><input type="text" id="tName" maxlength="50" placeholder="Casual Leave" autocomplete="off" /></div>
                <div><label for="tCode">Leave Code *</label><input type="text" id="tCode" maxlength="7" placeholder="c/l" autocomplete="off" /></div>
                <div><label for="tShort">Short Name *</label><input type="text" id="tShort" maxlength="3" placeholder="CL" autocomplete="off" /></div>
                <div><label for="tOrder">Order *</label><input type="number" id="tOrder" min="1" step="1" /></div>
                <label class="lt-check"><input type="checkbox" id="tActive" checked="checked" /> Active</label>
                <div class="lt-btns">
                    <button type="button" class="lt-btn primary" id="tSave" onclick="ltSaveType()">Save</button>
                    <button type="button" class="lt-btn" onclick="ltClearType()">Clear</button>
                </div>
            </div>
        </div>
        <div class="lt-card lt-scroll">
            <table class="lt-table">
                <thead><tr><th>SL</th><th>Leave Name</th><th>Leave Code</th><th>Short Name</th><th>Order</th><th>Status</th><th>Action</th></tr></thead>
                <tbody id="typeBody"><tr><td colspan="7">Loading...</td></tr></tbody>
            </table>
        </div>
    </div>

    <div id="panePolicy" style="display:none">
        <div class="lt-card" id="policyForm">
            <h2 id="policyTitle">Add Leave Policy</h2>
            <p class="lt-note">Leave days an employee gets in the joining year, by joining date. Leave types come from Leave &gt; Configuration.</p>
            <div class="lt-form policy">
                <div><label for="pLeave">Leave Type *</label><select id="pLeave"></select></div>
            </div>
            <div class="lt-scroll">
                <table class="lt-table lt-slabs">
                    <thead><tr><th>Joining From</th><th>Joining To</th><th style="width:110px">Days</th><th style="width:60px"></th></tr></thead>
                    <tbody id="slabBody"></tbody>
                </table>
            </div>
            <div class="lt-btns">
                <button type="button" class="lt-btn" onclick="ltAddSlab()">+ Add Row</button>
                <button type="button" class="lt-btn primary" id="pSave" onclick="ltSavePolicy()">Save</button>
                <button type="button" class="lt-btn" onclick="ltClearPolicy()">Clear</button>
            </div>
        </div>
        <div class="lt-card lt-scroll">
            <table class="lt-table">
                <thead><tr><th>SL</th><th>Leave Type</th><th>Policy (joining date: days)</th><th>Action</th></tr></thead>
                <tbody id="policyBody"><tr><td colspan="4">Loading...</td></tr></tbody>
            </table>
        </div>
    </div>
</div>

<script>
    var ltUrl = '<%= ResolveUrl("~/hrms/Leave/leaveTypeEntry.aspx") %>';
    var ltCan = { add: <%= CanAdd ? "true" : "false" %>, update: <%= CanUpdate ? "true" : "false" %>, del: <%= CanDelete ? "true" : "false" %> };
    var ltData = { types: [], leaves: [], policies: [] };
    var ltEditType = null, ltEditPolicy = null, ltBusy = false;
    var ltMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    var ltMonthDays = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];   // 29 Feb does not exist every year

    function ltEl(id) { return document.getElementById(id); }
    function ltPad(n) { return (n < 10 ? '0' : '') + n; }
    function ltEsc(s) {
        return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
            return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
        });
    }
    function ltMessage(ok, text) { Swal.fire({ icon: ok ? 'success' : 'error', text: text, timer: ok ? 1800 : undefined, showConfirmButton: !ok }); }
    function ltConfirm(text, button, done) {
        Swal.fire({ icon: 'warning', text: text, showCancelButton: true, confirmButtonText: button }).then(function (r) { if (r.isConfirmed) done(); });
    }

    function ltCall(method, data, done) {
        if (ltBusy) return;
        ltBusy = true;
        $.ajax({ url: ltUrl + '/' + method, type: 'POST', contentType: 'application/json; charset=utf-8', dataType: 'json', data: JSON.stringify(data || {}) })
            .always(function () { ltBusy = false; })
            .done(function (r) { if (r.d.success) done(r.d); else ltMessage(false, r.d.message); })
            .fail(function () { ltMessage(false, 'Request failed. Please reload the page and try again.'); });
    }

    function ltLoad() {
        ltCall('GetAll', {}, function (d) {
            ltData = d;
            ltClearType();
            ltClearPolicy();
            ltRenderTypes();
            ltRenderPolicies();
        });
    }

    function ltTab(name) {
        ['Type', 'Policy'].forEach(function (t) {
            ltEl('pane' + t).style.display = t === name ? '' : 'none';
            ltEl('tab' + t).className = t === name ? 'active' : '';
        });
    }

    function ltActions(kind, i) {
        return '<div class="lt-btns">'
            + (ltCan.update ? '<button type="button" class="lt-btn small" onclick="ltEdit' + kind + 'At(' + i + ')">Edit</button>' : '')
            + (ltCan.del ? '<button type="button" class="lt-btn small danger" onclick="ltDelete' + kind + 'At(' + i + ')">Delete</button>' : '') + '</div>';
    }

    /* ---------- Leave type ---------- */
    function ltRenderTypes() {
        ltEl('typeBody').innerHTML = ltData.types.map(function (t, i) {
            return '<tr><td>' + (i + 1) + '</td><td>' + ltEsc(t.name) + '</td><td>' + ltEsc(t.code) + '</td><td>' + ltEsc(t.shortName) + '</td><td>' + t.order
                + '</td><td><span class="lt-badge' + (t.isActive ? ' on">Active' : '">Inactive') + '</span></td><td>' + ltActions('Type', i) + '</td></tr>';
        }).join('') || '<tr><td colspan="7">No leave type found.</td></tr>';
    }

    function ltClearType() {
        ltEditType = null;
        ltEl('typeTitle').textContent = 'Add Leave Type';
        ltEl('tSave').textContent = 'Save';
        ltEl('tSave').disabled = !ltCan.add;
        ltEl('tName').value = ltEl('tCode').value = ltEl('tShort').value = '';
        ltEl('tCode').disabled = false;
        ltEl('tCode').title = '';
        ltEl('tOrder').value = ltData.types.reduce(function (m, t) { return Math.max(m, t.order); }, 0) + 1;
        ltEl('tActive').checked = true;
    }

    function ltEditTypeRow(t) {
        ltEditType = t;
        ltEl('typeTitle').textContent = 'Edit Leave Type';
        ltEl('tSave').textContent = 'Update';
        ltEl('tSave').disabled = false;
        ltEl('tName').value = t.name;
        ltEl('tCode').value = t.code;
        ltEl('tCode').disabled = t.inUse;
        ltEl('tCode').title = t.inUse ? 'Used in Leave Configuration, so the code can not be changed.' : '';
        ltEl('tShort').value = t.shortName;
        ltEl('tOrder').value = t.order;
        ltEl('tActive').checked = t.isActive;
        ltEl('typeForm').scrollIntoView({ block: 'center' });
    }
    function ltEditTypeAt(i) { ltEditTypeRow(ltData.types[i]); }

    function ltSaveType() {
        var order = Number(ltEl('tOrder').value);
        if (!ltEl('tName').value.trim() || !ltEl('tCode').value.trim() || !ltEl('tShort').value.trim())
            return ltMessage(false, 'Please fill Leave Name, Leave Code and Short Name.');
        if (!(order >= 1 && order <= 9999 && order % 1 === 0)) return ltMessage(false, 'Order must be a whole number from 1 to 9999.');
        ltCall('SaveType', {
            oldCode: ltEditType ? ltEditType.code : '', oldOrder: ltEditType ? ltEditType.order : 0,
            name: ltEl('tName').value, code: ltEl('tCode').value, shortName: ltEl('tShort').value, order: order, isActive: ltEl('tActive').checked
        }, ltSaved);
    }

    function ltDeleteTypeAt(i) {
        var t = ltData.types[i];
        ltConfirm('Delete leave type "' + t.name + '"?', 'Delete', function () { ltCall('DeleteType', { code: t.code, order: t.order }, ltSaved); });
    }

    function ltSaved(d) { ltMessage(true, d.message); ltLoad(); }

    /* ---------- Leave policy ---------- */
    // "06-30" -> { m: 6, d: 30 }, null when there is no such date
    function ltParse(s) {
        var p = /^(\d\d)-(\d\d)$/.exec(s || '');
        if (!p) return null;
        var m = Number(p[1]), d = Number(p[2]);
        return m >= 1 && m <= 12 && d >= 1 && d <= ltMonthDays[m - 1] ? { m: m, d: d } : null;
    }
    function ltDateText(s) { var p = ltParse(s); return p ? ltPad(p.d) + ' ' + ltMonths[p.m - 1] : (s || '?'); }
    function ltDayNo(s) { var p = ltParse(s); return ltMonthDays.slice(0, p.m - 1).reduce(function (a, b) { return a + b; }, 0) + p.d; }
    function ltFromDayNo(n) { var m = 0; while (n > ltMonthDays[m]) { n -= ltMonthDays[m]; m++; } return ltPad(m + 1) + '-' + ltPad(n); }

    // rows with a wrong date or overlapping another row
    function ltBadRows(slabs) {
        return slabs.map(function (a, i) {
            if (!ltParse(a.startDate) || !ltParse(a.endDate) || a.startDate > a.endDate) return true;
            return slabs.some(function (b, j) { return i !== j && a.startDate <= b.endDate && b.startDate <= a.endDate; });
        });
    }

    function ltRenderPolicies() {
        ltEl('policyBody').innerHTML = ltData.policies.map(function (p, i) {
            var bad = ltBadRows(p.slabs);
            var chips = p.slabs.map(function (s, k) {
                return '<span class="lt-chip' + (bad[k] ? ' bad" title="Wrong or overlapping date' : '') + '">'
                    + ltEsc(ltDateText(s.startDate)) + ' - ' + ltEsc(ltDateText(s.endDate)) + ': <b>' + ltEsc(s.days) + '</b></span>';
            }).join('');
            return '<tr><td>' + (i + 1) + '</td><td>' + (p.name ? ltEsc(p.name) + ' (' + ltEsc(p.code) + ')' : 'Not in Leave Configuration')
                + '</td><td>' + (chips || '-') + '</td><td>' + ltActions('Policy', i) + '</td></tr>';
        }).join('') || '<tr><td colspan="4">No leave policy found.</td></tr>';
    }

    function ltFillLeaves(selected) {
        // one policy per leave type: on Add only the leave types without a policy are listed
        var used = ltData.policies.map(function (p) { return p.leaveTypeId; });
        var list = ltData.leaves.filter(function (l) { return selected ? l.id === selected : used.indexOf(l.id) < 0; });
        ltEl('pLeave').innerHTML = (selected ? '' : '<option value="0">' + (list.length ? 'Select' : 'No leave type without a policy') + '</option>')
            + list.map(function (l) { return '<option value="' + l.id + '">' + ltEsc(l.name) + ' (' + ltEsc(l.code) + ')</option>'; }).join('');
        ltEl('pLeave').disabled = !!selected;
    }

    function ltDateCell(value) {
        var p = /^(\d\d)-(\d\d)$/.exec(value || ''), m = p ? Number(p[1]) : 0, d = p ? Number(p[2]) : 0, i;
        var html = '<div class="lt-date"><select aria-label="Day"><option value="">Day</option>';
        for (i = 1; i <= 31; i++) html += '<option value="' + ltPad(i) + '"' + (i === d ? ' selected' : '') + '>' + i + '</option>';
        html += '</select><select aria-label="Month"><option value="">Month</option>';
        for (i = 1; i <= 12; i++) html += '<option value="' + ltPad(i) + '"' + (i === m ? ' selected' : '') + '>' + ltMonths[i - 1] + '</option>';
        return html + '</select></div>';
    }

    function ltSlabRow(s) {
        var tr = document.createElement('tr');
        tr.innerHTML = '<td>' + ltDateCell(s.startDate) + '</td><td>' + ltDateCell(s.endDate) + '</td><td><input type="number" min="0" max="365" step="1" aria-label="Days" value="'
            + ltEsc(s.days) + '" /></td><td><button type="button" class="lt-btn small danger" title="Remove row" onclick="ltRemoveSlab(this)">&times;</button></td>';
        ltEl('slabBody').appendChild(tr);
    }

    function ltReadSlabs() {
        return Array.prototype.map.call(ltEl('slabBody').rows, function (tr) {
            var s = tr.querySelectorAll('select');
            return { startDate: s[1].value + '-' + s[0].value, endDate: s[3].value + '-' + s[2].value, days: tr.querySelector('input').value.trim() };
        });
    }

    // colours the wrong rows, returns their count
    function ltMark() {
        var bad = ltBadRows(ltReadSlabs()), count = 0;
        Array.prototype.forEach.call(ltEl('slabBody').rows, function (tr, i) {
            if (bad[i]) count++;
            Array.prototype.forEach.call(tr.querySelectorAll('select'), function (s) { s.classList.toggle('lt-bad', bad[i]); });
        });
        return count;
    }

    // a new row starts the day after the last one
    function ltAddSlab() {
        var slabs = ltReadSlabs(), last = slabs[slabs.length - 1], start = '';
        if (!last) start = '01-01';
        else if (ltParse(last.endDate) && last.endDate !== '12-31') start = ltFromDayNo(ltDayNo(last.endDate) + 1);
        ltSlabRow({ startDate: start, endDate: '', days: '' });
    }
    function ltRemoveSlab(button) { ltEl('slabBody').removeChild(button.closest('tr')); }

    function ltClearPolicy() {
        ltEditPolicy = null;
        ltEl('policyTitle').textContent = 'Add Leave Policy';
        ltEl('pSave').textContent = 'Save';
        ltEl('pSave').disabled = !ltCan.add;
        ltEl('slabBody').innerHTML = '';
        ltFillLeaves(0);
        ltAddSlab();
    }

    function ltEditPolicyAt(i) {
        var p = ltData.policies[i];
        if (!p.name) return ltMessage(false, 'This leave type is no longer in Leave Configuration. The policy can only be deleted.');
        ltEditPolicy = p;
        ltEl('policyTitle').textContent = 'Edit Leave Policy';
        ltEl('pSave').textContent = 'Update';
        ltEl('pSave').disabled = false;
        ltFillLeaves(p.leaveTypeId);
        ltEl('slabBody').innerHTML = '';
        p.slabs.forEach(ltSlabRow);
        if (!p.slabs.length) ltAddSlab();
        ltMark();
        ltEl('policyForm').scrollIntoView({ block: 'start' });
    }

    function ltGaps(slabs) {
        var next = 1, gaps = [];
        slabs.slice().sort(function (a, b) { return a.startDate < b.startDate ? -1 : 1; }).forEach(function (s) {
            var from = ltDayNo(s.startDate);
            if (from > next) gaps.push(ltDateText(ltFromDayNo(next)) + ' - ' + ltDateText(ltFromDayNo(from - 1)));
            next = ltDayNo(s.endDate) + 1;
        });
        if (next <= 365) gaps.push(ltDateText(ltFromDayNo(next)) + ' - 31 Dec');
        return gaps;
    }

    function ltSavePolicy() {
        var id = ltEditPolicy ? ltEditPolicy.id : 0, leaveTypeId = Number(ltEl('pLeave').value), slabs = ltReadSlabs();
        if (!leaveTypeId) return ltMessage(false, 'Please select a leave type.');
        if (!slabs.length) return ltMessage(false, 'Please add at least one date range.');
        if (ltMark()) return ltMessage(false, 'The red rows have a wrong or overlapping date. Please correct them. (29 Feb is not allowed, use 28 Feb.)');
        if (slabs.some(function (s) { return !/^\d{1,3}$/.test(s.days) || Number(s.days) > 365; })) return ltMessage(false, 'Days must be a whole number from 0 to 365.');

        var save = function () { ltCall('SavePolicy', { id: id, leaveTypeId: leaveTypeId, slabs: slabs }, ltSaved); };
        var gaps = ltGaps(slabs);
        if (gaps.length) ltConfirm('No range covers ' + gaps.join(', ') + '. Employees joining on these dates will get 0 days. Save anyway?', 'Save', save);
        else save();
    }

    function ltDeletePolicyAt(i) {
        var p = ltData.policies[i];
        ltConfirm('Delete the policy of "' + (p.name || 'unknown leave type') + '"?', 'Delete', function () { ltCall('DeletePolicy', { id: p.id }, ltSaved); });
    }

    ltEl('slabBody').addEventListener('change', ltMark);
    // Enter must not submit the page form
    ltEl('ltPage').addEventListener('keydown', function (e) { if (e.key === 'Enter' && e.target.tagName === 'INPUT') e.preventDefault(); });
    $(ltLoad);
</script>
</asp:Content>
