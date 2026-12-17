// CW-HRMS — Company-wise documentation data: SBR (Sayeman Beach Resort)
// Verified 2026-12-17 against: CW-HRMS-24 working tree, CW-HRMS-API working tree + commit 4fc6aa4 (2025-08-07),
// CW-HRMS-24 commit c8c80e9 (2025-07-23), DB cw_hrms_simon_beach (local server "CW").

const VERIFIED = '2026-12-17';
const API = 'CW-HRMS-API/';
const WEB = 'CW-HRMS-24/';
const REPO = API + 'Implementation/Attendance/AttendaceRecordRepository.cs';
const SAL = WEB + 'classes/SalaryProcessing.cs';
const OLD = ' [পুরনো কোড: API 4fc6aa4 / Web c8c80e9]';

const company = { code: 'SBR', id: '0001', name: 'Sayeman Beach Resort', db: 'cw_hrms_simon_beach', employees: 449 };

const meta = {
  code: 'SBR', docNo: 'Company 2 / 3', fileTitle: 'CW-HRMS — SBR Company Documentation',
  titleLine: 'Company 2 / 3 — SBR (Sayeman Beach Resort)',
  header: 'CW-HRMS — SBR (Sayeman Beach Resort) — v1.0',
  profileTitle: '4.2 SBR — Sayeman Beach Resort',
  profileRows: [
    ['Company Code / ID', 'SBR / 0001 (DB নাম cw_hrms_simon_beach হলেও কোম্পানির নাম Sayeman Beach Resort)'],
    ['Database', 'cw_hrms_simon_beach — EF migration 124টি, শেষ 20250807091506 (API commit 4fc6aa4, 2025-08-07)'],
    ['কর্মী', '449 (Personnel_EmployeeInfo)'],
    ['Employee type', 'শুধু Worker(1) ও Staff(2)'],
    ['Active কর্মী বণ্টন', 'Worker-Roster 350, Worker-Regular 43 (Staff-এ কেউ নেই)'],
    ['Punch উৎস', 'সবার PunchSource খালি → ZK; punch ডাটা tblAttendancePunch_temp-এ (1,58,79,586 row, 2022-03-01 → 2025-05-16)'],
    ['শিফট', '8টি (3টি active): General 04:00–15:00 (168 জন), C Shift 11:00–20:00 (164), Night 21:00–06:00 (1); inactive General_HOD-এ 57 জন, Evening-এ 3 জন'],
    ['Weekend', 'WeekendType Regular 448 জন (3 জনের Weekend=Friday), Roster 1; কোম্পানি ডিফল্ট Friday; Attendance_WeekendInfo 64 row (2027-03-26 পর্যন্ত)'],
    ['বেতন চক্র', 'ক্যালেন্ডার মাস (1 → মাসশেষ), employee type আলাদা নয় (EmpTypeId কলামই নেই), 03-2027 পর্যন্ত তৈরি'],
    ['বিশেষ নিয়ম', 'Minimum working time 00:00 ও Min OT 00:00 (configuration); SBR-ব্র্যান্ডেড রিপোর্ট; leave delete permission 487'],
    ['লোকাল DB অবস্থা', 'tblAttendanceRecord 0, Payroll_MonthlySalarySheet 0 — পুরনো/ছাঁটা snapshot; usage production দিয়ে যাচাই দরকার'],
  ],
  summaryRows: [
 [
  "DB schema / migration",
  "124 — 2025-08-07-এ থেমে আছে (৬৭টি বাকি)",
  "Deployment"
 ],
 [
  "চালু কোড সংস্করণ",
  "সম্ভবত পুরনো build (API 4fc6aa4-এর কাছাকাছি) — Needs Verification",
  "Deployment"
 ],
 [
  "কর্মী",
  "449; 2 ধরন (Worker, Staff); Roster 350, Regular 43",
  "Configuration"
 ],
 [
  "পাঞ্চ উৎস",
  "ZK → tblAttendancePunch_temp (সবাই)",
  "Configuration + Integration"
 ],
 [
  "Device punch পড়া",
  "পুরনো কোডে getPunch → temp টেবিল; বর্তমান কোডে কিছুই পড়বে না",
  "Code version"
 ],
 [
  "External punch অনুমোদন",
  "status কলাম নেই — সব external punch গণনা",
  "Schema"
 ],
 [
  "Minimum working time",
  "নেই — কনফিগারেশন MinWorking 00:00",
  "Configuration"
 ],
 [
  "Min OT",
  "00:00 (সব OT OtherOverTime-এ)",
  "Configuration"
 ],
 [
  "Night allowance",
  "পুরনো কোড: রোস্টার শিফট IsNight=1 এবং বেতনযোগ্য; বর্তমান কোডে সময়-উইন্ডো",
  "Code version"
 ],
 [
  "Weekend",
  "Regular weekend (448) — Attendance_WeekendInfo",
  "Configuration"
 ],
 [
  "Month setup",
  "ক্যালেন্ডার মাস, EmptypeId কলাম নেই",
  "Configuration + Schema"
 ],
 [
  "ছুটির ধরন",
  "AL 14, CL 10, SL 14, Lieu 60, LWP 31, ML 120",
  "Configuration"
 ],
 [
  "ছুটি soft-delete",
  "153টি (permission 487)",
  "Company-Specific (hardcoded permission)"
 ],
 [
  "Absent deduction",
  "Regular: ≤9 Basic/30, >9 Gross/DaysInMonth; Compliance: সবসময় Basic/30",
  "Configuration (JSON)"
 ],
 [
  "Late, Bonus, Night, Stamp নীতি",
  "Payroll_Policies JSON (template থেকে কপি সম্ভাব্য)",
  "Configuration"
 ],
 [
  "Holiday allowance",
  "নেই",
  "Feature"
 ],
 [
  "Asset / KPI / Incentive / App attendance / External approval / Letter template / Manual monthly",
  "নেই (মেনু ও টেবিল কোনোটাই নেই)",
  "Feature"
 ],
 [
  "Promotion / Increment পেজ",
  "পুরনো: ~/personnel/promotion.aspx, salary_increment.aspx",
  "Feature version"
 ],
 [
  "রিপোর্ট ব্র্যান্ডিং",
  "SAYEMAN ব্র্যান্ডেড Monthly Attendance V1 (ShortName=SBR শর্তে)",
  "Company-Specific"
 ]
],
  attIntro: 'SBR-এর attendance দুই স্তরে লেখা: (ক) DB configuration (যাচাইকৃত) এবং (খ) কোন কোড সংস্করণে কী হয়। বর্তমান working tree SBR DB-তে চলবে না (ISS-SBR-01), তাই DB-সামঞ্জস্যপূর্ণ পুরনো কোড (API 4fc6aa4) আলাদা করে দেখানো হয়েছে। Production-এ কোন build চলে তা নিশ্চিত নয়।',
  attTable: [
    ['Biometric (ZK)', 'পুরনো কোড: AttMachineName=ZK → tblAttendancePunch_temp থেকে shift window-এর punch। বর্তমান কোড: getPunch খালি → কোনো punch নেই', 'BL-SBR-ATT-05, ISS-SBR-02'],
    ['Mobile app / Web external', 'tblAttExternalPunchRecords (App 2, Web 4 row) — status কলাম নেই, সব গণনা', 'BL-SBR-ATT-05'],
    ['iDesk360 / Pendulum', 'ব্যবহার হয় না (PunchSource খালি)', '—'],
    ['Manual', 'AttManual = MC (একই কোড)', 'BL-SBR-ATT-08'],
    ['In / Out punch', 'প্রথম ও শেষ punch; temp table punch PunchTime অনুযায়ী sorted (পুরনো কোড)', 'BL-SBR-ATT-05'],
    ['Multiple / overnight shift', 'Night Shift 21:00–06:00, window 21:00 → পরদিন 07:59', 'BL-SBR-ATT-02'],
    ['Late', 'General 15 মিনিট, C/Night 30 মিনিট acceptable', 'BL-SBR-ATT-04'],
    ['Early leave', 'কোনো status/কর্তন নেই', 'Needs Verification'],
    ['Overtime', 'P/L: stay > 9h হলে; W/H: Out − Start; মিনিট < 15 বাদ; MinOT 00:00 → সব OtherOverTime', 'BL-SBR-ATT-06'],
    ['Missing / one punch', 'MinWorking 00:00 → একটি punch-এও Payable 1', 'BL-SBR-ATT-05'],
    ['Holiday / Weekend', 'Holiday (IsOpen false) > Weekend (Attendance_WeekendInfo / Weekend দিন)', 'BL-SBR-ATT-03'],
    ['Payable', 'StayTime ≥ 00:00 → punch থাকলেই 1 (configuration)', 'BL-SBR-ATT-05'],
    ['Night allowance', 'পুরনো: roster + shift IsNight=1 + payable; বর্তমান: In 21:30–23:00 ও Out 06:00–07:00', 'BL-SBR-ATT-07'],
    ['Correction', 'Manual process / পুনঃপ্রসেস', 'BL-SBR-ATT-08'],
  ],
  flowLast: '  P & LA --> SBR[SBR: MinWorking 00:00, PaybleDays = 1 by config]',
  payrollBullets: [
    'NetGross = Gross (ক্যালেন্ডার মাস) অথবা Gross ÷ DaysInMonth × কভার করা দিন।',
    'কর্তন = Late (Basic/30 × floor(L/3)) + Absent (regular: ≤9 Basic/30×A, >9 Gross/DaysInMonth×A; compliance: সবসময় Basic/30×A) + Advance + PF + Tax + Punishment।',
    'NetPayable = Payable + হাজিরা বোনাস (500/300) + Worker OT (Gross×0.5%×ঘণ্টা) + OthersPay + NightBill (Worker/Staff 10 × দিন) − Stamp (Cash 10)।',
    'হাজিরা বোনাস ও বেতন পিরিয়ডের নিয়ম পুরনো ও বর্তমান কোডে আলাদা — BL-SBR-PAY-04, ISS-SBR-06।',
  ],
  sources: [
    'CW-HRMS-24 working tree (branch rokibul) এবং commit c8c80e9 (2025-07-23, SalaryProcessing.cs)',
    'CW-HRMS-API working tree এবং commit 4fc6aa4 (2025-08-07) — SBR DB-র শেষ migration-এর সাথে মেলে',
    'SQL Server "CW" — cw_hrms_simon_beach (read-only)',
    '__EFMigrationsHistory তুলনা ও প্রয়োজনীয় কলাম/টেবিলের অস্তিত্ব যাচাই',
  ],
  nextSteps: ['Production SBR-এ কোন build চলে তা নিশ্চিত করা', 'আপগ্রেডের আগে WF-SBR-04 অনুযায়ী migration ও পাঞ্চ পড়ার পথ ঠিক করা', 'প্রোডাকশন DB দিয়ে ব্যবহার কলাম যাচাই'],
};

