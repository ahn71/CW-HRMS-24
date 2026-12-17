<%@ Page Title="Punishment and Other's Pay" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="Punishment_OthersPay.aspx.cs" Inherits="SigmaERP.payroll.Punishment_OthersPay" %>

<%@ Register Assembly="AjaxControlToolkit" Namespace="AjaxControlToolkit" TagPrefix="asp" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <%--<script src="../scripts/jquery-1.8.2.js"></script>--%>
    <!-- SheetJS: client-side Excel reader (used by the Adjustment-tab Excel import) -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>

    <script type="text/javascript">

        var oldgridcolor;
        function SetMouseOver(element) {
            oldgridcolor = element.style.backgroundColor;
            element.style.backgroundColor = '#ecebf7';
            element.style.cursor = 'pointer';
            // element.style.textDecoration = 'underline';
        }
        function SetMouseOut(element) {
            element.style.backgroundColor = oldgridcolor;
            // element.style.textDecoration = 'none';

        }

        // ---------- Page helpers (HRMS.Master has no adviitJS; its message.js owns the name "showMessage") ----------
        // adjNotify("success->Saved") or adjNotify("Saved", "success"); types: success / warning / error / info
        var adjToastTimer = null;
        function adjNotify(message, type) {
            var text = String(message == null ? "" : message);
            var idx = text.indexOf("->");
            if (idx > -1) { type = text.substring(0, idx); text = text.substring(idx + 2); }
            type = $.trim(type || "info").toLowerCase();
            if (["success", "warning", "error", "info"].indexOf(type) === -1) type = "info";
            text = $.trim(text);
            if (!text) return;

            var $t = $("#adjToast");
            if (!$t.length) {
                $t = $("<div id='adjToast' role='status'><i class='adj-toast-icon fas'></i><span class='adj-toast-text'></span><button type='button' class='adj-toast-close' aria-label='Close'>&times;</button></div>").appendTo(document.body);
                $t.on("click", ".adj-toast-close", function () { $t.removeClass("show"); });
            }
            var icon = { success: "fa-check-circle", warning: "fa-exclamation-triangle", error: "fa-times-circle", info: "fa-info-circle" }[type];
            $t.attr("class", "adj-toast adj-toast-" + type);
            $t.find(".adj-toast-icon").attr("class", "adj-toast-icon fas " + icon);
            $t.find(".adj-toast-text").text(text);
            // restart the slide-in animation
            void $t[0].offsetWidth;
            $t.addClass("show");
            clearTimeout(adjToastTimer);
            adjToastTimer = setTimeout(function () { $t.removeClass("show"); }, type === "error" ? 12000 : 5000);
        }

        // same contract as the old adviitJS validateText: length between min and max, else warn + focus
        function adjValidateText(id, minLength, maxLength, warningMessage) {
            var el = document.getElementById(id);
            if (!el) return true;
            var len = $.trim(el.value).length;
            if (len < minLength || len > maxLength) {
                adjNotify(warningMessage, "warning");
                $(el).addClass("adj-invalid").focus();
                return false;
            }
            $(el).removeClass("adj-invalid");
            return true;
        }

        function deleteSuccess() {
            adjNotify("Successfully deleted", "success");
        }

        // server sets lblMessage as "type->text": show it as a toast after every (partial) load
        function adjRenderServerMessage() {
            var $lbl = $("#lblMessage");
            var raw = $.trim($lbl.text());
            if (raw) { adjNotify(raw); $lbl.text(""); }
        }
        $(function () {
            adjRenderServerMessage();
            if (window.Sys && Sys.Application) Sys.Application.add_load(adjRenderServerMessage);
        });


