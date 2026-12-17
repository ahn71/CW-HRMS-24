// CW-HRMS — Company-wise documentation data: PKG (PAIKARI GHOR)
// Source of truth for both the Excel workbook and the Word document.
// Verified on 2026-12-17 against: CW-HRMS-24 (WebForms), CW-HRMS-API (.NET 8), DB cw_hrms_paikarighor (local server "CW").

const VERIFIED = '2026-12-17';
const API = 'CW-HRMS-API/';
const WEB = 'CW-HRMS-24/';
const REPO = API + 'Implementation/Attendance/AttendaceRecordRepository.cs';
const SAL = WEB + 'classes/SalaryProcessing.cs';

const company = {
  code: 'PKG', id: '0001', name: 'PAIKARI GHOR', db: 'cw_hrms_paikarighor', server: 'CW (local)',
  machine: 'ZK (HRD_CompanyInfo.AttMachineName)', weekend: 'Friday (HRD_CompanyInfo.Weekend)',
  employees: 515,
};

const overview = [
  ['প্রজেক্টের নাম', 'CW-HRMS'],
  ['এই ডকুমেন্টের পরিধি', 'PKG (PAIKARI GHOR), DB: cw_hrms_paikarighor।'],
  ['Web UI', 'CW-HRMS-24 — ASP.NET WebForms, .NET Framework 4.8 (690টি .aspx, প্রায় 1012টি .cs)। Salary processing এখানেই হয় (classes/SalaryProcessing.cs)।'],
  ['Backend API', 'CW-HRMS-API — ASP.NET Core Web API, .NET 8, EF Core (প্রায় 1075টি .cs)। Attendance processing, Leave, KPI, Asset, Push notification এখানে।'],
  ['অন্যান্য প্রজেক্ট', 'AdmsServer (ZK ADMS push receiver), CW-HRMS-Mobile (mobile app) — শুধু উপস্থিতি নিশ্চিত, বিস্তারিত বিশ্লেষণ বাকি।'],
  ['Database', 'Microsoft SQL Server — প্রতি কোম্পানির জন্য আলাদা database (Database-per-tenant)। PKG DB-তে 252 table, 110 view, 4 stored procedure, 78 foreign key।'],
  ['Tenant নির্বাচন', 'Web.config-এর connectionString "local/local1/local2" এবং API-র appsettings.json "DefaultConnection" — কোন DB-তে চলবে তা deployment-এ ঠিক হয়। কোডে CompanyId (এখানে 0001) দিয়ে filter হয়।'],
  ['Authentication', 'API: JWT Bearer (Program.cs)। Employee-level data access: DataAccessHelper.CanAccess। Web: session + userModules/permission।'],
  ['Background jobs (API)', 'PushWorker, CheckInReminderService, AssetWarrantyAlertService (HostedService); SignalR (attendance progress / notification)।'],
  ['লোকাল DB-র অবস্থা', 'লোকাল cw_hrms_paikarighor একটি dev/test কপি বলে মনে হয়: tblAttendanceRecord-এ মাত্র 30 row (Nov-2026), Payroll_MonthlySalarySheet-এ 2 row। তাই "Usage" কলাম production দিয়ে যাচাই করা দরকার।'],
  ['যাচাইয়ের তারিখ', VERIFIED],
];

// Company register
const companies = [
  ['PKG', '0001', 'PAIKARI GHOR', 'cw_hrms_paikarighor', 'CW (local)', '515', 'ZK', 'Friday', 'বিশ্লেষিত', 'Web.config ও appsettings.json-এ বর্তমানে active'],
];

// Feature matrix — modules/menus from userModules (all IsActive=1 in PKG DB)
// [featId, module, feature, page, description, availability, usage, implType, configKey, customization, api, dbObjects]
const U_ACT = 'Active (লোকাল DB-তে data আছে)';
const U_UNV = 'Implementation Found – Usage Unverified';
const features = [
  ['F-PKG-001','Settings','Department','~/hrms/settings/departmentSetup.aspx','বিভাগ তৈরি/সম্পাদনা','Active',U_UNV,'Shared Logic','—','—','/api/Department/*','HRD_Department'],
  ['F-PKG-002','Settings','Designation','~/hrms/settings/designationSetup.aspx','পদবি','Active',U_UNV,'Shared Logic','—','—','/api/Designation/*','HRD_Designation'],
  ['F-PKG-003','Settings','Grade','~/hrms/settings/gradeSetup.aspx','গ্রেড','Active',U_UNV,'Shared Logic','—','—','/api/Grade/*','HRD_Grade'],
  ['F-PKG-004','Settings','Shift','~/hrms/settings/shiftSetup.aspx','শিফট সময়, punch window, acceptable late','Active',U_ACT,'Configuration-Based','HRD_Shift (63টি shift, CompanyId 0001)','কিছু shift-এর StartingIN ভুল (ISS-PKG-13)','/api/Shift/*','HRD_Shift'],
  ['F-PKG-005','Settings','Special Timetable / Special Break Time','~/hrd/SpecialTimeTable.aspx','নির্দিষ্ট সময়ের বিশেষ টাইমটেবিল','Active',U_UNV,'Configuration-Based','HRD_SpecialTimetable','API v1 path-এ special timetable cache commented — ব্যবহার হয় না বলে মনে হয়','—','HRD_SpecialTimetable'],
  ['F-PKG-006','Settings','Religion / District / Thana / Floor / Business / Qualification / Line-Group','~/hrms/settings/*.aspx','মাস্টার ডাটা','Active',U_UNV,'Shared Logic','—','—','/api/Group, /api/Qualification ...','বিভিন্ন HRD_* table'],
  ['F-PKG-007','Settings','Stamp Deduction','~/hrd/allowancesetup.aspx','পুরনো stamp setting (HRD_AllownceSetting)','Active','Deprecated সম্ভাব্য','Configuration-Based','HRD_AllownceSetting.StampDeduct','Salary এখন Payroll_Policies.StampDeduction ব্যবহার করে; পুরনো table শুধু dead code-এ','—','HRD_AllownceSetting'],
  ['F-PKG-008','Settings','Others Setting','~/hrms/settings/othersSetup.aspx','Tiffin, min working time, min OT, break','Active',U_ACT,'Configuration-Based','HRD_OthersSetting (CompanyId 0001)','MinWorking 05:00 — কিন্তু PKG-তে hardcode করে উপেক্ষিত (BL-PKG-ATT-07)','—','HRD_OthersSetting'],
  ['F-PKG-009','Settings','Bank Entry','~/hrms/settings/bankEntryPanelSetup.aspx','ব্যাংক তথ্য','Active',U_UNV,'Shared Logic','—','—','/api/BankInfo/*','HRD_BankInfo'],
  ['F-PKG-010','Settings','Holiday Allowance Setting','~/payroll/HolidayAllowence.aspx','কোন ছুটিতে কাজ করলে allowance','Active',U_ACT,'Configuration-Based','HolidayAllowanceSettings (Gross, Multiplier .00, HolidayId 11239)','Multiplier/SalaryType কোডে ব্যবহার হয় না (ISS-PKG-06)','—','HolidayAllowanceSettings, tblHolydayWork'],
  ['F-PKG-011','Attendance','Attendance Processing','~/attendance_default.aspx → API','দৈনিক উপস্থিতি হিসাব','Active',U_ACT,'Company-Specific Logic','AttendanceProcessUseV1=true; ShortName=PKG','PKG: minimum working time নেই (BL-PKG-ATT-07)','POST /api/Attendance/attendance/process','tblAttendanceRecord, tblAttExternalPunchRecords, HRD_Shift, AttendanceEmployeeShiftRoster'],
  ['F-PKG-012','Attendance','Manual Attendance (single / range)','attendance/attendance.aspx','হাতে In/Out দিয়ে উপস্থিতি','Active',U_UNV,'Shared Logic','—','AttManual="MC"','POST /api/Attendance/attendance/manual-process','tblAttendanceRecord'],
  ['F-PKG-013','Attendance','Manually Monthly Count','~/attendance/manual_attendance_monthly.aspx','এক কর্মীর পুরো মাসের দিনভিত্তিক In/Out','Active',U_UNV,'Shared Logic','—','AttStatus সবসময় "AC"','POST /api/Attendance/attendance/manual-process-bulk','tblAttendanceRecord'],
  ['F-PKG-014','Attendance','Month Setup','~/attendance/monthly_setup.aspx','বেতন মাস, তারিখ পরিসর, weekend — employee type অনুযায়ী','Active',U_ACT,'Configuration-Based','tblMonthSetup (EmptypeId), Attendance_WeekendInfo','Worker/Staff/Contractual/Permanent: 26–25; Backend/Management: 1–শেষ (ISS-PKG-07)','/api/AttendanceMonthSetup/*','tblMonthSetup, Attendance_WeekendInfo'],
  ['F-PKG-015','Attendance','Roster','~/personnel/roster_index.aspx','দিনভিত্তিক শিফট ও weekend','Active',U_ACT,'Configuration-Based','EmpDutyType=Roster (432 জন)','—','/api/Roster/*','AttendanceEmployeeShiftRoster (13,907 row, শেষ 2026-11-30), TblEmpWiseWeekendinfo'],
  ['F-PKG-016','Attendance','Out Duty / Special Case','~/attendance/out_duty_approval.aspx, ~/SpecialCase/SpecialCase.aspx','Home office (Type 3) = Present','Active',U_UNV,'Shared Logic','tbloutduty.Type','—','/api/SpecialCase/*','tbloutduty'],
  ['F-PKG-017','Attendance','APP Attendance Control (Geo)','~/hrms/attendance/AttendanceControlPanel/AppAttendanceControl.aspx','মোবাইল অ্যাপ punch-এর এলাকা ও অনুমোদিত user','Active',U_ACT,'Integration-Based','AttendanceGeoAreas (1), AttendanceAppUsers (1)','—','/api/AttendanceControlPanel/*','AttendanceGeoAreas, AttendanceAppUsers, AttendanceAppUserAreas'],
  ['F-PKG-018','Attendance','External Attendance Approval / Report','~/hrms/attendance/AttendanceControlPanel/ExternalAttendanceApproval.aspx','App punch অনুমোদন (status 0→1/2)','Active',U_ACT,'Manual Process','tblAttExternalPunchRecords.status','ISS-PKG-01: device punch-ও status 0-তে আটকে','/api/ExternalAttendance/*','tblAttExternalPunchRecords'],
  ['F-PKG-019','Attendance','Biometric (ZK ADMS) punch','AdmsServer → DB','ZK device থেকে push হয়ে punch সংরক্ষণ','Active',U_ACT,'Integration-Based','PunchSource=ZK_Biometric_ADMS','—','POST /api/Attendance/attendace/biometric/create (Needs Verification)','tblAttExternalPunchRecords'],
  ['F-PKG-020','Attendance','iDesk360 login/logout','API → admin.idesk360.com','iDesk360 session থেকে উপস্থিতি ও OT','Active','Active (104 জন PunchSource=Idesk360)','Integration-Based','Personnel_EmployeeInfo.PunchSource','API key সোর্সকোডে hardcoded (ISS-PKG-08)','—','Personnel_EmployeeInfo'],
  ['F-PKG-021','Attendance','Pendulum login/logout','API → Pendulum','Pendulum LOGIN/LOGOUT event থেকে উপস্থিতি ও OT','Active','Active (170 জন PunchSource=Pendulum)','Integration-Based','Personnel_EmployeeInfo.PunchSource','—','—','Personnel_EmployeeInfo'],
  ['F-PKG-022','Personnel','Employees / Letters / Letter Template','~/personnel/employee_index.aspx, ~/hrms/settings/reportGenerate.aspx','কর্মী তথ্য, চিঠি','Active',U_ACT,'Shared Logic','—','—','/api/Employee/employees, /employees/create','Personnel_EmployeeInfo, Personnel_EmpCurrentStatus'],
  ['F-PKG-023','Leave','Leave Configuration','~/hrms/Leave/leaveConfiguration.aspx','ছুটির ধরন ও দিন','Active',U_ACT,'Configuration-Based','tblLeaveConfig: CL 6, SL 6','শুধু 2 ধরনের ছুটি কনফিগার','/api/LeaveConfiguration/*','tblLeaveConfig'],
  ['F-PKG-024','Leave','Leave Application & Approval','~/hrms/Leave/leaveApprove.aspx','আবেদন → অনুমোদন','Active',U_ACT,'Shared Logic','IsLeaveAuthority (NULL)','—','/api/Leave/*','Leave_LeaveApplications, Leave_LeaveApplicationDetails'],
  ['F-PKG-025','Leave','Holiday Setting','~/hrms/leave/HolyDaySetup.aspx','সরকারি/উৎসব ছুটি','Active',U_ACT,'Configuration-Based','tblHolydayWork (IsOpen)','—','—','tblHolydayWork'],
  ['F-PKG-026','Leave','Short Leave / Approval','~/leave/short_leave.aspx','স্বল্প ছুটি','Active',U_UNV,'Shared Logic','—','—','—','Needs Verification'],
  ['F-PKG-027','Leave','Earn Leave','hrms/Leave/EarnLeaveProcessing.aspx','অর্জিত ছুটি','Active (মেনুতে নেই)',U_UNV,'Configuration-Based','Earnleave_Setting: 18 দিনে 1, Basic, 50%','—','—','Earnleave_Setting'],
  ['F-PKG-028','Payroll','Salary Set / Allowance','~/hrms/payroll/salary-entry.aspx','কর্মীর বেতন কাঠামো','Active',U_UNV,'Configuration-Based','Payroll_AllowanceCalculationSetting (PKG-তে খালি)','—','—','Personnel_EmpCurrentStatus'],
  ['F-PKG-029','Payroll','Salary Processing (regular / compliance / separation)','~/payroll/salary/salary_processing.aspx','মাসিক বেতন শীট','Active',U_ACT,'Configuration-Based','Payroll_Policies (CompanyId 0001)','Worker OT rate hardcoded (ISS-PKG-05)','— (WebForms সরাসরি SQL)','Payroll_MonthlySalarySheet, v_tblAttendanceRecord, Payroll_Policies'],
  ['F-PKG-030','Payroll','Promotions / Increment','~/hrms/payroll/common-increment.aspx','পদোন্নতি/বেতন বৃদ্ধি','Active',U_UNV,'Shared Logic','—','—','/api/Salary/employeInfos/salaryIncrement/, /api/Promotion/*','—'],
  ['F-PKG-031','Payroll','KPI Configuration','~/hrms/payroll/KPIConfiguration.aspx','KPI স্কোর ও বোনাস','Active',U_UNV,'Configuration-Based','—','Salary-র Additional JSON-এ KPI','/api/KPI/*','KPI tables'],
  ['F-PKG-032','Payroll','Incentive Entry','~/hrms/payroll/IncentiveEntry.aspx','ইনসেনটিভ','Active',U_UNV,'Shared Logic','—','—','/api/Incentive/*','Payroll_Incentive'],
  ['F-PKG-033','Payroll','Advance / Monthly Installment','~/payroll/advance/advance_entry.aspx','অগ্রিম ও কিস্তি কর্তন','Active',U_UNV,'Shared Logic','—','—','/api/Advance/*','Payroll_LoanMonthlySetup'],
  ['F-PKG-034','Payroll','Provident Fund','~/pf/pf_settings.aspx','PF হিসাব, বিনিয়োগ, উত্তোলন','Active',U_UNV,'Configuration-Based','PF_CalculationSetting: 8% / 8%, সুদ 0','—','/api/PFPolicy, /api/PFTransaction ...','PF_* tables'],
  ['F-PKG-035','Payroll','Bonus','~/payroll/bonus_index.aspx','উৎসব বোনাস','Active',U_UNV,'Configuration-Based','—','—','/api/Bonus*','Payroll_YearlyBonus*'],
  ['F-PKG-036','Payroll','VAT / Tax','~/vat_tax/vat_tax_index.aspx','আয়কর','Active',U_UNV,'Configuration-Based','—','—','—','VatTax tables'],
  ['F-PKG-037','Access Control','User Roles / User / Leave & Out-Duty Authority','~/hrms/userRoles.aspx','ভূমিকা ও অনুমতি','Active',U_ACT,'Shared Logic','userModules, UserPermissions','—','/api/User/*, /api/UserRoles/*','userModules, user tables'],
  ['F-PKG-038','Asset','Asset (14টি মেনু: List, Assignment, Service, Gate Pass ...)','~/hrms/asset/*.aspx','সম্পদ ব্যবস্থাপনা ও গেট পাস','Active',U_UNV,'Shared Logic','—','—','/api/Asset*, /api/GatePass/*','AssetItems, Assets, Suppliers, ServiceCenters'],
  ['F-PKG-039','Notifications','Push notification','API HostedService','মোবাইলে push','Not Available (PKG)','—','Integration-Based','UserDeviceTokens','PKG DB-তে UserDeviceTokens table নেই (ISS-PKG-09)','/api/Notification/*','UserDeviceTokens'],
];

