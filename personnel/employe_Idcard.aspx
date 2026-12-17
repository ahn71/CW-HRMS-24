<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="employe_Idcard.aspx.cs" Inherits="SigmaERP.personnel.employe_Idcard" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <title>Employee ID Card</title>
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="anonymous" />
    <link href="https://fonts.googleapis.com/css2?family=Barlow:wght@500&family=Oswald:wght@700&family=Poppins:wght@400;600&family=Roboto:wght@400;500;700&display=swap" rel="stylesheet" />
    <style>
        /*
            Card size  : 153 x 243 pt = 2.125in x 3.375in = 204 x 324 CSS px (CR80 portrait)
            Page       : A4 portrait, 3 columns x 2 rows (top row = front, bottom row = back)
            Every position inside a card is in CSS px measured from the original design PDFs.
        */
        * { margin: 0; padding: 0; box-sizing: border-box; }
        html, body { background: #9aa0a6; }
        body { -webkit-print-color-adjust: exact; print-color-adjust: exact; }

        .toolbar { position: fixed; top: 12px; right: 16px; z-index: 10; display: flex; gap: 8px; align-items: center; font: 13px Arial, sans-serif; color: #fff; }
        .toolbar button { background: #305991; color: #fff; border: 0; padding: 9px 22px; border-radius: 4px; font-size: 15px; cursor: pointer; }
        .toolbar button:hover { background: #1f4267; }
        .empty-msg { margin: 60px auto; width: 420px; padding: 24px; background: #fff; font: 15px Arial, sans-serif; text-align: center; border-radius: 6px; }

        .sheet {
            width: 210mm; height: 297mm; margin: 16px auto; background: #fff;
            display: flex; align-items: center; justify-content: center;
            box-shadow: 0 2px 10px rgba(0,0,0,.35); overflow: hidden;
        }
        .grid { display: grid; grid-template-columns: repeat(3, 204px); grid-template-rows: 324px 324px; column-gap: 5mm; row-gap: 8mm; }
        .slot { width: 204px; height: 324px; }

        .card { position: relative; width: 204px; height: 324px; overflow: hidden; outline: 0.25pt dashed #c8c8c8; background: #fff; }
        .card > .bg { position: absolute; left: 0; top: 0; width: 204px; height: 324px; display: block; }
        .card .t { position: absolute; white-space: nowrap; overflow: hidden; line-height: 1; padding-bottom: 0.32em; }
        .card .photo { position: absolute; overflow: hidden; background: #fff; }
        .card .photo img { width: 100%; height: 100%; object-fit: cover; object-position: center top; display: block; }
        .card .sig { position: absolute; display: flex; align-items: flex-end; justify-content: center; }
        .card .sig img { max-width: 100%; max-height: 100%; object-fit: contain; display: block; }

        /* ===================== HIAN COURIER ===================== */
        .hian .t { color: #161616; font-family: Roboto, Arial, sans-serif; font-weight: 400; }
        .hian .photo { left: 54.85px; top: 41.25px; width: 95.65px; height: 95.65px; border-radius: 50%; }
        .hian .name { left: 19.95px; top: 159.7px; width: 180px; font-family: Oswald, 'Arial Narrow', Arial, sans-serif; font-weight: 700; font-size: 18.3px; color: #111; }
        .hian .dsg  { left: 19.95px; top: 180.8px; width: 180px; font-size: 12.25px; }
        .hian .v    { left: 94.3px; width: 104px; font-size: 8.5px; }
        .hian .v1 { top: 206.1px; } .hian .v2 { top: 217.8px; } .hian .v3 { top: 229.9px; } .hian .v4 { top: 242.0px; } .hian .v5 { top: 253.7px; }
        .hian .sig  { left: 134px; top: 276px; width: 41px; height: 18px; }
        .hian-b .addr { position: absolute; left: 45px; top: 164.4px; width: 147px; font-family: Roboto, Arial, sans-serif; font-weight: 500; font-size: 8.5px; line-height: 9.4px; letter-spacing: -0.01em; color: #1a1a1a; white-space: normal; overflow: hidden; max-height: 19.6px; }
        .hian-b .emg  { left: 45.7px; top: 198.9px; width: 150px; font-family: Roboto, Arial, sans-serif; font-weight: 700; font-size: 8.4px; color: #1a1a1a; }

        /* ===================== TASNEEM BEAUTY BOX (TBB) ===================== */
        .tbb .t { color: #E4352B; font-family: Poppins, Arial, sans-serif; font-weight: 400; }
        .tbb .photo { left: 62.45px; top: 75.4px; width: 79.56px; height: 79.56px; border-radius: 50%; }
        .tbb .name { left: 6px; top: 166.1px; width: 192px; text-align: center; font-weight: 600; font-size: 13.9px; letter-spacing: -0.02em; }
        .tbb .dsg  { left: 4px; top: 183.1px; width: 196px; text-align: center; font-size: 10.4px; }
        .tbb .v    { left: 120.7px; width: 80px; font-size: 10.8px; }
        .tbb .v1 { top: 203.4px; } .tbb .v2 { top: 217.1px; } .tbb .v3 { top: 231.0px; } .tbb .v4 { top: 243.9px; } .tbb .v5 { top: 256.6px; }
        .tbb .sig  { left: 17px; top: 274px; width: 52px; height: 21px; }
        .tbb-b .emg { left: 67.3px; top: 139.6px; width: 125px; font-family: Barlow, 'DIN Alternate', Arial, sans-serif; font-weight: 500; font-size: 9.5px; letter-spacing: 0.03em; color: #fff; }

        /* ===================== PAIKARIGHOR (PKG) ===================== */
        .pkg .t { color: #fff; font-family: Poppins, Arial, sans-serif; font-weight: 400; }
        .pkg .photo { left: 18.36px; top: 59.27px; width: 81.15px; height: 80.35px; border-radius: 8.05px; }
        .pkg .name { left: 15.75px; top: 161.0px; width: 161px; font-weight: 600; font-size: 14.6px; letter-spacing: -0.01em; }
        .pkg .dsg  { left: 16.2px; top: 178.4px; width: 160px; font-size: 10px; }
        .pkg .v    { left: 102.45px; width: 88px; font-size: 9.7px; }
        .pkg .v1 { top: 208.8px; } .pkg .v2 { top: 220.1px; } .pkg .v3 { top: 231.4px; } .pkg .v4 { top: 242.4px; } .pkg .v5 { top: 253.0px; }
        .pkg .sig  { left: 34px; top: 276px; width: 42px; height: 17.5px; }
        .pkg-b .emg { left: 46.2px; top: 176.6px; width: 140px; font-family: Barlow, 'DIN Alternate', Arial, sans-serif; font-weight: 500; font-size: 8.5px; letter-spacing: 0.02em; color: #fff; }

        @page { size: A4 portrait; margin: 0; }
        @media print {
            html, body { background: #fff; }
            .toolbar { display: none; }
            .sheet { margin: 0; box-shadow: none; page-break-after: always; break-after: page; }
            .sheet:last-child { page-break-after: auto; break-after: auto; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="toolbar">
            <asp:Literal ID="ltlInfo" runat="server"></asp:Literal>
            <button type="button" onclick="window.print()">Print</button>
        </div>
        <asp:Literal ID="ltlEmployeeCards" runat="server"></asp:Literal>
    </form>
    <script>
        // Shrink any text that is wider than its box (long names / designations / numbers).
        function fitText() {
            var els = document.querySelectorAll('.card .fit');
            for (var i = 0; i < els.length; i++) {
                var el = els[i];
                var size = parseFloat(window.getComputedStyle(el).fontSize);
                var min = size * 0.55;
                while (el.scrollWidth > el.clientWidth + 0.5 && size > min) {
                    size -= 0.2;
                    el.style.fontSize = size + 'px';
                }
            }
        }
        if (document.fonts && document.fonts.ready) { document.fonts.ready.then(fitText); } else { window.addEventListener('load', fitText); }
        // hide broken photo / signature images instead of showing the browser's broken-image icon
        document.addEventListener('error', function (e) {
            if (e.target && e.target.tagName === 'IMG' && e.target.className !== 'bg') e.target.style.visibility = 'hidden';
        }, true);
    </script>
</body>
</html>
