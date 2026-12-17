// CW-HRMS — Company-wise documentation data: MF (Mollah Fashion)
// Verified 2026-12-17 against: CW-HRMS-24 working tree (branch rokibul), CW-HRMS-API working tree,
// DB cw_mollahfasion-hrms (local server "CW", read-only queries).

const VERIFIED = '2026-12-17';
const API = 'CW-HRMS-API/';
const WEB = 'CW-HRMS-24/';
const REPO = API + 'Implementation/Attendance/AttendaceRecordRepository.cs';
const SAL = WEB + 'classes/SalaryProcessing.cs';

const company = { code: 'MF', id: '0001', name: 'Mollah Fashion', db: 'cw_mollahfasion-hrms', employees: 332 };

const meta = {
  code: 'MF', docNo: 'Company 3 / 3',
  profileRows: [
    ['কোম্পানি কোড / আইডি', 'MF / 0001 (HRD_CompanyInfo-তে নাম "Mollha Fasion" — বানান ভুল, রিপোর্টে এটাই ছাপা হবে)'],
    ['ডাটাবেস', 'cw_mollahfasion-hrms — EF migration 180টি, শেষ 20260628105620_add_OvertimeColumn (বর্তমান কোডের সাথে মেলে)'],
    ['কর্মী', '332 (Personnel_EmployeeInfo)'],
    ['সক্রিয় কর্মী বণ্টন', 'Worker-Regular 317, Staff-Regular 15 (কোনো Roster কর্মী নেই)'],
    ['পাঞ্চ উৎস', 'PunchSource NULL 143, খালি 189 → সবাই external punch পথে (ZK device / sync)'],
    ['শিফট', '3টি, সবই active: "Mollah Fashion" 08:00–17:00 (113 জন), Day Shift A 08:00–17:00 (219 জন), Marketing Manager 08:00–20:00 (0 জন); গ্রহণযোগ্য দেরি 5 মিনিট; কোনো নাইট শিফট নেই'],
    ['সাপ্তাহিক ছুটি', 'সবার WeekendType Regular, Weekend ঘর খালি → কোম্পানির Attendance_WeekendInfo (34টি তারিখ, 2026-04-03 → 2026-12-25)'],
    ['বেতন চক্র', 'ক্যালেন্ডার মাস (1 → মাসশেষ), EmptypeId 0 (সব ধরনের জন্য একটি), 2026-04 → 2026-12'],
    ['বিশেষ নিয়ম', 'হাজিরা বোনাস পদবি অনুযায়ী (অপারেটর 700, হেল্পার 500); ন্যূনতম কর্মসময় 5 ঘণ্টা; ছুটি মডিউল ব্যবহার হয় না'],
    ['লোকাল DB অবস্থা', 'বাস্তব ব্যবহারের ডাটা আছে: হাজিরা 51,855 row (2026-03 → 2026-12-12), বেতন শীট 2026-04 → 2026-09 (+ 2026-11-এ 1 জন)'],
  ],
  summaryRows: [
 [
  "DB schema / migration",
  "180 — বর্তমান কোডের সাথে মেলে, কিন্তু DatabaseScript (EmpTypeGroup) বাকি",
  "Deployment"
 ],
 [
  "কর্মী",
  "332; Worker 317, Staff 15; সবাই Regular",
  "Configuration"
 ],
 [
  "পাঞ্চ উৎস",
  "সবাই external (ZK device / sync)",
  "Configuration + Integration"
 ],
 [
  "External punch অনুমোদন",
  "সব 0 বা 2, একটিও 1 নেই → approval script দরকার (ISS-MF-01)",
  "Schema + Data"
 ],
 [
  "Minimum working time",
  "05:00 — প্রযোজ্য (P/L হলেও 5 ঘণ্টার কম হলে PaybleDays 0)",
  "Configuration"
 ],
 [
  "Min OT",
  "00:00",
  "Configuration"
 ],
 [
  "শিফট",
  "3টি, সব দিনের শিফট, নাইট নেই",
  "Configuration"
 ],
 [
  "Month setup",
  "ক্যালেন্ডার মাস, EmptypeId 0",
  "Configuration"
 ],
 [
  "Absent deduction",
  "Regular: Gross/DaysInMonth; Compliance: Basic/30 (সংরক্ষিত শীটে Basic/30 — ISS-MF-03)",
  "Configuration (JSON)"
 ],
 [
  "হাজিরা বোনাস",
  "পদবি অনুযায়ী: অপারেটর 700 (≤1 ছুটি), হেল্পার 500 (0 ছুটি)",
  "Configuration (JSON)"
 ],
 [
  "Late, Stamp, Night bill নীতি",
  "Late 3:1 Basic; Stamp Cash 10; Night 10/10/15",
  "Configuration (JSON)"
 ],
 [
  "ছুটি মডিউল",
  "কোনো ছুটির ধরন বা আবেদন নেই",
  "Configuration"
 ],
 [
  "Holiday allowance",
  "টেবিল আছে, setting 0 → কেউ পায় না",
  "Feature"
 ],
 [
  "KPI",
  "মেনু + Payroll_MonthlyKPIBonus আছে",
  "Feature"
 ],
 [
  "Asset / Incentive / App attendance / Push",
  "নেই",
  "Feature"
 ],
 [
  "হার্ডকোডেড নিয়ম",
  "OT হার Gross × 0.5%, 15 মিনিটের কম OT বাদ, Mollah পে-স্লিপ টেমপ্লেট",
  "Company-Specific"
 ],
 [
  "Template-কপির চিহ্ন",
  "tblAttendancePunch_temp ও ShiftTransferInfoDetails-এ অন্য DB-র ডাটা",
  "Data"
 ]
],
  attIntro: 'MF-এর হাজিরা API-র AttendaceRecordRepository দিয়ে হয় (AttendanceProcessUseV1 = true)। সব কর্মীর PunchSource খালি/NULL, তাই পাঞ্চ আসে শুধু tblAttExternalPunchRecords থেকে। নিচের নিয়ম শুধু MF-এর DB ও কোড দিয়ে যাচাই করা।',
  attTable: [
    ['Biometric (ZK / ADMS / sync)', 'tblAttExternalPunchRecords — বর্তমান কোড শুধু status 1/NULL গণনা করে; MF-এ সব row 0 বা 2', 'BL-MF-ATT-02, ISS-MF-01'],
    ['iDesk360 / Pendulum', 'কারো PunchSource-এ নেই; কিন্তু external টেবিলে IDESK360 উৎসের 13,866 row (status 2, sync) আছে', 'BL-MF-ATT-02'],
    ['Mobile app', 'অ্যাপ হাজিরার টেবিল ও মেনু নেই', '—'],
    ['Manual', 'AttManual = MC — মোট 4,638 row (2026-08 থেকে প্রতি মাসে প্রায় 900–1,700)', 'BL-MF-ATT-07'],
    ['In / Out punch', 'প্রথম ও শেষ punch (ID ক্রমে — সময় অনুযায়ী sort নেই)', 'BL-MF-ATT-02'],
    ['শিফট', 'সবাই Regular → Personnel_EmpCurrentStatus.SftId; window 06:30 → 23:59', 'BL-MF-ATT-01'],
    ['Late', 'In > 08:00 + 5 মিনিট → L', 'BL-MF-ATT-03'],
    ['Early leave', 'কোনো অবস্থা বা কর্তন নেই', 'যাচাই প্রয়োজন'],
    ['Overtime', 'P/L: অবস্থানকাল > 9 ঘণ্টা হলে; W/H: Out − শুরু; 15 মিনিটের কম বাদ; MinOT 00:00 → সব OtherOverTime-এ', 'BL-MF-ATT-05'],
    ['Payable', 'অবস্থানকাল ≥ 5 ঘণ্টা হলে 1, নইলে 0 (P/L থাকলেও)', 'BL-MF-ATT-04'],
    ['Holiday / Weekend', 'Holiday (IsOpen false) > Weekend (কোম্পানির Attendance_WeekendInfo)', 'BL-MF-ATT-06'],
    ['Night allowance', 'In 21:30–23:00 ও Out 06:00–07:00 — MF-এ কোনো row-এ NightAllowCount নেই', 'BL-MF-PAY-04'],
    ['Correction', 'Manual process বা পুনঃপ্রসেস', 'BL-MF-ATT-07'],
  ],
  flowLast: '  P & LA --> MF[MF: অবস্থানকাল >= 5h হলে PaybleDays 1, নইলে 0]',
  payrollBullets: [
    'NetGross = Gross (পূর্ণ মাস) অথবা Gross ÷ DaysInMonth × কভার করা দিন।',
    'কর্তন = Late (Basic/30 × floor(L/3)) + Absent (regular: Gross/DaysInMonth × A; compliance: Basic/30 × A) + Advance + PF + Tax + Punishment।',
    'NetPayable = Payable + হাজিরা বোনাস (পদবিভিত্তিক 700/500) + Worker OT (Gross × 0.5% × ঘণ্টা) + OthersPay + NightBill − Stamp (Cash 10)।',
    'সংরক্ষিত শীটে যাচাই: OTRate = Gross × 0.5% (যেমন Gross 8,000 → 40); বোনাস 700/500 সঠিক পদবিতে; কিন্তু absent কর্তন Basic/30 দিয়ে হিসাব হয়েছে (ISS-MF-03)।',
  ],
  sources: [
    'CW-HRMS-24 working tree (branch rokibul) — SalaryProcessing.cs, All Report/Report.aspx.cs, attendance/monthly_setup.aspx.cs',
    'CW-HRMS-API working tree — AttendaceRecordRepository.cs',
    'SQL Server "CW" — cw_mollahfasion-hrms (শুধু পড়ার কুয়েরি)',
    'DatabaseScripts/UpdateExternalPunchStatusForApproval.sql — MF ডাটায় এর প্রভাব হিসাব',
  ],
  nextSteps: ['প্রোডাকশন DB দিয়ে "ব্যবহার" কলাম যাচাই', 'ISS-MF-01 (approval script) ও ISS-MF-02 (EmpTypeGroup) deploy-এর আগে ঠিক করা', 'হার্ডকোডেড OT নিয়ম Payroll_Policies-এ কনফিগারযোগ্য করা'],
};