// Business logic register
// [id, module, feature, name, purpose, trigger, inputs, steps, formula, output, validation, exceptions, fallback, config, tables, sp, api, controller, service, repo, method, file, tests, status]
const BL = [
  ['BL-PKG-ATT-01','Attendance','Attendance Processing','প্রসেসিং path নির্বাচন',
   'কোন কোড দিয়ে দৈনিক উপস্থিতি হিসাব হবে তা ঠিক করা',
   'Web-এ Attendance → Process বাটন (attendance_default.aspx) → API কল',
   'CompanyId, FromDate, ToDate, EmpIds',
   '1) Controller প্রতিটি তারিখে লুপ করে। 2) appsettings "AttendanceProcessUseV1" true হলে CreateAttendanceRecord_v1, না হলে CreateAttendanceRecord। 3) iDesk360 agent list আগে থেকে লোড হয়।',
   '—','tblAttendanceRecord-এ প্রতি কর্মী/দিনে একটি row',
   'Employee access: DataAccessHelper.CanAccess (manual path-এ নিশ্চিত)','Exception হলে throw — পুরো দিনের প্রসেস ব্যর্থ','—',
   'AttendanceProcessUseV1 = true (appsettings.json)','tblAttendanceRecord','—','POST /api/Attendance/attendance/process','AttendanceController','UnitOfWork.AttendanceRecords','AttendaceRecordRepository','attendanceProcess → CreateAttendanceRecord_v1',
   API+'Controllers/Attendance/AttendanceController.cs (~line 643); '+REPO+':519','TC-PKG-01','Verified (code)'],
  ['BL-PKG-ATT-02','Attendance','Attendance Processing','কর্মী নির্বাচন ও শিফট নির্ধারণ',
   'কোন কর্মীর উপস্থিতি হিসাব হবে এবং কোন শিফট প্রযোজ্য',
   'প্রতিটি প্রসেসিং দিন',
   'CompanyId, তারিখ',
   '1) Active current status, EmpStatus 1/8 অথবা separation effective date ≥ তারিখ। 2) EmpProximityNo খালি নয়, যোগদান ≤ তারিখ। 3) EmpDutyType=Regular → Personnel_EmpCurrentStatus.SftId; Roster → AttendanceEmployeeShiftRoster (ঐ দিনের SftId)। 4) একই কর্মী একাধিকবার এলে প্রথমটি রাখা হয়।',
   '—','কর্মী তালিকা + SftId',
   'রোস্টার না থাকলে SftId null → "Roster Missing" লগ, কোনো attendance row তৈরি হয় না','—','—',
   'Personnel_EmpCurrentStatus.EmpDutyType (PKG: Roster 432, Regular 83)','Personnel_EmployeeInfo, Personnel_EmpCurrentStatus, AttendanceEmployeeShiftRoster, tblAttendance_NotCountableLogRecord','—','(internal)','—','—','AttendaceRecordRepository','getEmployeInfo, GetRosterInfoAsync',
   REPO+':1402, :1659','TC-PKG-02','Verified (code + DB)'],
  ['BL-PKG-ATT-03','Attendance','Attendance Processing','দিনের অবস্থা নির্ধারণের ক্রম (precedence)',
   'Leave/Holiday/Weekend/Present/Absent কোনটা আগে প্রযোজ্য',
   'প্রতিটি কর্মী/দিন',
   'Leave, Special case, Holiday, Weekend, Punch',
   'ডিফল্ট "A/Absent"। তারপর: 1) পূর্ণদিন অনুমোদিত ছুটি (TotalLeaveDays ≠ 0.5) → "Lv" + ছুটির নাম (punch দেখা হয় না)। 2) Special case Type 3 (Home Office) → P, Payable 1। 3) Holiday (tblHolydayWork, IsOpen false/null) → H। 4) Weekend → W। 5) Punch থাকলে BL-PKG-ATT-05/06 অনুযায়ী P/L/OT। অর্ধদিন ছুটি (0.5) → "LV", isHalfday=true, punch তবুও হিসাব হয়।',
   '—','AttStatus: A / P / L / Lv / LV / W / H',
   '—','—','Absent',
   'tblHolydayWork, Attendance_WeekendInfo, tbloutduty','Leave_LeaveApplications, tblLeaveConfig, tbloutduty, tblHolydayWork','—','—','—','—','AttendaceRecordRepository','CreateAttendanceRecord(_v1), CheckHolidayWeekend, _CheckLeaveDays, CheckSpeacialCases',
   REPO+':82-457, :1585','TC-PKG-03','Verified (code)'],
  ['BL-PKG-ATT-04','Attendance','Weekend','Weekend নির্ধারণ',
   'কর্মীর সাপ্তাহিক ছুটি বের করা',
   'Holiday না হলে প্রতিটি দিন',
   'WeekendType, Weekend (দিনের নাম), Month setup',
   'WeekendType=Roster → ঐ তারিখে TblEmpWiseWeekendinfo-তে কর্মী থাকলে W। WeekendType=Regular → (ক) Personnel_EmployeeInfo.Weekend-এ দিনের নাম থাকলে সেদিন W (যোগদানের দিন হলে W নয়, AttStatusComplance=1); (খ) খালি হলে Month setup-এর employee type অনুযায়ী Attendance_WeekendInfo; (গ) তাও না থাকলে কোম্পানি-ব্যাপী Attendance_WeekendInfo।',
   '—','IsWeekend true/false',
   '—','Exception হলে খালি dictionary → weekend নয়','কোম্পানি weekend',
   'PKG: WeekendType Roster 514 জন, Regular 1 জন (Tuesday); HRD_CompanyInfo.Weekend=Friday','TblEmpWiseWeekendinfo, tblMonthSetup, Attendance_WeekendInfo','—','—','—','—','AttendaceRecordRepository','GetRosterWeekendStatuses, GetWeekendByEmpType, ResolveRegularWeekend',
   REPO+':1938, :2995, :3030','TC-PKG-04','Verified (code + DB)'],
  ['BL-PKG-ATT-05','Attendance','Punch','Punch উৎস ও First/Last punch',
   'কোন উৎস থেকে punch নেওয়া হবে',
   'Leave/Home-office না হলে',
   'Personnel_EmployeeInfo.PunchSource, shift punch window',
   'Punch window = StartingIN থেকে EndingOUT (StartingIN > EndingOUT হলে পরের দিন)। PunchSource: (ক) "Idesk360" → iDesk360 session API; (খ) "Pendulum" → Pendulum LOGIN/LOGOUT; (গ) অন্য/খালি → getPunch() (বর্তমানে সবসময় খালি) + tblAttExternalPunchRecords (status 1 বা NULL)। ডুপ্লিকেট (CardNo+PunchTime) বাদ। প্রথম punch = In, শেষ punch = Out।',
   'In = first, Out = last','InTime, OutTime',
   'শুধু অনুমোদিত external punch (status 1/NULL)','iDesk/Pendulum error → NotCountable লগে কারণ, দিন Absent থেকে যায়','Punch না থাকলে Absent/W/H',
   'PunchSource (PKG: Idesk360 104, Pendulum 170, খালি 233, NULL 8)','tblAttExternalPunchRecords, Personnel_EmployeeInfo','—','—','—','—','AttendaceRecordRepository','getPunch, LoadExternalPunches_v1, GetExternalPunch_v1, _getIdeskPunch_v1, GetPendulumPunch_v1',
   REPO+':2078, :1001, :1027, :3564, :3961','TC-PKG-05','Verified (code) — ISS-PKG-01/02/12 দেখুন'],
  ['BL-PKG-ATT-06','Attendance','Late','Present/Late নির্ধারণ',
   'দেরিতে আসা চিহ্নিত করা',
   'Punch আছে এবং অবস্থা "A"',
   'InTime, SftStartTime, SftAcceptableLate (মিনিট)',
   'InTime ≤ SftStart + AcceptableLate → P। না হলে L এবং LateTime = InTime − SftStart। (W/H/Lv দিনে P/L বসে না।)',
   'LateTime = InTime − ShiftStart','P / L, LateTime',
   '—','—','—',
   'HRD_Shift.SftAcceptableLate — PKG-তে বেশিরভাগ shift 1 মিনিট; 3706, 3773-3781 = 30; 3707 = 10','HRD_Shift','—','—','—','—','AttendaceRecordRepository','attendanceRecord, attendanceRecord_idesk',
   REPO+':2179, :2349','TC-PKG-06','Verified (code + DB)'],
  ['BL-PKG-ATT-07','Attendance','Payable Day','PKG: Minimum working time নেই (Company-Specific)',
   'PKG-তে কম সময় থাকলেও বা একটি punch হলেও পূর্ণ দিন বেতনযোগ্য',
   'AttStatus P বা L',
   'CompanyId → HRD_CompanyInfo.ShortName',
   '1) সাধারণ নিয়ম: StayTime ≥ MinWorkingTime (HRD_OthersSetting, PKG = 05:00) হলে PaybleDays=1। 2) তারপর HasNoMinWorkingTime(companyId) — ShortName "PKG" হলে P/L দিনে PaybleDays=1 (30 মিনিট cache)। 3) W হলে PaybleDays=0।',
   'PKG: Payable = (P or L) ? 1 : (W ? 0 : StayTime ≥ 5h)','PaybleDays',
   '—','DB error হলে false','সাধারণ নিয়ম',
   'HRD_CompanyInfo.ShortName = "PKG" (hardcoded string)','HRD_CompanyInfo, tblAttendanceRecord','—','—','—','—','AttendaceRecordRepository (+ WebForms AttendanceProcessing)','HasNoMinWorkingTime',
   REPO+':69, :2306-2314, :2402-2410; '+WEB+'classes/AttendanceProcessing.cs:21','TC-PKG-07','Verified (code) — uncommitted পরিবর্তন (git diff)'],
  ['BL-PKG-ATT-08','Attendance','Overtime','Overtime — Biometric/External punch',
   'অতিরিক্ত কাজের সময় হিসাব',
   'Out > In',
   'In, Out, ShiftStart, ShiftEnd, MinOverTime',
   'W/H দিনে: OT = Out − ShiftStart (break বাদ)। P/L দিনে: StayTime > 9 ঘণ্টা হলেই — OT শুরু = ShiftEnd; কিন্তু In > ShiftStart (দেরি) হলে OT শুরু = In + 9h; OT = Out − OT শুরু (break বাদ, NetOverTimeAfterDeductedBreaks)। তারপর মিনিট < 15 হলে ঘণ্টায় নামিয়ে আনা। OT > MinOverTime হলে OverTime = MinOverTime, OtherOverTime = বাকি; অন্যথায় OverTime = MinOverTime (!)। TotalOverTime = মোট।',
   'TotalOT = Out − max(ShiftEnd, In+9h) − breaks; minute<15 → floor hour','OverTime, OtherOverTime, TotalOverTime',
   '—','—','—',
   'HRD_OthersSetting.MinOverTime (PKG 02:00), BreakBeforeStartOTAsMin 30','HRD_OthersSetting','—','—','—','—','AttendaceRecordRepository','attendanceRecord, NetOverTimeAfterDeductedBreaks',
   REPO+':2211-2303, :2422','TC-PKG-08','Verified (code) — ISS-PKG-03/04'],
  ['BL-PKG-ATT-09','Attendance','Overtime','Overtime — iDesk360 / Pendulum',
   'Login session ভিত্তিক OT',
   'PunchSource Idesk360/Pendulum',
   'Session list, break list, shift',
   'iDesk360: StayTime = সব session-এর যোগফল; OT = ShiftEnd-এর পরের session সময় − ShiftEnd-এর পরের break। Pendulum: shift window-এর মধ্যে শুরু হওয়া LOGIN→LOGOUT জোড়ার যোগফল = working time; OT = ShiftEnd-এর পরের অংশ। W/H দিনে পুরো StayTime OT। LOGOUT না থাকলে Out = In। তারপর একই 15-মিনিট নিয়ম ও MinOverTime split।',
   'OT = Σ overlap(session, [ShiftEnd, ∞)) − Σ overlap(break, [ShiftEnd, ∞))','StayTime, OT',
   '—','API error → NotCountable লগ','—',
   'PunchSource','—','—','—','—','—','AttendaceRecordRepository','CalculateIdeskStayAndOverTime, CalculatePendulumAttendance_v1, attendanceRecord_idesk',
   REPO+':3614, :4039, :2349','TC-PKG-09','Verified (code)'],
  ['BL-PKG-ATT-10','Attendance','Night Allowance','নাইট অ্যালাউন্স গণনা',
   'রাতের শিফটের দিন গণনা',
   'Punch আছে',
   'In, Out',
   'In 21:30–23:00 (একই দিন) এবং Out পরের দিন 06:00–07:00 হলে NightAllowCount = 1। (rosterInfo.IsNight ভিত্তিক পুরনো নিয়ম 28-01-2026 থেকে বন্ধ।)',
   '—','NightAllowCount',
   '—','—','0',
   'Hardcoded সময় (কোনো setting নেই)','tblAttendanceRecord','—','—','—','—','AttendaceRecordRepository','IsEligibleForNight',
   REPO+':3117','TC-PKG-10','Verified (code)'],
  ['BL-PKG-ATT-11','Attendance','Manual Attendance','হাতে উপস্থিতি',
   'Device ছাড়া In/Out দেওয়া',
   'manual-process / manual-process-bulk',
   'EmpIds, From/To, Inpunch, Outpunch, AttStatus',
   'AttManual = "MC"। AttStatus ≠ A এবং In/Out দুটোই থাকলে সেগুলোই punch; Out < In হলে Out পরের দিন। AttStatus = A হলে Absent। Bulk: প্রতিদিন আলাদা, In/Out দুটো দিতে হবে বা দুটোই খালি, সর্বোচ্চ 31 দিন, ডুপ্লিকেট তারিখ নয়; ব্যর্থ দিনগুলো 207 response-এ ফেরত।',
   '—','tblAttendanceRecord (MC)',
   'Bulk: 1–31 দিন, In/Out জোড়া, সময় < 24h; access check (403)','Bulk-এ দিনভিত্তিক try/catch','—',
   '—','tblAttendanceRecord','—','POST /api/Attendance/attendance/manual-process, /manual-process-bulk','AttendanceController','—','AttendaceRecordRepository','manualAttendanceProcess, manualAttendanceProcessBulk',
   API+'Controllers/Attendance/AttendanceController.cs:718, :755','TC-PKG-11','Verified (code)'],
  ['BL-PKG-ATT-12','Attendance','External Punch Approval','External punch অনুমোদন',
   'App/External punch যাচাই করে গণনায় নেওয়া',
   'External Attendance Approval পেজ',
   'tblAttExternalPunchRecords.status',
   'status: 0 = pending, 1 = approved, 2 = rejected, 3 = deleted। Attendance processing শুধু 1 (এবং পুরনো NULL) গণনা করে।',
   '—','গণনাযোগ্য punch',
   '—','—','—',
   '—','tblAttExternalPunchRecords','—','/api/ExternalAttendance/*','ExternalAttendanceController','—','—','LoadExternalPunches_v1, externalPunchRecord',
   REPO+':1001, :3342; '+WEB+'DatabaseScripts/UpdateExternalPunchStatusForApproval.sql','TC-PKG-12','Verified (code + DB) — ISS-PKG-01'],
  ['BL-PKG-PAY-01','Payroll','Salary Processing','বেতন মাস ও তারিখ পরিসর',
   'কোন তারিখ থেকে কোন তারিখের বেতন',
   'Salary Processing পেজ',
   'CompanyId, Selected date, EmpTypeIds, generateFor (regular/compliance), separation',
   'Regular: নির্বাচিত তারিখ = ToDate; যে Month setup ঐ তারিখ ধরে তার FromDate। Employee type-ভিত্তিক month setup আগে, না থাকলে EmpTypeId খালি/0 সাধারণ setup। একই বেতন মাসের পুরনো শীট মুছে নতুন। নতুন যোগদানকারীর FromDate = যোগদান। Separation: effective date = ToDate।',
   '—','Payroll_MonthlySalarySheet',
   'Month setup না থাকলে বার্তা; type-এর setup না থাকলে সেই type বাদ + warning','Exception message ফেরত','—',
   'tblMonthSetup (PKG: Worker/Staff/Contractual/Permanent 26→25, Backend/Management 1→শেষ)','tblMonthSetup, Payroll_MonthlySalarySheet','—','— (WebForms)','salary_processing.aspx.cs','SalaryProcessing','—','salaryProcessing',
   SAL+':44','TC-PKG-13','Verified (code + DB)'],
  ['BL-PKG-PAY-02','Payroll','Salary Processing','উপস্থিতি সারাংশ ও Payable days',
   'বেতনের জন্য দিন গণনা',
   'প্রতি কর্মী',
   'v_tblAttendanceRecord',
   'Present = P/L এবং PaybleDays=1; Late = L এবং Payable; Absent = A + LWP + (P/L কিন্তু PaybleDays=0); CL/SL/EL/ML/LWP নাম অনুযায়ী। W ও H আলাদা গণনা। PayableDays = CL + EL + SL + Present + W + H। পিরিয়ড < DaysInMonth হলে NetGross = Gross ÷ DaysInMonth × দিন। যেসব দিনে attendance row নেই সেগুলো Absent ধরা হয় না (warning)।',
   'PayableDays = CL+EL+SL+P+W+H','PresentDay, AbsentDay, PayableDays, EmpNetGross',
   '—','—','—',
   '—','v_tblAttendanceRecord','—','—','—','SalaryProcessing','—','getAttendanceStatus, getPayableDaysCalculation',
   SAL+':737, :763','TC-PKG-14','Verified (code)'],
  ['BL-PKG-PAY-03','Payroll','Deduction','Absent deduction',
   'অনুপস্থিতির জন্য কর্তন',
   'AbsentDay > 0',
   'Payroll_Policies.AbsentDeduction',
   'PKG নিয়ম: Absent ≤ 9 → Basic ÷ 30 × Absent; Absent > 9 → Gross ÷ DaysInMonth × Absent। (regular ও compliance একই)',
   '≤9: Basic/30×A; >9: Gross/DaysInMonth×A','AbsentDeduction',
   '—','JSON ভুল হলে exception → পুরো processing বার্তা','0',
   'Payroll_Policies (0001, AbsentDeduction)','Payroll_Policies','—','—','—','SalaryProcessing','—','getAbsentDeduction',
   SAL+':1601','TC-PKG-15','Verified (code + DB)'],
  ['BL-PKG-PAY-04','Payroll','Deduction','Late deduction',
   'দেরির জন্য কর্তন',
   'hasLateDeduction টিক',
   'Payroll_Policies.LateDeduction',
   'PKG: প্রতি 3 Late দিনে 1 দিনের Basic কাটা। কর্তন = Basic ÷ 30 × (floor(Late ÷ 3) × 1)।',
   'Basic/30 × floor(L/3)','LateFine',
   '—','—','0',
   'Payroll_Policies (LateDeduction: 3, 1, Basic)','Payroll_Policies','—','—','—','SalaryProcessing','—','getLateFine',
   SAL+':875','TC-PKG-16','Verified (code + DB)'],
  ['BL-PKG-PAY-05','Payroll','Attendance Bonus','হাজিরা বোনাস',
   'নিয়মিত উপস্থিতির পুরস্কার',
   'প্রতি কর্মী',
   'Payroll_Policies.AttendanceBonus',
   'শর্ত: (W/H দিন + Payable P/L দিন + LV দিন) = DaysInMonth, এবং AbsentDay = LWP (প্রকৃত absent নেই)। তারপর PKG নিয়ম ক্রমানুসারে: মোট ছুটি ≤ 1 ও Late 0 → 500 টাকা; মোট ছুটি ≤ 2 ও Late 0 → 300 টাকা; না হলে 0।',
   '—','AttendanceBonus',
   '—','যেকোনো error → 0 (processing চলবে)','0',
   'Payroll_Policies (AttendanceBonus)','Payroll_Policies, v_tblAttendanceRecord','—','—','—','SalaryProcessing','—','checkAttendanceBonus, HasCompleteDutyDays',
   SAL+':1087, :1730','TC-PKG-17','Verified (code + DB)'],
  ['BL-PKG-PAY-06','Payroll','Overtime Pay','Worker overtime পেমেন্ট',
   'OT টাকা',
   'EmpTypeId = 1 (Worker)',
   'Gross, TotalOverTime',
   'OT Rate = Gross × 0.5% (প্রতি ঘণ্টা, hardcoded, কোনো কোম্পানি শর্ত ছাড়া)। OT ঘণ্টা = পিরিয়ডের TotalOverTime যোগফল (IsOverTime=1 ও IsActive=1 কর্মী)। টাকা = Rate × ঘণ্টা + Rate/60 × মিনিট + Rate/3600 × সেকেন্ড (round)। অন্য employee type-এর OT টাকা হয় না।',
   'OTAmount = Gross×0.005×OT_hours','OverTimeAmount, TotalOTAmount',
   '—','—','0',
   'Hardcoded 0.005; শুধু EmpTypeId "1"','v_tblAttendanceRecord','—','—','—','SalaryProcessing','—','getOverTime, getOTRate, getOTAmout',
   SAL+':367, :1376-1420','TC-PKG-18','Verified (code) — ISS-PKG-05'],
  ['BL-PKG-PAY-07','Payroll','Night Bill','নাইট বিল',
   'রাতের শিফটের ভাতা',
   'প্রতি কর্মী',
   'NightAllowCount যোগফল, Payroll_Policies.NightAllowance',
   'নাইট বিল = দিন × হার। PKG হার: Worker (1) 10, Staff (2) 10, Contractual (3) 15 টাকা; Backend/Permanent/Management-এর নিয়ম নেই → 0। Compliance শীটে DsgId "0005" হলে 0 (hardcoded)।',
   'NightBill = NightDays × rate(EmpType)','NightbilAmount',
   '—','—','0',
   'Payroll_Policies (NightAllowance)','Payroll_Policies','—','—','—','SalaryProcessing','—','CalculatedNightBill',
   SAL+':1713, :392','TC-PKG-19','Verified (code + DB)'],
  ['BL-PKG-PAY-08','Payroll','Holiday Allowance','ছুটির দিনে কাজের ভাতা',
   'ছুটির দিনে কাজ করলে অতিরিক্ত টাকা',
   'HolidayCount = 1 এমন দিন',
   'HolidayAllowanceSettings + tblHolydayWork, Gross',
   'শুধু HolidayAllowanceSettings-এ active থাকা ছুটি গণনায়। HolidayType "EID" → Gross ÷ 26 × 2 (Worker/Staff-এর food 170 হিসাব হয় কিন্তু যোগ হয় না)। অন্য → Worker: Gross ÷ 26; অন্যরা: Gross ÷ DaysInMonth। Multiplier/SalaryType কলাম ব্যবহার হয় না।',
   'EID: Gross/26×2; Other: Worker Gross/26, else Gross/DaysInMonth','HoliDayBillAmount, HolidayWorkingDays',
   '—','—','0',
   'HolidayAllowanceSettings (PKG: Gross, Multiplier .00, General, HolidayId 11239)','HolidayAllowanceSettings, tblHolydayWork, tblAttendanceRecord','—','—','—','SalaryProcessing','—','CalculateHolidayAllowance, getHollidayList',
   SAL+':1910, :1923','TC-PKG-20','Verified (code) — ISS-PKG-06; NetPayable-এ যোগ হয় কিনা Needs Verification'],
  ['BL-PKG-PAY-09','Payroll','Net Pay','নিট বেতন ও স্ট্যাম্প',
   'চূড়ান্ত প্রদেয়',
   'প্রতি কর্মী',
   'সব উপাদান',
   'মোট কর্তন = LateFine + Absent + Advance + PF + Tax + OthersDeduction (punishment)। Payable = round(NetGross − মোট কর্তন)। NetPayable = Payable + AttendanceBonus + OverTimeAmount + OthersPay + NightBill। NetPayable > 0 হলে Stamp কাটা, না হলে Stamp 0। PKG Stamp: PaymentMethod 0 → 10 টাকা, 1/2 → 0।',
   'Net = round(NetGross − Ded) + Bonus + OT + OthersPay + NightBill − Stamp','Payable, NetPayable, TotalSalary',
   '—','—','—',
   'Payroll_Policies (StampDeduction)','Payroll_MonthlySalarySheet','—','—','—','SalaryProcessing','—','getNetPayableCalculation, getStampDeduction',
   SAL+':907, :1320','TC-PKG-21','Verified (code + DB); PaymentMethod 0/1/2-এর অর্থ Needs Verification'],
  ['BL-PKG-PAY-10','Payroll','Provident Fund','PF কর্তন',
   'কর্মীর PF অংশ',
   'hasPF টিক',
   'PfMember, PfDate, PFAmount',
   'PfMember = True এবং PfDate ≤ ToDate হলে কর্মীর রেকর্ডের PFAmount (round) কাটা; savePFRecord বেতন মাসে সংরক্ষণ।',
   '—','ProvidentFund',
   '—','—','0',
   'PF_CalculationSetting: Emp 8%, Employer 8%, সুদ 0','PF_*','—','—','—','SalaryProcessing','—','getPF, savePFRecord',
   SAL+':1347, :1474','TC-PKG-22','Verified (code + DB)'],
  ['BL-PKG-LV-01','Leave','Leave Configuration','PKG ছুটির ধরন',
   'বাৎসরিক ছুটি',
   '—',
   'tblLeaveConfig',
   'Casual Leave 6 দিন (CL), Sick Leave 6 দিন (SL); IsDeductionAllowed = 0। Earn Leave: 2019-01-01 থেকে, P/L-এর প্রতি 18 দিনে 1 দিন, পেমেন্ট Basic-এ, 50% উত্তোলনযোগ্য। Absent notification: 10 দিনে A/W/H হলে নোটিফিকেশন।',
   'EL = (P+L দিন) ÷ 18','ছুটির ব্যালেন্স',
   'LeaveEntryValidateDays, MinimumCompletedDaysForLv PKG-তে NULL','—','—',
   'tblLeaveConfig, Earnleave_Setting, AttAbsentNotificationSetting','tblLeaveConfig, Earnleave_Setting, AttAbsentNotificationSetting','—','/api/LeaveConfiguration/*, /api/Leave/*','LeaveConfigurationController, LeaveController','—','LeaveRepository','—',
   API+'Implementation/Leave/*','TC-PKG-23','Verified (DB) — leave balance কোড বিস্তারিত Needs Verification'],
];