const overview = [
  ['প্রজেক্টের নাম', 'CW-HRMS'],
  ['এই ডকুমেন্টের পরিধি', 'SBR (Sayeman Beach Resort), DB: cw_hrms_simon_beach — SBR-এর ফিচার, কনফিগারেশন, বিজনেস লজিক ও যাচাই।'],
  ['Web UI / API', 'একই কোডবেস: CW-HRMS-24 (WebForms .NET 4.8) + CW-HRMS-API (.NET 8)।'],
  ['সবচেয়ে বড় ফাইন্ডিং', 'SBR DB-র schema API commit 4fc6aa4 (2025-08-07)-এ থেমে আছে — বর্তমান কোডের 67টি migration ও কয়েকটি DatabaseScript প্রয়োগ হয়নি। বর্তমান build SBR-এ deploy করলে attendance process ও salary process দুটোই ব্যর্থ হবে (ISS-SBR-01)।'],
  ['Database', 'SBR DB-তে 228 table, 110 view, 4 stored procedure, 1 scalar function (GetInitials)।'],
  ['লোকাল DB-র অবস্থা', 'tblAttendanceRecord 0 row, Payroll_MonthlySalarySheet 0 row, Leave 180 (153 soft-deleted), punch temp 1.58 কোটি (2025-05-16 পর্যন্ত)। এটি পুরনো/ছাঁটা snapshot।'],
  ['Template-কপির চিহ্ন', 'ShiftTransferInfoDetails-এ 560,788 row (2017-11-18 → 2025-06-07), HRD_OthersSetting-এ অন্য CompanyId (0002/0003/0005/0007/0008)-এর row — DB একটি template থেকে কপি করা বলে মনে হয়।'],
  ['যাচাইয়ের তারিখ', VERIFIED],
];

const companies = [
  ['SBR', '0001', 'Sayeman Beach Resort', 'cw_hrms_simon_beach', 'CW (local)', '449', 'ZK', 'Friday', 'বিশ্লেষিত', 'Schema পুরনো (2025-08-07)'],
];

