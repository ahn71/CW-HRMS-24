// Usage: node build_docx.js <out.docx> <data.js>
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, Table, TableRow, TableCell, WidthType, ShadingType,
  AlignmentType, PageBreak, Footer, Header, PageNumber, TableOfContents, LevelFormat, PageOrientation,
} = require('docx');
const { T } = require(path.join(__dirname, 'bn.js'));
const d = require(path.resolve(process.argv[3] || './pkg_data.js'));
const M = d.meta;
const out = process.argv[2];
const FONT = 'Nirmala UI';
const W = 15840 - 2 * 1080;
const CODE = M.code;
const VER = d.changeHistory[d.changeHistory.length - 1][0];

const t = (text, o = {}) => new TextRun({ text: T(String(text)), font: FONT, size: o.size || 20, bold: o.bold, italics: o.italics, color: o.color });
const p = (text, o = {}) => new Paragraph({ children: Array.isArray(text) ? text : [t(text, o)], spacing: { after: o.after ?? 100 }, alignment: o.align, ...(o.bullet ? { numbering: { reference: 'bul', level: 0 } } : {}) });
const h1 = s => new Paragraph({ heading: HeadingLevel.HEADING_1, children: [t(s, { size: 32, bold: true, color: '1F3864' })] });
const h2 = s => new Paragraph({ heading: HeadingLevel.HEADING_2, children: [t(s, { size: 26, bold: true, color: '2E5597' })] });
const h3 = s => new Paragraph({ heading: HeadingLevel.HEADING_3, children: [t(s, { size: 22, bold: true })] });
const pb = () => new Paragraph({ children: [new PageBreak()] });
const bullets = arr => arr.map(x => p(x, { bullet: true, after: 60 }));

function table(headers, rows, rel) {
  const total = rel.reduce((a, b) => a + b, 0);
  const widths = rel.map(r => Math.floor(W * r / total));
  widths[widths.length - 1] += W - widths.reduce((a, b) => a + b, 0);
  const cell = (txt, i, head) => new TableCell({
    width: { size: widths[i], type: WidthType.DXA },
    shading: head ? { type: ShadingType.CLEAR, color: 'auto', fill: '1F3864' } : undefined,
    margins: { top: 40, bottom: 40, left: 80, right: 80 },
    children: String(txt ?? '').split('\n').map(line => new Paragraph({ children: [t(line, { size: 17, bold: head, color: head ? 'FFFFFF' : undefined })] })),
  });
  return new Table({
    width: { size: W, type: WidthType.DXA }, columnWidths: widths,
    rows: [new TableRow({ tableHeader: true, children: headers.map((h, i) => cell(h, i, true)) })]
      .concat(rows.map(r => new TableRow({ children: r.map((c, i) => cell(c, i, false)) }))),
  });
}
const kv = rows => table(['বিষয়', 'বিবরণ'], rows, [1, 4]);
const gap = () => p('', { after: 120 });
const code = lines => lines.forEach(l => C.push(p([new TextRun({ text: l, font: 'Consolas', size: 17 })], { after: 0 })));

const C = [];
// প্রচ্ছদ
C.push(p('', { after: 1800 }));
C.push(p([t('CW-HRMS', { size: 56, bold: true, color: '1F3864' })], { align: AlignmentType.CENTER }));
C.push(p([t('কোম্পানি-ভিত্তিক ফিচার, বিজনেস লজিক ও টেকনিক্যাল ডকুমেন্টেশন', { size: 32, bold: true })], { align: AlignmentType.CENTER }));
C.push(p([t(`${CODE} (${d.company.name})`, { size: 28, color: '2E5597' })], { align: AlignmentType.CENTER, after: 600 }));
C.push(p([t(`ডাটাবেস: ${d.company.db}  |  কোম্পানি আইডি: ${d.company.id}  |  যাচাইয়ের তারিখ: ${d.VERIFIED}`, { size: 22 })], { align: AlignmentType.CENTER }));
C.push(p([t('সংস্করণ ' + VER + ' — সোর্সকোড ও ডাটাবেস বিশ্লেষণ থেকে প্রস্তুত', { size: 20, italics: true })], { align: AlignmentType.CENTER }));
C.push(pb());