// Configuration matrix
// [id, name, current, default, stored, readBy, controls, ifChanged, type]
const configs = [
  ['CFG-PKG-01','ShortName','PKG','—','HRD_CompanyInfo.ShortName','AttendaceRecordRepository.HasNoMinWorkingTime; WebForms AttendanceProcessing.HasNoMinWorkingTime','PKG-only "minimum working time নেই" নিয়ম','ShortName বদলালে PKG-তে আবার 5 ঘণ্টার নিয়ম চালু হবে (30 মিনিট cache-এর পরে)','Hardcoded company check'],
  ['CFG-PKG-02','AttendanceProcessUseV1','true','false','CW-HRMS-API/appsettings.json','IsAttendanceProcessV1Enabled','Normal process কোন method-এ যাবে','false করলে পুরনো CreateAttendanceRecord (ধীর, external punch ক্রম আলাদা)','Configuration (deployment-wide)'],
  ['CFG-PKG-03','AttMachineName','ZK','—','HRD_CompanyInfo.AttMachineName','getDeviceName → getPunch','Device থেকে সরাসরি punch পড়া','এখন কোনো প্রভাব নেই — getPunch সবসময় খালি (ISS-PKG-02)','Configuration (inactive)'],
  ['CFG-PKG-04','MinWorkingHour/Min','05:00','—','HRD_OthersSetting (0001)','GetOthersSetting [3]','Payable day (PKG-তে P/L-এ প্রযোজ্য নয়), H দিনে payable','PKG-তে শুধু H দিনের payable-এ প্রভাব','Configuration'],
  ['CFG-PKG-05','MinOverTimeHour/Min','02:00','—','HRD_OthersSetting (0001)','GetOthersSetting [5]','OverTime/OtherOverTime ভাগ','ISS-PKG-03 এর কারণে কম OT-ও 2:00 দেখাবে','Configuration'],
  ['CFG-PKG-06','WorkerTiffin / StaffTiffin','09:45 / 09:45; টাকা 20 / 0','—','HRD_OthersSetting','GetOthersSetting [0],[1]','Tiffin (API-তে লোড হয়, গণনায় ব্যবহার Needs Verification)','Needs Verification','Configuration'],
  ['CFG-PKG-07','BreakBeforeStartOTAsMin','30','—','HRD_OthersSetting','NetOverTimeAfterDeductedBreaks (Needs Verification)','OT শুরুর আগে break','OT কমবেশি','Configuration'],
  ['CFG-PKG-08','PunchSource (per employee)','Idesk360 104, Pendulum 170, খালি 233, NULL 8','খালি','Personnel_EmployeeInfo.PunchSource','CreateAttendanceRecord(_v1)','Punch কোথা থেকে আসবে','ভুল source → কর্মী Absent','Configuration (per employee)'],
  ['CFG-PKG-09','EmpDutyType','Roster 432, Regular 83','—','Personnel_EmpCurrentStatus','getEmployeInfo','শিফট কোথা থেকে (Roster table বনাম স্থির SftId)','Roster-এ গেলে প্রতিদিন রোস্টার না থাকলে Roster Missing','Configuration (per employee)'],
  ['CFG-PKG-10','WeekendType / Weekend','Roster 514, Regular 1 (Tuesday)','—','Personnel_EmployeeInfo','CreateAttendanceRecord','Weekend নির্ধারণ','—','Configuration (per employee)'],
  ['CFG-PKG-11','HRD_Shift','63টি shift (CompanyId 0001)','—','HRD_Shift','LoadShiftCache, MapShiftToRosterInfo','শিফট সময়, punch window, late','Shift cache static: company বদল না হলে reload হয় না → API restart দরকার হতে পারে (ISS-PKG-14)','Configuration'],
  ['CFG-PKG-12','Month setup','26→25 (Worker/Staff/Contractual/Permanent), 1→শেষ (Backend/Management)','—','tblMonthSetup.EmptypeId','salaryProcessing, GetWeekendByEmpType','বেতন পিরিয়ড ও weekend','ফাঁক থাকলে সেই দিন বেতনে আসে না (ISS-PKG-07)','Configuration'],
  ['CFG-PKG-13','AbsentDeduction','≤9: Basic/30; >9: Gross/DaysInMonth','—','Payroll_Policies','getAbsentDeduction','Absent কর্তন','—','Configuration (JSON)'],
  ['CFG-PKG-14','LateDeduction','3 late = 1 দিন Basic','—','Payroll_Policies','getLateFine','Late কর্তন','—','Configuration (JSON)'],
  ['CFG-PKG-15','AttendanceBonus','≤1 ছুটি,0 late → 500; ≤2 ছুটি,0 late → 300','—','Payroll_Policies','checkAttendanceBonus','হাজিরা বোনাস','—','Configuration (JSON)'],
  ['CFG-PKG-16','NightAllowance','Worker 10, Staff 10, Contractual 15','—','Payroll_Policies','CalculatedNightBill','নাইট বিল হার','HRD_OthersSetting.NightBillTk (50) ব্যবহার হয় না','Configuration (JSON)'],
  ['CFG-PKG-17','StampDeduction','PaymentMethod 0 → 10, 1/2 → 0','—','Payroll_Policies','getStampDeduction','স্ট্যাম্প কর্তন','—','Configuration (JSON)'],
  ['CFG-PKG-18','PF_CalculationSetting','Emp 8%, Employer 8%, সুদ 0','—','PF_CalculationSetting','PF module','PF হার','—','Configuration'],
  ['CFG-PKG-19','tblLeaveConfig','CL 6, SL 6','—','tblLeaveConfig','Leave module','ছুটির দিন','—','Configuration'],
  ['CFG-PKG-20','Earnleave_Setting','18 দিনে 1, Basic, 50%','—','Earnleave_Setting','EarnLeaveProcessing','Earn leave','—','Configuration'],
  ['CFG-PKG-21','HolidayAllowanceSettings','Gross, Multiplier .00, General','—','HolidayAllowanceSettings','getHollidayList (শুধু কোন ছুটি)','Holiday allowance-যোগ্য ছুটি','Multiplier বদলালে কোনো প্রভাব নেই (ISS-PKG-06)','Configuration (আংশিক ব্যবহৃত)'],
  ['CFG-PKG-22','tblOvertimeConfiguration','কর্মী/তারিখভিত্তিক OverTimeLimit','—','tblOvertimeConfiguration','GetGrantOTCache (salary Additional JSON)','Grant OT','Needs Verification','Configuration'],
  ['CFG-PKG-23','AttendanceGeneralSettings.DeviceInfos','JSON (device DB server/serial/brand) — password masked','—','AttendanceGeneralSettings','getDeviceInfo → GetZkData','পুরনো ZK DB সংযোগ','plain-text password (ISS-PKG-08)','Integration config'],
  ['CFG-PKG-24','OnePunchPresent','false (PKG)','false','কোডে নির্দিষ্ট DB-নামের শর্ত (PKG-তে প্রযোজ্য নয়)','attendanceRecord','একটি punch-এ Present','—','Hardcoded DB-name check'],
];