const U_ACT = 'Active (লোকাল DB-তে data আছে)';
const U_UNV = 'Implementation Found – Usage Unverified';
const NA = 'Not Available';
const features = [
  ['F-SBR-001','Settings','Department / Designation / Grade / Religion / District / Thana / Floor / Business / Qualification / Line-Group','~/hrms/settings/*.aspx','মাস্টার ডাটা','Active',U_UNV,'Shared Logic','—','—','/api/Department, /api/Designation ...','HRD_* tables'],
  ['F-SBR-002','Settings','Shift','~/hrms/settings/shiftSetup.aspx','8টি shift (3 active)','Active',U_ACT,'Configuration-Based','HRD_Shift','60 জন inactive shift-এ (ISS-SBR-04)','/api/Shift/*','HRD_Shift'],
  ['F-SBR-003','Settings','Special Timetable / Break Time','~/hrd/SpecialTimeTable.aspx','বিশেষ টাইমটেবিল','Active',U_UNV,'Configuration-Based','HRD_SpecialTimetable','—','—','HRD_SpecialTimetable'],
  ['F-SBR-004','Settings','Stamp Deduction (legacy)','~/hrd/allowancesetup.aspx','পুরনো stamp setting','Active','Deprecated সম্ভাব্য','Configuration-Based','HRD_AllownceSetting','Payroll_Policies ব্যবহৃত','—','HRD_AllownceSetting'],
  ['F-SBR-005','Settings','Others Setting','~/hrms/settings/othersSetup.aspx','Tiffin, min working, min OT','Active',U_ACT,'Configuration-Based','HRD_OthersSetting (0001)','MinWorking 00:00, MinOT 00:00, WorkerTiffin 07:00','—','HRD_OthersSetting'],
  ['F-SBR-006','Settings','Bank Entry','~/hrms/settings/bankEntryPanelSetup.aspx','ব্যাংক','Active',U_UNV,'Shared Logic','—','—','/api/BankInfo/*','HRD_BankInfo'],
  ['F-SBR-007','Attendance','Attendance Processing','~/attendance_default.aspx → API','দৈনিক উপস্থিতি','Active','Active (punch 2025-05 পর্যন্ত; record 0 লোকালে)','Configuration-Based','AttMachineName=ZK, MinWorking 00:00','বর্তমান কোডে ভাঙবে (ISS-SBR-01/02)','POST /api/Attendance/attendance/process','tblAttendancePunch_temp, tblAttendanceRecord'],
  ['F-SBR-008','Attendance','Manual Attendance','attendance/attendance.aspx','হাতে In/Out','Active',U_UNV,'Shared Logic','—','—','POST /api/Attendance/attendance/manual-process','tblAttendanceRecord'],
  ['F-SBR-009','Attendance','Month Setup','~/attendance/monthly_setup.aspx','ক্যালেন্ডার মাস','Active',U_ACT,'Configuration-Based','tblMonthSetup (EmpTypeId নেই)','03-2027 পর্যন্ত','/api/AttendanceMonthSetup/*','tblMonthSetup, Attendance_WeekendInfo'],
  ['F-SBR-010','Attendance','Roster','~/personnel/roster_index.aspx','দিনভিত্তিক শিফট','Active','Usage Unverified — roster table খালি','Configuration-Based','EmpDutyType=Roster (350)','ISS-SBR-03','/api/Roster/*','AttendanceEmployeeShiftRoster (0), ShiftTransferInfoDetails'],
  ['F-SBR-011','Attendance','Out Duty / Special Case','~/attendance/out_duty_approval.aspx','Home office ইত্যাদি','Active',U_UNV,'Shared Logic','tbloutduty','—','/api/SpecialCase/*','tbloutduty'],
  ['F-SBR-012','Attendance','External punch (App / Web)','—','অ্যাপ/ওয়েব punch','Active',U_ACT,'Integration-Based','—','status/approval নেই','/api/Attendance/attendace/create','tblAttExternalPunchRecords (6)'],
  ['F-SBR-013','Attendance','Monthly Attendance Report V1 (SAYEMAN)','attendance/monthly_in_out_report.aspx → hrms/attendance/MonthlyAttendanceReportV1.aspx','SBR-ব্র্যান্ডেড মাসিক হাজিরা শীট','Active','Implementation Found – Usage Unverified','Company-Specific Logic','HRD_CompanyInfo.ShortName = "SBR"','Report type 1/2 হলে শুধু SBR-এ V1','—','Attendance views'],
  ['F-SBR-014','Personnel','Employees / Letters','~/personnel/employee_index.aspx','কর্মী তথ্য','Active',U_ACT,'Shared Logic','—','Letter Template মেনু নেই','/api/Employee/*','Personnel_EmployeeInfo'],
  ['F-SBR-015','Leave','Leave Configuration','~/hrms/Leave/leaveConfiguration.aspx','6 ধরনের ছুটি','Active',U_ACT,'Configuration-Based','tblLeaveConfig','AL 14, CL 10, SL 14, Lieu 60, LWP 31, ML 120','/api/LeaveConfiguration/*','tblLeaveConfig'],
  ['F-SBR-016','Leave','Leave Application / Approval / Delete','~/hrms/Leave/leaveApprove.aspx','আবেদন, অনুমোদন, soft-delete','Active',U_ACT,'Company-Specific Logic','Permission 487','153 soft-deleted (ISS-SBR-10)','/api/Leave/*, DELETE /api/Leave/delete/{id}','Leave_LeaveApplications'],
  ['F-SBR-017','Leave','Holiday Setting','~/hrms/leave/HolyDaySetup.aspx','25টি ছুটি (2025-02 → 2026-12)','Active',U_ACT,'Configuration-Based','tblHolydayWork','—','—','tblHolydayWork'],
  ['F-SBR-018','Leave','Short Leave / Approval','~/leave/short_leave.aspx','স্বল্প ছুটি','Active',U_UNV,'Shared Logic','—','—','—','Needs Verification'],
  ['F-SBR-019','Leave','Monthwise Leave Summary Report (SAYEMAN)','hrms/Leave/MonthwiseLeaveSummaryReport.aspx','SAYEMAN ব্র্যান্ডেড ছুটির সারাংশ','Active (মেনুতে লিংক পাওয়া যায়নি)',U_UNV,'Company-Specific Logic','— (শর্ত নেই, হার্ডকোড ব্র্যান্ড)','ISS-SBR-09','—','Leave views'],
  ['F-SBR-020','Leave','Earn Leave','hrms/Leave/EarnLeaveProcessing.aspx','অর্জিত ছুটি','Active (মেনুতে নেই)',U_UNV,'Configuration-Based','Earnleave_Setting: 18 দিনে 1','—','—','Earnleave_Setting'],
  ['F-SBR-021','Payroll','Salary Set / Allowance','~/hrms/payroll/salary-entry.aspx','বেতন কাঠামো','Active',U_UNV,'Configuration-Based','—','—','—','Personnel_EmpCurrentStatus'],
  ['F-SBR-022','Payroll','Salary Processing','~/payroll/salary/salary_processing.aspx','মাসিক বেতন','Active','Implementation Found – লোকালে শীট 0','Configuration-Based','Payroll_Policies','বর্তমান কোডে ভাঙবে (ISS-SBR-01)','—','Payroll_MonthlySalarySheet'],
  ['F-SBR-023','Payroll','Promotions / Salary Increment (পুরনো পেজ)','~/personnel/promotion.aspx, ~/personnel/salary_increment.aspx','পদোন্নতি/বৃদ্ধি','Active',U_UNV,'Shared Logic','—','নতুন hrms পেজ (common-increment, promotion-entry) মেনুতে নেই','—','Personnel_EmpCurrentStatus*Log'],
  ['F-SBR-024','Payroll','Advance / Installment','~/payroll/advance/advance_entry.aspx','অগ্রিম','Active',U_UNV,'Shared Logic','—','Payroll_Advance নতুন table-এর migration বাকি','/api/Advance/*','Payroll_LoanMonthlySetup'],
  ['F-SBR-025','Payroll','Provident Fund','~/pf/pf_settings.aspx','PF','Active',U_UNV,'Configuration-Based','PF_CalculationSetting 8/8','নতুন PF policy table নেই','—','PF_*'],
  ['F-SBR-026','Payroll','Bonus','~/payroll/bonus_index.aspx','উৎসব বোনাস','Active',U_UNV,'Configuration-Based','—','নতুন Bonus policy table নেই','—','Payroll_YearlyBonus*'],
  ['F-SBR-027','Payroll','VAT / Tax','~/vat_tax/vat_tax_index.aspx','আয়কর','Active',U_UNV,'Configuration-Based','—','—','—','VatTax_*'],
  ['F-SBR-028','Access Control','User Roles / User / Authority','~/hrms/userRoles.aspx','অনুমতি','Active',U_UNV,'Shared Logic','userModules','—','/api/User/*','userModules'],
  ['F-SBR-029','Settings','Holiday Allowance Setting','—','—',NA,'—','—','—','table ও menu নেই','—','—'],
  ['F-SBR-030','Attendance','Manually Monthly Count / APP Attendance Control / External Attendance Approval & Report','—','—',NA,'—','—','—','table/menu নেই','—','—'],
  ['F-SBR-031','Payroll','KPI / Incentive','—','—',NA,'—','—','—','table/menu নেই','—','—'],
  ['F-SBR-032','Asset','Asset ও Gate Pass','—','—',NA,'—','—','—','table/menu নেই','—','—'],
  ['F-SBR-033','Personnel','Letter Template','—','—',NA,'—','—','—','menu নেই','—','—'],
  ['F-SBR-034','Notifications','Push notification','—','—',NA,'—','—','—','UserDeviceTokens নেই','—','—'],
];