const overview = [
  ['প্রজেক্টের নাম', 'CW-HRMS'],
  ['এই ডকুমেন্টের পরিধি', 'MF (Mollah Fashion), DB: cw_mollahfasion-hrms — MF-এর ফিচার, কনফিগারেশন, বিজনেস লজিক ও যাচাই।'],
  ['Web UI / API', 'একই কোডবেস: CW-HRMS-24 (WebForms .NET 4.8) + CW-HRMS-API (.NET 8)।'],
  ['সবচেয়ে বড় ফাইন্ডিং', 'MF-এর external punch-এর একটিও status 1 নয় (0: 5,120; 2 "Sync Unauthorized Punch": 20,002)। বর্তমান কোড শুধু status 1/NULL গণনা করে, তাই approval script না চালিয়ে কোনো তারিখ পুনঃপ্রসেস করলে পাঞ্চ-ভিত্তিক সব হাজিরা Absent হবে (ISS-MF-01)।'],
  ['Database', 'MF DB-তে 238 table, 110 view, 4 stored procedure। EF migration 180টি (বর্তমান কোডের সাথে মেলে)।'],
  ['লোকাল DB-র অবস্থা', 'হাজিরা 51,855 row, বেতন শীট 6 মাস — বাস্তব ব্যবহারের কপি। তবে external punch 2026-08-09-এ শেষ, অথচ device-ভিত্তিক P row ডিসেম্বর পর্যন্ত আছে → পরের পাঞ্চ লোকাল কপিতে নেই (যাচাই প্রয়োজন)।'],
  ['"Mollah Fashion" কোড', 'কোডে "Mollah Fashion" লেখা কয়েকটি নিয়ম (OT হার Gross × 0.5%, 15 মিনিটের কম OT বাদ, Mollah payslip) কোনো শর্ত ছাড়াই সব কোম্পানিতে চলে — এগুলো MF-এর জন্য লেখা হয়েছিল।'],
  ['যাচাইয়ের তারিখ', VERIFIED],
];

const companies = [
  ['MF', '0001', 'Mollah Fashion (DB-তে "Mollha Fasion")', 'cw_mollahfasion-hrms', 'CW (local)', '332', 'ZK', 'Friday', 'বিশ্লেষিত', 'Schema মেলে; EmpTypeGroup script বাকি'],
];