// API documentation (verified routes)
// [id, name, method, endpoint, controller, action, request, auth, logic, db, companyBehaviour]
const apis = [
  ['API-01','Attendance process','POST','/api/Attendance/attendance/process','AttendanceController','attendanceProcess','[FromForm] AttendanceRequestDTO (CompanyId, FromDate, ToDate, EmpIds)','JWT','BL-PKG-ATT-01..10','tblAttendanceRecord, tblAttExternalPunchRecords, HRD_Shift','PKG: HasNoMinWorkingTime'],
  ['API-02','Manual process','POST','/api/Attendance/attendance/manual-process','AttendanceController','manualAttendanceProcess','[FromForm] ManualAttendanceDTO (EmpIds JSON, CompanyId, FromDate, ToDate, Inpunch, Outpunch, AttStatus)','JWT + DataAccessHelper (403)','BL-PKG-ATT-11','tblAttendanceRecord','একই'],
  ['API-03','Manual process bulk','POST','/api/Attendance/attendance/manual-process-bulk','AttendanceController','manualAttendanceProcessBulk','[FromBody] ManualAttendanceBulkDTO (EmpId, CompanyId, Days[])','JWT + DataAccessHelper','BL-PKG-ATT-11','tblAttendanceRecord','একই; 400/207 response'],
  ['API-04','Attendance list','POST','/api/Attendance/attendance/attendance-list','AttendanceController','getAttendaceList','[FromForm] AttendanceListRequestDTO','JWT','তালিকা','tblAttendanceRecord','—'],
  ['API-05','Device info','GET','/api/Attendance/attendance/deivceInfo?companyId=','AttendanceController','getDeviceInfo','companyId','JWT','AttendanceGeneralSettings JSON পড়ে','AttendanceGeneralSettings','Response-এ device DB password যেতে পারে — Needs Verification (ISS-PKG-08)'],
  ['API-06','Job card','GET','/api/Attendance/attendance/jobcard','AttendanceController','getJobcard','companyId, empId, monthName (সব বাধ্যতামূলক)','JWT','মাসিক job card','tblAttendanceRecord','—'],
  ['API-07','Unauthorized records','GET','/api/Attendance/unauthorized-records','AttendanceController','GetUnAuthorizedRecords','registrationId?, fromDate?, toDate?','JWT','অননুমোদিত punch','unauthorized punch table','—'],
  ['API-08','App / manual punch create','POST','/api/Attendance/attendace/create','AttendanceController','—','Needs Verification','JWT','মোবাইল অ্যাপ punch','tblAttExternalPunchRecords','App punch status 0 (approval লাগবে)'],
  ['API-09','Biometric create','POST','/api/Attendance/attendace/biometric/create','AttendanceController','—','Needs Verification','Needs Verification','Device punch সংরক্ষণ','tblAttExternalPunchRecords','—'],
  ['API-10','My punches / app status / today','GET','/api/Attendance/attendance/myPunches, /myAppStatus, /myToday','AttendanceController','—','—','JWT','মোবাইল অ্যাপ ড্যাশবোর্ড','tblAttExternalPunchRecords, tblAttendanceRecord','—'],
  ['API-11','User attendance status/summary/profile','GET','/api/Attendance/attendance/userAttendaceStaus/{companyId}/{empId}/{date}, /userAttendanceSummary/..., /profile/{empId}/{date}/{companyId}','AttendanceController','get, getUserAttendanceSummary, getAttendanceprofile','route params','JWT','—','tblAttendanceRecord','—'],
  ['API-12','Employee check-in list / activity','GET/POST','/api/Attendance/attendance/employeeCheckinList, /attendance/employeecitvity/create','AttendanceController','—','—','JWT','—','—','—'],
  ['API-13','Login','POST','/api/LogIn/Login','LogInController','—','credentials','Anonymous','JWT ইস্যু','user tables','—'],
  ['API-14','Employee','GET/POST','/api/Employee/employees, /employees/create, /by-card-numbers','EmployeeController','—','—','JWT','কর্মী তৈরি/খোঁজ','Personnel_EmployeeInfo','—'],
  ['API-15','Company create','POST','/api/Company/company/create','CompanyController','—','—','JWT','কোম্পানি তৈরি','HRD_CompanyInfo','—'],
  ['API-16','User / permission','GET','/api/User/userWithPermission, /userWithModule, /allPermission, /allModule','UserController','—','—','JWT','মেনু ও অনুমতি','userModules, permission tables','—'],
  ['API-17','Salary increment','GET/POST','/api/Salary/employeInfos/salaryIncrement/','SalaryController','—','—','JWT','বেতন বৃদ্ধি','—','—'],
  ['API-18','KPI','GET/POST','/api/KPI/kpis, /create, /update, /delete/, /import','KPIController','—','—','JWT','KPI','KPI tables','—'],
];

