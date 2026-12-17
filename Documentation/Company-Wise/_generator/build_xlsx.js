// Usage: node build_xlsx.js <out.xlsx> <data.js>
const path = require('path');
const ExcelJS = require('exceljs');
const { T } = require(path.join(__dirname, 'bn.js'));
const d = require(path.resolve(process.argv[3] || './pkg_data.js'));
const M = d.meta;
const out = process.argv[2];
const FONT = 'Nirmala UI';
const CODE = M.code;

const wb = new ExcelJS.Workbook();
wb.creator = 'CW-HRMS Documentation';
wb.created = new Date();

const HEAD_FILL = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF1F3864' } };
const STATUS = ['সক্রিয়', 'নিষ্ক্রিয়', 'পরিকল্পিত', 'নেই', 'নির্মাণাধীন'];
const IMPL = ['সাধারণ (শেয়ার্ড) লজিক', 'কনফিগারেশন-ভিত্তিক', 'কোম্পানি-নির্দিষ্ট লজিক', 'ইন্টিগ্রেশন-ভিত্তিক', 'ম্যানুয়াল প্রক্রিয়া'];
const SEV = ['অতি জরুরি', 'উচ্চ', 'মাঝারি', 'নিম্ন'];

function sheet(name, headers, rows, widths, opts = {}) {
  const ws = wb.addWorksheet(name, { views: [{ state: 'frozen', ySplit: 1, xSplit: opts.xSplit || 0 }] });
  ws.columns = headers.map((h, i) => ({ header: h, width: widths[i] || 20 }));
  rows.forEach(r => ws.addRow(r.map(v => T(v))));
  ws.getRow(1).eachCell(c => {
    c.font = { name: FONT, bold: true, color: { argb: 'FFFFFFFF' }, size: 10 };
    c.fill = HEAD_FILL;
    c.alignment = { vertical: 'middle', wrapText: true };
  });
  ws.getRow(1).height = 32;
  ws.eachRow((row, i) => {
    if (i === 1) return;
    row.eachCell({ includeEmpty: true }, c => {
      c.font = { name: FONT, size: 10 };
      c.alignment = { vertical: 'top', wrapText: true };
      c.border = { bottom: { style: 'hair', color: { argb: 'FFBFBFBF' } } };
    });
    if (i % 2 === 0) row.eachCell({ includeEmpty: true }, c => { c.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFF2F5FA' } }; });
  });
  if (rows.length) ws.autoFilter = { from: { row: 1, column: 1 }, to: { row: rows.length + 1, column: headers.length } };
  return ws;
}
function dropdown(ws, col, list, n) {
  for (let r = 2; r <= n + 1; r++)
    ws.getCell(r, col).dataValidation = { type: 'list', allowBlank: true, formulae: ['"' + list.join(',') + '"'], showErrorMessage: false };
}
function colorRule(ws, colLetter, n, map) {
  ws.addConditionalFormatting({
    ref: `${colLetter}2:${colLetter}${n + 1}`,
    rules: Object.entries(map).map(([text, argb], i) => ({
      type: 'containsText', operator: 'containsText', text, priority: i + 1,
      style: { fill: { type: 'pattern', pattern: 'solid', bgColor: { argb } }, font: { bold: true } },
    })),
  });
}

sheet('1. প্রজেক্ট পরিচিতি', ['বিষয়', 'বিবরণ'], d.overview, [28, 120]);

sheet('2. কোম্পানি তথ্য', ['কোম্পানি কোড', 'কোম্পানি আইডি', 'কোম্পানির নাম', 'ডাটাবেস', 'সার্ভার', 'কর্মী', 'হাজিরা মেশিন', 'সাপ্তাহিক ছুটি', 'ডকুমেন্টেশনের অবস্থা', 'মন্তব্য'], d.companies, [16, 11, 24, 30, 16, 10, 12, 12, 22, 60]);

{
  const rows = d.features.map(f => [CODE, d.company.name, f[1], f[0], f[2], f[4], f[5], f[6], f[7], f[8], f[9], f[10], f[11], f[3], d.VERIFIED]);
  const ws = sheet('3. ফিচার ম্যাট্রিক্স', ['কোম্পানি কোড', 'কোম্পানির নাম', 'মডিউল', 'ফিচার আইডি', 'ফিচার', 'বিবরণ', 'প্রাপ্যতা', 'ব্যবহারের অবস্থা', 'বাস্তবায়নের ধরন', 'কনফিগারেশন কী', 'কাস্টমাইজেশন', 'সংশ্লিষ্ট API', 'সংশ্লিষ্ট ডাটাবেস অবজেক্ট', 'পেজ', 'শেষ যাচাই'], rows, [9, 14, 14, 11, 30, 32, 14, 26, 22, 30, 34, 30, 30, 32, 11], { xSplit: 5 });
  dropdown(ws, 7, STATUS, rows.length);
  dropdown(ws, 9, IMPL, rows.length);
  colorRule(ws, 'I', rows.length, { 'কোম্পানি-নির্দিষ্ট': 'FFF8CBAD', 'ইন্টিগ্রেশন': 'FFDDEBF7', 'ম্যানুয়াল': 'FFFFF2CC' });
  colorRule(ws, 'H', rows.length, { 'যাচাই হয়নি': 'FFFFF2CC', 'সক্রিয় (': 'FFE2EFDA', 'অপ্রচলিত': 'FFF8CBAD' });
}

{
  const mods = {};
  d.features.forEach(f => { (mods[f[1]] = mods[f[1]] || []).push(f[2]); });
  const rows = Object.entries(mods).map(([m, fs], i) => [`M-${String(i + 1).padStart(2, '0')}`, m, fs.length, fs.map(T).join('; '), d.BL.filter(b => b[1] === m).map(b => b[0]).join(', ') || '—']);
  sheet('4. মডিউল তালিকা', ['মডিউল আইডি', 'মডিউল', 'ফিচার সংখ্যা', 'ফিচার', 'বিজনেস লজিক আইডি'], rows, [10, 18, 12, 80, 50]);
}

{
  const H = ['লজিক আইডি', 'কোম্পানি', 'মডিউল', 'ফিচার', 'ব্যবসায়িক নিয়ম', 'উদ্দেশ্য', 'কখন চলে', 'ইনপুট', 'প্রসেসিং ধাপ', 'সূত্র', 'আউটপুট', 'যাচাই', 'ব্যতিক্রম', 'বিকল্প ব্যবস্থা', 'কনফিগারেশন', 'টেবিল', 'স্টোরড প্রসিডিউর', 'API', 'কন্ট্রোলার', 'সার্ভিস', 'রিপোজিটরি', 'মেথড', 'সোর্স ফাইল', 'টেস্ট আইডি', 'যাচাইয়ের অবস্থা'];
  const ws = sheet('5. বিজনেস লজিক', H, d.BL.map(b => [b[0], CODE + ' (' + d.company.id + ')'].concat(b.slice(1))), [15, 11, 12, 16, 26, 28, 24, 24, 70, 30, 24, 24, 24, 16, 30, 30, 10, 28, 18, 18, 20, 30, 40, 11, 22], { xSplit: 1 });
  colorRule(ws, 'Y', d.BL.length, { 'ISS-': 'FFFFF2CC', 'যাচাই প্রয়োজন': 'FFFFF2CC' });
}

sheet('6. কনফিগারেশন', ['কনফিগ আইডি', 'কনফিগারেশন', 'বর্তমান মান (' + CODE + ')', 'ডিফল্ট', 'কোথায় রাখা', 'কে পড়ে (কোড)', 'কী নিয়ন্ত্রণ করে', 'বদলালে কী হবে', 'ধরন'], d.configs, [12, 24, 30, 10, 28, 40, 34, 40, 22]);

sheet('7. API ডকুমেন্টেশন', ['API আইডি', 'নাম', 'মেথড', 'Endpoint', 'কন্ট্রোলার', 'অ্যাকশন', 'রিকোয়েস্ট', 'অথেনটিকেশন', 'বিজনেস লজিক', 'ডাটাবেস নির্ভরতা', 'কোম্পানির আচরণ'], d.apis, [8, 24, 9, 50, 22, 24, 40, 18, 20, 30, 30]);

sheet('8. ডাটাবেস', ['অবজেক্ট', 'ধরন', 'মডিউল', 'মূল কলাম', 'কোম্পানি নির্ভরতা', 'কে ব্যবহার করে', 'নোট (' + CODE + ')'], d.dbObjects, [36, 14, 16, 50, 16, 34, 44]);

sheet('9. ওয়ার্কফ্লো', ['WF আইডি', 'ওয়ার্কফ্লো', 'শুরুর ঘটনা', 'ভূমিকা', 'ধাপ', 'সিদ্ধান্ত', 'অনুমোদন', 'নোটিফিকেশন', 'আউটপুট', 'ব্যতিক্রম'], d.workflows, [11, 22, 22, 16, 70, 26, 20, 18, 20, 30]);

{
  const rows = d.BL.map(b => [b[0], b[3], b[20], b[21], b[16], b[14], b[22], d.issues.filter(i => b[23].includes(i[0]) || b[21].includes(i[0])).map(i => i[0]).join(', ')]);
  sheet('10. টেকনিক্যাল রেফারেন্স', ['লজিক আইডি', 'নিয়ম', 'মেথড', 'সোর্স ফাইল : লাইন', 'API', 'ডাটাবেস অবজেক্ট', 'টেস্ট আইডি', 'সংশ্লিষ্ট সমস্যা'], rows, [15, 30, 36, 60, 30, 36, 11, 16]);
}

sheet('11. ইন্টিগ্রেশন', ['INT আইডি', 'সিস্টেম', 'Endpoint / অবস্থান', 'পদ্ধতি', CODE + '-তে ব্যবহার', 'নিরাপত্তা নোট', 'ব্যর্থ হলে'], d.integrations, [9, 24, 40, 36, 22, 36, 30]);

{
  const rows = d.tests.map(t => t.concat(['Not Run']));
  const ws = sheet('12. টেস্ট কেস', ['টেস্ট আইডি', 'লজিক আইডি', 'পরিস্থিতি', 'ধাপ', 'প্রত্যাশিত ফল', 'ফলাফল'], rows, [11, 15, 40, 36, 50, 14]);
  dropdown(ws, 6, ['চালানো হয়নি', 'সফল', 'ব্যর্থ', 'আটকে আছে'], rows.length);
  colorRule(ws, 'F', rows.length, { 'সফল': 'FFC6EFCE', 'ব্যর্থ': 'FFFFC7CE', 'আটকে আছে': 'FFFFEB9C' });
}

sheet('13. পরিবর্তনের ইতিহাস', ['সংস্করণ', 'তারিখ', 'প্রস্তুতকারী', 'পরিবর্তন'], d.changeHistory, [9, 12, 30, 100]);

{
  const ws = sheet('14. জানা সমস্যা', ['সমস্যা আইডি', 'গুরুত্ব', 'ক্ষেত্র', 'শিরোনাম', 'বিবরণ', 'প্রমাণ', 'সুপারিশ', 'অবস্থা'], d.issues, [12, 11, 14, 34, 60, 40, 44, 16]);
  dropdown(ws, 2, SEV, d.issues.length);
  dropdown(ws, 8, ['খোলা', 'যাচাই প্রয়োজন', 'চলমান', 'সমাধান হয়েছে', 'ঠিক করা হবে না'], d.issues.length);
  colorRule(ws, 'B', d.issues.length, { 'অতি জরুরি': 'FFFF7C80', 'উচ্চ': 'FFF8CBAD', 'মাঝারি': 'FFFFE699', 'নিম্ন': 'FFE2EFDA' });
}

sheet('15. পরিবর্তনের প্রভাব', ['পরিবর্তনের ক্ষেত্র', 'কোম্পানি', 'মডিউল', 'API', 'ডাটাবেস অবজেক্ট', 'কনফিগ', 'কী ভাঙতে পারে', 'রিগ্রেশন টেস্ট'], d.impacts, [30, 26, 22, 16, 30, 18, 50, 28]);

sheet('17. সারসংক্ষেপ', ['বিষয়', CODE + '-তে অবস্থা', 'ধরন'], M.summaryRows, [40, 90, 26]);

sheet('16. খোলা প্রশ্ন', ['#', 'প্রশ্ন'], d.openQuestions.map((q, i) => [i + 1, q]), [5, 120]);

wb.xlsx.writeFile(out).then(() => console.log('xlsx written', out));