const U_ACT = 'Active (লোকাল DB-তে data আছে)';
const U_UNV = 'Implementation Found – Usage Unverified';
const NA = 'Not Available';
const features = [
  ['F-MF-001','Settings','Department / Designation / Grade / Religion / District / Thana / Floor / Business / Qualification / Line-Group','~/hrms/settings/*.aspx','মাস্টার ডাটা','Active',U_UNV,'Shared Logic','—','—','/api/Department, /api/Designation ...','HRD_* tables'],
  ['F-MF-002','Settings','Shift','~/hrms/settings/shiftSetup.aspx','3টি দিনের শিফট','Active',U_ACT,'Configuration-Based','HRD_Shift','একটি শিফটের নাম "Mollah Fashion"','/api/Shift/*','HRD_Shift'],
  ['F-MF-003','Settings','Special Timetable / Special Break Time','~/hrd/SpecialTimeTable.aspx','বিশেষ টাইমটেবিল','Active',U_UNV,'Configuration-Based','HRD_SpecialTimetable','—','—','HRD_SpecialTimetable'],
  ['F-MF-004','Settings','Stamp Deduction (legacy)','~/hrd/allowancesetup.aspx','পুরনো stamp setting','Active','Deprecated সম্ভাব্য','Configuration-Based','HRD_AllownceSetting','Payroll_Policies ব্যবহৃত','—','HRD_AllownceSetting'],
  ['F-MF-005','Settings','Others Setting','~/hrms/settings/othersSetup.aspx','Tiffin, min working, min OT','Active',U_ACT,'Configuration-Based','HRD_OthersSetting (0001)','MinWorking 05:00, MinOT 00:00, WorkerTiffin 09:45 / 20 টাকা','—','HRD_OthersSetting'],
  ['F-MF-006','Settings','Bank Entry','~/hrms/settings/bankEntryPanelSetup.aspx','ব্যাংক','Active',U_UNV,'Shared Logic','—','—','/api/BankInfo/*','HRD_BankInfo'],
  ['F-MF-007','Attendance','Attendance Processing','~/attendance_default.aspx → API','দৈনিক হাজিরা','Active','Active (51,855 row, 2026-03 → 2026-12)','Configuration-Based','PunchSource খালি, MinWorking 05:00','পুনঃপ্রসেসে পাঞ্চ হারাবে (ISS-MF-01)','POST /api/Attendance/attendance/process','tblAttExternalPunchRecords, tblAttendanceRecord'],
  ['F-MF-008','Attendance','Manual Attendance','attendance/attendance.aspx','হাতে In/Out','Active','Active (MC 4,638 row)','Shared Logic','—','—','POST /api/Attendance/attendance/manual-process','tblAttendanceRecord'],
  ['F-MF-009','Attendance','Month Setup','~/attendance/monthly_setup.aspx','ক্যালেন্ডার মাস','Active',U_ACT,'Configuration-Based','tblMonthSetup (EmptypeId 0)','EmpTypeGroup কলাম নেই → সেভ ব্যর্থ (ISS-MF-02)','/api/AttendanceMonthSetup/*','tblMonthSetup, Attendance_WeekendInfo'],
  ['F-MF-010','Attendance','Roster','~/personnel/roster_index.aspx','দিনভিত্তিক শিফট','Active','ব্যবহার নেই — সবাই Regular, roster table খালি','Configuration-Based','EmpDutyType Regular (332)','—','/api/Roster/*','AttendanceEmployeeShiftRoster (0)'],
  ['F-MF-011','Attendance','Out Duty / Special Case','~/attendance/out_duty_approval.aspx, ~/SpecialCase/SpecialCase.aspx','আউট ডিউটি / হোম অফিস','Active','Active (tbloutduty 2,734 row)','Shared Logic','tbloutduty.Type','—','/api/SpecialCase/*','tbloutduty'],
  ['F-MF-012','Attendance','External punch (device / sync)','AdmsServer / sync → DB','ডিভাইস পাঞ্চ','Active','Active (25,122 row, 2026-07-01 → 2026-08-09)','Integration-Based','tblAttExternalPunchRecords.status','অনুমোদন মেনু নেই; সব 0/2 (ISS-MF-01)','/api/Attendance/attendace/biometric/create (Needs Verification)','tblAttExternalPunchRecords, tblAttExternalUnAuthorizedRecords (8,735)'],
  ['F-MF-013','Personnel','Employees / Letters','~/personnel/employee_index.aspx','কর্মী তথ্য, চিঠি','Active',U_ACT,'Shared Logic','—','Letter Template মেনু নেই','/api/Employee/*','Personnel_EmployeeInfo'],
  ['F-MF-014','Leave','Leave Configuration / Application / Approval','~/hrms/Leave/leaveConfiguration.aspx, ~/hrms/Leave/leaveApprove.aspx','ছুটি','Active','ব্যবহার নেই — ছুটির ধরন 0, আবেদন 0','Configuration-Based','tblLeaveConfig (খালি)','ISS-MF-05','/api/Leave/*','tblLeaveConfig, Leave_LeaveApplications'],
  ['F-MF-015','Leave','Holiday Setting','~/hrms/leave/HolyDaySetup.aspx','2টি ছুটি','Active',U_ACT,'Configuration-Based','tblHolydayWork','2026-12-16 IsOpen = 1 (খোলা — ছুটি গণ্য নয়)','—','tblHolydayWork'],
  ['F-MF-016','Leave','Short Leave / Approval','~/leave/short_leave.aspx','স্বল্প ছুটি','Active',U_UNV,'Shared Logic','—','—','—','Needs Verification'],
  ['F-MF-017','Payroll','Salary Set / Allowance','~/hrms/payroll/salary-entry.aspx','বেতন কাঠামো','Active',U_UNV,'Configuration-Based','—','—','—','Personnel_EmpCurrentStatus'],
  ['F-MF-018','Payroll','Salary Processing (regular / compliance)','~/payroll/salary/salary_processing.aspx','মাসিক বেতন শীট','Active','Active (2026-04 → 2026-09; অক্টোবর নেই)','Configuration-Based','Payroll_Policies','Worker OT হার হার্ডকোডেড','— (WebForms সরাসরি SQL)','Payroll_MonthlySalarySheet'],
  ['F-MF-019','Payroll','Promotions / Salary Increment','~/personnel/promotion.aspx, ~/personnel/salary_increment.aspx','পদোন্নতি/বৃদ্ধি','Active',U_UNV,'Shared Logic','—','—','/api/Salary/employeInfos/salaryIncrement/','Personnel_EmpCurrentStatus*Log'],
  ['F-MF-020','Payroll','Advance / Monthly Installment','~/payroll/advance/advance_entry.aspx','অগ্রিম','Active',U_UNV,'Shared Logic','—','Payroll_Advance টেবিল নেই','/api/Advance/*','Payroll_LoanMonthlySetup'],
  ['F-MF-021','Payroll','Provident Fund','~/pf/pf_settings.aspx','PF','Active',U_UNV,'Configuration-Based','PF_CalculationSetting 8/8','—','—','PF_*'],
  ['F-MF-022','Payroll','Bonus','~/payroll/bonus_index.aspx','উৎসব বোনাস','Active',U_UNV,'Configuration-Based','Payroll_BonusPolicy (1)','—','—','Payroll_YearlyBonus*'],
  ['F-MF-023','Payroll','VAT / Tax','~/vat_tax/vat_tax_index.aspx','আয়কর','Active',U_UNV,'Configuration-Based','—','—','—','VatTax_*'],
  ['F-MF-024','Payroll','KPI Configuration','~/hrms/payroll/KPIConfiguration.aspx','KPI বোনাস','Active','Active (1,340 শীটে Additional JSON)','Configuration-Based','—','—','/api/KPI/*','Payroll_MonthlyKPIBonus'],
  ['F-MF-025','Payroll','Payslip / Salary sheet (Mollah report)','All Report/Report.aspx','বাংলা পে-স্লিপ ও স্টাফ শীট','Active',U_UNV,'Company-Specific Logic','—','PaySlipBangla_RSS_New_Mollah.rpt সব কোম্পানির জন্য লোড হয় (ISS-MF-07)','—','Payroll_MonthlySalarySheet'],
  ['F-MF-026','Access Control','User Roles / User / Leave & Out-Duty Authority','~/hrms/userRoles.aspx','অনুমতি','Active',U_UNV,'Shared Logic','userModules (74 সক্রিয়)','—','/api/User/*','userModules'],
  ['F-MF-027','Settings','Holiday Allowance Setting','—','—',NA,'—','—','HolidayAllowanceSettings (0 row)','টেবিল আছে, মেনু ও setting নেই','—','HolidayAllowanceSettings'],
  ['F-MF-028','Attendance','Manually Monthly Count / APP Attendance Control / External Attendance Approval','—','—',NA,'—','—','—','মেনু/টেবিল নেই','—','—'],
  ['F-MF-029','Payroll','Incentive','—','—',NA,'—','—','—','টেবিল/মেনু নেই','—','—'],
  ['F-MF-030','Asset','Asset ও Gate Pass','—','—',NA,'—','—','—','টেবিল/মেনু নেই','—','—'],
  ['F-MF-031','Notifications','Push notification','—','—',NA,'—','—','—','UserDeviceTokens নেই','—','—'],
];