// Database documentation (key objects for PKG)
// [object, type, module, keyCols, companyDep, usedBy, notes]
const dbObjects = [
  ['HRD_CompanyInfo','Table','Company','CompanyId, ShortName, AttMachineName, Weekend','PK CompanyId','সব মডিউল','PKG: 0001 / PKG / ZK / Friday'],
  ['HRD_Shift','Table','Attendance','SftId, SftStartTime, SftEndTime, StartingIN, EndingIN, StartingOUT, EndingOUT, SftAcceptableLate, IsNight','CompanyId','LoadShiftCache','63 row'],
  ['AttendanceEmployeeShiftRoster','Table','Roster','EmpId, RosterDate, SftId','—','getEmployeInfo','13,907 row; 2001-10-01 → 2026-11-30'],
  ['ShiftTransferInfo / ShiftTransferInfoDetails','Table','Roster (legacy)','STId, EmpId, SDate, SftId','—','WebForms legacy AttendanceCommonTasks','560,788 row; শেষ 2025-06-07 — API ব্যবহার করে না'],
  ['TblEmpWiseWeekendinfo','Table','Weekend','EmpId, Date','—','GetRosterWeekendStatuses','Roster weekend'],
  ['Attendance_WeekendInfo','Table','Weekend','WeekendDate, MonthId','CompanyId','CheckHolidayWeekend, GetWeekendByEmpType','—'],
  ['tblMonthSetup','Table','Attendance/Payroll','MonthId, FromDate, ToDate, TotalDays, EmptypeId, EmpTypeGroup','CompanyId','salaryProcessing, GetWeekendByEmpType','EmpTypeGroup কলাম আছে'],
  ['tblHolydayWork','Table','Leave/Holiday','HCode, HDate, IsOpen','CompanyId','CheckHolidayWeekend, getHollidayList','2 row (শেষ 2026-11-07)'],
  ['tblAttExternalPunchRecords','Table','Attendance','EmpId, PunchTime, PunchSource, status, ApprovedBy, Note','—','LoadExternalPunches_v1, externalPunchRecord','status 0 = 104,175; 1 = 1; 2 = 20,326 (মোট)'],
  ['tblAttendanceRecord','Table','Attendance','EmpId, AttDate, AttStatus, StateStatus, InHour.., LateTime, StayTime, OverTime, OtherOverTime, TotalOverTime, PaybleDays, NightAllowCount, HolidayCount, AttManual','CompanyId','Salary, reports','PK_tblAttendanceRecord_1 (EmpId+AttDate ধারণা); 30 row লোকালে'],
  ['v_tblAttendanceRecord','View','Payroll','IsOverTime, IsActive, isWeekend সহ','—','SalaryProcessing','—'],
  ['tblAttendance_NotCountableLogRecord','Table','Attendance','EmpId, Reason, AttDate','—','Roster missing, iDesk/Pendulum error','Roster missing log'],
  ['HRD_OthersSetting','Table','Settings','MinWorking, MinOverTime, Tiffin, NightBillTk, BreakBeforeStartOTAsMin','CompanyId','GetOthersSetting','PKG DB-তে 0002/0003/0005/0007/0008-এর row-ও আছে (template কপির অবশিষ্ট)'],
  ['Personnel_EmployeeInfo','Table','Personnel','EmpId, EmpProximityNo, PunchSource, WeekendType, Weekend, EmpJoiningDate','—','সব','515 row'],
  ['Personnel_EmpCurrentStatus','Table','Personnel','EmpId, CompanyId, EmpTypeId, EmpDutyType, SftId, EmpStatus, IsActive, salary fields','CompanyId','attendance, salary','—'],
  ['Leave_LeaveApplications / Leave_LeaveApplicationDetails','Table','Leave','EmpId, LeaveTypeId, LeaveDate, TotalLeaveDays, ApprovalStatus','—','_CheckLeaveDays','8 আবেদন'],
  ['tblLeaveConfig','Table','Leave','LeaveId, LeaveName, LeaveDays, LeaveNature','CompanyId','Leave','CL 6, SL 6'],
  ['tbloutduty','Table','Attendance','EmpID, Date, Type, Status','—','CheckSpeacialCases','Type 3 = Home office'],
  ['Payroll_Policies','Table','Payroll','CompanyId, PolicyCategory, PolicyType, PolicyJson','CompanyId','getPayrollPolicy','6 row (0001)'],
  ['Payroll_MonthlySalarySheet','Table','Payroll','EmpId, YearMonth, সব বেতন কলাম, Additional (JSON)','CompanyId','saveSalary','2 row লোকালে'],
  ['HolidayAllowanceSettings','Table','Payroll','SalaryType, Multiplier, HolidayId, HolidayType','CompanyId','getHollidayList','1 row'],
  ['tblOvertimeConfiguration','Table','Attendance/Payroll','EmpId, OvertimeDate, OverTimeLimit','CompanyId','GetGrantOTCache','—'],
  ['PF_CalculationSetting','Table','PF','EmpContribution, EmprContribution','CompanyId','PF','8/8'],
  ['AttendanceGeoAreas / AttendanceAppUsers / AttendanceAppUserAreas','Table','App attendance','—','—','AttendanceControlPanelController','1 / 1 row'],
  ['AttendanceGeneralSettings','Table','Integration','CompanyId, DeviceInfos (JSON)','CompanyId','getDeviceInfo','JSON-এ plain-text password'],
  ['userModules','Table','Access','ModuleID, ParentID, PhysicalLocation, IsActive','—','মেনু','সব IsActive=1'],
  ['UserDeviceTokens','Table (নেই)','Notification','—','—','PushWorker','PKG DB-তে তৈরি হয়নি'],
  ['getUserInfo, Payroll_MonthlySalary_Payslip, SaveEmployeeinfo, UpdateEmployeeInfo','Stored Procedure','Login/Payroll/Personnel','—','—','Needs Verification','DB-তে মাত্র 4টি SP; বেশিরভাগ লজিক C#-এ'],
];