// [id, module, feature, name, purpose, trigger, inputs, steps, formula, output, validation, exceptions, fallback, config, tables, sp, api, controller, service, repo, method, file, tests, status]
const BL = [
  ['BL-SBR-ATT-01','Attendance','Attendance Processing','কোড সংস্করণ ও DB সামঞ্জস্য',
   'SBR-এ কোন কোড চলতে পারে তা নির্ধারণ',
   'Deploy / process',
   '__EFMigrationsHistory, প্রয়োজনীয় কলাম',
   'SBR DB-র শেষ migration 20250807091506 = API commit 4fc6aa4। বর্তমান API: LoadExternalPunches_v1 / externalPunchRecord-এ tblAttExternalPunchRecords.status কলাম দরকার — SBR-এ নেই → SQL error → process ব্যর্থ। বর্তমান Web salary: tblMonthSetup.EmpTypeId ও Payroll_MonthlySalarySheet.Additional দরকার — নেই।',
   '—','Process ব্যর্থ বা "Month setup not found"',
   '—','Web CRUD error হলে null ফেরত দেয় → ভুল বার্তা','—',
   'appsettings DefaultConnection, Web.config local','__EFMigrationsHistory','—','POST /api/Attendance/attendance/process','AttendanceController','—','AttendaceRecordRepository','LoadExternalPunches_v1, getMonthInfoByDate',
   REPO+':1001; '+SAL+':646','TC-SBR-01','Verified (DB + code)'],
  ['BL-SBR-ATT-02','Attendance','Attendance Processing','কর্মী ও শিফট নির্ধারণ',
   'কার উপস্থিতি, কোন শিফটে',
   'প্রতিটি দিন',
   'EmpDutyType, SftId, Roster',
   'Regular (43) → Personnel_EmpCurrentStatus.SftId; Roster (350) → AttendanceEmployeeShiftRoster (SBR লোকালে 0 row) → Roster Missing। পুরনো (4fc6aa4) কোডেও একই table। Shift cache সব shift (inactive সহ) লোড করে, তাই inactive 3708/3709-এর 60 জন process হয়।',
   '—','SftId',
   'রোস্টার না থাকলে Roster Missing','—','—',
   'EmpDutyType (Roster 350, Regular 43)','AttendanceEmployeeShiftRoster, HRD_Shift','—','—','—','—','AttendaceRecordRepository','getEmployeInfo, LoadShiftCache',
   REPO+':1402, :2687','TC-SBR-02','Verified (code + DB); production roster Needs Verification'],
  ['BL-SBR-ATT-03','Attendance','Weekend / Holiday','Weekend ও Holiday',
   'সাপ্তাহিক ও সরকারি ছুটি',
   'প্রতিটি দিন',
   'WeekendType, Weekend, Attendance_WeekendInfo, tblHolydayWork',
   'Holiday (tblHolydayWork, IsOpen false/null) আগে। WeekendType=Regular (448) → Weekend দিনের নাম (3 জন Friday) নইলে কোম্পানি Attendance_WeekendInfo। বর্তমান কোডে মাঝে month-setup-by-type ধাপ আছে, কিন্তু SBR-এ EmptypeId কলাম না থাকায় ধাপটি catch হয়ে বাদ পড়ে → কোম্পানি weekend। পুরনো কোডে যোগদানের দিনের weekend ব্যতিক্রম নেই।',
   '—','H / W',
   '—','GetWeekendByEmpType exception → খালি','কোম্পানি weekend',
   'Attendance_WeekendInfo (64 row), tblHolydayWork (25)','Attendance_WeekendInfo, tblHolydayWork','—','—','—','—','AttendaceRecordRepository','CheckHolidayWeekend, GetWeekendByEmpType',
   REPO+':1585, :2995'+OLD,'TC-SBR-03','Verified (code + DB)'],
  ['BL-SBR-ATT-04','Attendance','Late','Present/Late',
   'দেরি চিহ্নিত',
   'Punch আছে, অবস্থা A',
   'In, SftStart, SftAcceptableLate',
   'In ≤ Start + acceptable late → P, নইলে L (LateTime = In − Start)। SBR: General 04:00 (15 মিনিট), C Shift 11:00 (30), Night 21:00 (30)।',
   'LateTime = In − Start','P / L',
   '—','—','—',
   'HRD_Shift.SftAcceptableLate','HRD_Shift','—','—','—','—','AttendaceRecordRepository','attendanceRecord',
   REPO+':2179','TC-SBR-04','Verified (code + DB) — General shift 04:00 শুরু অস্বাভাবিক (ISS-SBR-04)'],
  ['BL-SBR-ATT-05','Attendance','Punch / Payable','Punch উৎস ও Payable day',
   'punch কোথা থেকে, দিন বেতনযোগ্য কিনা',
   'Leave/Home-office না হলে',
   'AttMachineName, PunchSource, MinWorkingTime',
   'PunchSource খালি → getPunch + external punch। [পুরনো কোড] AttMachineName "ZK" (Stellar নয়) → tblAttendancePunch_temp থেকে window-এর punch (PunchTime অনুযায়ী sorted) + সব external punch (status নেই)। [বর্তমান কোড] getPunch খালি → শুধু external (SBR-এ মাত্র 6 row) → প্রায় সবাই Absent। Payable: StayTime ≥ MinWorkingTime (SBR 00:00) → punch থাকলেই 1; HasNoMinWorkingTime SBR-এ false (ShortName SBR)। বর্তমান কোডে W → 0; পুরনো কোডে W-তেও punch থাকলে 1 (বেতনে W আলাদা গোনা হয়)।',
   'Payable = punch আছে ? 1 : 0 (MinWorking 00:00)','In/Out, PaybleDays',
   '—','—','Absent',
   'AttMachineName=ZK, HRD_OthersSetting.MinWorking 00:00','tblAttendancePunch_temp (1.58 কোটি), tblAttExternalPunchRecords','—','—','—','—','AttendaceRecordRepository','getPunch, externalPunchRecord, attendanceRecord',
   REPO+':2078, :2306'+OLD+' getPunch :1237','TC-SBR-05','Verified (code + DB)'],
  ['BL-SBR-ATT-06','Attendance','Overtime','Overtime',
   'অতিরিক্ত সময়',
   'Out > In',
   'In, Out, shift, MinOverTime',
   'P/L-এ stay > 9h হলে OT শুরু = ShiftEnd বা In+9h; W/H-এ Out − Start; মিনিট < 15 বাদ। SBR MinOverTime 00:00 → OverTime সবসময় "00:00:00", পুরো OT OtherOverTime-এ; TotalOverTime = মোট। Shift SftOverTime ফ্ল্যাগ (3706/3707/3705 = 1) কোডে ব্যবহার হয় না।',
   'TotalOT = Out − max(ShiftEnd, In+9h) − breaks','OverTime=0, OtherOverTime=TotalOverTime',
   '—','—','—',
   'MinOverTime 00:00, BreakBeforeStartOTAsMin NULL','HRD_OthersSetting','—','—','—','—','AttendaceRecordRepository','attendanceRecord, NetOverTimeAfterDeductedBreaks',
   REPO+':2211-2303'+OLD+' :1396-1425','TC-SBR-06','Verified (code + DB)'],
  ['BL-SBR-ATT-07','Attendance','Night Allowance','নাইট অ্যালাউন্স',
   'রাতের শিফট গণনা',
   'Punch আছে',
   'Shift IsNight, DutyType, In/Out',
   '[পুরনো কোড] rosterInfo.IsNight = "1" এবং PaybleDays = 1 হলে NightAllowCount = 1; Regular duty-তে IsNight সবসময় "0" → শুধু Roster কর্মী (Night/C/General shift IsNight=1)। [বর্তমান কোড] In 21:30–23:00 এবং Out পরদিন 06:00–07:00।',
   '—','NightAllowCount',
   '—','—','0',
   'HRD_Shift.IsNight (3705, 3706, 3707 = 1)','HRD_Shift','—','—','—','—','AttendaceRecordRepository','attendanceRecord, IsEligibleForNight',
   REPO+':3117'+OLD+' :1434','TC-SBR-07','Verified (code)'],
  ['BL-SBR-ATT-08','Attendance','Manual Attendance','হাতে উপস্থিতি',
   'Device ছাড়া In/Out',
   'manual-process',
   'EmpIds, তারিখ, In/Out, AttStatus',
   'AttManual = "MC"; In/Out দুটো থাকলে সেগুলোই পাঞ্চ, Out < In হলে Out পরের দিন। manual-process-bulk ও Manually Monthly Count মেনু SBR-এ নেই।',
   '—','tblAttendanceRecord (MC)',
   'access check','—','—',
   '—','tblAttendanceRecord','—','POST /api/Attendance/attendance/manual-process','AttendanceController','—','AttendaceRecordRepository','manualAttendanceProcess',
   API+'Controllers/Attendance/AttendanceController.cs:718','TC-SBR-08','Verified (code)'],
  ['BL-SBR-PAY-01','Payroll','Salary Processing','বেতন পিরিয়ড',
   'কোন তারিখ থেকে কোন তারিখ',
   'Salary Processing',
   'Selected date, tblMonthSetup',
   '[পুরনো কোড c8c80e9] FromDate = নির্বাচিত মাসের 1 তারিখ, ToDate = নির্বাচিত তারিখ। [বর্তমান কোড] Month setup-এর FromDate (EmpTypeId কলাম পড়ে) — SBR-এ কলাম নেই → query null → "Month setup not found"। SBR month setup ক্যালেন্ডার মাস, তাই কলাম যোগ হলে ফল একই।',
   '—','পিরিয়ড',
   'Month setup না থাকলে বার্তা','—','—',
   'tblMonthSetup (ক্যালেন্ডার মাস, 03-2027 পর্যন্ত)','tblMonthSetup','—','—','salary_processing.aspx.cs','SalaryProcessing','—','salaryProcessing, getMonthInfoByDate',
   SAL+':44, :646','TC-SBR-09','Verified (code + DB)'],
  ['BL-SBR-PAY-02','Payroll','Deduction','Absent ও Late কর্তন',
   'অনুপস্থিতি/দেরির কর্তন',
   'AbsentDay > 0 / hasLateDeduction',
   'Payroll_Policies',
   'Regular: Absent ≤ 9 → Basic ÷ 30 × A; > 9 → Gross ÷ DaysInMonth × A। Compliance: সবসময় Basic ÷ 30 × A। Late: প্রতি 3 Late-এ 1 দিনের Basic (Basic ÷ 30 × floor(L/3))। পুরনো কোডে একই policy-ভিত্তিক সূত্র।',
   'Absent(reg): ≤9 Basic/30×A, >9 Gross/DIM×A; Late: Basic/30×floor(L/3)','AbsentDeduction, LateFine',
   '—','JSON ভুল → exception','0',
   'Payroll_Policies (0001)','Payroll_Policies','—','—','—','SalaryProcessing','—','getAbsentDeduction, getLateFine',
   SAL+':1601, :875','TC-SBR-10','Verified (code + DB)'],
  ['BL-SBR-PAY-03','Payroll','Overtime / Night / Stamp','OT, নাইট বিল, স্ট্যাম্প',
   'অতিরিক্ত পেমেন্ট ও স্ট্যাম্প',
   'প্রতি কর্মী',
   'Gross, TotalOverTime, NightAllowCount, PaymentMethod',
   'Worker (সব active কর্মী Worker) OT Rate = Gross × 0.5%/ঘণ্টা (পুরনো ও বর্তমান কোডে একই hardcode)। NightBill = দিন × 10 (Worker/Staff); policy-তে Contractual (3)-এর 15 আছে কিন্তু SBR-এ ঐ type নেই। Stamp: PaymentMethod 0 → 10, 1/2 → 0।',
   'OT = Gross×0.005×ঘণ্টা; Night = দিন×10','OverTimeAmount, NightbilAmount, Stampdeduct',
   '—','—','0',
   'Payroll_Policies (NightAllowance, StampDeduction)','Payroll_Policies','—','—','—','SalaryProcessing','—','getOverTime, CalculatedNightBill, getStampDeduction',
   SAL+':1376-1420, :1713, :1320','TC-SBR-11','Verified (code + DB)'],
  ['BL-SBR-PAY-04','Payroll','Attendance Bonus','হাজিরা বোনাস (সংস্করণভেদে আলাদা)',
   'নিয়মিত উপস্থিতির পুরস্কার',
   'প্রতি কর্মী',
   'Payroll_Policies.AttendanceBonus (≤1 ছুটি/0 late → 500; ≤2 ছুটি/0 late → 300)',
   '[পুরনো কোড c8c80e9] AbsentDay > 0 হলে বোনাস নেই; maxLate = 0 মানে কোনো সীমা নেই (শর্ত maxLate != 0 && ...) → late যত হোক বোনাস পায়; complete-duty শর্ত নেই; কোনো rule না মিললে কর্মীর রেকর্ডের AttendanceBonus মান থেকে যায়। [বর্তমান কোড] প্রথমে 0; (W/H + payable P/L + LV) = DaysInMonth হতে হবে; AbsentDay = LWP হতে হবে; Late ≤ 0 হতে হবে।',
   '—','AttendanceBonus',
   '—','বর্তমান: error → 0','পুরনো: কর্মীর মান; বর্তমান: 0',
   'Payroll_Policies (AttendanceBonus)','Payroll_Policies, v_tblAttendanceRecord','—','—','—','SalaryProcessing','—','checkAttendanceBonus',
   SAL+':1087; c8c80e9 classes/SalaryProcessing.cs:619','TC-SBR-12','Verified (code) — ISS-SBR-06'],
  ['BL-SBR-PAY-05','Payroll','Net Pay','নিট বেতন',
   'চূড়ান্ত প্রদেয়',
   'প্রতি কর্মী',
   'সব উপাদান',
   'PayableDays = CL + EL + SL + Present + W + H। Payable = round(NetGross − (Late + Absent + Advance + PF + Tax + Punishment))। NetPayable = Payable + Bonus + OT + OthersPay + NightBill − Stamp (NetPayable > 0 হলে)। Holiday allowance SBR-এ নেই (বর্তমান কোডে table না থাকায় exception — ISS-SBR-01)।',
   'Net = round(NetGross − Ded) + Bonus + OT + OthersPay + Night − Stamp','NetPayable',
   '—','—','—',
   'Payroll_Policies','Payroll_MonthlySalarySheet','—','—','—','SalaryProcessing','—','getPayableDaysCalculation, getNetPayableCalculation',
   SAL+':763, :907','TC-SBR-13','Verified (code)'],
  ['BL-SBR-LV-01','Leave','Leave Configuration','SBR ছুটির ধরন ও soft-delete',
   'বাৎসরিক ছুটি ও আবেদন মুছে ফেলা',
   'Leave module',
   'tblLeaveConfig, permission',
   'Annual 14, Casual 10, Sick 14, Lieu 60 (LL/DO), LWP 31, Maternity 120; কোনোটিতে IsDeductionAllowed নেই। Earn Leave: 2019-01-01 থেকে P/L-এর প্রতি 18 দিনে 1, Basic, 50%। Delete: user-এর permission তালিকায় "487" থাকলে যেকোনো অবস্থার আবেদন IsDeleted = true (soft-delete); নইলে শুধু অনুমোদন-প্রক্রিয়া শুরু না হওয়া আবেদন মোছা যায়। Salary-তে Annual Leave = "EL" কলাম, Lieu/অন্য ছুটি OthersLeave — PayableDays-এ যোগ হয় না কিন্তু Gross থেকে কাটা হয় না।',
   '—','ছুটির ব্যালেন্স, IsDeleted',
   'Approval অবস্থা অনুযায়ী 401/402/403','Transaction rollback','—',
   'tblLeaveConfig, Earnleave_Setting, Permission 487','tblLeaveConfig, Leave_LeaveApplications','—','DELETE /api/Leave/delete/{leaveId}','LeaveController','—','LeaveRepository','DeleteLeave',
   API+'Controllers/Leave/LeaveController.cs:660-700','TC-SBR-14','Verified (code + DB)'],
  ['BL-SBR-RPT-01','Reports','Monthly Attendance','SBR-ব্র্যান্ডেড মাসিক হাজিরা রিপোর্ট',
   'SBR-এর নিজস্ব ফরম্যাট',
   'Monthly In/Out report, type 1 বা 2',
   'ViewState __CShortName__',
   'ShortName == "SBR" হলে AttendnaceSummaryReport_V1 → MonthlyAttendanceReportV1.aspx (SAYEMAN / ESTD. 1964 / BEACH RESORT হেডার, ReportExcelHeader)। অন্য কোম্পানিতে পুরনো রিপোর্ট।',
   '—','HTML/Excel রিপোর্ট',
   '—','—','পুরনো রিপোর্ট',
   'HRD_CompanyInfo.ShortName','Attendance views','—','—','monthly_in_out_report.aspx.cs','—','—','AttendnaceSummaryReport_V1',
   WEB+'attendance/monthly_in_out_report.aspx.cs:250; '+WEB+'hrms/attendance/MonthlyAttendanceReportV1.aspx.cs; '+WEB+'classes/ReportExcelHeader.cs:85','TC-SBR-15','Verified (code)'],
];