// [id, module, feature, name, purpose, trigger, inputs, steps, formula, output, validation, exceptions, fallback, config, tables, sp, api, controller, service, repo, method, file, tests, status]
const BL = [
  ['BL-MF-ATT-01','Attendance','Attendance Processing','কর্মী ও শিফট নির্ধারণ',
   'কার হাজিরা, কোন শিফটে',
   'প্রতিটি প্রসেসিং দিন',
   'EmpDutyType, SftId',
   'সব 332 কর্মী Regular → Personnel_EmpCurrentStatus.SftId। শিফট: 3709 / 4710 = 08:00–17:00, window 06:30 → 23:59; 4709 = 08:00–20:00 (কেউ নেই)। Roster টেবিল খালি এবং দরকারও নেই।',
   '—','SftId',
   'EmpProximityNo খালি হলে কর্মী বাদ','—','—',
   'EmpDutyType Regular (332)','Personnel_EmpCurrentStatus, HRD_Shift','—','—','—','—','AttendaceRecordRepository','getEmployeInfo, LoadShiftCache',
   REPO+':1402, :2687','TC-MF-01','Verified (code + DB)'],
  ['BL-MF-ATT-02','Attendance','Punch','পাঞ্চ উৎস ও অনুমোদন অবস্থা',
   'কোন পাঞ্চ গণনায় আসবে',
   'Leave/Home-office না হলে',
   'PunchSource, tblAttExternalPunchRecords.status',
   'PunchSource খালি/NULL → getPunch() (সবসময় খালি) + external punch (status 1 বা NULL)। MF-এ: ZK_Biometric_ADMS 0 = 3,880 / 2 = 319; ZK_Biometric 0 = 1,240 / 2 = 5,817; IDESK360 2 = 13,866 — status 1 একটিও নেই। "2" row-গুলোর Note "Sync Unauthorized Punch", ApprovedBy NULL — অর্থাৎ কেউ বাতিল করেনি, sync এভাবে সেভ করেছে। ডুপ্লিকেট (CardNo + PunchTime) বাদ; প্রথম = In, শেষ = Out (ID ক্রমে)।',
   'In = first, Out = last','InTime, OutTime',
   'শুধু status 1/NULL','—','পাঞ্চ না থাকলে Absent',
   'PunchSource (NULL 143, খালি 189)','tblAttExternalPunchRecords (25,122), tblAttExternalUnAuthorizedRecords (8,735)','—','—','—','—','AttendaceRecordRepository','getPunch, LoadExternalPunches_v1, GetExternalPunch_v1',
   REPO+':2078, :1001; '+WEB+'DatabaseScripts/UpdateExternalPunchStatusForApproval.sql','TC-MF-02','Verified (code + DB) — ISS-MF-01'],
  ['BL-MF-ATT-03','Attendance','Late','উপস্থিত/দেরি',
   'দেরিতে আসা চিহ্নিত',
   'পাঞ্চ আছে, অবস্থা A',
   'In, SftStart, SftAcceptableLate',
   'In ≤ 08:00 + 5 মিনিট → P; নইলে L, LateTime = In − 08:00। (লোকাল ডাটা: P 27,735, L 1,053)',
   'LateTime = In − Start','P / L',
   '—','—','—',
   'HRD_Shift.SftAcceptableLate = 5','HRD_Shift','—','—','—','—','AttendaceRecordRepository','attendanceRecord',
   REPO+':2179','TC-MF-03','Verified (code + DB)'],
  ['BL-MF-ATT-04','Attendance','Payable Day','ন্যূনতম কর্মসময় 5 ঘণ্টা',
   'কম সময় থাকলে দিন বেতনযোগ্য নয়',
   'AttStatus P বা L',
   'StayTime, MinWorkingTime',
   'StayTime ≥ 05:00 হলে PaybleDays = 1, নইলে 0। HasNoMinWorkingTime (কোডের কোম্পানি-নির্দিষ্ট ব্যতিক্রম) MF-এর জন্য false, তাই নিয়ম প্রযোজ্য। W হলে PaybleDays 0। বেতনে P/L কিন্তু PaybleDays 0 দিন Absent হিসেবে গোনা হয়। লোকাল ডাটায় এমন দিন প্রতি মাসে প্রায় 75–240টি।',
   'Payable = StayTime ≥ 5h ? 1 : 0','PaybleDays',
   '—','—','—',
   'HRD_OthersSetting MinWorking 05:00; HRD_CompanyInfo.ShortName = MF','HRD_OthersSetting, tblAttendanceRecord','—','—','—','—','AttendaceRecordRepository','attendanceRecord, HasNoMinWorkingTime',
   REPO+':69, :2306-2314','TC-MF-04','Verified (code + DB)'],
  ['BL-MF-ATT-05','Attendance','Overtime','ওভারটাইম',
   'অতিরিক্ত কাজের সময়',
   'Out > In',
   'In, Out, shift, MinOverTime',
   'P/L দিনে StayTime > 9 ঘণ্টা হলে — OT শুরু = ShiftEnd (17:00); দেরিতে এলে In + 9h। W/H দিনে Out − Start। বিরতি বাদ (BreakBeforeStartOTAsMin 30)। মিনিট < 15 হলে বাদ ("Mollah Fashion" নিয়ম)। MinOverTime 00:00 → OverTime "00:00:00", পুরো OT OtherOverTime ও TotalOverTime-এ।',
   'TotalOT = Out − max(ShiftEnd, In+9h) − breaks; minute<15 → floor hour','OverTime, OtherOverTime, TotalOverTime',
   '—','—','—',
   'MinOverTime 00:00, BreakBeforeStartOTAsMin 30','HRD_OthersSetting','—','—','—','—','AttendaceRecordRepository','attendanceRecord, NetOverTimeAfterDeductedBreaks',
   REPO+':2211-2303','TC-MF-05','Verified (code + DB)'],
  ['BL-MF-ATT-06','Attendance','Weekend / Holiday','সাপ্তাহিক ছুটি ও সরকারি ছুটি',
   'কোন দিন ছুটি',
   'প্রতিটি দিন',
   'WeekendType, Weekend, Attendance_WeekendInfo, tblHolydayWork',
   'Holiday (tblHolydayWork, IsOpen false/null) আগে: 2026-08-05 ছুটি; 2026-12-16 IsOpen = 1 → ছুটি নয় (খোলা দিন)। তারপর Weekend: সবার WeekendType Regular ও Weekend খালি → month setup-এর ধরন (EmptypeId 0) বা কোম্পানির Attendance_WeekendInfo (34টি তারিখ)।',
   '—','H / W',
   '—','ব্যতিক্রম হলে খালি dictionary','কোম্পানি weekend',
   'Attendance_WeekendInfo (34), tblHolydayWork (2)','Attendance_WeekendInfo, tblHolydayWork, tblMonthSetup','—','—','—','—','AttendaceRecordRepository','CheckHolidayWeekend, GetWeekendByEmpType',
   REPO+':1585, :2995','TC-MF-06','Verified (code + DB) — 2026-12-16-এর IsOpen ইচ্ছাকৃত কিনা যাচাই প্রয়োজন'],
  ['BL-MF-ATT-07','Attendance','Manual Attendance','হাতে হাজিরা',
   'ডিভাইস ছাড়া In/Out',
   'manual-process',
   'EmpIds, তারিখ, In/Out, AttStatus',
   'AttManual = "MC"; Out < In হলে Out পরের দিন; পুনঃপ্রসেস MC রেকর্ড মোছে না। MF-এ 2026-08 থেকে প্রতি মাসে প্রায় 900–1,700 MC row — পাঞ্চ ঘাটতির প্রধান সমাধান হিসেবে ব্যবহৃত।',
   '—','tblAttendanceRecord (MC)',
   'access check (403)','—','—',
   '—','tblAttendanceRecord','—','POST /api/Attendance/attendance/manual-process','AttendanceController','—','AttendaceRecordRepository','manualAttendanceProcess',
   API+'Controllers/Attendance/AttendanceController.cs:718','TC-MF-07','Verified (code + DB)'],
  ['BL-MF-PAY-01','Payroll','Salary Processing','বেতন পিরিয়ড',
   'কোন তারিখ থেকে কোন তারিখ',
   'Salary Processing',
   'Selected date, tblMonthSetup',
   'ক্যালেন্ডার মাস (1 → শেষ), EmptypeId 0 = সব ধরনের জন্য সাধারণ setup। 2026-04 থেকে 2026-12 পর্যন্ত। সংরক্ষিত শীটে FromDate/ToDate মাসের 1 → শেষ তারিখ।',
   '—','পিরিয়ড',
   'Month setup না থাকলে বার্তা','—','—',
   'tblMonthSetup (8 row, EmptypeId 0)','tblMonthSetup','—','—','salary_processing.aspx.cs','SalaryProcessing','—','salaryProcessing, getMonthInfoByDate',
   SAL+':44, :646','TC-MF-08','Verified (code + DB)'],
  ['BL-MF-PAY-02','Payroll','Deduction','অনুপস্থিতি ও দেরি কর্তন',
   'অনুপস্থিতি/দেরির কর্তন',
   'AbsentDay > 0 / hasLateDeduction',
   'Payroll_Policies',
   'MF নীতিতে maxAbsent নেই, তাই প্রথম rule-ই প্রযোজ্য। Regular: Gross ÷ DaysInMonth × A। Compliance: Basic ÷ 30 × A। Late: প্রতি 3 দেরিতে 1 দিনের Basic (Basic ÷ 30 × floor(L/3))। সংরক্ষিত সেপ্টেম্বর-2026 শীটে (2026-11-25-এ তৈরি) absent কর্তন = Basic ÷ 30 × A — বর্তমান regular নীতির সাথে মেলে না।',
   'Absent(reg) = Gross/DaysInMonth×A; Absent(comp) = Basic/30×A; Late = Basic/30×floor(L/3)','AbsentDeduction, LateFine',
   '—','JSON ভুল → exception','0',
   'Payroll_Policies (AbsentDeduction, LateDeduction)','Payroll_Policies','—','—','—','SalaryProcessing','—','getAbsentDeduction, getLateFine',
   SAL+':1601, :875','TC-MF-09','Verified (code + DB) — ISS-MF-03'],
  ['BL-MF-PAY-03','Payroll','Attendance Bonus','পদবিভিত্তিক হাজিরা বোনাস',
   'অপারেটর ও হেল্পারদের নিয়মিত উপস্থিতির পুরস্কার',
   'প্রতি কর্মী',
   'DsgId, TotalLeave, LateDays',
   'আগে শর্ত: (W/H + বেতনযোগ্য P/L + LV) = DaysInMonth এবং AbsentDay = LWP। তারপর rule ক্রমে: (1) পদবি 0034 Cutting Master, 0036 Denim Operator, 0038 Printing Operator, 0041 Finishing Operator, 0043 Need Operator — ছুটি ≤ 1 ও দেরি 0 → 700 টাকা; (2) পদবি 0037 Denim Helper, 0039 Printing Helper, 0040 Cutting Helper, 0042 Finishing Helper, 0044 Need Helper — ছুটি 0 ও দেরি 0 → 500 টাকা; অন্য পদবি → 0। আগস্ট-2026 শীটে 40 জন 700 ও 22 জন 500 পেয়েছে — নিয়মের সাথে মেলে।',
   '—','AttendanceBonus',
   '—','rule ভুল হলে পরের rule; error → 0','0',
   'Payroll_Policies (AttendanceBonus, designationIds)','Payroll_Policies, Payroll_MonthlySalarySheet','—','—','—','SalaryProcessing','—','checkAttendanceBonus, IsIdMatched, HasCompleteDutyDays',
   SAL+':1087-1250, :1730','TC-MF-10','Verified (code + DB)'],
  ['BL-MF-PAY-04','Payroll','Overtime / Night / Stamp','ওভারটাইম টাকা, নাইট বিল, স্ট্যাম্প',
   'অতিরিক্ত পেমেন্ট ও স্ট্যাম্প',
   'প্রতি কর্মী',
   'Gross, TotalOverTime, NightAllowCount, PaymentMethod',
   'শুধু Worker (EmpTypeId 1): OTRate = Gross × 0.5% প্রতি ঘণ্টা; OT টাকা = Rate × TotalOverTime। Staff-এর OT টাকা নেই (সেপ্টেম্বর-2026: 258 Worker-এর 213 জন OT পেয়েছে, 13 Staff-এর 0)। Night bill = দিন × 10/10/15 — MF-এ NightAllowCount সব 0। Stamp: PaymentMethod 0 → 10 টাকা।',
   'OT = Gross×0.005×ঘণ্টা; Night = দিন×হার','OverTimeAmount, NightbilAmount, Stampdeduct',
   '—','—','0',
   'Hardcoded 0.005; Payroll_Policies (NightAllowance, StampDeduction)','Payroll_Policies, v_tblAttendanceRecord','—','—','—','SalaryProcessing','—','getOverTime, getOTRate, CalculatedNightBill, getStampDeduction',
   SAL+':1376-1420, :1713, :1320','TC-MF-11','Verified (code + DB) — OTRate সংরক্ষিত শীটে মেলে (Gross 8,000 → 40)'],
  ['BL-MF-PAY-05','Payroll','Net Pay','নিট বেতন',
   'চূড়ান্ত প্রদেয়',
   'প্রতি কর্মী',
   'সব উপাদান',
   'PayableDays = CL + EL + SL + Present + W + H। Payable = round(NetGross − (Late + Absent + Advance + PF + Tax + Punishment))। NetPayable = Payable + Bonus + OT + OthersPay + NightBill − Stamp। Holiday allowance: HolidayAllowanceSettings খালি → 0। KPI বোনাস Additional JSON-এ (1,340 শীটে আছে)।',
   'Net = round(NetGross − Ded) + Bonus + OT + OthersPay + Night − Stamp','NetPayable',
   '—','—','—',
   'Payroll_Policies','Payroll_MonthlySalarySheet','—','—','—','SalaryProcessing','—','getPayableDaysCalculation, getNetPayableCalculation',
   SAL+':763, :907','TC-MF-12','Verified (code)'],
  ['BL-MF-LV-01','Leave','Leave Configuration','ছুটি মডিউল (ব্যবহার নেই)',
   'MF-এ ছুটির অবস্থা',
   '—',
   'tblLeaveConfig, Leave_LeaveApplications',
   'tblLeaveConfig-এ কোনো ছুটির ধরন নেই, Leave_LeaveApplications-এ কোনো আবেদন নেই। তাই হাজিরায় কখনো "Lv" আসে না; বেতনে CL/SL/EL সব 0; হাজিরা বোনাসের ছুটি শর্ত সবসময় 0। Earn Leave setting (18 দিনে 1, Basic, 50%) ও PF 8/8 template থেকে আছে।',
   '—','—',
   '—','—','—',
   'tblLeaveConfig (0), Earnleave_Setting','tblLeaveConfig, Leave_LeaveApplications, Earnleave_Setting','—','/api/Leave/*','LeaveController','—','LeaveRepository','—',
   API+'Implementation/Leave/*','TC-MF-13','Verified (DB) — ছুটি অন্য কোথাও রাখা হয় কিনা যাচাই প্রয়োজন'],
  ['BL-MF-RPT-01','Reports','Payslip / Salary sheet','Mollah রিপোর্ট টেমপ্লেট',
   'বাংলা পে-স্লিপ ও স্টাফ বেতন শীট',
   'রিপোর্ট খোলা',
   'Session __PaySlip__, EmpTypeId',
   'loadPaySlipNew কোনো শর্ত ছাড়াই PaySlipBangla_RSS_New_Mollah.rpt লোড করে; স্টাফ বেতন শীট (EmpTypeId ≠ 1) MonthlySalarySheetRSS_Staff_Actual_New_Mollah.rpt; Worker শীট _ABR.rpt। অর্থাৎ MF-এর টেমপ্লেট সব কোম্পানিতে ব্যবহার হয়।',
   '—','Crystal Report',
   '—','—','—',
   '—','Payroll_MonthlySalarySheet','—','—','Report.aspx.cs','—','—','loadPaySlipNew',
   WEB+'All Report/Report.aspx.cs:960, :4292-4302','TC-MF-14','Verified (code)'],
];