// Workflow register
const workflows = [
  ['WF-PKG-01','দৈনিক Attendance Processing','HR/Admin "Process" চাপে','HR Admin','1) Web পেজ API কল করে। 2) প্রতিটি তারিখ: কর্মী লোড → শিফট cache → আগের (non-manual) রেকর্ড মুছে → Holiday/Weekend/Leave/Special case → PunchSource অনুযায়ী punch → P/L/OT/Payable → bulk save। 3) Roster missing ও API error লগ।','রোস্টার আছে? Leave? Holiday/Weekend? PunchSource কী?','নেই','SignalR progress','tblAttendanceRecord','Roster Missing / iDesk / Pendulum error → tblAttendance_NotCountableLogRecord'],
  ['WF-PKG-02','App punch অনুমোদন','মোবাইল অ্যাপে punch','কর্মী → অনুমোদনকারী','1) App punch status 0। 2) External Attendance Approval পেজে 1 (approve) বা 2 (reject)। 3) পরে ঐ তারিখ পুনরায় process করতে হবে।','Geo area / অনুমোদিত user?','1 স্তর','Push (UserDeviceTokens লাগবে)','গণনাযোগ্য punch','পুনরায় process না করলে উপস্থিতি বদলায় না'],
  ['WF-PKG-03','Manual attendance','Device সমস্যা / অনুপস্থিত punch','HR Admin','1) In/Out বা Absent দিয়ে manual-process (একাধিক কর্মী, তারিখ পরিসর) বা bulk (এক কর্মী, মাস)। 2) AttManual=MC।','Out < In → পরের দিন','নেই','—','tblAttendanceRecord','Bulk: 207 সহ ব্যর্থ তারিখ'],
  ['WF-PKG-04','ছুটির আবেদন ও অনুমোদন','কর্মী আবেদন করে','কর্মী → Leave Authority','1) আবেদন (Leave_LeaveApplications)। 2) Leave Approval পেজে অনুমোদন (ApprovalStatus=1)। 3) Attendance পুনঃপ্রসেসে "Lv"।','অর্ধদিন (0.5)?','Leave Authority (IsLeaveAuthority NULL — কনফিগ Needs Verification)','Needs Verification','Lv অবস্থা','—'],
  ['WF-PKG-05','মাসিক বেতন প্রসেস','মাস শেষে','Payroll Admin','1) Month setup নিশ্চিত। 2) Attendance পুরো পিরিয়ডে প্রসেস। 3) Salary Processing: type, regular/compliance, PF/Advance/Stamp/Late টিক। 4) শীট সংরক্ষণ, PF/Tax/Loan আপডেট।','Month setup আছে? Attendance missing?','নেই','Warning বার্তা','Payroll_MonthlySalarySheet','Month setup না থাকলে বাধা; missing attendance warning'],
  ['WF-PKG-06','Separation / Final settlement','কর্মী অব্যাহতি','HR/Payroll','separation salary (effective date পর্যন্ত) এবং FinalSattlementProcessing (service benefit, notice pay, earn leave)।','—','Needs Verification','—','Final settlement sheet','Needs Verification'],
];

// Integration register
const integrations = [
  ['INT-01','iDesk360','https://admin.idesk360.com/api/agent-login-sessions-report','API → HTTPS (bulk, 3 parallel, rate-limit retry 8)','104 কর্মী','API key সোর্সকোডে hardcoded — key এই ডকুমেন্টে দেওয়া হয়নি','Error হলে দিন Absent + log'],
  ['INT-02','Pendulum','Needs Verification (URL কোডে)','API → HTTPS, দিনভিত্তিক cache','170 কর্মী','—','Reachability check (CheckPendulumReachable_v1)'],
  ['INT-03','ZK Biometric (ADMS)','AdmsServer প্রজেক্ট','Device push → tblAttExternalPunchRecords (PunchSource ZK_Biometric_ADMS)','233 কর্মী (খালি PunchSource)','status 1 হিসেবে সেভ হওয়ার কথা — লোকাল DB-তে 0','ISS-PKG-01'],
  ['INT-04','ZK Biometric sync / unauthorized punch','Needs Verification','Sync → tblAttExternalPunchRecords (ZK_Biometric)','—','—','—'],
  ['INT-05','Mobile app (CW-HRMS-Mobile)','/api/Attendance/attendace/create ইত্যাদি','JWT','AttendanceAppUsers (1)','Geo area যাচাই','App punch approval লাগবে'],
  ['INT-06','Push notification','PushWorker, CheckInReminderService','HostedService','—','UserDeviceTokens table নেই','ISS-PKG-09'],
  ['INT-07','Old ZK database (att2000/UNIS)','AttendanceGeneralSettings.DeviceInfos','SQL connection','—','বর্তমানে নিষ্ক্রিয় (getPunch খালি)','ISS-PKG-02'],
];