C.push(h1('1. ডকুমেন্ট নিয়ন্ত্রণ'));
C.push(table(['সংস্করণ', 'তারিখ', 'প্রস্তুতকারী', 'পরিবর্তন'], d.changeHistory, [1, 1.3, 3, 8]));
C.push(gap());
C.push(p('চিহ্নের অর্থ: "যাচাইকৃত" = কোড বা ডাটাবেস দিয়ে নিশ্চিত; "কোড আছে – ব্যবহার যাচাই হয়নি" = কোড আছে কিন্তু ' + CODE + ' এটি ব্যবহার করে কিনা নিশ্চিত নয়; "যাচাই প্রয়োজন" = ব্যবসায়িক বা প্রোডাকশন যাচাই দরকার। এই ডকুমেন্টে কোনো পাসওয়ার্ড, টোকেন বা কর্মীর ব্যক্তিগত তথ্য নেই।'));
C.push(p('সব আইডি (F-, BL-, CFG-, API-, WF-, INT-, ISS-, TC-) সাথের Excel workbook-এর সাথে মেলে। টেবিল, কলাম, মেথড ও ফাইলের নাম এবং API ঠিকানা কোডের সাথে মিল রাখতে ইংরেজিতেই রাখা হয়েছে।'));
C.push(pb());

C.push(new Paragraph({ children: [t('সূচিপত্র', { size: 32, bold: true, color: '1F3864' })] }));
C.push(new TableOfContents('সূচিপত্র', { hyperlink: true, headingStyleRange: '1-2' }));
C.push(pb());

C.push(h1('2. প্রজেক্ট পরিচিতি'));
C.push(kv(d.overview));
C.push(pb());