const configs = [
  ['CFG-MF-01','ShortName','MF','—','HRD_CompanyInfo.ShortName','HasNoMinWorkingTime (false)','কোডের কোম্পানি-নির্দিষ্ট ব্যতিক্রম MF-এ প্রযোজ্য নয়','ShortName বদলালে কোম্পানি চেকের ফল বদলাতে পারে','Hardcoded company check'],
  ['CFG-MF-02','CompanyName','Mollha Fasion','—','HRD_CompanyInfo','রিপোর্ট হেডার','রিপোর্টে নাম','বানান ঠিক করলে রিপোর্টে সঠিক নাম','Configuration'],
  ['CFG-MF-03','MinWorkingHour/Min','05:00','—','HRD_OthersSetting (0001)','GetOthersSetting [3]','বেতনযোগ্য দিন','কমালে বেশি দিন বেতনযোগ্য','Configuration'],
  ['CFG-MF-04','MinOverTimeHour/Min','00:00','—','HRD_OthersSetting','GetOthersSetting [5]','OverTime/OtherOverTime ভাগ','বাড়ালে OverTime কলামে মান আসবে (MinOverTime-এর কম OT-ও MinOverTime হিসেবে লেখা হয়)','Configuration'],
  ['CFG-MF-05','Tiffin / NightBillTk / BreakBeforeStartOT','Worker 09:45 (20 টাকা), Staff 09:45 (0); 50; 30','—','HRD_OthersSetting','GetOthersSetting','Tiffin, OT বিরতি','NightBillTk ব্যবহার হয় না','Configuration'],
  ['CFG-MF-06','PunchSource','NULL 143, খালি 189','খালি','Personnel_EmployeeInfo','CreateAttendanceRecord','পাঞ্চ উৎস','—','Configuration (per employee)'],
  ['CFG-MF-07','EmpDutyType / WeekendType','Regular 332 / Regular 332','—','Personnel_EmpCurrentStatus, Personnel_EmployeeInfo','getEmployeInfo','শিফট ও weekend উৎস','—','Configuration (per employee)'],
  ['CFG-MF-08','HRD_Shift','3টি (3709, 4709, 4710), late 5 মিনিট','—','HRD_Shift','LoadShiftCache','শিফট সময়','—','Configuration'],
  ['CFG-MF-09','Month setup','ক্যালেন্ডার মাস, EmptypeId 0, 2026-04 → 2026-12','—','tblMonthSetup','salaryProcessing','বেতন পিরিয়ড','নতুন মাস সেভ ব্যর্থ (ISS-MF-02)','Configuration'],
  ['CFG-MF-10','AbsentDeduction','Regular: Gross; Compliance: Basic','—','Payroll_Policies','getAbsentDeduction','অনুপস্থিতি কর্তন','ISS-MF-03','Configuration (JSON)'],
  ['CFG-MF-11','LateDeduction','3 দেরি = 1 দিন Basic','—','Payroll_Policies','getLateFine','দেরি কর্তন','—','Configuration (JSON)'],
  ['CFG-MF-12','AttendanceBonus','অপারেটর পদবি: ≤1 ছুটি, 0 দেরি → 700; হেল্পার পদবি: 0 ছুটি, 0 দেরি → 500','—','Payroll_Policies','checkAttendanceBonus','বোনাস','পদবি আইডি বদলালে JSON আপডেট দরকার','Configuration (JSON)'],
  ['CFG-MF-13','NightAllowance / StampDeduction','10/10/15; Method 0 → 10','—','Payroll_Policies','CalculatedNightBill, getStampDeduction','নাইট বিল, স্ট্যাম্প','—','Configuration (JSON)'],
  ['CFG-MF-14','tblLeaveConfig','খালি','—','tblLeaveConfig','Leave','ছুটি','—','Configuration'],
  ['CFG-MF-15','HolidayAllowanceSettings','0 row','—','HolidayAllowanceSettings','getHollidayList','ছুটির দিনের ভাতা','setting যোগ করলে চালু হবে (কোডে Multiplier উপেক্ষিত)','Configuration'],
  ['CFG-MF-16','tblOvertimeConfiguration','4 row, OvertimeDate 0001-01-01','—','tblOvertimeConfiguration','GetGrantOTCache','Grant OT','অবৈধ তারিখ → কোনো দিনের সাথে মিলবে না (ISS-MF-06)','Configuration'],
  ['CFG-MF-17','Earnleave / PF','18 দিনে 1, Basic, 50%; PF 8/8','—','Earnleave_Setting, PF_CalculationSetting','—','—','—','Configuration'],
  ['CFG-MF-18','OT rate','Gross × 0.5% (শুধু Worker)','—','কোড (SalaryProcessing.getOTRate)','getOverTime','OT টাকা','কোড বদলালে তিন কোম্পানিতেই প্রভাব','Hardcoded company check'],
];