const configs = [
  ['CFG-SBR-01','ShortName','SBR','—','HRD_CompanyInfo.ShortName','monthly_in_out_report (SBR রিপোর্ট); HasNoMinWorkingTime (false)','SBR রিপোর্ট শাখা','বদলালে SBR ব্র্যান্ডেড রিপোর্ট বন্ধ','Hardcoded company check'],
  ['CFG-SBR-02','DB schema version','EF 124 migration (4fc6aa4)','—','__EFMigrationsHistory','—','কোন কোড চলবে','বর্তমান build deploy করলে ব্যর্থ','Deployment'],
  ['CFG-SBR-03','AttMachineName','ZK','—','HRD_CompanyInfo','getDeviceName → getPunch','পুরনো কোডে temp table থেকে punch','বর্তমান কোডে প্রভাব নেই','Configuration'],
  ['CFG-SBR-04','MinWorkingHour/Min','00:00','—','HRD_OthersSetting (0001)','GetOthersSetting [3]','Payable day','বাড়ালে কম সময় থাকা দিন Absent হিসেবে বেতনে কাটা','Configuration'],
  ['CFG-SBR-05','MinOverTimeHour/Min','00:00','—','HRD_OthersSetting','GetOthersSetting [5]','OverTime/OtherOverTime ভাগ','—','Configuration'],
  ['CFG-SBR-06','Tiffin','Worker 07:00, Staff 00:00, টাকা 0/0','—','HRD_OthersSetting','GetOthersSetting [0],[1]','Tiffin','Needs Verification','Configuration'],
  ['CFG-SBR-07','PunchSource','সবাই খালি','খালি','Personnel_EmployeeInfo','CreateAttendanceRecord','Punch উৎস','—','Configuration'],
  ['CFG-SBR-08','EmpDutyType','Roster 350, Regular 43','—','Personnel_EmpCurrentStatus','getEmployeInfo','Shift উৎস','Roster table খালি থাকলে Roster Missing','Configuration'],
  ['CFG-SBR-09','WeekendType / Weekend','Regular 448 (Friday 3), Roster 1','—','Personnel_EmployeeInfo','CreateAttendanceRecord','Weekend','—','Configuration'],
  ['CFG-SBR-10','HRD_Shift','8 (active 3705, 3706, 3707)','—','HRD_Shift','LoadShiftCache','Shift','inactive shift-এ 60 জন','Configuration'],
  ['CFG-SBR-11','Month setup','ক্যালেন্ডার মাস, 03-2027 পর্যন্ত','—','tblMonthSetup','salaryProcessing','বেতন পিরিয়ড','—','Configuration'],
  ['CFG-SBR-12','AbsentDeduction','Regular: ≤9 Basic / >9 Gross; Compliance: Basic','—','Payroll_Policies','getAbsentDeduction','Absent কর্তন','—','Configuration (JSON)'],
  ['CFG-SBR-13','LateDeduction','3 late = 1 দিন Basic','—','Payroll_Policies','getLateFine','Late কর্তন','—','Configuration (JSON)'],
  ['CFG-SBR-14','AttendanceBonus','≤1 ছুটি → 500; ≤2 → 300 (maxLate 0)','—','Payroll_Policies','checkAttendanceBonus','বোনাস','কোড সংস্করণে অর্থ বদলায় (ISS-SBR-06)','Configuration (JSON)'],
  ['CFG-SBR-15','NightAllowance','Worker 10, Staff 10, Contractual 15','—','Payroll_Policies','CalculatedNightBill','নাইট বিল','—','Configuration (JSON)'],
  ['CFG-SBR-16','StampDeduction','Method 0 → 10','—','Payroll_Policies','getStampDeduction','স্ট্যাম্প','—','Configuration (JSON)'],
  ['CFG-SBR-17','tblLeaveConfig','AL 14, CL 10, SL 14, LL 60, LWP 31, ML 120','—','tblLeaveConfig','Leave','ছুটি','—','Configuration'],
  ['CFG-SBR-18','Earnleave / PF / Absent notification','18 দিনে 1; PF 8/8; 10 দিনে A,W,H','—','Earnleave_Setting, PF_CalculationSetting, AttAbsentNotificationSetting','—','—','—','Configuration'],
  ['CFG-SBR-19','Leave delete permission','"487"','—','API কোড (hardcoded) + user permission','LeaveController.DeleteLeave','যেকোনো ছুটি soft-delete','অন্য DB-তে 487 অন্য permission হতে পারে','Hardcoded permission id'],
  ['CFG-SBR-20','AttendanceGeneralSettings.DeviceInfos','JSON (password masked)','—','AttendanceGeneralSettings','getDeviceInfo','পুরনো ZK DB','plain-text password','Integration config'],
];