C.push(h1('3. সিস্টেম আর্কিটেকচার'));
C.push(p('CW-HRMS দুটি মূল অংশে বিভক্ত। ব্যবহারকারী WebForms UI ব্যবহার করেন; হাজিরা ও নতুন মডিউলের লজিক .NET 8 API-তে; বেতন প্রসেসিং এখনো WebForms-এর C# ক্লাসে সরাসরি SQL দিয়ে হয়।'));
C.push(table(['স্তর', 'প্রজেক্ট / ফাইল', 'দায়িত্ব'], [
  ['ইউজার ইন্টারফেস', 'CW-HRMS-24: *.aspx, hrms/HRMS.Master', 'মেনু (userModules), ফর্ম, রিপোর্ট (Crystal Reports — All Report/Report.aspx)'],
  ['ওয়েবের ব্যবসায়িক লজিক', 'CW-HRMS-24/classes: SalaryProcessing.cs, AttendanceCommonTasks.cs, CRUD/SQLOperation', 'বেতন প্রসেসিং, পুরনো হাজিরা লজিক, সরাসরি SQL (string জোড়া লাগিয়ে)'],
  ['API কন্ট্রোলার', 'CW-HRMS-API/Controllers/*', 'REST endpoint, JWT, ডাটা অ্যাক্সেস চেক'],
  ['রিপোজিটরি / UnitOfWork', 'CW-HRMS-API/Implementation/*, Repository/*', 'EF Core কুয়েরি ও ব্যবসায়িক নিয়ম (আলাদা সার্ভিস স্তর নেই — লজিক রিপোজিটরিতেই)'],
  ['এনটিটি / DTO', 'CW-HRMS-API/Data, Entities, DTO', 'ডাটাবেস ম্যাপিং (ApplicationDbContext), রিকোয়েস্ট/রেসপন্স'],
  ['ব্যাকগ্রাউন্ড সার্ভিস', 'PushWorker, CheckInReminderService, AssetWarrantyAlertService, SignalR', 'পুশ, রিমাইন্ডার, সম্পদ সতর্কবার্তা, অগ্রগতি'],
  ['ডাটাবেস', `SQL Server — ${d.company.db}`, 'প্রতি কোম্পানির আলাদা ডাটাবেস'],
  ['বাহ্যিক সিস্টেম', 'iDesk360, Pendulum, ZK ADMS (AdmsServer), মোবাইল অ্যাপ', 'পাঞ্চের উৎস'],
], [2, 4, 6]));
C.push(gap());
C.push(h2('3.1 হাজিরা ডাটা প্রবাহ (Mermaid ডায়াগ্রাম কোড)'));
code(['flowchart LR',
  '  ZK[ZK ডিভাইস] -->|ADMS push| ADMS[AdmsServer] --> EXT[(tblAttExternalPunchRecords)]',
  '  APP[মোবাইল অ্যাপ] -->|attendace/create, status 0| EXT',
  '  APPR[বাহ্যিক হাজিরা অনুমোদন] -->|status 1/2| EXT',
  '  UI[attendance_default.aspx] -->|POST attendance/process| API[AttendanceController]',
  '  API --> REPO[AttendaceRecordRepository.CreateAttendanceRecord_v1]',
  '  REPO -->|PunchSource খালি| EXT',
  '  REPO -->|PunchSource Idesk360| IDESK[iDesk360 API]',
  '  REPO -->|PunchSource Pendulum| PEN[Pendulum API]',
  '  REPO --> ATT[(tblAttendanceRecord)] --> SAL[SalaryProcessing.cs] --> SHEET[(Payroll_MonthlySalarySheet)]',
]);
C.push(gap());
C.push(h2('3.2 মাল্টি-টেন্যান্ট কৌশল'));
C.push(...bullets([
  'প্রতিটি কোম্পানির আলাদা ডাটাবেস; Web.config ও appsettings.json-এ connection string বদলে কোম্পানি ঠিক হয় (একটি deployment = একটি কোম্পানি)।',
  'কোডে কোম্পানি-নির্দিষ্ট আচরণ তিনভাবে আসে: (ক) ডাটাবেসের কনফিগারেশন টেবিল (Payroll_Policies, HRD_OthersSetting ইত্যাদি) — সবচেয়ে বেশি; (খ) HRD_CompanyInfo.ShortName চেক; (গ) ডাটাবেস নামের string চেক।',
  'কিছু হার্ডকোডেড নিয়মে কোনো কোম্পানি শর্ত নেই — সব deployment-এ একইভাবে চলে (এই ডকুমেন্টের জানা সমস্যা অধ্যায়ে চিহ্নিত)।',
]));
C.push(pb());

C.push(h1('4. কোম্পানি প্রোফাইল'));
C.push(h2('4.1 কোম্পানির মূল তথ্য'));
C.push(table(['কোড', 'আইডি', 'নাম', 'ডাটাবেস', 'সার্ভার', 'কর্মী', 'মেশিন', 'সাপ্তাহিক ছুটি', 'অবস্থা', 'মন্তব্য'], d.companies, [1.3, 0.7, 2, 2.4, 1.3, 0.7, 1, 1, 1.6, 4]));
C.push(gap());
C.push(h2(`4.2 ${CODE} — ${d.company.name}`));
C.push(kv(M.profileRows));
C.push(pb());

C.push(h1('5. মডিউলভিত্তিক ডকুমেন্টেশন'));
const mods = {};
d.features.forEach(f => { (mods[f[1]] = mods[f[1]] || []).push(f); });
Object.entries(mods).forEach(([m, fs], mi) => {
  C.push(h2('5.' + (mi + 1) + ' ' + m));
  C.push(table(['আইডি', 'ফিচার', 'বিবরণ', 'প্রাপ্যতা', 'ব্যবহার', 'ধরন', 'কনফিগ / কাস্টমাইজেশন'], fs.map(f => [f[0], f[2], f[4], f[5], f[6], f[7], [f[8], f[9]].filter(x => x && x !== '—').join(' — ')]), [1.2, 2.4, 2.6, 1.2, 2.2, 1.6, 3.6]));
  const bl = d.BL.filter(b => b[1] === m).map(b => b[0]);
  if (bl.length) C.push(p('সংশ্লিষ্ট বিজনেস লজিক: ' + bl.join(', '), { italics: true }));
  C.push(gap());
});
C.push(pb());