const apis = [
  ['API-01','Attendance process','POST','/api/Attendance/attendance/process','AttendanceController','attendanceProcess','[FromForm] AttendanceRequestDTO','JWT','BL-MF-ATT-01..06','tblAttExternalPunchRecords, tblAttendanceRecord','approval script ছাড়া পাঞ্চ গণনা হবে না'],
  ['API-02','Manual process','POST','/api/Attendance/attendance/manual-process','AttendanceController','manualAttendanceProcess','[FromForm] ManualAttendanceDTO','JWT + DataAccessHelper','BL-MF-ATT-07','tblAttendanceRecord','MF-এ ব্যাপক ব্যবহার'],
  ['API-03','Biometric create','POST','/api/Attendance/attendace/biometric/create','AttendanceController','—','Needs Verification','Needs Verification','Device punch সংরক্ষণ','tblAttExternalPunchRecords','—'],
  ['API-04','Unauthorized records','GET','/api/Attendance/unauthorized-records','AttendanceController','GetUnAuthorizedRecords','registrationId?, fromDate?, toDate?','JWT','অননুমোদিত পাঞ্চ','tblAttExternalUnAuthorizedRecords (8,735)','—'],
  ['API-05','Attendance list / job card','POST/GET','/api/Attendance/attendance/attendance-list, /jobcard','AttendanceController','—','—','JWT','—','tblAttendanceRecord','সাধারণ (shared) আচরণ'],
  ['API-06','KPI','GET/POST','/api/KPI/kpis, /create, /update, /delete/, /import','KPIController','—','—','JWT','KPI','Payroll_MonthlyKPIBonus','—'],
  ['API-07','Login / Employee / User','POST/GET','/api/LogIn/Login, /api/Employee/*, /api/User/*','—','—','—','JWT','—','—','সাধারণ (shared) আচরণ'],
];

const dbObjects = [
  ['__EFMigrationsHistory','Table','Deployment','MigrationId','—','—','180 row; শেষ 20260628105620_add_OvertimeColumn (বর্তমান কোডের সাথে মেলে)'],
  ['HRD_CompanyInfo','Table','Company','CompanyId, CompanyName, ShortName','PK CompanyId','সব','0001 / "Mollha Fasion" / MF / ZK / Friday'],
  ['HRD_Shift','Table','Attendance','SftId, times, SftAcceptableLate, IsNight','CompanyId','LoadShiftCache','3 row'],
  ['tblAttExternalPunchRecords','Table','Attendance','EmpId, PunchTime, PunchSource, status, Note, ApprovedBy','—','LoadExternalPunches_v1','25,122 row (2026-07-01 → 2026-08-09); status 0 = 5,120, 2 = 20,002, 1 = 0'],
  ['tblAttExternalUnAuthorizedRecords','Table','Attendance','—','—','GetUnAuthorizedRecords','8,735 row (2025-09-28 → 2026-08-09)'],
  ['tblAttendanceRecord','Table','Attendance','EmpId, ATTDate, ATTStatus, PaybleDays, TotalOverTime, AttManual ...','CompanyId','Salary','51,855 row (2026-03-01 → 2026-12-12)'],
  ['tblAttendancePunch_temp / ShiftTransferInfoDetails','Table','Legacy','—','—','বর্তমান কোডে ব্যবহার নেই','15,879,586 / 560,788 row — অন্য DB থেকে template কপি'],
  ['tbloutduty','Table','Attendance','EmpID, Date, Type, Status','—','CheckSpeacialCases','2,734 row'],
  ['Attendance_WeekendInfo','Table','Weekend','WeekendDate','CompanyId','CheckHolidayWeekend','34 row (2026-04-03 → 2026-12-25)'],
  ['tblMonthSetup','Table','Attendance/Payroll','MonthName, FromDate, ToDate, EmptypeId (EmpTypeGroup নেই)','CompanyId','salaryProcessing, monthly_setup.aspx','8 row, EmptypeId 0'],
  ['tblHolydayWork','Table','Holiday','HCode, HDate, Description, IsOpen','CompanyId','CheckHolidayWeekend','2 row'],
  ['HRD_OthersSetting','Table','Settings','MinWorking, MinOverTime, Tiffin ...','CompanyId','GetOthersSetting','1 row (0001)'],
  ['Payroll_Policies','Table','Payroll','PolicyCategory, PolicyType, PolicyJson','CompanyId','getPayrollPolicy','6 row; bonus designationIds-ভিত্তিক'],
  ['Payroll_MonthlySalarySheet','Table','Payroll','EmpId, YearMonth, ... Additional','CompanyId','saveSalary','1,340 row (2026-04 → 2026-09, 2026-11-এ 1)'],
  ['Payroll_MonthlyKPIBonus','Table','Payroll','—','—','KPI','KPI বোনাস'],
  ['HolidayAllowanceSettings / tblOvertimeConfiguration','Table','Payroll','—','CompanyId','getHollidayList, GetGrantOTCache','0 row / 4 row (অবৈধ তারিখ)'],
  ['tblLeaveConfig / Leave_LeaveApplications','Table','Leave','—','—','Leave','0 / 0 row'],
  ['Missing vs current code','—','—','tblMonthSetup.EmpTypeGroup, UserDeviceTokens, Asset/Incentive/AppAttendance টেবিল, Payroll_Advance','—','—','ISS-MF-02, ISS-MF-08'],
  ['getUserInfo, Payroll_MonthlySalary_Payslip, SaveEmployeeinfo, UpdateEmployeeInfo','Stored Procedure','—','—','—','Needs Verification','—'],
];