const apis = [
  ['API-01','Attendance process','POST','/api/Attendance/attendance/process','AttendanceController','attendanceProcess','[FromForm] AttendanceRequestDTO','JWT','BL-SBR-ATT-01..07','tblAttendancePunch_temp, tblAttendanceRecord','বর্তমান কোডে status কলামের জন্য ব্যর্থ'],
  ['API-02','Manual process','POST','/api/Attendance/attendance/manual-process','AttendanceController','manualAttendanceProcess','[FromForm] ManualAttendanceDTO','JWT + DataAccessHelper','BL-SBR-ATT-08','tblAttendanceRecord','Manual path external punch পড়ে না — সম্ভবত চলে (Needs Verification)'],
  ['API-03','Leave delete','DELETE','/api/Leave/delete/{leaveId}','LeaveController','DeleteLeave','leaveId','JWT [Authorize]','BL-SBR-LV-01','Leave_LeaveApplications','Permission 487 → soft-delete'],
  ['API-04','Attendance list / job card / device info','POST/GET','/api/Attendance/attendance/attendance-list, /jobcard, /deivceInfo','AttendanceController','—','—','JWT','—','—','সাধারণ (shared) আচরণ'],
  ['API-05','App / Web punch create','POST','/api/Attendance/attendace/create','AttendanceController','—','Needs Verification','JWT','External punch','tblAttExternalPunchRecords','SBR-এ status নেই'],
  ['API-06','Login / Employee / User','POST/GET','/api/LogIn/Login, /api/Employee/*, /api/User/*','—','—','—','JWT','—','—','সাধারণ (shared) আচরণ'],
];

const dbObjects = [
  ['__EFMigrationsHistory','Table','Deployment','MigrationId','—','—','124 row; শেষ 20250807091506'],
  ['HRD_CompanyInfo','Table','Company','CompanyId, ShortName','PK','সব','0001 / SBR / ZK / Friday'],
  ['HRD_Shift','Table','Attendance','SftId, times, SftAcceptableLate, IsNight, IsActive','CompanyId','LoadShiftCache','8 row (3 active)'],
  ['tblAttendancePunch_temp','Table','Attendance','CompanyID, CardNo, PunchTime, ProcessingID','CompanyId','getPunch (পুরনো কোড)','1,58,79,586 row; 2022-03-01 → 2025-05-16'],
  ['tblAttExternalPunchRecords','Table','Attendance','EmpId, PunchTime, PunchSource (status নেই)','—','externalPunchRecord','6 row (App 2, Web 4)'],
  ['CHECKINOUT / AttendancePunchLogs / attendanceExternalPunch','Table','Attendance (legacy)','—','—','—','0 / 1 / 38 row'],
  ['tblAttendanceRecord','Table','Attendance','EmpId, AttDate, AttStatus ...','CompanyId','Salary','0 row লোকালে'],
  ['AttendanceEmployeeShiftRoster','Table','Roster','EmpId, RosterDate, SftId','—','getEmployeInfo','0 row'],
  ['ShiftTransferInfoDetails','Table','Roster (legacy)','EmpId, SDate, SftId','—','WebForms legacy','560,788 row — template কপি; active কর্মীর 2025-এর কোনো row নেই'],
  ['TblEmpWiseWeekendinfo','Table','Weekend','EmpId, Date','—','GetRosterWeekendStatuses','0 row'],
  ['Attendance_WeekendInfo','Table','Weekend','WeekendDate','CompanyId','CheckHolidayWeekend','64 row, 2027-03-26 পর্যন্ত'],
  ['tblMonthSetup','Table','Attendance/Payroll','MonthName, FromDate, ToDate (EmptypeId নেই)','CompanyId','salary','03-2027 পর্যন্ত'],
  ['tblHolydayWork','Table','Holiday','HCode, HDate, Description, IsOpen','CompanyId','CheckHolidayWeekend','25 row'],
  ['HRD_OthersSetting','Table','Settings','MinWorking, MinOT ...','CompanyId','GetOthersSetting','0001 ছাড়াও 0002/0003/0005/0007/0008'],
  ['Payroll_Policies','Table','Payroll','PolicyCategory, PolicyType, PolicyJson','CompanyId','getPayrollPolicy','6 row'],
  ['Payroll_MonthlySalarySheet','Table','Payroll','(Additional কলাম নেই)','CompanyId','saveSalary','0 row'],
  ['Leave_LeaveApplications','Table','Leave','IsDeleted সহ','—','Leave','180 (153 deleted)'],
  ['tblLeaveConfig','Table','Leave','LeaveName, LeaveDays, LeaveNature','CompanyId','Leave','6 row'],
  ['Missing vs current code','—','—','tblAttExternalPunchRecords.status, tblMonthSetup.EmptypeId/EmpTypeGroup, Payroll_MonthlySalarySheet.Additional, HolidayAllowanceSettings, tblOvertimeConfiguration, Payroll_PFPolicy, Payroll_BonusPolicy, KPI/Asset/Incentive/AppAttendance tables, UserDeviceTokens','—','—','ISS-SBR-01'],
  ['getUserInfo, Payroll_MonthlySalary_Payslip, SaveEmployeeinfo, UpdateEmployeeInfo; GetInitials()','SP / Function','—','—','—','Needs Verification','—'],
];