// Known issues
// [id, severity, area, title, detail, evidence, recommendation, status]
const issues = [
  ['ISS-PKG-01','Critical','Attendance','Device punch status 0-তে আটকে — গণনা হবে না',
   'API ও Web এখন শুধু status 1/NULL punch গণনা করে। PKG লোকাল DB-তে ZK_Biometric_ADMS 60,106, ZK_Biometric 2,462, IDESK360 14,867, PENDULUM 26,740 row status 0। PunchSource খালি এমন 233 কর্মীর উপস্থিতি পুনঃপ্রসেসে Absent হয়ে যাবে।',
   'tblAttExternalPunchRecords GROUP BY PunchSource,status; '+REPO+':1011; DatabaseScripts/UpdateExternalPunchStatusForApproval.sql',
   'Deploy-এর আগে PKG DB-তে UpdateExternalPunchStatusForApproval.sql চালান; AdmsServer নতুন punch status 1-এ সেভ করছে কিনা যাচাই করুন।','Open'],
  ['ISS-PKG-02','High','Attendance','getPunch() সবসময় খালি list ফেরত দেয়',
   'প্রথম লাইনেই return new List — Stellar/ZK/temp table থেকে পড়ার কোড unreachable। AttMachineName (ZK) এর কোনো প্রভাব নেই। Device punch শুধু external table দিয়েই আসে।',
   REPO+':2078-2093','উদ্দেশ্যমূলক হলে dead code ও AttMachineName setting মুছে ডকুমেন্ট করুন; না হলে return সরান।','Needs Verification'],
  ['ISS-PKG-03','Medium','Attendance','MinOverTime-এর কম OT-ও MinOverTime হিসেবে লেখা হয়',
   'totalOT ≤ MinOverTime হলে else শাখায় OverTime = MinOverTime (PKG 02:00)। যেমন 1 ঘণ্টা OT → OverTime "02:00:00", TotalOverTime "01:00:00"। Salary TotalOverTime ব্যবহার করে বলে টাকায় প্রভাব নেই, কিন্তু রিপোর্টে OverTime ভুল।',
   REPO+':2294-2300, :2390-2396','else শাখায় OverTime = totalOTTime করুন (ব্যবসায়িক নিশ্চিতকরণ সাপেক্ষে)।','Needs Verification'],
  ['ISS-PKG-04','Medium','Attendance','15 মিনিটের কম OT বাদ দেওয়ার হার্ডকোডেড নিয়ম PKG-তেও চলে',
   'OT-এর মিনিট < 15 হলে ঘণ্টায় নামানো — কোনো company শর্ত নেই।','{REPO}:2290-2292'.replace('{REPO}',REPO),'PKG-তে এই নিয়ম চাওয়া হয়েছে কিনা নিশ্চিত করুন; দরকার হলে Payroll_Policies/OthersSetting-এ configurable করুন।','Needs Verification'],
  ['ISS-PKG-05','High','Payroll','Worker OT rate = Gross × 0.5% hardcoded',
   'getOTRate সব কোম্পানিতে একই। PKG-এর 58 জন Worker-এর OT টাকা এই হারে। অন্য employee type-এর OT টাকা হয় না।',
   SAL+':1376-1380, :367','PKG-এর আসল OT নীতি জেনে Payroll_Policies-এ "OvertimeRate" নীতি যোগ করুন।','Needs Verification'],
  ['ISS-PKG-06','High','Payroll','Holiday allowance setting-এর Multiplier/SalaryType উপেক্ষিত; food allowance যোগ হয় না',
   'CalculateHolidayAllowance হার hardcoded (Gross/26, EID ×2)। foodAllowance (170) হিসাব হয় কিন্তু return-এ নেই। HoliDayBillAmount NetPayable সূত্রে নেই — বেতনে যোগ হয় কিনা যাচাই দরকার।',
   SAL+':1923-1980, :929-937','Multiplier ও SalaryType ব্যবহার করুন; food allowance ও NetPayable-এ অন্তর্ভুক্তি নিশ্চিত করুন।','Open'],
  ['ISS-PKG-07','Medium','Payroll','Month setup ফাঁক: 26–30 Nov 2026',
   'Worker/Staff/Contractual/Permanent-এর Nov চক্র 2026-11-25-এ শেষ, Dec 2026-12-01 থেকে শুরু। 26–30 Nov কোনো বেতন মাসে নেই।',
   'tblMonthSetup MonthId 70205-70216','চক্র পরিবর্তন উদ্দেশ্যমূলক কিনা নিশ্চিত করুন; না হলে Dec FromDate 2026-11-26 করুন।','Needs Verification'],
  ['ISS-PKG-08','High','Security','গোপন তথ্য plain-text-এ',
   'Web.config ও appsettings.json-এ sa password; AttendanceGeneralSettings.DeviceInfos JSON-এ device DB password; iDesk360 API key সোর্সকোডে; WebForms-এ string-concatenated SQL (SQL injection ঝুঁকি)।',
   'Web.config, appsettings.json, AttendanceGeneralSettings, '+REPO+':1039','Secret store/encrypted config ব্যবহার, key rotate, parameterized query।','Open'],
  ['ISS-PKG-09','Medium','Notification','UserDeviceTokens table PKG DB-তে নেই',
   'সর্বশেষ commit-এ push notification যোগ হয়েছে; PKG DB-তে CreateUserDeviceTokensTable.sql চালানো হয়নি।',
   'OBJECT_ID(\'dbo.UserDeviceTokens\') IS NULL','Script চালান অথবা PKG-তে feature বন্ধ রাখুন।','Open'],
  ['ISS-PKG-10','Low','Attendance (legacy)','WebForms AttendanceProcessing._AttendanceProcessing ভাঙা কিন্তু সম্ভবত অব্যবহৃত',
   'GetShiftsByCompany("0008") hardcoded (PKG shift 0001); GetPunch-এ start = end (শূন্য window); GetExternalPunch-এ সবসময় dtEmpInfo.Rows[0]-এর EmpId; নির্দিষ্ট DB-নামের শর্ত।',
   WEB+'classes/AttendanceProcessing.cs:338, :447, :451','ব্যবহৃত না হলে deprecated চিহ্নিত/মুছুন; attendance.aspx এখন API ব্যবহার করে।','Needs Verification'],
  ['ISS-PKG-11','Medium','Performance','প্রতিদিনের প্রসেসে কোম্পানির সব attendance key মেমরিতে লোড',
   'CreateAttendanceRecord: existingKeys = TblAttendanceRecords.Where(CompanyId).ToList() — ডাটা বাড়লে ধীর।',
   REPO+':474-481','শুধু ঐ তারিখের key লোড করুন।','Open'],
  ['ISS-PKG-12','High','Attendance','External punch সময় অনুযায়ী sort হয় না',
   'v1: LoadExternalPunches_v1 OrderBy(ID) — insert ক্রম; পুরনো path-এ ORDER BY নেই। দেরিতে sync হওয়া punch থাকলে First/Last punch (In/Out) ভুল হতে পারে।',
   REPO+':1012, :400, :3342','allPunch-কে PunchTime অনুযায়ী sort করুন।','Open'],
  ['ISS-PKG-13','Medium','Data','কিছু shift-এর punch window অস্বাভাবিক',
   'যেমন 3707 (12:00–21:00) StartingIN 22:00; 3742 (10:00–16:00) StartingIN 21:00; 3771 (18:00–01:30) StartingIN 05:30; ML/NTR/CL/DL/PH/SL/AL/DAY OFF/Resign নামে "shift" (ছুটির কোড হিসেবে রোস্টারে ব্যবহার সম্ভাব্য)।',
   'HRD_Shift (CompanyId 0001)','Shift data সংশোধন; ছুটি-কোড shift-এর আচরণ নিশ্চিত করুন।','Needs Verification'],
  ['ISS-PKG-14','Low','Attendance','Shift cache static — shift পরিবর্তন সাথে সাথে প্রযোজ্য নাও হতে পারে',
   'LoadShiftCache শুধু companyId বদলালে reload করে। এক-কোম্পানি deployment-এ shift এডিটের পর API restart না হলে পুরনো shift।',
   REPO+':2687-2711','Shift save-এর সময় cache invalidate করুন।','Open'],
  ['ISS-PKG-15','Low','Data','PKG DB-তে অন্য CompanyId-এর setting row',
   'HRD_OthersSetting-এ 0002/0003/0005/0007/0008 row — template DB থেকে কপি।','HRD_OthersSetting','পরিষ্কার করুন বা কারণ ডকুমেন্ট করুন।','Open'],
  ['ISS-PKG-16','Medium','Process','Uncommitted পরিবর্তন',
   'PKG-নির্দিষ্ট HasNoMinWorkingTime ও external punch approval ফিল্টার working tree-তে, commit হয়নি (rokibul branch)।','git status / git diff','Review করে commit করুন; ডকুমেন্ট এই অবস্থা ধরে লেখা।','Open'],
];

// Test cases
// [id, ref, scenario, steps, expected]
const tests = [
  ['TC-PKG-01','BL-PKG-ATT-01','AttendanceProcessUseV1=true-এ process','একটি তারিখ process করুন; log/Debug দেখুন','CreateAttendanceRecord_v1 চলে; প্রতি কর্মী একটি row'],
  ['TC-PKG-02','BL-PKG-ATT-02','Roster কর্মীর রোস্টার নেই','রোস্টার ছাড়া Roster কর্মী process','attendance row নেই; NotCountable-এ "Roster Missing"'],
  ['TC-PKG-03','BL-PKG-ATT-03','অনুমোদিত পূর্ণদিন ছুটি + punch আছে','ছুটির দিনে punch রেখে process','AttStatus Lv, punch উপেক্ষিত'],
  ['TC-PKG-04','BL-PKG-ATT-04','Roster weekend','TblEmpWiseWeekendinfo-তে তারিখ রেখে process','AttStatus W, PaybleDays 0'],
  ['TC-PKG-05','BL-PKG-ATT-05','PunchSource খালি, external punch status 0','status 0 punch রেখে process','Absent (punch গণনা হয় না)'],
  ['TC-PKG-06','BL-PKG-ATT-06','Shift 3709 (07:00, late 1 মিনিট), In 07:02','process','L, LateTime 00:02:00'],
  ['TC-PKG-07','BL-PKG-ATT-07','PKG: In 10:00, Out 11:00 (stay 1h)','process','P/L এবং PaybleDays 1 (অন্য কোম্পানিতে 0)'],
  ['TC-PKG-08','BL-PKG-ATT-08','Shift 08:00–17:00, In 08:00, Out 18:10','process','TotalOverTime ≈ 01:00 (10 মিনিট বাদ), OverTime 02:00 (ISS-PKG-03)'],
  ['TC-PKG-09','BL-PKG-ATT-09','iDesk: shift শেষের পরে 1h30m session, 20m break','process','OT 01:10, মিনিট 10 < 15 তাই TotalOverTime 01:00'],
  ['TC-PKG-10','BL-PKG-ATT-10','In 22:00, Out পরের দিন 06:30','process','NightAllowCount 1'],
  ['TC-PKG-11','BL-PKG-ATT-11','Bulk: In আছে Out নেই','bulk API কল','400 "give both In and Out time"'],
  ['TC-PKG-12','BL-PKG-ATT-12','App punch approve করে পুনঃপ্রসেস','status 0→1, process','উপস্থিতিতে punch আসে'],
  ['TC-PKG-13','BL-PKG-PAY-01','Worker, তারিখ 2026-11-25','salary process','পিরিয়ড 2026-10-26 → 2026-11-25'],
  ['TC-PKG-14','BL-PKG-PAY-02','পিরিয়ডে কিছু দিনের attendance নেই','salary process','সেই দিন absent নয়; warning দেখায়'],
  ['TC-PKG-15','BL-PKG-PAY-03','Absent 9 বনাম 10','salary process','9: Basic/30×9; 10: Gross/DaysInMonth×10'],
  ['TC-PKG-16','BL-PKG-PAY-04','Late 7 দিন','late deduction টিক','Basic/30 × 2'],
  ['TC-PKG-17','BL-PKG-PAY-05','পূর্ণ মাস, 1 ছুটি, 0 late','salary process','AttendanceBonus 500'],
  ['TC-PKG-18','BL-PKG-PAY-06','Worker Gross 12,000, OT 10h','salary process','Rate 60, OT 600'],
  ['TC-PKG-19','BL-PKG-PAY-07','Contractual, 4 night দিন','salary process','NightBill 60'],
  ['TC-PKG-20','BL-PKG-PAY-08','Worker setting-যুক্ত General holiday-তে কাজ','salary process','HoliDayBillAmount = Gross/26; NetPayable-এ আছে কিনা যাচাই'],
  ['TC-PKG-21','BL-PKG-PAY-09','PaymentMethod 0, NetPayable > 0','salary process','Stamp 10 কাটা'],
  ['TC-PKG-22','BL-PKG-PAY-10','PfMember True, PfDate ভবিষ্যতে','salary process','PF 0'],
  ['TC-PKG-23','BL-PKG-LV-01','CL 7তম দিন আবেদন','Leave apply','বাধা/সতর্কতা (Needs Verification)'],
];

// Change impact
const impacts = [
  ['HasNoMinWorkingTime (PKG rule)','শুধু PKG (ShortName=PKG)','Attendance, Payroll (Present/Absent/Bonus)','API-01/02/03','HRD_CompanyInfo, tblAttendanceRecord','CFG-PKG-01, CFG-PKG-04','অন্য কোম্পানির ShortName ভুলে "PKG" হলে সেখানেও চালু; বোনাসের complete-duty গণনা বদলায়','TC-PKG-07, TC-PKG-14, TC-PKG-17'],
  ['External punch status ফিল্টার','সব কোম্পানি (shared)','Attendance, Payroll','API-01/08/09','tblAttExternalPunchRecords','—','Script না চালালে device punch হারায় (ISS-PKG-01)','TC-PKG-05, TC-PKG-12'],
  ['attendanceRecord() OT/late','সব কোম্পানি','Attendance, Payroll OT','API-01/02/03','tblAttendanceRecord','CFG-PKG-05/07','সব কোম্পানির OT একসাথে বদলাবে','TC-PKG-06, TC-PKG-08'],
  ['getOTRate / getOverTime','সব কোম্পানি (WebForms shared)','Payroll','—','Payroll_MonthlySalarySheet','—','সব Worker-এর OT টাকা','TC-PKG-18'],
  ['CalculateHolidayAllowance','PKG','Payroll','—','HolidayAllowanceSettings, tblHolydayWork','CFG-PKG-21','Multiplier/food allowance নিয়ম বদলালে holiday bill বদলাবে','TC-PKG-20'],
  ['Payroll_Policies JSON','প্রতি কোম্পানি আলাদা','Payroll','—','Payroll_Policies','CFG-PKG-13..17','JSON ভুল হলে পুরো salary process exception','TC-PKG-15..21'],
  ['HRD_Shift / Roster','প্রতি কোম্পানি','Attendance','API-01','HRD_Shift, AttendanceEmployeeShiftRoster','CFG-PKG-11','Static cache — restart দরকার','TC-PKG-02, TC-PKG-06'],
  ['Month setup','প্রতি কোম্পানি/employee type','Payroll, Weekend','—','tblMonthSetup','CFG-PKG-12','ফাঁক/ওভারল্যাপ বেতনে ভুল','TC-PKG-13'],
];