const workflows = [
  ['WF-MF-01','দৈনিক হাজিরা প্রসেস','HR "Process"','HR Admin','ডিভাইস/sync পাঞ্চ external টেবিলে → API process → Holiday/Weekend/Special case → পাঞ্চ → P/L/OT/Payable (5 ঘণ্টা নিয়ম) → সেভ। পাঞ্চ ঘাটতি হলে manual process (MC)।','পাঞ্চ status 1? StayTime ≥ 5h?','নেই','SignalR অগ্রগতি','tblAttendanceRecord','status 0/2 পাঞ্চ বাদ → Absent (ISS-MF-01)'],
  ['WF-MF-02','মাসিক বেতন','মাস শেষে','Payroll Admin','Month setup (ক্যালেন্ডার) → হাজিরা পূর্ণ মাস → Salary Processing (regular/compliance) → পদবিভিত্তিক বোনাস, Worker OT → Mollah পে-স্লিপ','Month setup আছে?','নেই','সতর্কবার্তা','Payroll_MonthlySalarySheet','অক্টোবর-2026 শীট লোকালে নেই (যাচাই প্রয়োজন)'],
  ['WF-MF-03','নতুন মাস সেটআপ','বছর/মাস শুরু','HR Admin','monthly_setup.aspx-এ মাস সেভ → EmpTypeGroup কলামে লেখার চেষ্টা → MF DB-তে কলাম নেই → ব্যর্থ','—','নেই','—','tblMonthSetup','ISS-MF-02'],
  ['WF-MF-04','Deploy-এর আগে প্রস্তুতি (সুপারিশ)','Deploy সিদ্ধান্ত','Dev/DBA','1) DB backup। 2) UpdateExternalPunchStatusForApproval.sql চালানো (25,122 row → status 1)। 3) MonthSetup EmpTypeGroup script। 4) একটি পুরনো তারিখ পুনঃপ্রসেস করে আগের ফলের সাথে মেলানো।','—','—','—','নিরাপদ deploy','ISS-MF-01/02'],
];

const integrations = [
  ['INT-01','ZK Biometric (ADMS push)','AdmsServer প্রজেক্ট','Device push → tblAttExternalPunchRecords (ZK_Biometric_ADMS)','4,199 row','status 0 হিসেবে সেভ — অনুমোদন না হলে গণনা হবে না','ISS-MF-01'],
  ['INT-02','ZK / iDesk sync (unauthorized punch)','Needs Verification','Sync → tblAttExternalPunchRecords (status 2, Note "Sync Unauthorized Punch")','19,683 row (IDESK360 13,866 সহ)','status 2 = "বাতিল" অর্থ বহন করে','ISS-MF-01'],
  ['INT-03','Crystal Reports (Mollah টেমপ্লেট)','All Report/Payroll/*_Mollah.rpt','Server-side রিপোর্ট','পে-স্লিপ, স্টাফ শীট','—','—'],
];

const issues = [
  ['ISS-MF-01','Critical','Attendance','External punch-এর একটিও অনুমোদিত (status 1) নয়',
   'বর্তমান API ও Web শুধু status 1/NULL পাঞ্চ গণনা করে। MF-এ 25,122 পাঞ্চের মধ্যে status 0 = 5,120 (ZK device), status 2 = 20,002 ("Sync Unauthorized Punch", ApprovedBy NULL)। কোনো তারিখ পুনঃপ্রসেস করলে MC ছাড়া সব হাজিরা Absent হবে, বেতন ও বোনাস কমে যাবে।',
   'tblAttExternalPunchRecords GROUP BY PunchSource, status, Note; '+REPO+':1011; DatabaseScripts/UpdateExternalPunchStatusForApproval.sql',
   'Deploy-এর আগে MF DB-তে UpdateExternalPunchStatusForApproval.sql চালান (block b ও c 25,122 row approve করবে); AdmsServer ও sync নতুন পাঞ্চ status 1-এ সেভ করছে কিনা যাচাই করুন।','Open'],
  ['ISS-MF-02','High','Attendance','Month setup সেভ ব্যর্থ হবে — EmpTypeGroup কলাম নেই',
   'monthly_setup.aspx.cs (commit না করা পরিবর্তন) insert/update ও edit-এ EmpTypeGroup কলাম ব্যবহার করে। MF DB-তে কলামটি নেই (migration নয়, DatabaseScript)। 2027-এর মাস তৈরি করা যাবে না; 2026-12-এর পরে বেতন প্রসেস আটকে যাবে।',
   WEB+'attendance/monthly_setup.aspx.cs:168, :230-231, :392; COL_LENGTH(tblMonthSetup, EmpTypeGroup) = NULL',
   'MF DB-তে EmpTypeGroup কলামের script চালান।','Open'],
  ['ISS-MF-03','High','Payroll','সংরক্ষিত শীটের absent কর্তন বর্তমান নীতির সাথে মেলে না',
   'বর্তমান regular নীতি: Gross ÷ DaysInMonth × A। কিন্তু সেপ্টেম্বর-2026 শীটে (2026-11-25-এ তৈরি) absent কর্তন = Basic ÷ 30 × A (যেমন Gross 8,000, Basic 4,000, 5 দিন → 667; Gross নিয়মে হতো 1,333)। হয় শীটটি compliance হিসেবে তৈরি, নয়তো পরে নীতি বদলানো হয়েছে।',
   'Payroll_MonthlySalarySheet 2026-09; Payroll_Policies; '+SAL+':1601','MF-এর আসল নিয়ম নিশ্চিত করুন; পুনঃপ্রসেসে কর্মীর বেতন বদলাতে পারে।','Needs Verification'],
  ['ISS-MF-04','Medium','Data','লোকাল কপিতে 2026-08-09-এর পরের পাঞ্চ নেই',
   'External ও unauthorized পাঞ্চ 2026-08-09-এ শেষ, কিন্তু device-ভিত্তিক P/L row ডিসেম্বর পর্যন্ত (যেমন নভেম্বরে 4,926)। পাঞ্চ ডাটা ছাঁটা হয়েছে, নাকি অন্য পথে এসেছে — জানা নেই।',
   'tblAttExternalPunchRecords MAX(PunchTime); tblAttendanceRecord মাসভিত্তিক গণনা','প্রোডাকশন DB-তে পাঞ্চের পরিমাণ যাচাই করুন।','Needs Verification'],
  ['ISS-MF-05','Medium','Leave','ছুটি মডিউল একদম ব্যবহার হয় না',
   'tblLeaveConfig ও Leave_LeaveApplications দুটোই খালি। ফলে বেতনে কোনো ছুটি গণনা নেই, এবং ছুটির দিন Absent হিসেবে কাটা যেতে পারে (বা manual দিয়ে ঠিক করা হয়)।','DB counts','MF ছুটি কোথায় রাখে নিশ্চিত করুন; দরকার হলে ছুটির ধরন কনফিগার করুন।','Needs Verification'],
  ['ISS-MF-06','Low','Data','tblOvertimeConfiguration-এ অবৈধ তারিখ',
   '4টি row-এর OvertimeDate 0001-01-01 — কোনো দিনের সাথে মিলবে না, Grant OT কাজ করবে না।','tblOvertimeConfiguration','ভুল row মুছুন বা সঠিক তারিখ দিন।','Open'],
  ['ISS-MF-07','Medium','Reports','Mollah রিপোর্ট টেমপ্লেট সব কোম্পানিতে চলে',
   'loadPaySlipNew সবসময় PaySlipBangla_RSS_New_Mollah.rpt লোড করে; স্টাফ শীট _Mollah.rpt। অন্য কোম্পানিতেও একই টেমপ্লেট।',
   WEB+'All Report/Report.aspx.cs:960, :4302','কোম্পানি অনুযায়ী টেমপ্লেট বাছাই কনফিগারযোগ্য করুন।','Needs Verification'],
  ['ISS-MF-08','Low','Data','কোম্পানির নামের বানান ভুল',
   'HRD_CompanyInfo.CompanyName = "Mollha Fasion" — রিপোর্ট হেডারে এটাই আসবে।','HRD_CompanyInfo','নাম সংশোধন করুন।','Open'],
  ['ISS-MF-09','Medium','Payroll','"Mollah Fashion" হার্ডকোডেড নিয়ম',
   'OT হার Gross × 0.5% ও 15 মিনিটের কম OT বাদ — MF-এর জন্য লেখা, কিন্তু কোডে কোনো শর্ত নেই, তাই সব কোম্পানিতে চলে। MF-এর জন্য সঠিক (শীটে যাচাইকৃত)।',
   SAL+':1379; '+REPO+':2290','Payroll_Policies-এ "OvertimeRate" নীতি করে প্রতি কোম্পানি আলাদা করুন।','Open'],
  ['ISS-MF-10','Low','Data','Template-কপির অবশিষ্ট ডাটা',
   'tblAttendancePunch_temp (15,879,586) ও ShiftTransferInfoDetails (560,788) অন্য DB থেকে কপি — অন্য প্রতিষ্ঠানের কর্মীর পাঞ্চ MF DB-তে।','DB counts','গোপনীয়তার জন্য মুছে ফেলুন।','Open'],
  ['ISS-MF-11','Medium','Payroll','অক্টোবর-2026 বেতন শীট নেই',
   'শীট আছে 2026-04 → 2026-09 এবং 2026-11-এ মাত্র 1 জন। অক্টোবরের হাজিরা (8,923 row) থাকলেও শীট নেই।','Payroll_MonthlySalarySheet GROUP BY YearMonth','প্রোডাকশনে যাচাই করুন।','Needs Verification'],
  ['ISS-MF-12','High','Security','Plain-text secret',
   'config ফাইলে sa পাসওয়ার্ড; AttendanceGeneralSettings-এ device সংযোগ তথ্য।','Web.config, appsettings.json, AttendanceGeneralSettings','Secret store বা এনক্রিপ্টেড config ব্যবহার করুন; পাসওয়ার্ড বদলান।','Open'],
];