</script>
    <style>
        /* ============ Adjustment / Other's Pay - Modern Design ============ */

        .Mbox.PBoxheader-wrap {
            border-radius: 12px;
            overflow: hidden;
        }

        .PBoxheader {
            background: linear-gradient(135deg, #4C46B6, #27235C) !important;
            border-radius: 10px 10px 0 0;
        }

            .PBoxheader h2 {
                color: #ffffff !important;
                font-weight: 600;
                font-size: 19px;
                margin: 0;
                padding: 4px 0;
                letter-spacing: 0.3px;
            }

        .Pbody {
            background: #ffffff;
            border-radius: 0 0 12px 12px;
            padding: 10px 6px 20px 6px;
        }

        /* Tab container look - full reset so header doesn't collapse/overflow below */
        .fancy-green.ajax__tab_container {
            width: 100% !important;
        }

        .fancy-green .ajax__tab_header {
            width: 100% !important;
            height: auto !important;
            background: transparent !important;
            border: none !important;
            border-bottom: 2px solid #dcdaf2 !important;
            margin: 0 0 18px 0 !important;
            padding: 0 !important;
        }

        .fancy-green .ajax__tab_outer {
            width: 100% !important;
            height: auto !important;
        }

        .fancy-green .ajax__tab_body {
            border: none !important;
            padding: 0 !important;
        }

        /* the <ul> that holds the tab items */
        .fancy-green .ajax__tab_header ul {
            display: flex !important;
            flex-wrap: wrap !important;
            list-style: none !important;
            margin: 0 !important;
            padding: 0 !important;
            float: none !important;
            width: auto !important;
        }

            .fancy-green .ajax__tab_header ul li {
                display: block !important;
                float: none !important;
                width: auto !important;
                height: auto !important;
                background: none !important;
                border: none !important;
                margin: 0 6px 0 0 !important;
                padding: 0 !important;
            }

        .fancy-green .ajax__tab_tab {
            display: block !important;
            box-sizing: border-box !important;
            font-weight: 600 !important;
            font-size: 14px !important;
            padding: 12px 24px !important;
            color: #718096 !important;
            background: #f7fafc !important;
            border: 1px solid transparent !important;
            border-bottom: 3px solid transparent !important;
            border-radius: 8px 8px 0 0 !important;
            white-space: nowrap !important;
            cursor: pointer;
            transition: color 0.2s ease-in-out, background-color 0.2s ease-in-out, border-color 0.2s ease-in-out;
        }

            .fancy-green .ajax__tab_tab:hover {
                color: #27235C !important;
                background: #f1f0fb !important;
            }

        .fancy-green .ajax__tab_active .ajax__tab_tab,
        .fancy-green .ajax__tab_active a.ajax__tab_tab {
            color: #27235C !important;
            background: #ffffff !important;
            border: 1px solid #c9c6ec !important;
            border-bottom: 3px solid #27235C !important;
        }

        .fancy-green .ajax__tab_hover .ajax__tab_tab {
            color: #27235C !important;
        }

        /* Keep content area from collapsing/jumping while the UpdatePanel
           reloads on tab switch (AutoPostBack) */
        .fancy-green .ajax__tab_body {
            min-height: 420px !important;
        }

        /* Message/alert bar - convert to a fixed toast so it doesn't push
           the tab/button/input content up-down when it shows or hides
           during an async postback (this was the main cause of the shake) */
        .message {
            position: fixed !important;
            top: 18px !important;
            right: 18px !important;
            left: auto !important;
            z-index: 9999 !important;
            max-width: 380px !important;
            margin: 0 !important;
            min-height: 0 !important;
        }

            .message:empty {
                display: none !important;
            }

        /* Reserve stable space for the form + buttons so an async postback
           (tab click, dropdown change, submit) can't collapse/expand the
           box and make the content appear to jump */
        .adj-form-grid {
            min-height: 92px;
        }

        .em_button_table_wrap {
            min-height: 46px;
        }

        /* Prevent the browser from auto-scrolling to compensate for any
           residual height change above the fold during partial postbacks */
        html {
            overflow-anchor: none;
        }

        /* Some skins render tab text inside nested spans/divs that force a fixed
           small height, causing the label to wrap and spill below the tab box */
        .fancy-green .ajax__tab_tab span,
        .fancy-green .ajax__tab_tab div {
            display: inline !important;
            height: auto !important;
            line-height: normal !important;
            padding: 0 !important;
            margin: 0 !important;
            background: none !important;
            float: none !important;
        }

        /* ---- Form grid (row/column based input layout) ---- */
        .adj-form-grid {
            display: flex;
            flex-wrap: wrap;
            margin: 18px -12px 8px -12px;
        }

            .adj-form-grid .form-col {
                box-sizing: border-box;
                padding: 0 12px;
                margin-bottom: 20px;
                width: 33.333%;
            }

        @media (max-width: 992px) {
            .adj-form-grid .form-col {
                width: 50%;
            }
        }

        @media (max-width: 600px) {
            .adj-form-grid .form-col {
                width: 100%;
            }
        }

        .adj-form-grid .form-label {
            display: block;
            font-size: 13px;
            font-weight: 600;
            color: #4a5568;
            margin-bottom: 6px;
            text-transform: uppercase;
            letter-spacing: 0.4px;
        }

        .adj-form-grid .form-field-wrap {
            position: relative;
        }

        .adj-form-grid .form-control,
        .adj-form-grid .select_width,
        .adj-form-grid .text_box_width {
            width: 100% !important;
            border: 1.5px solid #e2e8f0 !important;
            border-radius: 8px !important;
            padding: 6px 12px !important;
            font-size: 14px !important;
            color: #2d3748 !important;
            background-color: #f9fafb !important;
            transition: all 0.2s ease-in-out;
            box-sizing: border-box;
        }

            .adj-form-grid .form-control:focus,
            .adj-form-grid .select_width:focus,
            .adj-form-grid .text_box_width:focus {
                border-color: #4C46B6 !important;
                background-color: #ffffff !important;
                box-shadow: 0 0 0 3px rgba(76,70,182,0.15) !important;
                outline: none !important;
            }

        .adj-form-grid .radio-inline-group {
            display: flex;
            align-items: center;
            gap: 20px;
            padding: 9px 2px;
        }

            .adj-form-grid .radio-inline-group input[type="radio"] {
                accent-color: #4C46B6;
                width: 16px;
                height: 16px;
                margin-right: 6px;
                cursor: pointer;
                vertical-align: middle;
            }

            .adj-form-grid .radio-inline-group label {
                font-size: 14px;
                color: #2d3748;
                cursor: pointer;
                margin: 0;
            }

        .adj-form-grid .checkbox-row {
            display: flex;
            align-items: center;
            padding: 9px 2px;
        }

            .adj-form-grid .checkbox-row input[type="checkbox"] {
                accent-color: #4C46B6;
                width: 18px;
                height: 18px;
                cursor: pointer;
            }

        /* Buttons */
        .em_button_table_wrap {
            margin: 6px 0 26px 0;
            display: flex;
            gap: 12px;
        }

        .Pbutton {
            border: none !important;
            border-radius: 8px !important;
            padding: 10px 26px !important;
            font-size: 14px !important;
            font-weight: 600 !important;
            cursor: pointer;
            transition: all 0.2s ease-in-out;
        }

            .Pbutton.btn-primary-adj {
                background: linear-gradient(135deg, #4C46B6, #27235C) !important;
                color: #ffffff !important;
                box-shadow: 0 3px 10px rgba(39,35,92,0.3);
            }

                .Pbutton.btn-primary-adj:hover {
                    background: linear-gradient(135deg, #3d3894, #1d1a47) !important;
                    transform: translateY(-1px);
                    box-shadow: 0 5px 14px rgba(39,35,92,0.4);
                }

            .Pbutton.btn-secondary-adj {
                background: #edf2f7 !important;
                color: #4a5568 !important;
                border: 1.5px solid #e2e8f0 !important;
            }

                .Pbutton.btn-secondary-adj:hover {
                    background: #e2e8f0 !important;
                }

        /* GridView */
        .gvdisplay1 {
            width: 100% !important;
            border-collapse: collapse !important;
            border-radius: 10px;
            overflow: hidden;
            font-size: 13.5px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }

            .gvdisplay1 th {
                background: linear-gradient(135deg, #4C46B6, #27235C) !important;
                color: #ffffff !important;
                font-weight: 600 !important;
                height: 40px !important;
                padding: 8px 10px !important;
                text-align: center;
            }

            .gvdisplay1 td {
                padding: 2px 10px !important;
                border-bottom: 1px solid #edf2f7 !important;
                color: #2d3748;
            }

            .gvdisplay1 tr:nth-child(even) td {
                background-color: #f9fafb;
            }

            .gvdisplay1 tr:hover td {
                background-color: #f1f0fb;
            }

            .gvdisplay1 a {
                text-decoration: none;
                padding: 4px 10px;
                border-radius: 6px;
                font-size: 13px;
            }

        /* Combined Action column - icon buttons */
        .action-cell {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }

        .action-icon-btn {
            display: inline-flex !important;
            align-items: center;
            justify-content: center;
            width: 32px;
            height: 32px;
            border-radius: 8px;
            text-decoration: none !important;
            transition: all 0.15s ease-in-out;
            font-size: 14px !important;
        }

            .action-icon-btn.edit-icon {
                background: #e6fffa;
                color: #16a34a !important;
            }

                .action-icon-btn.edit-icon:hover {
                    background: #16a34a;
                    color: #ffffff !important;
                    transform: translateY(-1px);
                }

            .action-icon-btn.delete-icon {
                background: #fef2f2;
                color: #e53e3e !important;
            }

                .action-icon-btn.delete-icon:hover {
                    background: #e53e3e;
                    color: #ffffff !important;
                    transform: translateY(-1px);
                }

            .action-icon-btn svg {
                width: 16px;
                height: 16px;
                fill: currentColor;
                pointer-events: none;
            }

        /* Navigation bar */
        .ds_nagevation_bar ul {
            display: flex;
            gap: 6px;
            list-style: none;
            padding: 10px 4px;
            margin: 0;
            font-size: 13.5px;
            color: #718096;
        }

            .ds_nagevation_bar ul li a {
                color: #718096;
                text-decoration: none;
            }

                .ds_nagevation_bar ul li a.Pactive,
                .ds_nagevation_bar ul li a:hover {
                    color: #27235C;
                    font-weight: 600;
                }

        /* ============ Excel Import (Adjustment tab) - compact, inline with buttons ============ */
        .adj-excel-inline {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            margin-left: auto;
            padding-left: 12px;
            border-left: 1.5px solid #e2e8f0;
        }

            .adj-excel-inline input[type="file"] {
                font-size: 12px;
                max-width: 190px;
            }

        .adj-btn-sm {
            padding: 7px 18px !important;
            font-size: 13px !important;
        }

        /* Popup modal (shared: error/success + excel preview) */
        .adj-modal-overlay {
            display: none;
            position: fixed !important;
            top: 0 !important;
            left: 0 !important;
            right: 0 !important;
            bottom: 0 !important;
            width: 100vw !important;
            height: 100vh !important;
            margin: 0 !important;
            background: rgba(0, 0, 0, 0.45);
            z-index: 99999;
            align-items: center !important;
            justify-content: center !important;
        }

            .adj-modal-overlay.show {
                display: flex !important;
            }

        /* Excel preview modal (bigger box) */
        .adj-preview-box {
            background: #fff;
            border-radius: 12px;
            max-width: 950px;
            width: 95%;
            max-height: 85vh;
            padding: 20px 24px;
            margin: 0 !important;
            box-shadow: 0 10px 35px rgba(0,0,0,0.25);
            text-align: left;
            display: flex;
            flex-direction: column;
        }

        .adj-preview-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 10px;
        }

            .adj-preview-header .adj-preview-title {
                font-size: 17px;
                font-weight: 600;
                color: #2d3748;
            }

        .adj-preview-close {
            background: none;
            border: none;
            font-size: 22px;
            cursor: pointer;
            color: #888;
            line-height: 1;
        }

            .adj-preview-close:hover {
                color: #333;
            }

        .adj-preview-body {
            overflow-y: auto;
        }

        .adj-missing-msg {
            color: #b45309;
            background: #fffbeb;
            border: 1px solid #fde68a;
            border-radius: 6px;
            padding: 8px 10px;
            font-size: 13px;
            margin-bottom: 10px;
        }

        /* ============ Toast (adjNotify) ============ */
        #lblMessage {
            display: none !important;
        }

        .adj-toast {
            position: fixed;
            top: 76px;
            right: 20px;
            z-index: 100000;
            display: flex;
            align-items: flex-start;
            gap: 10px;
            max-width: 420px;
            min-width: 260px;
            padding: 12px 14px;
            border-radius: 10px;
            background: #ffffff;
            border-left: 4px solid #4C46B6;
            box-shadow: 0 10px 30px rgba(20,22,50,0.18);
            font-size: 13.5px;
            color: #1f2937;
            opacity: 0;
            transform: translateX(24px);
            pointer-events: none;
            transition: opacity 0.2s ease, transform 0.2s ease;
        }

            .adj-toast.show {
                opacity: 1;
                transform: translateX(0);
                pointer-events: auto;
            }

        .adj-toast-icon {
            font-size: 17px;
            margin-top: 1px;
        }

        .adj-toast-text {
            flex: 1;
            line-height: 1.45;
            word-break: break-word;
        }

        .adj-toast-close {
            background: none;
            border: none;
            font-size: 18px;
            line-height: 1;
            color: #9ca3af;
            cursor: pointer;
            padding: 0 2px;
        }

        .adj-toast-success { border-left-color: #16a34a; }
        .adj-toast-success .adj-toast-icon { color: #16a34a; }
        .adj-toast-warning { border-left-color: #d97706; }
        .adj-toast-warning .adj-toast-icon { color: #d97706; }
        .adj-toast-error { border-left-color: #dc2626; }
        .adj-toast-error .adj-toast-icon { color: #dc2626; }
        .adj-toast-info .adj-toast-icon { color: #4C46B6; }

        .adj-invalid {
            border-color: #dc2626 !important;
            box-shadow: 0 0 0 3px rgba(220,38,38,0.12) !important;
        }

        /* ============ Card layout (redesign) ============ */
        .PBoxheader {
            padding: 14px 20px !important;
        }

        .adj-header-sub {
            color: rgba(255,255,255,0.88);
            font-size: 13px;
            margin-top: 2px;
        }

        .Pbody {
            background: #f6f7fb;
            padding: 16px 16px 24px 16px;
        }

        .adj-layout {
            display: grid;
            grid-template-columns: minmax(0, 3fr) minmax(0, 2fr);
            gap: 18px;
            margin-bottom: 18px;
        }

        @media (max-width: 1100px) {
            .adj-layout {
                grid-template-columns: minmax(0, 1fr);
            }
        }

        .adj-card {
            background: #ffffff;
            border: 1px solid #edf0f5;
            border-radius: 12px;
            box-shadow: 0 1px 3px rgba(16,24,40,0.06);
            padding: 18px 20px;
            margin-bottom: 18px;
        }

        .adj-layout .adj-card {
            margin-bottom: 0;
        }

        .adj-card-head {
            display: flex;
            align-items: center;
            gap: 12px;
            padding-bottom: 14px;
            margin-bottom: 4px;
            border-bottom: 1px solid #f1f3f7;
        }

        .adj-card-icon {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex: 0 0 40px;
        }

            .adj-card-icon svg {
                width: 20px;
                height: 20px;
                fill: currentColor;
            }

            .adj-card-icon.icon-orange { background: #ecebf7; color: #4C46B6; }
            .adj-card-icon.icon-green { background: #e7f8ef; color: #16a34a; }
            .adj-card-icon.icon-blue { background: #e8f1fe; color: #2563eb; }

        .adj-card-title {
            font-size: 15.5px;
            font-weight: 700;
            color: #1f2937;
        }

        .adj-card-sub {
            font-size: 12.5px;
            color: #8a94a6;
            margin-top: 1px;
        }

        /* form: 2 columns inside the entry card, employee field full width */
        .adj-form-grid {
            margin: 14px -8px 0 -8px;
            min-height: 0;
        }

            .adj-form-grid .form-col {
                width: 50%;
                padding: 0 8px;
                margin-bottom: 14px;
            }

            .adj-form-grid .form-col-wide {
                width: 100%;
            }

        @media (max-width: 600px) {
            .adj-form-grid .form-col {
                width: 100%;
            }
        }

        .adj-form-grid .form-label {
            font-size: 11.5px;
            color: #6b7280;
            margin-bottom: 5px;
        }

        .adj-form-grid .form-control,
        .adj-form-grid .select_width,
        .adj-form-grid .text_box_width {
            height: 38px;
            background-color: #ffffff !important;
        }

        /* select2 matches the other inputs */
        .adj-form-grid .select2-container .select2-selection--single {
            height: 38px !important;
            border: 1.5px solid #e2e8f0 !important;
            border-radius: 8px !important;
        }

        .adj-form-grid .select2-container .select2-selection__rendered {
            line-height: 35px !important;
            padding-left: 12px !important;
            color: #2d3748 !important;
        }

        .adj-form-grid .select2-container .select2-selection__arrow {
            height: 36px !important;
        }

        .adj-form-grid .select2-container--open .select2-selection--single,
        .adj-form-grid .select2-container--focus .select2-selection--single {
            border-color: #4C46B6 !important;
            box-shadow: 0 0 0 3px rgba(76,70,182,0.15);
        }

        /* Addition / Deduction segmented toggle (rdType, RepeatLayout=Flow) */
        .adj-type-toggle > span {
            display: flex;
            background: #f1f3f7;
            border-radius: 9px;
            padding: 3px;
            height: 38px;
            box-sizing: border-box;
        }

        .adj-type-toggle input[type="radio"] {
            position: absolute;
            opacity: 0;
            pointer-events: none;
        }

        .adj-type-toggle label {
            flex: 1;
            text-align: center;
            line-height: 32px;
            font-size: 13.5px;
            font-weight: 600;
            color: #6b7280;
            border-radius: 7px;
            cursor: pointer;
            margin: 0;
            transition: all 0.15s ease-in-out;
            user-select: none;
        }

        .adj-type-toggle input[value="Addition"]:checked + label {
            background: #ffffff;
            color: #16a34a;
            box-shadow: 0 1px 3px rgba(16,24,40,0.12);
        }

        .adj-type-toggle input[value="Deduction"]:checked + label {
            background: #ffffff;
            color: #dc2626;
            box-shadow: 0 1px 3px rgba(16,24,40,0.12);
        }

        .em_button_table_wrap {
            margin: 4px 0 0 0;
            min-height: 0;
        }

        /* Import card */
        .adj-drop {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 6px;
            margin: 14px 0 12px 0;
            padding: 18px 12px;
            border: 2px dashed #cfe9d9;
            border-radius: 10px;
            background: #f6fcf8;
            color: #16a34a;
            cursor: pointer;
            text-align: center;
            transition: all 0.15s ease-in-out;
        }

            .adj-drop:hover {
                background: #ecf9f1;
                border-color: #86d3a5;
            }

            .adj-drop.has-file {
                border-style: solid;
                border-color: #16a34a;
            }

            .adj-drop input[type="file"] {
                display: none;
            }

            .adj-drop svg {
                width: 30px;
                height: 30px;
                fill: currentColor;
            }

        .adj-drop-text {
            font-size: 13px;
            color: #4b5563;
            word-break: break-all;
        }

        .adj-drop.has-file .adj-drop-text {
            color: #15803d;
            font-weight: 600;
        }

        .adj-import-actions {
            display: flex;
            gap: 10px;
            justify-content: flex-end;
            flex-wrap: wrap;
        }

            .adj-import-actions .Pbutton {
                display: inline-flex;
                align-items: center;
                gap: 6px;
            }

            .adj-import-actions svg {
                width: 16px;
                height: 16px;
                fill: currentColor;
            }

        .adj-guide {
            margin-top: 14px;
            padding: 10px 12px;
            background: #f9fafb;
            border-radius: 8px;
            font-size: 12.5px;
            color: #4b5563;
        }

        .adj-guide-title {
            font-weight: 700;
            color: #374151;
            margin-bottom: 6px;
        }

        .adj-guide ul {
            margin: 0;
            padding-left: 16px;
        }

        .adj-guide li {
            margin-bottom: 3px;
        }

        .adj-guide code {
            background: #eef0f4;
            color: #b45309;
            padding: 1px 5px;
            border-radius: 4px;
            font-size: 12px;
        }

        /* Addition / Deduction badge (list, guide, preview) */
        .adj-badge {
            display: inline-block;
            padding: 2px 10px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            line-height: 18px;
        }

            .adj-badge.add { background: #e7f8ef; color: #15803d; }
            .adj-badge.ded { background: #fdecec; color: #b91c1c; }
            .adj-badge.bad { background: #fff4e5; color: #b45309; }

        /* List card */
        .adj-list-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            margin-bottom: 12px;
            flex-wrap: wrap;
        }

        .adj-list-search {
            height: 34px;
            width: 240px;
            max-width: 100%;
            border: 1.5px solid #e2e8f0;
            border-radius: 8px;
            padding: 0 12px;
            font-size: 13px;
        }

            .adj-list-search:focus {
                outline: none;
                border-color: #4C46B6;
                box-shadow: 0 0 0 3px rgba(76,70,182,0.15);
            }

        .adj-table-wrap {
            overflow-x: auto;
            border: 1px solid #edf0f5;
            border-radius: 10px;
        }

            .adj-table-wrap .gvdisplay1 {
                box-shadow: none;
                border-radius: 0;
                margin: 0;
            }

        .gvdisplay1 th {
            background: #ecebf7 !important;
            color: #27235C !important;
            font-size: 12px !important;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            border-bottom: 1px solid #dcdaf2 !important;
            white-space: nowrap;
        }

        .gvdisplay1 td {
            padding: 8px 12px !important;
            vertical-align: middle;
        }

        .gvdisplay1 td.adj-amount {
            font-weight: 600;
            font-variant-numeric: tabular-nums;
        }

        /* Preview modal */
        .adj-preview-header {
            align-items: flex-start;
            padding-bottom: 10px;
            border-bottom: 1px solid #f1f3f7;
        }

        .adj-preview-summary {
            font-size: 12.5px;
            color: #6b7280;
            margin-top: 3px;
        }

        .adj-preview-body {
            flex: 1;
            min-height: 0;
            margin-top: 10px;
        }

            .adj-preview-body .gvdisplay1 td {
                padding: 6px 10px !important;
            }

        .adj-preview-footer {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            padding-top: 12px;
            margin-top: 10px;
            border-top: 1px solid #f1f3f7;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <div class="row">
        <div class="col-md-12">
            <div class="ds_nagevation_bar">
                <ul>
                    <li><a href="/default.aspx">Dashboard</a></li>

                    <li><a class="seperator" href="#">/</a></li>
                    <li><a href="/payroll/salary_index.aspx">Salary</a></li>
                    <li><a class="seperator" href="#">/</a></li>
                    <li><a href="#" class="ds_negevation_inactive Pactive">Adjustment Panel</a></li>
                </ul>
            </div>
        </div>
    </div>
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <asp:UpdatePanel ID="uplMessage" runat="server">
        <ContentTemplate>
            <p class="message" id="lblMessage" clientidmode="Static" runat="server"></p>
        </ContentTemplate>
    </asp:UpdatePanel>

    <asp:UpdatePanel ID="UpdatePanel1" runat="server">
        <ContentTemplate>


            <div class="main_box Mbox">
                <div class="main_box_header PBoxheader">
                    <h2>Adjustment Panel</h2>
                    <div class="adj-header-sub">Salary additions &amp; deductions by month, and other's pay</div>
                </div>
                <div class="main_box_body Pbody">
                    <div class="main_box_content">
                        <%--<input type="text" class="form-control" visible="false" id="txtFinding" runat="server" style="margin-left: 0px; width: 99%; text-align:center"  placeholder="Search by anythings" />--%>
                        <div class="em_personal_info" id="divEmpPersonnelInfo" style="margin: 0px">

                            <asp:UpdatePanel ID="UpdatePanel5" runat="server">
                                <Triggers>
                                </Triggers>
                                <ContentTemplate>

                                    <asp:TabContainer ID="tc1" runat="server" CssClass="fancy fancy-green" AutoPostBack="true" OnActiveTabChanged="tc1_ActiveTabChanged" ActiveTabIndex="0">
                                        <asp:TabPanel runat="server" TabIndex="0" ID="tab1" HeaderText="Adjustment">
                                            <ContentTemplate>
                                                <asp:UpdatePanel runat="server" ID="up1" UpdateMode="Conditional">
                                                    <Triggers>
                                                        <asp:AsyncPostBackTrigger ControlID="ddlEmpCardNo" />
                                                        <asp:AsyncPostBackTrigger ControlID="ddlCompanyList" />

                                                        <asp:AsyncPostBackTrigger ControlID="btnSave" />
                                                        <asp:AsyncPostBackTrigger ControlID="btnAdjImportSubmit" />

                                                    </Triggers>
                                                    <ContentTemplate>

                                                      <div class="adj-layout">
                                                       <div class="adj-card adj-card-entry">
                                                        <div class="adj-card-head">
                                                            <div class="adj-card-icon icon-orange">
                                                                <svg viewBox="0 0 24 24"><path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04a1 1 0 0 0 0-1.41l-2.34-2.34a1 1 0 0 0-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/></svg>
                                                            </div>
                                                            <div>
                                                                <div class="adj-card-title">Manual Entry</div>
                                                                <div class="adj-card-sub">Add one adjustment for an employee</div>
                                                            </div>
                                                        </div>

                                                        <div class="adj-form-grid">

                                                            <div class="form-col">
                                                                <span class="form-label">Company</span>
                                                                <div class="form-field-wrap">
                                                                    <asp:DropDownList ID="ddlCompanyList" runat="server" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged" ClientIDMode="Static" AutoPostBack="true" CssClass="form-control select_width">
                                                                    </asp:DropDownList>
                                                                </div>
                                                            </div>

                                                            <div class="form-col form-col-wide">
                                                                <span class="form-label">Employee (Card No / Proximity / Name)</span>
                                                                <div class="form-field-wrap">
                                                                    <asp:DropDownList runat="server" ID="ddlEmpCardNo" ClientIDMode="Static" AutoPostBack="false" CssClass="form-control select_width"></asp:DropDownList>
                                                                </div>
                                                            </div>

                                                            <div class="form-col">
                                                                <span class="form-label">Adjustment Type</span>
                                                                <div class="form-field-wrap adj-type-toggle">
                                                                    <asp:RadioButtonList runat="server" ID="rdType" RepeatDirection="Horizontal" RepeatLayout="Flow">
                                                                        <asp:ListItem Value="Addition">Addition</asp:ListItem>
                                                                        <asp:ListItem Value="Deduction" Selected="True">Deduction</asp:ListItem>
                                                                    </asp:RadioButtonList>
                                                                </div>
                                                            </div>

                                                            <div class="form-col">
                                                                <span class="form-label">Purpose Name</span>
                                                                <div class="form-field-wrap">
                                                                    <asp:DropDownList runat="server" ID="ddlPurpuse" CssClass="form-control">
                                                                        <asp:ListItem Value="Mobile Bill deduction">Mobile bill Deduction</asp:ListItem>
                                                                        <asp:ListItem Value="Retrun percel deduction">Retrun percel Deduction</asp:ListItem>
                                                                        <asp:ListItem Value="Others Ddeduction">Others Ddeduction</asp:ListItem>
                                                                    </asp:DropDownList>
                                                                </div>
                                                            </div>

                                                            <div class="form-col">
                                                                <span class="form-label">Amount</span>
                                                                <div class="form-field-wrap">
                                                                    <asp:TextBox ID="txtPAmount" runat="server" ClientIDMode="Static" CssClass="form-control text_box_width">0</asp:TextBox>
                                                                </div>
                                                            </div>

                                                            <div class="form-col">
                                                                <span class="form-label">Month Name</span>
                                                                <div class="form-field-wrap">
                                                                    <asp:TextBox ID="txtmonthname" runat="server" ClientIDMode="Static" CssClass="form-control text_box_width" placeholder="MM-yyyy" AutoComplete="off"></asp:TextBox>
                                                                    <asp:CalendarExtender ID="CalendarExtender3" Format="MM-yyyy" runat="server" TargetControlID="txtmonthname"></asp:CalendarExtender>
                                                                </div>
                                                            </div>

                                                        </div>

                                                        <div class="em_button_table_wrap">

                                                            <%--  <asp:Button ID="btnNew" Class="Pbutton" runat="server" Text="New" />   --%>

                                                            <asp:Button ID="btnSave" CssClass="Pbutton btn-primary-adj" ClientIDMode="Static" runat="server" OnClientClick="return validateInputspunishment();" Text="Submit" OnClick="btnSave_Click" />

                                                            <asp:Button ID="btnClose" CssClass="Pbutton btn-secondary-adj" runat="server" Text="Close" PostBackUrl="/payroll/salary_index.aspx" />

                                                        </div>
                                                       </div>

                                                       <div class="adj-card adj-card-import">
                                                        <div class="adj-card-head">
                                                            <div class="adj-card-icon icon-green">
                                                                <svg viewBox="0 0 24 24"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8l-6-6zm-1 7V3.5L18.5 9H13zM8.5 18l2.2-3.4L8.6 11.5h1.8l1.3 2.1 1.3-2.1h1.8l-2.1 3.1 2.2 3.4h-1.8l-1.4-2.2-1.4 2.2H8.5z"/></svg>
                                                            </div>
                                                            <div>
                                                                <div class="adj-card-title">Bulk Import from Excel</div>
                                                                <div class="adj-card-sub">Upload many adjustments at once</div>
                                                            </div>
                                                        </div>

                                                        <label for="fuAdjExcel" class="adj-drop">
                                                            <input type="file" id="fuAdjExcel" accept=".xlsx,.xls" />
                                                            <svg viewBox="0 0 24 24"><path d="M19.35 10.04A7.49 7.49 0 0 0 12 4C9.11 4 6.6 5.64 5.35 8.04A5.994 5.994 0 0 0 0 14c0 3.31 2.69 6 6 6h13c2.76 0 5-2.24 5-5 0-2.64-2.05-4.78-4.65-4.96zM14 13v4h-4v-4H7l5-5 5 5h-3z"/></svg>
                                                            <span class="adj-drop-text" id="adjFileName">Click to choose an Excel file (.xlsx / .xls)</span>
                                                        </label>

                                                        <div class="adj-import-actions">
                                                            <button type="button" id="btnAdjDemo" class="Pbutton btn-secondary-adj adj-btn-sm">
                                                                <svg viewBox="0 0 24 24"><path d="M5 20h14v-2H5v2zM19 9h-4V3H9v6H5l7 7 7-7z"/></svg> Download Demo
                                                            </button>
                                                            <button type="button" id="btnAdjLoad" class="Pbutton btn-primary-adj adj-btn-sm">Import Excel</button>
                                                        </div>

                                                        <div class="adj-guide">
                                                            <div class="adj-guide-title">Excel columns (first sheet, row 1 = header)</div>
                                                            <ul>
                                                                <li><code>EmpCardNum</code> card no (e.g. 99001) or proximity no</li>
                                                                <li><code>AdjusmentType</code> <span class="adj-badge add">Addition</span> or <span class="adj-badge ded">Deduction</span></li>
                                                                <li><code>AdjustmentName</code> e.g. Mobile Bill deduction, Retrun percel deduction</li>
                                                                <li><code>Amount</code> number greater than 0</li>
                                                                <li><code>MontName</code> salary month as MM-yyyy (e.g. 11-2026)</li>
                                                            </ul>
                                                        </div>

                                                        <asp:HiddenField ID="hdnAdjImportJson" runat="server" ClientIDMode="Static" />
                                                        <asp:Button ID="btnAdjImportSubmit" runat="server" ClientIDMode="Static" Text="ImportSubmit" style="display:none;" OnClick="btnAdjImportSubmit_Click" />
                                                       </div>
                                                      </div>

                                                      <div class="adj-card adj-card-list">
                                                        <div class="adj-list-head">
                                                            <div class="adj-card-title">Adjustment List</div>
                                                            <input type="text" id="adjListSearch" class="adj-list-search" placeholder="Search in list..." autocomplete="off" />
                                                        </div>
                                                        <div class="adj-table-wrap">
                                                        <asp:GridView runat="server" ID="gvpunishment" CssClass="gvdisplay1" DataKeyNames="PSN,CompanyId,EmpId,AdjustmentType" EmptyDataText="No adjustment found for this company." AutoGenerateColumns="false" HeaderStyle-BackColor="#4C46B6" HeaderStyle-Height="28px" HeaderStyle-ForeColor="White" PageSize="25" Width="100%" OnRowCommand="gvpunishment_RowCommand">
                                                            <Columns>
                                                               <asp:BoundField DataField="CompanyName" HeaderText="Company" ItemStyle-HorizontalAlign="Center"  Visible="false" />
                                                                <asp:TemplateField HeaderText="Emp Card No">
                                                                    <ItemTemplate>
                                                                        <%# Eval("EmpCardNo").ToString().Length >= 13
                                                                       ? Eval("EmpCardNo").ToString().Substring(7, 6) + "(" + Eval("EmpProximityNo") + ")"
                                                                       : Eval("EmpCardNo") + "(" + Eval("EmpProximityNo") + ")" %>
                                                                    </ItemTemplate>
                                                                </asp:TemplateField>
                                                                <asp:BoundField DataField="EmpName" HeaderStyle-HorizontalAlign="Left" HeaderText="Name" />
                                                                <asp:BoundField DataField="PName" HeaderText="Adjustment Name" ItemStyle-HorizontalAlign="Left" />
                                                                <asp:TemplateField HeaderText="Type" ItemStyle-HorizontalAlign="Center">
                                                                    <ItemTemplate>
                                                                        <span class='adj-badge <%# Convert.ToString(Eval("AdjustmentType")) == "Addition" ? "add" : "ded" %>'><%# HttpUtility.HtmlEncode(Convert.ToString(Eval("AdjustmentType"))) %></span>
                                                                    </ItemTemplate>
                                                                </asp:TemplateField>
                                                                <asp:BoundField DataField="PAmount" HeaderText="Amount" ItemStyle-HorizontalAlign="Right" ItemStyle-CssClass="adj-amount" />
                                                                <asp:BoundField DataField="MonthName" HeaderText="Month" ItemStyle-HorizontalAlign="Center" />
                                                                <asp:TemplateField HeaderText="Action">
                                                                    <ItemTemplate>
                                                                        <div class="action-cell">
                                                                            <asp:LinkButton ID="lnkAlter" runat="server" CssClass="action-icon-btn edit-icon" ToolTip="Edit" CommandName="Alter" CommandArgument="<%#((GridViewRow)Container).RowIndex%>">
                                                <svg viewBox="0 0 24 24"><path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34a.9959.9959 0 0 0-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/></svg>
                                                </asp:LinkButton>
                                                                            <asp:LinkButton ID="lnkDelete" runat="server" CssClass="action-icon-btn delete-icon" ToolTip="Delete" CommandName="deleterow" CommandArgument="<%#((GridViewRow)Container).RowIndex%>" OnClientClick="return confirm('Are you sure to delete?');">
                                                <svg viewBox="0 0 24 24"><path d="M6 7h12l-1 13.5a1.5 1.5 0 0 1-1.5 1.5h-7a1.5 1.5 0 0 1-1.5-1.5L6 7zm3-3h6l1 2H8l1-2zM4 6h16"/></svg>
                                                </asp:LinkButton>
                                                                        </div>
                                                                    </ItemTemplate>
                                                                </asp:TemplateField>
                                                            </Columns>
                                                        </asp:GridView>
                                                        </div>
                                                      </div>
                                                    </ContentTemplate>
                                                </asp:UpdatePanel>
                                            </ContentTemplate>

                                        </asp:TabPanel>






                                        <asp:TabPanel runat="server" ID="tab2" TabIndex="1" HeaderText="Other's Pay">
                                            <ContentTemplate>
                                                <asp:UpdatePanel runat="server" ID="up2" UpdateMode="Conditional">
                                                    <Triggers>
                                                        <asp:AsyncPostBackTrigger ControlID="ddlEmpCardNo2" />
                                                        <asp:AsyncPostBackTrigger ControlID="ddlCompanyList2" />

                                                        <asp:AsyncPostBackTrigger ControlID="btnSave2" />

                                                    </Triggers>
                                                    <ContentTemplate>

                                                      <div class="adj-card">
                                                        <div class="adj-card-head">
                                                            <div class="adj-card-icon icon-blue">
                                                                <svg viewBox="0 0 24 24"><path d="M11.8 10.9c-2.27-.59-3-1.2-3-2.15 0-1.09 1.01-1.85 2.7-1.85 1.78 0 2.44.85 2.5 2.1h2.21c-.07-1.72-1.12-3.3-3.21-3.81V3h-3v2.16c-1.94.42-3.5 1.68-3.5 3.61 0 2.31 1.91 3.46 4.7 4.13 2.5.6 3 1.48 3 2.41 0 .69-.49 1.79-2.7 1.79-2.06 0-2.87-.92-2.98-2.1h-2.2c.12 2.19 1.76 3.42 3.68 3.83V21h3v-2.15c1.95-.37 3.5-1.5 3.5-3.55 0-2.84-2.43-3.81-4.7-4.4z"/></svg>
                                                            </div>
                                                            <div>
                                                                <div class="adj-card-title">Other's Pay</div>
                                                                <div class="adj-card-sub">Recurring extra payment for an employee</div>
                                                            </div>
                                                        </div>

                                                        <div class="adj-form-grid">

                                                            <div class="form-col">
                                                                <span class="form-label">Company</span>
                                                                <div class="form-field-wrap">
                                                                    <asp:DropDownList ID="ddlCompanyList2" runat="server" OnSelectedIndexChanged="ddlCompanyList2_SelectedIndexChanged" ClientIDMode="Static" AutoPostBack="true" CssClass="form-control select_width">
                                                                    </asp:DropDownList>
                                                                </div>
                                                            </div>

                                                            <div class="form-col">
                                                                <span class="form-label">Employee (Card No / Proximity / Name)</span>
                                                                <div class="form-field-wrap">
                                                                    <asp:DropDownList runat="server" ID="ddlEmpCardNo2" ClientIDMode="Static" AutoPostBack="false" CssClass="form-control select_width"></asp:DropDownList>
                                                                </div>
                                                            </div>

                                                            <div class="form-col">
                                                                <span class="form-label">Purpose</span>
                                                                <div class="form-field-wrap">
                                                                    <asp:TextBox ID="txtpurpose" runat="server" ClientIDMode="Static" CssClass="form-control text_box_width" AutoComplete="off"></asp:TextBox>
                                                                </div>
                                                            </div>

                                                            <div class="form-col">
                                                                <span class="form-label">Amount</span>
                                                                <div class="form-field-wrap">
                                                                    <asp:TextBox ID="txtotherpayAmount" runat="server" ClientIDMode="Static" CssClass="form-control text_box_width">0</asp:TextBox>
                                                                </div>
                                                            </div>

                                                            <div class="form-col">
                                                                <span class="form-label">Active</span>
                                                                <div class="form-field-wrap checkbox-row">
                                                                    <asp:CheckBox ID="checkActive" runat="server" Checked="true" ClientIDMode="Static" AutoPostBack="false" />
                                                                </div>
                                                            </div>

                                                        </div>

                                                        <div class="em_button_table_wrap">

                                                            <asp:Button ID="Button1" CssClass="Pbutton btn-secondary-adj" runat="server" Text="New" />

                                                            <asp:Button ID="btnSave2" CssClass="Pbutton btn-primary-adj" ClientIDMode="Static" runat="server" OnClientClick="return validateInputsotherspay();" Text="Submit" OnClick="btnSave2_Click" />

                                                            <asp:Button ID="Button3" CssClass="Pbutton btn-secondary-adj" runat="server" Text="Close" PostBackUrl="~/personnel_defult.aspx" />

                                                        </div>
                                                      </div>

                                                      <div class="adj-card adj-card-list">
                                                        <div class="adj-list-head">
                                                            <div class="adj-card-title">Other's Pay List</div>
                                                        </div>
                                                        <div class="adj-table-wrap">
                                                        <asp:GridView runat="server" ID="gvotherspay" CssClass="gvdisplay1" DataKeyNames="OPSN,CompanyId,EmpId" EmptyDataText="No other's pay found for this company." AutoGenerateColumns="false" HeaderStyle-BackColor="#4C46B6" HeaderStyle-Height="28px" HeaderStyle-ForeColor="White" PageSize="25" Width="100%" OnRowCommand="gvotherspay_RowCommand">
                                                            <Columns>
                                                                <asp:BoundField DataField="CompanyName" HeaderText="Company" ItemStyle-HorizontalAlign="Center" />
                                                                <asp:BoundField DataField="EmpCardNo" HeaderText="Card No" ItemStyle-HorizontalAlign="Center" />
                                                                <asp:BoundField DataField="EmpName" HeaderStyle-HorizontalAlign="Left" HeaderText="Name" />
                                                                <asp:BoundField DataField="OPpurpose" HeaderText="Purpose" ItemStyle-HorizontalAlign="Center" />
                                                                <asp:BoundField DataField="OtherPay" HeaderText="Amount" ItemStyle-HorizontalAlign="Center" />
                                                                <asp:BoundField DataField="IsActive" HeaderText="Enable" ItemStyle-HorizontalAlign="Center" />
                                                                <asp:TemplateField HeaderText="Action">
                                                                    <ItemTemplate>
                                                                        <div class="action-cell">
                                                                            <asp:LinkButton ID="lnkAlter" runat="server" CssClass="action-icon-btn edit-icon" ToolTip="Edit" CommandName="Alter" CommandArgument="<%#((GridViewRow)Container).RowIndex%>">
                                                <svg viewBox="0 0 24 24"><path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34a.9959.9959 0 0 0-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/></svg>
                                                </asp:LinkButton>
                                                                            <asp:LinkButton ID="lnkDelete" runat="server" CssClass="action-icon-btn delete-icon" ToolTip="Delete" CommandName="deleterow" CommandArgument="<%#((GridViewRow)Container).RowIndex%>" OnClientClick="return confirm('Are you sure to delete?');">
                                                <svg viewBox="0 0 24 24"><path d="M6 7h12l-1 13.5a1.5 1.5 0 0 1-1.5 1.5h-7a1.5 1.5 0 0 1-1.5-1.5L6 7zm3-3h6l1 2H8l1-2zM4 6h16"/></svg>
                                                </asp:LinkButton>
                                                                        </div>
                                                                    </ItemTemplate>
                                                                </asp:TemplateField>
                                                            </Columns>
                                                        </asp:GridView>
                                                        </div>
                                                      </div>
                                                    </ContentTemplate>
                                                </asp:UpdatePanel>
                                            </ContentTemplate>

                                        </asp:TabPanel>
                                    </asp:TabContainer>

                                </ContentTemplate>
                            </asp:UpdatePanel>


                        </div>
                    </div>
                </div>
            </div>
        </ContentTemplate>
    </asp:UpdatePanel>

    <!-- ============ Excel Preview Modal (Bulk Adjustment Import) ============ -->
    <div id="adjExcelPreviewOverlay" class="adj-modal-overlay">
        <div class="adj-preview-box">
            <div class="adj-preview-header">
                <div>
                    <div class="adj-preview-title">Excel Preview - Adjustment</div>
                    <div class="adj-preview-summary" id="adjPreviewSummary"></div>
                </div>
                <button type="button" id="btnAdjClosePreview" class="adj-preview-close" title="Close">&times;</button>
            </div>

            <div id="adjMissingMsgWrap" class="adj-missing-msg" style="display:none;"></div>

            <div class="adj-preview-body">
                <div id="adjResultTableWrapper"></div>
            </div>

            <div class="adj-preview-footer">
                <button type="button" id="btnAdjCancelPreview" class="Pbutton btn-secondary-adj adj-btn-sm">Cancel</button>
                <button type="button" id="btnAdjSubmit" class="Pbutton btn-primary-adj adj-btn-sm" style="display:none;">Submit</button>
            </div>
        </div>
    </div>

    <script type="text/javascript">

        $(document).ready(function () {
            // quick filter for the Adjustment List (delegated: the grid is re-rendered by the UpdatePanel)
            $(document).on("input", "#adjListSearch", function () {
                var q = $.trim($(this).val()).toLowerCase();
                $(this).closest(".adj-card-list").find("table.gvdisplay1 tr").each(function (i) {
                    if ($(this).find("th").length) return;
                    $(this).toggle(q === "" || $(this).text().toLowerCase().indexOf(q) !== -1);
                });
            });
            $(document).on("keypress", "body", function (e) {
                if (e.keyCode == 13) e.preventDefault();
                // alert('deafault prevented');

            });
            load();
            // UpdatePanel async postbacks replace the dropdowns, so select2 (search box) must be applied again
            if (typeof Sys !== "undefined" && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(load);
            }
        });

        // Card No dropdowns with search: text is "CardNo [ProximityNo] Name", so typing any of them finds the employee
        function load() {
            $("#ddlEmpCardNo, #ddlEmpCardNo2").each(function () {
                var $ddl = $(this);
                if ($ddl.hasClass("select2-hidden-accessible")) $ddl.select2("destroy");
                $ddl.select2({ width: "100%", placeholder: "Search card no / proximity / name", allowClear: true });
            });
        }
        function Messageshow(messagetype, message) {
            adjNotify(message, messagetype);
            load();
        }
        function goToNewTab(url) {
            $("#ddlEmpCardNo").select2();
            $("#ddlEmpCardNo").select2();
            window.open(url);
        }

        function validateInputspunishment() {
            if ($('#ddlCompanyList option:selected').text().length == 0) {
                adjNotify("warning->Please Select Company ");
                $('#ddlCompanyList').focus();
                return false;
            }
            if ($('#ddlEmpCardNo option:selected').text().length == 0) {
                adjNotify("warning->Please Select Card No ");
                $('#ddlEmpCardNo').focus();
                return false;
            }
            if ($("input[name$='rdType']:checked").length == 0) {
                adjNotify("warning->Please Select Adjustment Type");
                return false;
            }
            if (adjValidateText('txtPAmount', 1, 6, 'Enter Punishment Amount') == false) return false;
            if (adjValidateText('txtmonthname', 1, 7, 'Select Month Name') == false) return false;
            return true;
        }
        function validateInputsotherspay() {
            if ($('#ddlCompanyList2 option:selected').text().length == 0) {
                adjNotify("warning->Please Select Company ");
                $('#ddlCompanyList2').focus();
                return false;
            }
            if ($('#ddlEmpCardNo2 option:selected').text().length == 0) {
                adjNotify("warning->Please Select Card No ");
                $('#ddlEmpCardNo2').focus();
                return false;
            }
            if (adjValidateText('txtpurpose', 1, 60, 'Enter Purpose Name') == false) return false;
            if (adjValidateText('txtotherpayAmount', 1, 6, 'Enter Other pay Amount') == false) return false;
            return true;
        }







        function ShowdivEmpAddress() {
            $('#divEmpInfo').hide();
            $('#div_emp_save').hide();
            $('#divEmpAddress').show();
            $('#divEmpPersonnelInfo').hide();
        }
        function AllHidewithoutEmployeediv() {
            $('#divEmpInfo').show();
            $('#div_emp_save').show();
            $('#divEmpAddress').hide();
            $('#divEmpPersonnelInfo').hide();
            $('#divEmpExperience').hide();
            $('#divEmpEducation').hide();
        }
        function divEmpExperienceList() {
            if ($('#ddlEmpCardNo option:selected').text().length == 0) {
                adjNotify('Please Select Employee Card No', 'warning');
                return false;
            }

            return true;
        }



        function SaveSuccess() {
            adjNotify("Successfully saved", "success");
        }
        function UnableSave() {
            $("#ddlEmpCardNo").select2();
            adjNotify("Unable to save", "error");
        }
        function UpdateSuccess() {
            adjNotify("Successfully Updated", "success");
        }
        function UnableUpdate() {
            adjNotify("Unable to Update", "error");
        }

    </script>

    <!-- ============ Excel Import logic (Adjustment tab bulk upload) ============ -->
    <script type="text/javascript">
        (function () {
            // ---------------- Values coming from server-side Session ----------------
            var TOKEN = '<%= Session["__UserToken__"] %>';
            var ROOT_URL = '<%= Session["__RootUrl__"] %>';

            // NOTE: assumed to be the same Employee lookup API used elsewhere in this system.
            // Confirm the route/response field names match; adjust if different.
            var EMPLOYEE_LOOKUP_URL = ROOT_URL + "/api/Employee/by-card-numbers?companyId=";

            var REQUIRED_COLUMNS = ["EmpCardNum", "AdjusmentType", "AdjustmentName", "Amount", "MontName"];

            var btnAdjSubmit = document.getElementById("btnAdjSubmit");
            var adjExcelPreviewOverlay = document.getElementById("adjExcelPreviewOverlay");
            var btnAdjClosePreview = document.getElementById("btnAdjClosePreview");
            var adjResultTableWrapper = document.getElementById("adjResultTableWrapper");
            var adjMissingMsgWrap = document.getElementById("adjMissingMsgWrap");

            // Move the modal to be a direct child of <body>. Deeply nested layouts (master
            // pages, UpdatePanels, transformed ancestors) can break position:fixed centering;
            // re-parenting guarantees it centers against the real viewport every time.
            if (adjExcelPreviewOverlay.parentElement !== document.body) {
                document.body.appendChild(adjExcelPreviewOverlay);
            }

            var currentFoundRows = [];
            var currentEmployeeMap = {};

            function getSelectedCompanyId() {
                var ddl = document.getElementById("ddlCompanyList");
                return ddl ? ddl.value : "";
            }

            function showExcelPreviewModal() {
                adjExcelPreviewOverlay.classList.add("show");
            }

            function hideExcelPreviewModal() {
                adjExcelPreviewOverlay.classList.remove("show");
            }

            btnAdjClosePreview.addEventListener("click", hideExcelPreviewModal);
            document.getElementById("btnAdjCancelPreview").addEventListener("click", hideExcelPreviewModal);

            // show the chosen file name in the upload box (delegated: the input is inside the UpdatePanel)
            document.addEventListener("change", function (e) {
                if (!e.target || e.target.id !== "fuAdjExcel") return;
                var label = document.getElementById("adjFileName");
                var drop = e.target.closest(".adj-drop");
                var file = e.target.files && e.target.files[0];
                if (label) label.textContent = file ? file.name : "Click to choose an Excel file (.xlsx / .xls)";
                if (drop) drop.classList.toggle("has-file", !!file);
            });

            // ---------------- Demo Excel (built in the browser, no server file needed) ----------------
            // Sample rows use real employees from the Card No dropdown so the demo imports without error:
            // row 1 by card no, row 2 by proximity no (both are accepted).
            document.addEventListener("click", function (e) {
                var btn = e.target && e.target.closest ? e.target.closest("#btnAdjDemo") : null;
                if (!btn) return;

                var emps = [];
                $("#ddlEmpCardNo option").each(function () {
                    var text = $.trim($(this).text());
                    if (!text || this.value === "0") return;
                    // "PKG202699001 [1008] NAME" -> card part, proximity part
                    var m = text.match(/^(\S+)(?:\s+\[([^\]]+)\])?/);
                    if (!m) return;
                    var full = m[1];
                    emps.push({ card: full.length >= 13 ? full.substring(7, 13) : full, proximity: m[2] || "" });
                    if (emps.length >= 3) return false;
                });
                while (emps.length < 3) emps.push({ card: "99001", proximity: "" });

                var now = new Date();
                var month = String(now.getMonth() + 1).padStart(2, "0") + "-" + now.getFullYear();

                var rows = [
                    ["EmpCardNum", "AdjusmentType", "AdjustmentName", "Amount", "MontName"],
                    [emps[0].card, "Deduction", "Mobile Bill deduction", "500", month],
                    [emps[1].proximity || emps[1].card, "Deduction", "Retrun percel deduction", "300", month],
                    [emps[2].card, "Addition", "Others Addition", "1000", month]
                ];
                var ws = XLSX.utils.aoa_to_sheet(rows);
                // keep every cell as text so card numbers / months are not changed by Excel
                Object.keys(ws).forEach(function (k) { if (k.charAt(0) !== "!") { ws[k].t = "s"; ws[k].z = "@"; } });
                ws["!cols"] = [{ wch: 14 }, { wch: 16 }, { wch: 26 }, { wch: 10 }, { wch: 12 }];

                var guide = XLSX.utils.aoa_to_sheet([
                    ["How to fill (only the FIRST sheet is imported, keep the header names exactly)"],
                    [""],
                    ["EmpCardNum", "Card no (e.g. 99001) or proximity no of an active employee of the selected company"],
                    ["AdjusmentType", "Addition or Deduction"],
                    ["AdjustmentName", "Mobile Bill deduction / Retrun percel deduction / Others Ddeduction (same text as the Purpose list)"],
                    ["Amount", "Number greater than 0 (1500 or 1,500)"],
                    ["MontName", "Salary month as MM-yyyy, e.g. " + month],
                    [""],
                    ["If any row is wrong, nothing is saved and the page shows which row to fix."]
                ]);
                guide["!cols"] = [{ wch: 18 }, { wch: 95 }];

                var wb = XLSX.utils.book_new();
                XLSX.utils.book_append_sheet(wb, ws, "Adjustment");
                XLSX.utils.book_append_sheet(wb, guide, "Instructions");
                XLSX.writeFile(wb, "Adjustment_Import_Demo.xlsx");
            });
            adjExcelPreviewOverlay.addEventListener("click", function (e) {
                if (e.target === adjExcelPreviewOverlay) hideExcelPreviewModal();
            });

            // The button and file input live inside the UpdatePanel and are replaced on every async postback,
            // so the click is handled on document and both elements are looked up again at click time.
            document.addEventListener("click", function (e) {
                if (!e.target || e.target.id !== "btnAdjLoad") return;
                var btnAdjLoad = e.target;
                var fuAdjExcel = document.getElementById("fuAdjExcel");
                adjResultTableWrapper.innerHTML = "";
                adjMissingMsgWrap.style.display = "none";
                adjMissingMsgWrap.innerHTML = "";
                btnAdjSubmit.style.display = "none";
                currentFoundRows = [];
                currentEmployeeMap = {};

                var companyId = getSelectedCompanyId();
                if (!companyId) {
                    adjNotify("warning->Please Select Company first");
                    return;
                }

                var file = fuAdjExcel.files[0];
                if (!file) {
                    adjNotify("warning->Please select an Excel file");
                    return;
                }

                btnAdjLoad.disabled = true;
                btnAdjLoad.textContent = "Processing...";

                readAdjExcelFile(file)
                    .then(function (rows) {
                        if (!rows.length) {
                            throw new Error("No data found in the Excel file.");
                        }

                        var cardNumbers = uniqueValues(rows.map(function (r) { return String(r.EmpCardNum).trim(); }));

                        return fetchEmployeesByCardNumbers(cardNumbers, companyId).then(function (employeeMap) {
                            var foundRows = rows.filter(function (r) { return !!employeeMap[r.EmpCardNum]; });
                            var missingCards = cardNumbers.filter(function (c) { return !employeeMap[c]; });
                            var missingRows = rows.filter(function (r) { return missingCards.indexOf(r.EmpCardNum) !== -1; });

                            currentFoundRows = foundRows;
                            currentEmployeeMap = employeeMap;

                            renderAdjPreviewTable(foundRows, employeeMap);
                            btnAdjSubmit.style.display = foundRows.length ? "inline-block" : "none";

                            if (missingCards.length) {
                                showAdjMissingMessage(missingCards.length, missingRows);
                            }

                            showExcelPreviewModal();
                        });
                    })
                    .catch(function (err) {
                        console.error(err);
                        adjNotify("error->" + (err.message || "Something went wrong while processing the Excel file."));
                    })
                    .finally(function () {
                        btnAdjLoad.disabled = false;
                        btnAdjLoad.textContent = "Import Excel";
                    });
            });

            btnAdjSubmit.addEventListener("click", function () {
                if (!currentFoundRows.length) {
                    adjNotify("warning->Nothing to submit");
                    return;
                }

                var payload = currentFoundRows.map(function (row) {
                    var emp = currentEmployeeMap[row.EmpCardNum];
                    return {
                        CardNo: row.EmpCardNum,
                        EmpId: emp.empId,
                        PName: row.AdjustmentName,
                        PAmount: parseAmount(row.Amount),
                        MonthName: toMonthNameString(row.MontName),
                        AdjustmentType: row.AdjusmentType
                    };
                });

                btnAdjSubmit.disabled = true;
                btnAdjSubmit.textContent = "Submitting...";

                // Put the JSON into the hidden field, then trigger the real ASP.NET
                // server button (btnAdjImportSubmit) so it does a normal postback.
                // The code-behind (btnAdjImportSubmit_Click) reads hdnAdjImportJson.Value,
                // deserializes it, and inserts the rows - no separate REST API needed.
                document.getElementById("hdnAdjImportJson").value = JSON.stringify(payload);
                document.getElementById("btnAdjImportSubmit").click();

                // The modal stays open with a "Submitting..." state through the async
                // postback. The code-behind should call, on success:
                //   ScriptManager.RegisterStartupScript(this, GetType(), "adjImportDone",
                //     "hideAdjExcelPreviewModalFromServer();", true);
                // (helper defined below) so the modal closes and the button resets.
            });

            // Exposed so the code-behind can close the modal + reset the button after
            // the postback completes (see comment above).
            window.hideAdjExcelPreviewModalFromServer = function () {
                hideExcelPreviewModal();
                btnAdjSubmit.disabled = false;
                btnAdjSubmit.textContent = "Submit";
                currentFoundRows = [];
                currentEmployeeMap = {};
            };

            // Validation error from the server: keep the preview open and allow submitting again
            window.resetAdjSubmitFromServer = function () {
                btnAdjSubmit.disabled = false;
                btnAdjSubmit.textContent = "Submit";
            };

            // "1,500" / " 1500 " -> 1500 ; invalid -> 0 (server rejects 0)
            function parseAmount(value) {
                var n = parseFloat(String(value == null ? "" : value).replace(/,/g, "").trim());
                return isNaN(n) ? 0 : n;
            }

            function showAdjMissingMessage(count, missingRows) {
                adjMissingMsgWrap.innerHTML = "";
                adjMissingMsgWrap.style.display = "block";

                var textSpan = document.createElement("span");
                textSpan.textContent = count + " card number(s) not found. ";
                adjMissingMsgWrap.appendChild(textSpan);

                var downloadBtn = document.createElement("button");
                downloadBtn.type = "button";
                downloadBtn.textContent = "Download Missing List";
                downloadBtn.className = "Pbutton btn-secondary-adj adj-btn-sm";
                downloadBtn.style.marginLeft = "8px";
                downloadBtn.addEventListener("click", function () {
                    downloadMissingAdjExcel(missingRows);
                });
                adjMissingMsgWrap.appendChild(downloadBtn);
            }

            function downloadMissingAdjExcel(missingRows) {
                var exportData = missingRows.map(function (row) {
                    return {
                        EmpCardNum: row.EmpCardNum,
                        AdjusmentType: row.AdjusmentType,
                        AdjustmentName: row.AdjustmentName,
                        Amount: row.Amount,
                        MontName: toMonthNameString(row.MontName)
                    };
                });

                var worksheet = XLSX.utils.json_to_sheet(exportData);
                var wb = XLSX.utils.book_new();
                XLSX.utils.book_append_sheet(wb, worksheet, "Missing Employees");
                XLSX.writeFile(wb, "Missing_Adjustment_Employees.xlsx");
            }

            function uniqueValues(arr) {
                return arr.filter(function (v, i) { return arr.indexOf(v) === i; });
            }

            function readAdjExcelFile(file) {
                return new Promise(function (resolve, reject) {
                    var reader = new FileReader();

                    reader.onload = function (e) {
                        try {
                            var data = new Uint8Array(e.target.result);
                            // cellDates:false -> a date cell comes as its Excel serial number and is converted
                            // with XLSX.SSF (no browser timezone shift, so 01-Nov never becomes 31-Oct)
                            var workbook = XLSX.read(data, { type: "array", cellDates: false });
                            var sheet = workbook.Sheets[workbook.SheetNames[0]];
                            var rows = XLSX.utils.sheet_to_json(sheet, { defval: "" });

                            if (rows.length === 0) {
                                resolve([]);
                                return;
                            }

                            var headers = Object.keys(rows[0]);
                            var missing = REQUIRED_COLUMNS.filter(function (col) { return headers.indexOf(col) === -1; });
                            if (missing.length) {
                                reject(new Error("Missing column(s) in Excel file: " + missing.join(", ")));
                                return;
                            }

                            var parsedRows = rows
                                .filter(function (r) { return String(r.EmpCardNum).trim() !== ""; })
                                .map(function (r) {
                                    return {
                                        EmpCardNum: String(r.EmpCardNum).trim(),
                                        AdjusmentType: String(r.AdjusmentType).trim(),
                                        AdjustmentName: String(r.AdjustmentName).trim(),
                                        Amount: String(r.Amount).trim(),
                                        MontName: r.MontName
                                    };
                                });

                            resolve(parsedRows);
                        } catch (err) {
                            reject(err);
                        }
                    };

                    reader.onerror = function () {
                        reject(new Error("Could not read the Excel file."));
                    };

                    reader.readAsArrayBuffer(file);
                });
            }

            function fetchEmployeesByCardNumbers(cardNumbers, companyId) {
                return fetch(EMPLOYEE_LOOKUP_URL + companyId, {
                    method: "POST",
                    headers: {
                        "Content-Type": "application/json",
                        "Authorization": "Bearer " + TOKEN
                    },
                    body: JSON.stringify({ cardNumbers: cardNumbers })
                })
                    .catch(function () {
                        throw new Error("Could not connect to the Employee API.");
                    })
                    .then(function (response) {
                        if (!response.ok) {
                            throw new Error("Employee lookup failed (status " + response.status + ").");
                        }
                        return response.json();
                    })
                    .then(function (json) {
                        var list = Array.isArray(json) ? json : (json.data || json.result || []);

                        // The API matches EmpCardNum against the card no OR the proximity no, so the map is keyed
                        // by both. Proximity keys are added first so a card no always wins on a clash.
                        var map = {};
                        function toEmp(emp) {
                            return {
                                empId: emp.empId || "",
                                name: emp.empName || "N/A",
                                department: emp.dptName || "N/A",
                                designation: emp.dsgName || "N/A"
                            };
                        }
                        list.forEach(function (emp) {
                            var proximity = emp.empProximityNo == null ? "" : String(emp.empProximityNo).trim();
                            if (proximity) map[proximity] = toEmp(emp);
                        });
                        list.forEach(function (emp) {
                            var cardNo = emp.empCard == null ? "" : String(emp.empCard).trim();
                            if (cardNo) map[cardNo] = toEmp(emp);
                        });
                        return map;
                    });
            }

            function renderAdjPreviewTable(rows, employeeMap) {
                if (!rows.length) {
                    adjResultTableWrapper.innerHTML = "";
                    var emptySummary = document.getElementById("adjPreviewSummary");
                    if (emptySummary) emptySummary.textContent = "No row matched an employee of the selected company.";
                    return;
                }

                var html = "<table class='gvdisplay1'><thead><tr>" +
                    "<th>#</th><th>Card No</th><th>Name</th><th>Type</th><th>Adjustment Name</th>" +
                    "<th style='text-align:right'>Amount</th><th>Month</th>" +
                    "</tr></thead><tbody>";

                var total = 0, badRows = 0;
                rows.forEach(function (row, i) {
                    var emp = employeeMap[row.EmpCardNum];
                    var type = String(row.AdjusmentType || "").trim().toLowerCase();
                    var badgeClass = (type === "addition" || type === "add") ? "add" : (type === "deduction" || type === "deduct") ? "ded" : "bad";
                    var amount = parseAmount(row.Amount);
                    var month = toMonthNameString(row.MontName);
                    var monthOk = /^\d{2}-\d{4}$/.test(month);
                    if (badgeClass === "bad" || amount <= 0 || !monthOk || !String(row.AdjustmentName || "").trim()) badRows++;
                    total += amount;
                    html += "<tr>" +
                        "<td>" + (i + 1) + "</td>" +
                        "<td>" + escapeHtml(row.EmpCardNum) + "</td>" +
                        "<td>" + escapeHtml(emp.name) + "</td>" +
                        "<td><span class='adj-badge " + badgeClass + "'>" + escapeHtml(row.AdjusmentType || "missing") + "</span></td>" +
                        "<td>" + escapeHtml(row.AdjustmentName) + "</td>" +
                        "<td style='text-align:right;font-weight:600" + (amount <= 0 ? ";color:#b91c1c" : "") + "'>" + escapeHtml(amount.toLocaleString()) + "</td>" +
                        "<td" + (monthOk ? "" : " style='color:#b91c1c;font-weight:600'") + ">" + escapeHtml(month || "missing") + "</td>" +
                        "</tr>";
                });

                html += "</tbody></table>";
                adjResultTableWrapper.innerHTML = html;

                var summary = document.getElementById("adjPreviewSummary");
                if (summary) {
                    summary.textContent = rows.length + " row(s) ready · total " + total.toLocaleString() +
                        (badRows ? " · " + badRows + " row(s) need fixing (shown in red/orange)" : "");
                }
            }

            // Converts the Excel month cell into "MM-yyyy" (format saved in Payroll_Punishment and read by salary processing).
            // Accepts: Excel date cell (serial no), "11-2026", "11/2026", "2026-11", "01-11-2026" (dd-MM-yyyy),
            // "Nov-2026", "November 2026". Anything else is returned as typed and the server rejects it.
            var MONTH_NAMES = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"];
            function toMonthNameString(value) {
                if (value === null || value === undefined) return "";

                function fmt(m, y) {
                    m = parseInt(m, 10); y = parseInt(y, 10);
                    if (!(m >= 1 && m <= 12) || !(y >= 1900 && y <= 2100)) return null;
                    return String(m).padStart(2, "0") + "-" + y;
                }

                if (typeof value === "number") {
                    var dc = XLSX.SSF.parse_date_code(value);
                    var r0 = dc ? fmt(dc.m, dc.y) : null;
                    return r0 || String(value);
                }
                if (value instanceof Date) {
                    return fmt(value.getMonth() + 1, value.getFullYear()) || "";
                }

                var text = String(value).trim();
                var m;
                if ((m = text.match(/^(\d{1,2})[-\/.](\d{4})$/))) return fmt(m[1], m[2]) || text;                    // 11-2026
                if ((m = text.match(/^(\d{4})[-\/.](\d{1,2})(?:[-\/.]\d{1,2})?$/))) return fmt(m[2], m[1]) || text;  // 2026-11(-01)
                if ((m = text.match(/^\d{1,2}[-\/.](\d{1,2})[-\/.](\d{4})$/))) return fmt(m[1], m[2]) || text;        // 01-11-2026
                if ((m = text.match(/^([A-Za-z]{3,9})[\s\-\/.,]*(\d{4})$/))) {                                       // Nov-2026
                    var idx = MONTH_NAMES.indexOf(m[1].substring(0, 3).toLowerCase());
                    if (idx !== -1) return fmt(idx + 1, m[2]) || text;
                }
                return text;
            }

            function escapeHtml(str) {
                var div = document.createElement("div");
                div.textContent = str == null ? "" : String(str);
                return div.innerHTML;
            }
        })();
    </script>

</asp:Content>