const changeHistory = [
  ['1.0', VERIFIED, 'CW-HRMS টিম (সোর্সকোড ও ডাটাবেস বিশ্লেষণ)', 'প্রথম প্রকাশ। উৎস: CW-HRMS-24 (branch rokibul), CW-HRMS-API, cw_hrms_paikarighor।'],
];

const openQuestions = [
  'লোকাল cw_hrms_paikarighor কি production-এর কপি? Usage কলাম production DB দিয়ে নিশ্চিত করা দরকার।',
  'Production PKG DB-তে UpdateExternalPunchStatusForApproval.sql চালানো হয়েছে কি? (ISS-PKG-01)',
  'getPunch() খালি ফেরত দেওয়া কি উদ্দেশ্যমূলক? (ISS-PKG-02)',
  'PKG-এর Worker OT হার কী হওয়া উচিত — Gross × 0.5% নাকি অন্য? (ISS-PKG-05)',
  'Holiday allowance-এ Multiplier ও food allowance-এর নিয়ম কী? NetPayable-এ যোগ হবে কি? (ISS-PKG-06)',
  'Nov-Dec 2026 month setup পরিবর্তন (26→25 থেকে 1→শেষ) কি উদ্দেশ্যমূলক? (ISS-PKG-07)',
  'Stamp policy-র PaymentMethod 0/1/2 মানে কী (Cash/Bank/Mobile)?',
  'Leave/Out-duty authority (IsLeaveAuthority NULL) PKG-তে কীভাবে কাজ করে?',
  'Pendulum API URL/credential কোথায় কনফিগার? (কোড বিস্তারিত দেখা বাকি)',
];

const meta = {
 "code": "PKG",
 "docNo": "Company 1 / 3",
 "fileTitle": "CW-HRMS — PKG Company Documentation",
 "titleLine": "Company 1 / 3 — PKG (PAIKARI GHOR)",
 "header": "CW-HRMS — PKG (PAIKARI GHOR) — v1.0",
 "profileTitle": "4.2 PKG — PAIKARI GHOR",
 "profileRows": [
  [
   "Company Code / ID",
   "PKG / 0001"
  ],
  [
   "Database",
   "cw_hrms_paikarighor"
  ],
  [
   "কর্মী",
   "515 (Personnel_EmployeeInfo)"
  ],
  [
   "Employee type",
   "Worker(1), Staff(2), Contractual(3), Backend(4), Permanent(5), Management(6)"
  ],
  [
   "Active কর্মী বণ্টন",
   "Contractual-Roster 316, Permanent-Roster 57, Worker-Roster 57, Backend-Regular 52, Permanent-Regular 24, Management 8, Worker-Regular 1"
  ],
  [
   "Punch উৎস",
   "Idesk360 104, Pendulum 170, খালি (Biometric/App) 233, NULL 8"
  ],
  [
   "শিফট",
   "63টি (বেশিরভাগ acceptable late 1 মিনিট); রোস্টার-ভিত্তিক কাজ প্রধান"
  ],
  [
   "Weekend",
   "Roster weekend 514 জন; কোম্পানি ডিফল্ট Friday"
  ],
  [
   "বেতন চক্র",
   "Worker/Staff/Contractual/Permanent: 26 → 25; Backend/Management: 1 → মাসশেষ (Dec-2026 থেকে সবার 1 → 31)"
  ],
  [
   "বিশেষ (company-specific) নিয়ম",
   "Minimum working time নেই — P/L হলেই পূর্ণ দিন বেতনযোগ্য (BL-PKG-ATT-07)"
  ]
 ],
 "summaryRows": [
 [
  "DB schema / migration",
  "180 — বর্তমান কোডের সাথে মেলে",
  "Deployment"
 ],
 [
  "কর্মী",
  "515; 6 ধরন; Roster 432, Regular 83",
  "Configuration"
 ],
 [
  "পাঞ্চ উৎস",
  "iDesk360 104, Pendulum 170, external/ADMS 233",
  "Configuration + Integration"
 ],
 [
  "External punch অনুমোদন",
  "status কলাম আছে; বেশিরভাগ device punch status 0 → approval script দরকার (ISS-PKG-01)",
  "Schema + Data"
 ],
 [
  "Minimum working time",
  "নেই — hardcoded ShortName PKG (MinWorking 05:00 উপেক্ষিত)",
  "Company-Specific"
 ],
 [
  "Min OT",
  "02:00",
  "Configuration"
 ],
 [
  "শিফট",
  "63টি, রোস্টার-ভিত্তিক",
  "Configuration"
 ],
 [
  "Weekend",
  "Roster weekend (514 জন)",
  "Configuration"
 ],
 [
  "Month setup",
  "Employee type অনুযায়ী 26→25 / 1→শেষ",
  "Configuration"
 ],
 [
  "Absent deduction",
  "≤9 Basic/30, >9 Gross/DaysInMonth (regular ও compliance একই)",
  "Configuration (JSON)"
 ],
 [
  "হাজিরা বোনাস",
  "≤1 ছুটি ও 0 দেরি → 500; ≤2 ছুটি ও 0 দেরি → 300",
  "Configuration (JSON)"
 ],
 [
  "ছুটির ধরন",
  "CL 6, SL 6",
  "Configuration"
 ],
 [
  "Holiday allowance",
  "চালু (1 setting) — Multiplier উপেক্ষিত (ISS-PKG-06)",
  "Feature"
 ],
 [
  "Night allowance",
  "In 21:30–23:00 ও Out 06:00–07:00",
  "Code"
 ],
 [
  "Asset / KPI / Incentive / App attendance / External approval / Letter template",
  "আছে",
  "Feature"
 ],
 [
  "Push notification",
  "UserDeviceTokens টেবিল নেই (ISS-PKG-09)",
  "Feature"
 ]
],
 "attIntro": "PKG-এর attendance সম্পূর্ণভাবে API-র AttendaceRecordRepository দিয়ে হয় (AttendanceProcessUseV1 = true)। নিচের নিয়মগুলো শুধু PKG-এর জন্য যাচাই করা; অন্য কোম্পানির সাথে মিশানো হয়নি।",
 "attTable": [
  [
   "Biometric (ZK ADMS)",
   "AdmsServer → tblAttExternalPunchRecords; শুধু status 1/NULL গণনা",
   "BL-PKG-ATT-05, ISS-PKG-01"
  ],
  [
   "Mobile app",
   "status 0 → অনুমোদনের পর গণনা; Geo area 1টি",
   "BL-PKG-ATT-12"
  ],
  [
   "iDesk360",
   "Session API; StayTime = session যোগফল; OT = shift শেষের পরের session − break",
   "BL-PKG-ATT-09"
  ],
  [
   "Pendulum",
   "LOGIN/LOGOUT জোড়া; shift window-এ শুরু হওয়া session",
   "BL-PKG-ATT-09"
  ],
  [
   "Manual",
   "AttManual = MC; In/Out বা Absent",
   "BL-PKG-ATT-11"
  ],
  [
   "In / Out punch",
   "প্রথম ও শেষ punch (ID ক্রমে — sort নেই)",
   "ISS-PKG-12"
  ],
  [
   "Multiple punch / duplicate",
   "CardNo + PunchTime ডুপ্লিকেট বাদ; মাঝের punch উপেক্ষিত",
   "BL-PKG-ATT-05"
  ],
  [
   "Multiple / overnight shift",
   "প্রতিদিন একটি shift (Regular SftId বা রোস্টার); StartingIN > EndingOUT হলে window পরের দিন পর্যন্ত; ShiftStart > ShiftEnd হলে end পরের দিন",
   "BL-PKG-ATT-02"
  ],
  [
   "Late",
   "In > Start + acceptable late (বেশিরভাগ 1 মিনিট)",
   "BL-PKG-ATT-06"
  ],
  [
   "Early leave",
   "API-তে early-out status বা কর্তন নেই (SftAcceptableEarlyOut ব্যবহার হয় না)",
   "Needs Verification"
  ],
  [
   "Overtime",
   "P/L: stay > 9h হলে; W/H: Out − Start; মিনিট < 15 বাদ; MinOT 2:00 split",
   "BL-PKG-ATT-08"
  ],
  [
   "Missing punch (একটি punch)",
   "In = Out → P/L, StayTime 0; PKG-তে তবুও Payable 1",
   "BL-PKG-ATT-07"
  ],
  [
   "Unauthorized punch",
   "status 2 / unauthorized-records API — গণনা হয় না",
   "API-07"
  ],
  [
   "Holiday / Weekend",
   "Holiday > Weekend; W-এ Payable 0; holiday-তে কাজ → HolidayCount 1",
   "BL-PKG-ATT-03/04"
  ],
  [
   "Working hour",
   "Device: Out − In; iDesk/Pendulum: session যোগফল",
   "BL-PKG-ATT-08/09"
  ],
  [
   "Payable attendance",
   "PKG: P/L = 1 সবসময়",
   "BL-PKG-ATT-07"
  ],
  [
   "Attendance correction",
   "Manual process বা punch approve করে পুনঃপ্রসেস; পুনঃপ্রসেস non-manual রেকর্ড মুছে নতুন লেখে",
   "WF-PKG-03"
  ],
  [
   "Night allowance",
   "In 21:30–23:00 এবং Out পরের দিন 06:00–07:00",
   "BL-PKG-ATT-10"
  ]
 ],
 "flowLast": "  P & LA --> PKG[PKG: PaybleDays = 1]",
 "payrollBullets": [
  "NetGross = Gross (পূর্ণ পিরিয়ড) অথবা Gross ÷ DaysInMonth × কভার করা দিন (নতুন যোগদান/separation)।",
  "কর্তন = Late (Basic/30 × floor(L/3)) + Absent (≤9: Basic/30×A, >9: Gross/DaysInMonth×A) + Advance + PF + Tax + Punishment।",
  "Payable = round(NetGross − কর্তন)।",
  "NetPayable = Payable + হাজিরা বোনাস (500/300/0) + Worker OT (Gross×0.5%×ঘণ্টা) + OthersPay + NightBill (10/10/15 × দিন) − Stamp (Cash 10)।"
 ],
 "sources": [
  "CW-HRMS-24 (branch rokibul, working tree — uncommitted পরিবর্তনসহ)",
  "CW-HRMS-API (Hrms_api.csproj, net8.0)",
  "SQL Server \"CW\" — cw_hrms_paikarighor (read-only query)",
  "DatabaseScripts/*.sql — কোনগুলো PKG DB-তে প্রয়োগ হয়েছে তা object-এর অস্তিত্ব দিয়ে যাচাই"
 ],
 "nextSteps": [
    "প্রোডাকশন DB দিয়ে ব্যবহার কলাম যাচাই", "ISS-PKG-01 (approval script) deploy-এর আগে চালানো", "হার্ডকোডেড OT নিয়ম কনফিগারযোগ্য করা"
 ]
};

module.exports = { VERIFIED, company, meta, overview, companies, features, BL, configs, apis, dbObjects, workflows, integrations, issues, tests, impacts, changeHistory, openQuestions };