const tests = [
  ['TC-MF-01','BL-MF-ATT-01','Regular কর্মী, শিফট 4710','process','SftId 4710, window 06:30 → 23:59'],
  ['TC-MF-02','BL-MF-ATT-02','status 2 sync পাঞ্চ, script ছাড়া','2026-07-15 পুনঃপ্রসেস','Absent; script চালানোর পর P'],
  ['TC-MF-03','BL-MF-ATT-03','In 08:06','process','L, LateTime 00:06:00'],
  ['TC-MF-04','BL-MF-ATT-04','In 08:00, Out 12:00 (4 ঘণ্টা)','process','P, PaybleDays 0 → বেতনে Absent'],
  ['TC-MF-05','BL-MF-ATT-05','In 08:00, Out 18:40','process','OT শুরু 17:00; বিরতি কাটার আগে 01:40 (মিনিট 40 ≥ 15, তাই থাকে); OverTime 00:00, বাকি OtherOverTime-এ'],
  ['TC-MF-06','BL-MF-ATT-06','2026-12-16 (IsOpen 1)','process','সরকারি ছুটি নয় — Weekend/পাঞ্চ অনুযায়ী'],
  ['TC-MF-07','BL-MF-ATT-07','Manual In/Out','manual-process','AttManual MC; পুনঃপ্রসেসে থেকে যায়'],
  ['TC-MF-08','BL-MF-PAY-01','তারিখ 2026-11-30','salary process','পিরিয়ড 2026-11-01 → 2026-11-30'],
  ['TC-MF-09','BL-MF-PAY-02','Regular, Gross 8,000, Basic 4,000, Absent 5, মাস 30 দিন','salary process','বর্তমান নীতিতে 1,333 (Gross); compliance-এ 667'],
  ['TC-MF-10','BL-MF-PAY-03','Denim Operator 1 ছুটি 0 দেরি; Denim Helper 1 ছুটি 0 দেরি','salary process','Operator 700; Helper 0'],
  ['TC-MF-11','BL-MF-PAY-04','Worker Gross 8,000, OT 30 ঘণ্টা; Staff OT 10 ঘণ্টা','salary process','Worker Rate 40, OT 1,200; Staff 0'],
  ['TC-MF-12','BL-MF-PAY-05','Cash কর্মী, NetPayable > 0','salary process','Stamp 10'],
  ['TC-MF-13','BL-MF-LV-01','ছুটির আবেদন','Leave apply','কোনো ছুটির ধরন নেই — আবেদন সম্ভব নয়'],
  ['TC-MF-14','BL-MF-RPT-01','পে-স্লিপ খোলা','রিপোর্ট','PaySlipBangla_RSS_New_Mollah.rpt'],
  ['TC-MF-15','ISS-MF-02','নতুন মাস 01-2027 সেভ','monthly_setup.aspx','Invalid column EmpTypeGroup ত্রুটি (প্রত্যাশিত ব্যর্থতা)'],
];

const impacts = [
  ['External punch status ফিল্টার','MF','Attendance, Payroll','API-01','tblAttExternalPunchRecords','—','script ছাড়া MF-এর সব পাঞ্চ হারাবে','TC-MF-02'],
  ['monthly_setup.aspx EmpTypeGroup','MF','Attendance, Payroll','—','tblMonthSetup','CFG-MF-09','মাস সেটআপ সেভ ব্যর্থ','TC-MF-15'],
  ['getOTRate / 15 মিনিট নিয়ম','সব কোম্পানি (shared)','Attendance, Payroll','API-01','Payroll_MonthlySalarySheet','CFG-MF-18','MF-এর জন্য সঠিক; কোড বদলালে MF-এর OT বদলাবে','TC-MF-05, TC-MF-11'],
  ['checkAttendanceBonus','সব কোম্পানি (shared)','Payroll','—','Payroll_Policies','CFG-MF-12','MF পদবিভিত্তিক rule-এ নির্ভরশীল','TC-MF-10'],
  ['Mollah রিপোর্ট টেমপ্লেট','সব কোম্পানি (shared)','Reports','—','—','—','টেমপ্লেট বদলালে সব কোম্পানির পে-স্লিপ বদলাবে','TC-MF-14'],
  ['HRD_OthersSetting MinWorking','MF (05:00)','Attendance, Payroll','API-01','HRD_OthersSetting','CFG-MF-03','বেতনযোগ্য দিন বদলাবে','TC-MF-04'],
];

const changeHistory = [
  ['1.0', VERIFIED, 'CW-HRMS টিম (সোর্সকোড ও ডাটাবেস বিশ্লেষণ)', 'প্রথম প্রকাশ। উৎস: CW-HRMS-24 (branch rokibul), CW-HRMS-API, cw_mollahfasion-hrms।'],
];

const openQuestions = [
  'প্রোডাকশন MF DB-তে UpdateExternalPunchStatusForApproval.sql চালানো হয়েছে কি? (ISS-MF-01)',
  'MF-এর regular absent কর্তন Gross না Basic দিয়ে হওয়া উচিত? (ISS-MF-03)',
  '2026-08-09-এর পরের পাঞ্চ কোথা থেকে এসেছে? (ISS-MF-04)',
  'MF ছুটির হিসাব কোথায় রাখে? (ISS-MF-05)',
  '2026-12-16 (বিজয় দিবস) IsOpen = 1 কি ইচ্ছাকৃত?',
  'অক্টোবর-2026 বেতন শীট কেন নেই? (ISS-MF-11)',
  'হেল্পারদের বোনাসে ছুটি 0 শর্ত (অপারেটরে 1) কি সঠিক?',
];

module.exports = { VERIFIED, company, meta, overview, companies, features, BL, configs, apis, dbObjects, workflows, integrations, issues, tests, impacts, changeHistory, openQuestions };