const workflows = [
  ['WF-SBR-01','দৈনিক Attendance Processing','HR "Process"','HR Admin','প্রতিটি তারিখ: কর্মী লোড → শিফট → সরকারি/সাপ্তাহিক ছুটি → ছুটি → পাঞ্চ (পুরনো কোডে ZK temp table) → P/L/OT/Payable → সেভ। Device থেকে temp table-এ কীভাবে আসে (import/sync) — Needs Verification।','রোস্টার? Leave? Holiday/Weekend?','নেই','—','tblAttendanceRecord','Roster Missing; বর্তমান কোডে SQL error'],
  ['WF-SBR-02','ছুটির আবেদন, অনুমোদন ও মুছে ফেলা','কর্মী আবেদন','কর্মী → Authority → Admin (487)','আবেদন → অনুমোদন → প্রয়োজনে permission 487 দিয়ে soft-delete → পুনঃপ্রসেস','অনুমোদন অবস্থা','Leave Authority','Needs Verification','Lv / IsDeleted','401/402/403'],
  ['WF-SBR-03','মাসিক বেতন','মাস শেষে','Payroll Admin','Month setup (ক্যালেন্ডার) → attendance → salary processing','—','নেই','—','Payroll_MonthlySalarySheet','বর্তমান কোডে "Month setup not found"'],
  ['WF-SBR-04','SBR-কে বর্তমান build-এ আপগ্রেড (সুপারিশ)','Deploy সিদ্ধান্ত','Dev/DBA','1) DB backup। 2) 67টি EF migration। 3) DatabaseScripts (MonthSetup EmpTypeGroup, ExternalPunchStatus ইত্যাদি)। 4) tblAttendancePunch_temp-এর punch কীভাবে পড়া হবে ঠিক করা (getPunch)। 5) Bonus নিয়ম পরিবর্তন জানানো। 6) সমান্তরাল বেতন তুলনা।','—','—','—','আপগ্রেডেড SBR','ISS-SBR-01/02/06'],
];

const integrations = [
  ['INT-01','ZK device → tblAttendancePunch_temp','Needs Verification (import/sync পদ্ধতি)','DB table','সব কর্মী','—','পুরনো কোডেই পড়া হয়'],
  ['INT-02','Old ZK DB (AttendanceGeneralSettings)','JSON connection','SQL','—','plain-text password','বর্তমান কোডে নিষ্ক্রিয়'],
  ['INT-03','Mobile app / Web punch','/api/Attendance/attendace/create','JWT','6 row','approval নেই','—'],
];

const issues = [
  ['ISS-SBR-01','Critical','Deployment','SBR DB schema বর্তমান কোডের চেয়ে 16 মাস পিছিয়ে',
   'EF migration 124/177+ (শেষ 2025-08-07, API 4fc6aa4), 67টি বাকি। বর্তমান কোড SBR-এ: (1) API attendance — tblAttExternalPunchRecords.status নেই → SQL error; (2) Web salary — tblMonthSetup.EmpTypeId নেই → CRUD null → "Month setup not found"; (3) Additional কলাম নেই → saveSalary ব্যর্থ; (4) HolidayAllowanceSettings নেই → getHollidayList-এ NullReference; (5) tblOvertimeConfiguration নেই → GetGrantOTCache-এ exception।',
   '__EFMigrationsHistory তুলনা; COL_LENGTH/OBJECT_ID চেক; '+SAL+':646, :1910, :2111',
   'Production SBR-এ কোন build চলে তা নিশ্চিত করুন। আপগ্রেডের আগে migration + scripts চালিয়ে staging-এ পরীক্ষা (WF-SBR-04)।','Open'],
  ['ISS-SBR-02','Critical','Attendance','বর্তমান কোডে SBR-এর ZK punch একেবারেই পড়া হবে না',
   'SBR-এর সব punch tblAttendancePunch_temp-এ এবং PunchSource খালি। বর্তমান getPunch() শুরুতেই খালি list ফেরত দেয় → আপগ্রেডের পর সব কর্মী Absent।',
   REPO+':2078-2080; tblAttendancePunch_temp 1.58 কোটি row','আপগ্রেডের আগে temp table পড়ার পথ ফিরিয়ে আনুন বা punch external table-এ নিন।','Open'],
  ['ISS-SBR-03','High','Roster','350 জন Roster কর্মী, কিন্তু roster table খালি',
   'AttendanceEmployeeShiftRoster 0 row (লোকাল); legacy ShiftTransferInfoDetails template-এর কপি, active কর্মীর 2025-এর row নেই। পুরনো ও বর্তমান দুই কোডেই → Roster Missing।',
   'DB counts','Production-এ roster কোথায় রাখা হয় যাচাই; না থাকলে EmpDutyType Regular করুন।','Needs Verification'],
  ['ISS-SBR-04','Medium','Data','Shift data সমস্যা',
   '57 জন inactive 3708 (General_HOD), 3 জন inactive 3709-এ; General Shift 04:00–15:00 (শুরু 04:00 অস্বাভাবিক, StartingIN = শুরু); Evening D 15:00–14:00 (23 ঘণ্টা); General/C shift-এ IsNight = 1 (পুরনো কোডে roster কর্মী রোজ night allowance পেতে পারে)।',
   'HRD_Shift, Personnel_EmpCurrentStatus','Shift সময় ও IsNight ঠিক করুন; inactive shift-এর কর্মী সরান।','Needs Verification'],
  ['ISS-SBR-05','Low','Attendance','MinWorking ও MinOT 00:00',
   'একটি punch-এও পূর্ণ দিন বেতনযোগ্য; OverTime কলাম সবসময় 0 (সব OT OtherOverTime-এ)। ইচ্ছাকৃত কিনা নিশ্চিত নয়।',
   'HRD_OthersSetting 0001','ব্যবসায়িক নিশ্চিতকরণ।','Needs Verification'],
  ['ISS-SBR-06','High','Payroll','আপগ্রেড করলে হাজিরা বোনাসের ফল বদলাবে',
   'পুরনো: Absent > 0 → বোনাস নেই, late সীমাহীন (maxLate 0), complete-duty শর্ত নেই, না মিললে কর্মীর পুরনো মান থাকে। বর্তমান: late 0 বাধ্যতামূলক, complete-duty দরকার, LWP absent গণ্য নয়, না মিললে 0।',
   SAL+':1087; c8c80e9 SalaryProcessing.cs:619-660','SBR ম্যানেজমেন্টের সাথে নিয়ম নিশ্চিত করে policy JSON ঠিক করুন।','Open'],
  ['ISS-SBR-07','Medium','Payroll','Policy JSON template থেকে কপি বলে মনে হয়',
   'NightAllowance-এ Contractual (3) — SBR-এ এই type নেই; policy JSON template থেকে অপরিবর্তিত বলে মনে হয়।',
   'Payroll_Policies','SBR-এর আসল নীতি যাচাই।','Needs Verification'],
  ['ISS-SBR-08','Medium','Payroll','Worker OT rate = Gross × 0.5% hardcoded',
   'SBR-এর সব active কর্মী Worker — সবার OT এই হারে।',SAL+':1376','SBR-এর OT নীতি নিশ্চিত করে configurable করুন।','Needs Verification'],
  ['ISS-SBR-09','Medium','Reports','SAYEMAN ব্র্যান্ড hardcoded',
   'MonthwiseLeaveSummaryReport ও ReportExcelHeader সবসময় "SAYEMAN … BEACH RESORT" লেখে — কোনো company শর্ত নেই; অন্য কোম্পানি এই রিপোর্ট খুললে ভুল ব্র্যান্ড।',
   WEB+'hrms/Leave/MonthwiseLeaveSummaryReport.aspx.cs:340-432; '+WEB+'classes/ReportExcelHeader.cs:85','ব্র্যান্ড HRD_CompanyInfo থেকে নিন বা ShortName শর্ত দিন।','Open'],
  ['ISS-SBR-10','Medium','Security','Leave delete permission id "487" hardcoded',
   'Permission id DB-ভেদে আলাদা হতে পারে; 487 থাকলে অনুমোদিত ছুটিও মুছে ফেলা যায় (153টি মুছা)।',
   API+'Controllers/Leave/LeaveController.cs:677','Permission নাম/কোড দিয়ে চেক করুন; audit log রাখুন।','Open'],
  ['ISS-SBR-11','Low','Data','Template-কপির অবশিষ্ট ডাটা',
   'ShiftTransferInfoDetails (template কপি), HRD_OthersSetting-এ অন্য CompanyId।','DB','পরিষ্কার করুন।','Open'],
  ['ISS-SBR-12','High','Security','Plain-text secret',
   'AttendanceGeneralSettings.DeviceInfos-এ password; config ফাইলে sa।','AttendanceGeneralSettings','Secret store বা এনক্রিপ্টেড config ব্যবহার করুন; পাসওয়ার্ড বদলান।','Open'],
  ['ISS-SBR-13','Low','Attendance (পুরনো কোড)','getPunch format string-এ স্পেস',
   'PunchTime.ToString(@"yyyy- MM-dd HH\\:mm:ss") — EF translation/parse-এ সমস্যা হতে পারে।','4fc6aa4 AttendaceRecordRepository.cs:1270','পুরনো build চললে যাচাই করুন।','Needs Verification'],
  ['ISS-SBR-14','Low','Data','লোকাল snapshot usage যাচাইয়ের অনুপযুক্ত',
   'attendance ও salary 0 row; punch 2025-05-16 পর্যন্ত।','DB counts','Production কপি দিয়ে পুনরায় যাচাই।','Open'],
];