C.push(h1('6. ফিচার ও কনফিগারেশন সারসংক্ষেপ'));
C.push(p(CODE + '-এর মূল ফিচার, কনফিগারেশন ও কোম্পানি-নির্দিষ্ট আচরণ এক নজরে:'));
C.push(table(['বিষয়', CODE + '-তে অবস্থা', 'ধরন'], M.summaryRows, [3, 7, 2]));
C.push(pb());

C.push(h1('7. বিস্তারিত বিজনেস লজিক'));
C.push(p('প্রতিটি নিয়ম প্রথমে সহজ ভাষায় (উদ্দেশ্য), তারপর টেকনিক্যাল ধাপ, সূত্র ও সোর্স কোডের অবস্থান দিয়ে লেখা। নিয়মগুলো অধ্যায় 8 (হাজিরা), 9 (ছুটি) ও 10 (বেতন)-এ সাজানো।'));
const blSection = b => {
  C.push(h2(`${b[0]} — ${b[3]}`));
  C.push(kv([
    ['কোম্পানি', CODE + ' (' + d.company.id + ') — ' + d.company.name], ['মডিউল / ফিচার', `${b[1]} / ${b[2]}`],
    ['উদ্দেশ্য (সহজ ভাষায়)', b[4]], ['কখন চলে', b[5]], ['ইনপুট', b[6]], ['প্রসেসিং ধাপ', b[7]],
    ['সূত্র', b[8]], ['আউটপুট', b[9]], ['যাচাই', b[10]], ['ব্যতিক্রম', b[11]], ['বিকল্প ব্যবস্থা', b[12]],
    ['কনফিগারেশন', b[13]], ['টেবিল', b[14]], ['স্টোরড প্রসিডিউর', b[15]], ['API', b[16]],
    ['কন্ট্রোলার / সার্ভিস / রিপোজিটরি', `${b[17]} / ${b[18]} / ${b[19]}`], ['মেথড', b[20]], ['সোর্স', b[21]],
    ['টেস্ট', b[22]], ['যাচাইয়ের অবস্থা', b[23]],
  ]));
  C.push(gap());
};
C.push(h1('8. হাজিরার নিয়ম (' + CODE + ')'));
C.push(p(M.attIntro));
C.push(h2('8.1 হাজিরার উৎস ও বিশেষ বিশ্লেষণ'));
C.push(table(['বিষয়', CODE + '-তে আচরণ', 'রেফারেন্স'], M.attTable, [2.5, 7, 2.5]));
C.push(gap());
C.push(h2('8.2 হাজিরার অবস্থা নির্ধারণ (Mermaid ডায়াগ্রাম কোড)'));
code(['flowchart TD',
  '  S[কর্মী + তারিখ] --> R{শিফট/রোস্টার আছে?}',
  '  R -- না --> NC[লগ: Roster Missing, রেকর্ড তৈরি হয় না]',
  '  R -- হ্যাঁ --> L{পূর্ণদিনের অনুমোদিত ছুটি?}',
  '  L -- হ্যাঁ --> LV[Lv]',
  '  L -- না --> HO{বিশেষ ক্ষেত্র Type 3?}',
  '  HO -- হ্যাঁ --> P1[P, বেতনযোগ্য 1]',
  '  HO -- না --> H{সরকারি ছুটি?} -- হ্যাঁ --> HH[H]',
  '  H -- না --> W{সাপ্তাহিক ছুটি?} -- হ্যাঁ --> WW[W]',
  '  W -- না --> A[A ডিফল্ট]',
  '  HH & WW & A --> PU{পাঞ্চ আছে?}',
  '  PU -- হ্যাঁ --> LT{In <= শুরু + গ্রহণযোগ্য দেরি?}',
  '  LT -- হ্যাঁ --> P[P]',
  '  LT -- না --> LA[L + LateTime]',
  CODE === 'PKG' ? '  P & LA --> PKG[PKG: PaybleDays = 1]' : CODE === 'SBR' ? '  P & LA --> SBR[SBR: MinWorking 00:00, কনফিগ অনুযায়ী PaybleDays = 1]' : M.flowLast,
]);
C.push(gap());
d.BL.filter(b => b[0].includes('-ATT-')).forEach(blSection);
C.push(pb());
C.push(h1('9. ছুটির নিয়ম (' + CODE + ')'));
d.BL.filter(b => b[0].includes('-LV-')).forEach(blSection);
C.push(pb());
C.push(h1('10. বেতনের নিয়ম (' + CODE + ')'));
C.push(h2('10.1 সংক্ষিপ্ত বেতন সূত্র'));
C.push(...bullets(M.payrollBullets));
d.BL.filter(b => b[0].includes('-PAY-')).forEach(blSection);
const otherBL = d.BL.filter(b => !/-(ATT|LV|PAY)-/.test(b[0]));
if (otherBL.length) { C.push(h2('10.2 অন্যান্য নিয়ম (রিপোর্ট ইত্যাদি)')); otherBL.forEach(blSection); }
C.push(pb());

C.push(h1('11. ওয়ার্কফ্লো'));
d.workflows.forEach(w => {
  C.push(h2(`${w[0]} — ${w[1]}`));
  C.push(kv([['শুরুর ঘটনা', w[2]], ['ভূমিকা', w[3]], ['ধাপ', w[4]], ['সিদ্ধান্ত', w[5]], ['অনুমোদন', w[6]], ['নোটিফিকেশন', w[7]], ['আউটপুট', w[8]], ['ব্যতিক্রম', w[9]]]));
  C.push(gap());
});
C.push(pb());

C.push(h1('12. API রেফারেন্স'));
C.push(p('সব endpoint সোর্সকোড থেকে নেওয়া (CW-HRMS-API/Controllers এবং WebForms থেকে করা কল)। শুরুর অংশ: /api/{Controller}।'));
C.push(table(['আইডি', 'নাম', 'মেথড', 'Endpoint', 'কন্ট্রোলার / অ্যাকশন', 'রিকোয়েস্ট', 'অথেনটিকেশন', CODE + '-তে আচরণ'], d.apis.map(a => [a[0], a[1], a[2], a[3], `${a[4]} / ${a[5]}`, a[6], a[7], a[10]]), [0.8, 2, 0.9, 4, 2.6, 3, 1.5, 2.2]));
C.push(pb());

C.push(h1('13. ডাটাবেস রেফারেন্স'));
C.push(table(['অবজেক্ট', 'ধরন', 'মডিউল', 'মূল কলাম', 'কোম্পানি নির্ভরতা', 'কে ব্যবহার করে', CODE + ' নোট'], d.dbObjects, [2.8, 1.1, 1.3, 3.6, 1.1, 2.6, 3]));
C.push(pb());

C.push(h1('14. কনফিগারেশন ও কাস্টমাইজেশন'));
C.push(p('কনফিগারেশন-ভিত্তিক পার্থক্য (ডাটাবেস টেবিল) এবং হার্ডকোডেড কোম্পানি লজিক "ধরন" কলামে আলাদা করে চিহ্নিত।'));
C.push(table(['আইডি', 'কনফিগারেশন', 'বর্তমান মান (' + CODE + ')', 'কোথায় রাখা', 'কে পড়ে', 'কী নিয়ন্ত্রণ করে', 'বদলালে কী হবে', 'ধরন'], d.configs.map(c => [c[0], c[1], c[2], c[4], c[5], c[6], c[7], c[8]]), [1.1, 1.9, 2.3, 2, 2.8, 2.2, 2.8, 1.6]));
C.push(pb());