const tests = [
  ['TC-SBR-01','BL-SBR-ATT-01','বর্তমান API SBR DB-তে process','একটি তারিখ process','SQL ত্রুটি "Invalid column name status" (প্রত্যাশিত ব্যর্থতা)'],
  ['TC-SBR-02','BL-SBR-ATT-02','Roster কর্মী, roster নেই','process','Roster Missing লগ'],
  ['TC-SBR-03','BL-SBR-ATT-03','Attendance_WeekendInfo-তে থাকা শুক্রবার','process','W'],
  ['TC-SBR-04','BL-SBR-ATT-04','C Shift 11:00, In 11:25','process','P (30 মিনিট সীমার মধ্যে)'],
  ['TC-SBR-05','BL-SBR-ATT-05','পুরনো build: temp table-এ একটি punch','process','P, PaybleDays 1'],
  ['TC-SBR-06','BL-SBR-ATT-06','C Shift, In 11:00, Out 21:20','process','Stay 10h20 > 9h → OT = 21:20 − 20:00 = 01:20 (break বাদে); OverTime 00:00, OtherOverTime = TotalOverTime'],
  ['TC-SBR-07','BL-SBR-ATT-07','পুরনো build: Roster কর্মী Night Shift, payable','process','NightAllowCount 1'],
  ['TC-SBR-08','BL-SBR-ATT-08','Manual In/Out','manual-process','AttManual MC'],
  ['TC-SBR-09','BL-SBR-PAY-01','বর্তমান Web salary, SBR DB','salary process','"Month setup not found" (প্রত্যাশিত ব্যর্থতা)'],
  ['TC-SBR-10','BL-SBR-PAY-02','Compliance, Absent 12','salary (compliance)','Basic/30 × 12'],
  ['TC-SBR-11','BL-SBR-PAY-03','Worker, 3 night দিন','salary','NightBill 30'],
  ['TC-SBR-12','BL-SBR-PAY-04','0 absent, 0 leave, 5 late','পুরনো বনাম বর্তমান salary','পুরনো 500; বর্তমান 0'],
  ['TC-SBR-13','BL-SBR-PAY-05','Cash কর্মী, NetPayable > 0','salary','Stamp 10'],
  ['TC-SBR-14','BL-SBR-LV-01','অনুমোদিত ছুটি মুছুন (487 ছাড়া / সহ)','DELETE API','ছাড়া: 402; সহ: IsDeleted true'],
  ['TC-SBR-15','BL-SBR-RPT-01','Monthly In/Out report type 1','রিপোর্ট','SAYEMAN V1 রিপোর্ট খোলে'],
];

const impacts = [
  ['SBR-কে বর্তমান build-এ আপগ্রেড','SBR','Attendance, Payroll, Leave','API-01/02','67 migration, scripts','CFG-SBR-02','Attendance (getPunch), bonus, night allowance, weekend-এর ফল বদলাবে','TC-SBR-01..15'],
  ['getPunch() নিষ্ক্রিয়করণ (shared)','SBR (সব পাঞ্চ হারাবে)','Attendance','API-01','tblAttendancePunch_temp','CFG-SBR-03','SBR-এ সবাই Absent','TC-SBR-05'],
  ['checkAttendanceBonus পরিবর্তন (shared)','সব কোম্পানি (shared)','Payroll','—','Payroll_Policies','CFG-SBR-14','late-যুক্ত কর্মী বোনাস হারাবে','TC-SBR-12'],
  ['SAYEMAN রিপোর্ট','SBR (উদ্দিষ্ট), অন্য সব (ভুল ব্র্যান্ড)','Reports','—','—','CFG-SBR-01','—','TC-SBR-15'],
  ['Permission 487','যে DB-তে 487 আছে','Leave','API-03','Leave_LeaveApplications','CFG-SBR-19','অনিচ্ছাকৃত মুছে ফেলার অধিকার','TC-SBR-14'],
  ['HRD_OthersSetting MinWorking/MinOT','SBR','Attendance, Payroll','API-01','HRD_OthersSetting','CFG-SBR-04/05','মান বাড়ালে payable/OT বদলাবে','TC-SBR-05/06'],
];

const changeHistory = [
  ['1.0', VERIFIED, 'CW-HRMS টিম (সোর্সকোড ও ডাটাবেস বিশ্লেষণ)', 'প্রথম প্রকাশ। উৎস: CW-HRMS-24, CW-HRMS-API (commit 4fc6aa4 সহ), cw_hrms_simon_beach।'],
];

const openQuestions = [
  'Production SBR-এ কোন API/Web build চলে? (DB 4fc6aa4-এ থেমে আছে)',
  'SBR-এর ZK punch tblAttendancePunch_temp-এ কীভাবে আসে (import/sync), এবং আপগ্রেডের পর কোথা থেকে পড়া হবে?',
  '350 জন Roster কর্মীর roster production-এ কোথায় রাখা হয়?',
  'General Shift 04:00–15:00 কি সঠিক? IsNight = 1 কেন General/C shift-এ?',
  'MinWorking 00:00 ও MinOT 00:00 কি ইচ্ছাকৃত?',
  'SBR-এর আসল হাজিরা বোনাস নিয়ম কী — late সীমা আছে কি?',
  'SBR-এর OT হার ও night bill হার কি policy অনুযায়ী সঠিক?',
  'Permission 487-এর সঠিক নাম কী, কারা পাবে?',
];

module.exports = { VERIFIED, company, meta, overview, companies, features, BL, configs, apis, dbObjects, workflows, integrations, issues, tests, impacts, changeHistory, openQuestions };