C.push(h1('15. ইন্টিগ্রেশন'));
C.push(table(['আইডি', 'সিস্টেম', 'Endpoint / অবস্থান', 'পদ্ধতি', CODE + '-তে ব্যবহার', 'নিরাপত্তা', 'ব্যর্থ হলে'], d.integrations, [0.8, 1.8, 3, 3, 1.8, 2.6, 2.2]));
C.push(pb());

C.push(h1('16. পরিবর্তনের প্রভাব বিশ্লেষণ'));
C.push(table(['পরিবর্তনের ক্ষেত্র', 'কোম্পানি', 'মডিউল', 'API', 'ডাটাবেস', 'কনফিগ', 'কী ভাঙতে পারে', 'রিগ্রেশন টেস্ট'], d.impacts, [2.4, 2, 1.8, 1.2, 2.2, 1.4, 3.4, 1.8]));
C.push(pb());

C.push(h1('17. টেস্টিং ও যাচাই'));
C.push(table(['টেস্ট', 'লজিক', 'পরিস্থিতি', 'ধাপ', 'প্রত্যাশিত ফল'], d.tests, [1, 1.4, 3.6, 3, 4]));
C.push(pb());

C.push(h1('18. জানা সমস্যা'));
d.issues.forEach(i => {
  C.push(h3(`${i[0]} [${T(i[1])}] — ${i[3]}`));
  C.push(kv([['ক্ষেত্র', i[2]], ['বিবরণ', i[4]], ['প্রমাণ', i[5]], ['সুপারিশ', i[6]], ['অবস্থা', i[7]]]));
  C.push(gap());
});
C.push(pb());

C.push(h1('19. পরিবর্তনের ইতিহাস'));
C.push(table(['সংস্করণ', 'তারিখ', 'প্রস্তুতকারী', 'পরিবর্তন'], d.changeHistory, [1, 1.3, 3, 8]));
C.push(gap());

C.push(h1('20. পরিশিষ্ট'));
C.push(h2('20.1 খোলা প্রশ্ন (যাচাই প্রয়োজন)'));
d.openQuestions.forEach((q, i) => C.push(p(`${i + 1}. ${q}`)));
C.push(h2('20.2 বিশ্লেষণের উৎস'));
C.push(...bullets(M.sources));
C.push(h2('20.3 পরের ধাপ'));
C.push(...bullets(M.nextSteps));

const doc = new Document({
  creator: 'CW-HRMS Documentation', title: `CW-HRMS — ${CODE} কোম্পানি ডকুমেন্টেশন`,
  styles: {
    default: { document: { run: { font: FONT, size: 20 } } },
    paragraphStyles: [
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { font: FONT, size: 32, bold: true, color: '1F3864' }, paragraph: { spacing: { before: 240, after: 160 }, keepNext: true, outlineLevel: 0 } },
      { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { font: FONT, size: 26, bold: true, color: '2E5597' }, paragraph: { spacing: { before: 200, after: 120 }, keepNext: true, outlineLevel: 1 } },
      { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { font: FONT, size: 22, bold: true }, paragraph: { spacing: { before: 160, after: 80 }, keepNext: true, outlineLevel: 2 } },
    ],
  },
  numbering: { config: [{ reference: 'bul', levels: [{ level: 0, format: LevelFormat.BULLET, text: '•', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 540, hanging: 270 } } } }] }] },
  features: { updateFields: true },
  sections: [{
    properties: { page: { size: { width: 12240, height: 15840, orientation: PageOrientation.LANDSCAPE }, margin: { top: 1080, bottom: 1080, left: 1080, right: 1080 } } },
    headers: { default: new Header({ children: [new Paragraph({ alignment: AlignmentType.RIGHT, children: [t(`CW-HRMS — ${CODE} (${d.company.name}) — সংস্করণ ${VER}`, { size: 16, color: '808080' })] })] }) },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ font: FONT, size: 16, children: ['পৃষ্ঠা ', PageNumber.CURRENT, ' / ', PageNumber.TOTAL_PAGES] })] })] }) },
    children: C,
  }],
});
Packer.toBuffer(doc).then(b => { fs.writeFileSync(out, b); console.log('docx written', out); });
