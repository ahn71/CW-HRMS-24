// Bangla translation layer for the company-wise documentation.
// Code identifiers (tables, columns, methods, files, URLs, IDs) are protected and stay in English.

const EXACT = {
  'Active': 'সক্রিয়', 'Inactive': 'নিষ্ক্রিয়', 'Planned': 'পরিকল্পিত', 'Not Available': 'নেই', 'Under Development': 'নির্মাণাধীন',
  'Critical': 'অতি জরুরি', 'High': 'উচ্চ', 'Medium': 'মাঝারি', 'Low': 'নিম্ন',
  'Open': 'খোলা', 'In Progress': 'চলমান', 'Resolved': 'সমাধান হয়েছে', "Won't Fix": 'ঠিক করা হবে না',
  'Not Run': 'চালানো হয়নি', 'Pass': 'সফল', 'Fail': 'ব্যর্থ', 'Blocked': 'আটকে আছে',
  'Table': 'টেবিল', 'View': 'ভিউ', 'Stored Procedure': 'স্টোরড প্রসিডিউর', 'SP / Function': 'SP / ফাংশন', 'Table (নেই)': 'টেবিল (নেই)',
  'Anonymous': 'লগইন ছাড়া', 'JWT': 'JWT', '(internal)': '(অভ্যন্তরীণ)', 'Company': 'কোম্পানি', 'PK': 'প্রাইমারি কী',
  'PK CompanyId': 'প্রাইমারি কী CompanyId',
  'flowchart LR': 'flowchart LR', 'flowchart TD': 'flowchart TD',
};

// [english, bangla] — matched case-insensitively, longest first, in one pass (no double translation)
const G = [
  // status / classification
  ['Implementation Found – Usage Unverified', 'কোড আছে – ব্যবহার যাচাই হয়নি'],
  ['Implementation Found', 'কোড পাওয়া গেছে'], ['Usage Unverified', 'ব্যবহার যাচাই হয়নি'],
  ['Needs Verification', 'যাচাই প্রয়োজন'], ['Verified', 'যাচাইকৃত'], ['Unverified', 'অযাচাইকৃত'],
  ['Shared Logic', 'সাধারণ (শেয়ার্ড) লজিক'], ['Configuration-Based', 'কনফিগারেশন-ভিত্তিক'],
  ['Company-Specific Logic', 'কোম্পানি-নির্দিষ্ট লজিক'], ['Company-Specific', 'কোম্পানি-নির্দিষ্ট'], ['company-specific', 'কোম্পানি-নির্দিষ্ট'],
  ['Integration-Based', 'ইন্টিগ্রেশন-ভিত্তিক'], ['Manual Process', 'ম্যানুয়াল প্রক্রিয়া'],
  ['Hardcoded company check', 'হার্ডকোডেড কোম্পানি চেক'], ['Hardcoded permission id', 'হার্ডকোডেড permission id'],
  ['Hardcoded DB-name check', 'হার্ডকোডেড DB-নাম চেক'], ['Integration config', 'ইন্টিগ্রেশন কনফিগ'],
  ['Feature version', 'ফিচার সংস্করণ'], ['Code version', 'কোড সংস্করণ'], ['deployment-wide', 'পুরো deployment-এ'],
  ['per employee', 'প্রতি কর্মী'], ['Deprecated', 'অপ্রচলিত'], ['dead code', 'অব্যবহৃত কোড'],
  ['Done', 'সম্পন্ন'], ['Active', 'সক্রিয়'], ['active', 'সক্রিয়'], ['Inactive', 'নিষ্ক্রিয়'],
  ['Not Available', 'নেই'], ['uncommitted', 'commit না করা'], ['commented', 'কমেন্ট করা'],
  ['hardcoded', 'হার্ডকোডেড'], ['hardcode', 'হার্ডকোড'], ['configurable', 'কনফিগারযোগ্য'],
  ['Configuration', 'কনফিগারেশন'], ['config', 'কনফিগ'], ['Customization', 'কাস্টমাইজেশন'], ['setting', 'সেটিং'], ['settings', 'সেটিংস'],
  ['Deployment', 'ডিপ্লয়মেন্ট'], ['Schema', 'স্কিমা'], ['Feature', 'ফিচার'], ['features', 'ফিচার'],
  ['Integration', 'ইন্টিগ্রেশন'], ['Security', 'নিরাপত্তা'], ['Performance', 'পারফরম্যান্স'], ['Data', 'ডাটা'],
  ['Notifications', 'নোটিফিকেশন'], ['Notification', 'নোটিফিকেশন'], ['Access Control', 'অ্যাক্সেস নিয়ন্ত্রণ'], ['Access', 'অ্যাক্সেস'],
  ['Reports', 'রিপোর্ট'], ['Report', 'রিপোর্ট'], ['report', 'রিপোর্ট'], ['Personnel', 'কর্মী তথ্য'], ['Asset', 'সম্পদ'],
  ['legacy', 'পুরনো'], ['Monthly', 'মাসিক'], ['Monthwise', 'মাসভিত্তিক'], ['Summary', 'সারাংশ'], ['summary', 'সারাংশ'],
  ['App attendance', 'অ্যাপ হাজিরা'],

  // feature / module names
  ['Special Timetable / Special Break Time', 'বিশেষ টাইমটেবিল / বিশেষ বিরতির সময়'],
  ['Special Timetable', 'বিশেষ টাইমটেবিল'], ['Break Time', 'বিরতির সময়'],
  ['Department', 'বিভাগ'], ['Designation', 'পদবি'], ['Grade', 'গ্রেড'], ['Religion', 'ধর্ম'], ['District', 'জেলা'],
  ['Thana', 'থানা'], ['Floor', 'ফ্লোর'], ['Business', 'ব্যবসা'], ['Qualification', 'যোগ্যতা'], ['Line-Group', 'লাইন-গ্রুপ'],
  ['Stamp Deduction', 'স্ট্যাম্প কর্তন'], ['Others Setting', 'অন্যান্য সেটিং'], ['Bank Entry', 'ব্যাংক এন্ট্রি'],
  ['Holiday Allowance Setting', 'ছুটির দিনের ভাতা সেটিং'], ['Holiday Allowance', 'ছুটির দিনের ভাতা'], ['Holiday allowance', 'ছুটির দিনের ভাতা'],
  ['Attendance Processing', 'হাজিরা প্রসেসিং'], ['Manual Attendance', 'ম্যানুয়াল হাজিরা'], ['Manually Monthly Count', 'ম্যানুয়াল মাসিক গণনা'],
  ['Month Setup', 'মাস সেটআপ'], ['Month setup', 'মাস সেটআপ'], ['Out Duty', 'আউট ডিউটি'], ['Out-Duty', 'আউট-ডিউটি'], ['Special Case', 'বিশেষ ক্ষেত্র'], ['Special case', 'বিশেষ ক্ষেত্র'],
  ['APP Attendance Control', 'অ্যাপ হাজিরা নিয়ন্ত্রণ'], ['External Attendance Approval', 'বাহ্যিক হাজিরা অনুমোদন'],
  ['External Punch Approval', 'বাহ্যিক পাঞ্চ অনুমোদন'], ['External punch', 'বাহ্যিক পাঞ্চ'], ['external punch', 'বাহ্যিক পাঞ্চ'],
  ['Biometric', 'বায়োমেট্রিক'], ['login/logout', 'লগইন/লগআউট'], ['Login', 'লগইন'], ['login', 'লগইন'],
  ['Letter Template', 'চিঠির টেমপ্লেট'], ['Letters', 'চিঠি'], ['Employees', 'কর্মী'],
  ['Leave Configuration', 'ছুটি কনফিগারেশন'], ['Leave Application', 'ছুটির আবেদন'], ['Leave Approval', 'ছুটি অনুমোদন'],
  ['Leave Authority', 'ছুটি অনুমোদনকারী'], ['Holiday Setting', 'ছুটির দিন সেটিং'], ['Short Leave', 'স্বল্প ছুটি'], ['Earn Leave', 'অর্জিত ছুটি'], ['Earn leave', 'অর্জিত ছুটি'],
  ['Salary Set', 'বেতন নির্ধারণ'], ['Allowance', 'ভাতা'], ['Salary Processing', 'বেতন প্রসেসিং'], ['Salary Increment', 'বেতন বৃদ্ধি'],
  ['Promotions', 'পদোন্নতি'], ['Increment', 'ইনক্রিমেন্ট'], ['KPI Configuration', 'KPI কনফিগারেশন'], ['Incentive Entry', 'ইনসেনটিভ এন্ট্রি'], ['Incentive', 'ইনসেনটিভ'],
  ['Monthly Installment', 'মাসিক কিস্তি'], ['Installment', 'কিস্তি'], ['Provident Fund', 'প্রভিডেন্ট ফান্ড'], ['VAT', 'ভ্যাট'],
  ['User Roles', 'ইউজার রোল'], ['User', 'ইউজার'], ['Authority', 'অনুমোদনকারী'], ['Gate Pass', 'গেট পাস'], ['Assignment', 'বরাদ্দ'],
  ['Service', 'সার্ভিস'], ['List', 'তালিকা'], ['Push notification', 'পুশ নোটিফিকেশন'], ['push', 'পুশ'], ['Push', 'পুশ'],
  ['Monthly Attendance', 'মাসিক হাজিরা'], ['Attendance Bonus', 'হাজিরা বোনাস'], ['Overtime Pay', 'ওভারটাইম পেমেন্ট'],
  ['Night Allowance', 'নাইট অ্যালাউন্স'], ['Night allowance', 'নাইট অ্যালাউন্স'], ['Night Bill', 'নাইট বিল'], ['Net Pay', 'নিট বেতন'],
  ['Payable Day', 'বেতনযোগ্য দিন'], ['Payable attendance', 'বেতনযোগ্য হাজিরা'], ['Deduction', 'কর্তন'], ['deduction', 'কর্তন'],
  ['Absent deduction', 'অনুপস্থিতি কর্তন'], ['Late deduction', 'দেরি কর্তন'], ['Early leave', 'আগে চলে যাওয়া'],
  ['Unauthorized punch', 'অননুমোদিত পাঞ্চ'], ['Unauthorized records', 'অননুমোদিত রেকর্ড'], ['Working hour', 'কর্মঘণ্টা'],
  ['Attendance correction', 'হাজিরা সংশোধন'], ['Correction', 'সংশোধন'], ['Missing punch', 'অনুপস্থিত পাঞ্চ'], ['Missing / one punch', 'অনুপস্থিত / একটি পাঞ্চ'],
  ['Multiple punch', 'একাধিক পাঞ্চ'], ['Multiple / overnight shift', 'একাধিক / রাতব্যাপী শিফট'], ['overnight', 'রাতব্যাপী'],
  ['In / Out punch', 'In / Out পাঞ্চ'], ['Mobile app', 'মোবাইল অ্যাপ'], ['mobile app', 'মোবাইল অ্যাপ'], ['App punch', 'অ্যাপ পাঞ্চ'], ['app punch', 'অ্যাপ পাঞ্চ'],
  ['Device punch', 'ডিভাইস পাঞ্চ'], ['device punch', 'ডিভাইস পাঞ্চ'], ['Device info', 'ডিভাইস তথ্য'], ['Job card', 'জব কার্ড'], ['job card', 'জব কার্ড'],
  ['Attendance list', 'হাজিরা তালিকা'], ['Attendance process', 'হাজিরা প্রসেস'], ['Manual process bulk', 'ম্যানুয়াল প্রসেস (বাল্ক)'], ['Manual process', 'ম্যানুয়াল প্রসেস'],
  ['Biometric create', 'বায়োমেট্রিক পাঞ্চ তৈরি'], ['App / manual punch create', 'অ্যাপ / ম্যানুয়াল পাঞ্চ তৈরি'], ['App / Web punch create', 'অ্যাপ / ওয়েব পাঞ্চ তৈরি'],
  ['My punches / app status / today', 'আমার পাঞ্চ / অ্যাপ অবস্থা / আজ'], ['User attendance status/summary/profile', 'ইউজারের হাজিরা অবস্থা/সারাংশ/প্রোফাইল'],
  ['Employee check-in list / activity', 'কর্মীর চেক-ইন তালিকা / কার্যক্রম'], ['Company create', 'কোম্পানি তৈরি'], ['User / permission', 'ইউজার / অনুমতি'],
  ['Leave delete', 'ছুটি মুছে ফেলা'], ['Attendance list / job card / device info', 'হাজিরা তালিকা / জব কার্ড / ডিভাইস তথ্য'],
  ['Login / Employee / User', 'লগইন / কর্মী / ইউজার'],
  ['Delete', 'মুছে ফেলা'], ['delete', 'মুছে ফেলা'], ['Approval', 'অনুমোদন'], ['approval', 'অনুমোদন'], ['approve', 'অনুমোদন'], ['reject', 'বাতিল'],

  // core HR terms
  ['Payroll Admin', 'পে-রোল অ্যাডমিন'], ['HR Admin', 'HR অ্যাডমিন'], ['Dev/DBA', 'ডেভেলপার/DBA'],
  ['Attendance', 'হাজিরা'], ['attendance', 'হাজিরা'], ['Payroll', 'পে-রোল'], ['payroll', 'পে-রোল'],
  ['Salary', 'বেতন'], ['salary', 'বেতন'], ['Leave', 'ছুটি'], ['leave', 'ছুটি'], ['Settings', 'সেটিংস'], ['Setting', 'সেটিং'],
  ['Roster Missing', 'Roster Missing (রোস্টার নেই)'], ['Roster missing', 'রোস্টার নেই'], ['Roster', 'রোস্টার'], ['roster', 'রোস্টার'],
  ['Shift', 'শিফট'], ['shift', 'শিফট'], ['shifts', 'শিফট'], ['Punch', 'পাঞ্চ'], ['punch', 'পাঞ্চ'], ['punches', 'পাঞ্চ'],
  ['Weekend', 'সাপ্তাহিক ছুটি'], ['weekend', 'সাপ্তাহিক ছুটি'], ['Holiday', 'সরকারি ছুটি'], ['holiday', 'সরকারি ছুটি'],
  ['Overtime', 'ওভারটাইম'], ['overtime', 'ওভারটাইম'], ['Late', 'দেরি'], ['late', 'দেরি'], ['Absent', 'অনুপস্থিত'], ['absent', 'অনুপস্থিত'],
  ['Present', 'উপস্থিত'], ['present', 'উপস্থিত'], ['Payable', 'বেতনযোগ্য'], ['payable', 'বেতনযোগ্য'],
  ['Worker', 'ওয়ার্কার'], ['Staff', 'স্টাফ'], ['Contractual', 'চুক্তিভিত্তিক'], ['Permanent', 'স্থায়ী'], ['Backend', 'ব্যাকএন্ড'], ['Management', 'ম্যানেজমেন্ট'],
  ['Regular', 'রেগুলার'], ['regular', 'নিয়মিত'], ['compliance', 'কমপ্লায়েন্স'], ['Compliance', 'কমপ্লায়েন্স'], ['separation', 'অব্যাহতি'], ['Separation', 'অব্যাহতি'],
  ['Final settlement', 'চূড়ান্ত নিষ্পত্তি'], ['service benefit', 'সার্ভিস বেনিফিট'], ['notice pay', 'নোটিশ পে'], ['Employee type', 'কর্মীর ধরন'], ['employee type', 'কর্মীর ধরন'],
  ['Employee', 'কর্মী'], ['employee', 'কর্মী'], ['Duty type', 'ডিউটির ধরন'], ['Leave types', 'ছুটির ধরন'], ['Leave soft-delete', 'ছুটি soft-delete'],
  ['Gross', 'গ্রস'], ['Basic', 'বেসিক'], ['Bonus', 'বোনাস'], ['bonus', 'বোনাস'], ['Stamp', 'স্ট্যাম্প'], ['stamp', 'স্ট্যাম্প'],
  ['Advance', 'অগ্রিম'], ['Tax', 'কর'], ['Punishment', 'শাস্তি'], ['punishment', 'শাস্তি'], ['Night Shift', 'নাইট শিফট'], ['Night', 'নাইট'], ['night', 'নাইট'],
  ['General', 'জেনারেল'], ['Evening', 'ইভনিং'], ['Cash', 'নগদ'], ['Casual', 'ক্যাজুয়াল'], ['Sick', 'অসুস্থতা'], ['Annual', 'বার্ষিক'], ['Maternity', 'মাতৃত্বকালীন'], ['Lieu', 'বদলি (Lieu)'],
  ['Friday', 'শুক্রবার'], ['Tuesday', 'মঙ্গলবার'], ['Home office', 'হোম অফিস'], ['Home Office', 'হোম অফিস'], ['food allowance', 'খাদ্য ভাতা'], ['food', 'খাদ্য'],
  ['Tiffin', 'টিফিন'], ['Min OT', 'ন্যূনতম OT'], ['Minimum working time', 'ন্যূনতম কর্মসময়'], ['minimum working time', 'ন্যূনতম কর্মসময়'], ['min working time', 'ন্যূনতম কর্মসময়'],
  ['min working', 'ন্যূনতম কর্মসময়'], ['min OT', 'ন্যূনতম OT'], ['break', 'বিরতি'], ['breaks', 'বিরতি'], ['Break', 'বিরতি'],
  ['acceptable late', 'গ্রহণযোগ্য দেরি'], ['punch window', 'পাঞ্চ উইন্ডো'], ['window', 'উইন্ডো'], ['session', 'সেশন'], ['sessions', 'সেশন'], ['Session', 'সেশন'],
  ['Session list', 'সেশন তালিকা'], ['break list', 'বিরতি তালিকা'],
  ['first', 'প্রথম'], ['last', 'শেষ'], ['Status', 'অবস্থা'], ['status', 'অবস্থা'], ['pending', 'অপেক্ষমাণ'], ['approved', 'অনুমোদিত'], ['rejected', 'বাতিল'], ['deleted', 'মুছে ফেলা'],
  ['Exception', 'ব্যতিক্রম'], ['exception', 'ব্যতিক্রম'], ['error', 'ত্রুটি'], ['Error', 'ত্রুটি'], ['warning', 'সতর্কবার্তা'], ['Warning', 'সতর্কবার্তা'],
  ['log', 'লগ'], ['Log', 'লগ'], ['cache', 'ক্যাশ'], ['Static cache', 'স্ট্যাটিক ক্যাশ'], ['static', 'স্ট্যাটিক'], ['restart', 'রিস্টার্ট'],
  ['response', 'রেসপন্স'], ['request', 'রিকোয়েস্ট'], ['route params', 'route প্যারামিটার'], ['credentials', 'লগইন তথ্য'],
  ['Process', 'প্রসেস'], ['process', 'প্রসেস'], ['processing', 'প্রসেসিং'], ['Processing', 'প্রসেসিং'], ['re-process', 'পুনঃপ্রসেস'],
  ['code', 'কোড'], ['Code', 'কোড'], ['table', 'টেবিল'], ['tables', 'টেবিল'], ['column', 'কলাম'], ['row', 'সারি'], ['menu', 'মেনু'], ['Menu', 'মেনু'], ['page', 'পেজ'], ['pages', 'পেজ'],
  ['data', 'ডাটা'], ['Database', 'ডাটাবেস'], ['database', 'ডাটাবেস'], ['query', 'কুয়েরি'], ['script', 'স্ক্রিপ্ট'], ['Script', 'স্ক্রিপ্ট'], ['scripts', 'স্ক্রিপ্ট'],
  ['branch', 'ব্রাঞ্চ'], ['working tree', 'working tree (চলতি কোড)'], ['commit', 'commit'], ['build', 'বিল্ড'], ['upgrade', 'আপগ্রেড'], ['backup', 'ব্যাকআপ'], ['staging', 'স্টেজিং'],
  ['production', 'প্রোডাকশন'], ['Production', 'প্রোডাকশন'], ['local', 'লোকাল'], ['snapshot', 'স্ন্যাপশট'], ['template', 'টেমপ্লেট'], ['Template', 'টেমপ্লেট'],
  ['device', 'ডিভাইস'], ['Device', 'ডিভাইস'], ['source', 'উৎস'], ['Source', 'উৎস'], ['sync', 'সিঙ্ক'], ['Sync', 'সিঙ্ক'], ['import', 'ইমপোর্ট'],
  ['Mobile', 'মোবাইল'], ['App', 'অ্যাপ'], ['app', 'অ্যাপ'], ['Web', 'ওয়েব'], ['Manual', 'ম্যানুয়াল'], ['manual', 'ম্যানুয়াল'], ['bulk', 'বাল্ক'], ['Bulk', 'বাল্ক'],
  ['Geo area', 'জিও এলাকা'], ['Geo', 'জিও'], ['Reachability check', 'সংযোগ পরীক্ষা'], ['rate-limit retry', 'rate-limit হলে পুনঃচেষ্টা'], ['parallel', 'সমান্তরাল'],
  ['credential', 'লগইন তথ্য'], ['password', 'পাসওয়ার্ড'], ['masked', 'গোপন রাখা'], ['plain-text', 'সাধারণ লেখায় (plain-text)'], ['secret', 'গোপন তথ্য'], ['key', 'কী'], ['rotate', 'বদলানো'],
  ['Secret store', 'Secret store'], ['encrypted', 'এনক্রিপ্টেড'], ['parameterized', 'প্যারামিটারাইজড'], ['SQL injection', 'SQL injection'],
  ['Remote', 'রিমোট'], ['remote', 'রিমোট'], ['Server', 'সার্ভার'], ['server', 'সার্ভার'], ['Company', 'কোম্পানি'], ['company', 'কোম্পানি'],
  ['Mechanism', 'পদ্ধতি'], ['Background', 'ব্যাকগ্রাউন্ড'], ['Background jobs', 'ব্যাকগ্রাউন্ড জব'], ['Authentication', 'অথেনটিকেশন'],
  ['Backend API', 'ব্যাকএন্ড API'], ['Web UI', 'ওয়েব UI'], ['Web UI / API', 'ওয়েব UI / API'], ['Tenant', 'টেন্যান্ট'], ['tenant', 'টেন্যান্ট'],
  ['Company Code / ID', 'কোম্পানি কোড / ID'], ['Punch source', 'পাঞ্চ উৎস'], ['Asset tables', 'সম্পদ টেবিল'], ['App attendance (Geo) tables', 'অ্যাপ হাজিরা (জিও) টেবিল'],
  ['DB schema / migration', 'DB স্কিমা / migration'], ['External punch approval', 'বাহ্যিক পাঞ্চ অনুমোদন'], ['Device punch পড়া', 'ডিভাইস পাঞ্চ পড়া'],
  ['Promotion', 'পদোন্নতি'], ['Holiday / Weekend', 'সরকারি ছুটি / সাপ্তাহিক ছুটি'],
  ['Trigger', 'ট্রিগার'], ['Input', 'ইনপুট'], ['Output', 'আউটপুট'], ['Formula', 'সূত্র'], ['Validation', 'যাচাই'], ['Fallback', 'বিকল্প'],
  ['Change area', 'পরিবর্তনের ক্ষেত্র'], ['Mollah Fashion', 'Mollah Fashion'], ['Simon Heritage', 'Simon Heritage'], ['Marico', 'Marico'], ['TMC Hospital', 'TMC Hospital'], ['RND', 'RND'],
  ['Pendulum', 'Pendulum'], ['Idesk360', 'Idesk360'],

  ['permission', 'অনুমতি'], ['Permission', 'অনুমতি'], ['migration', 'মাইগ্রেশন'], ['migrations', 'মাইগ্রেশন'], ['Multiplier', 'Multiplier (গুণক)'],
  ['type', 'ধরন'], ['soft-delete', 'সফট-ডিলিট'], ['soft-deleted', 'সফট-ডিলিট করা'], ['Start', 'শুরু'], ['start', 'শুরু'], ['end', 'শেষ'],
  ['policy', 'নীতি'], ['policies', 'নীতি'], ['Policy', 'নীতি'], ['Nov', 'নভেম্বর'], ['Dec', 'ডিসেম্বর'], ['path', 'পথ'], ['duty', 'ডিউটি'],
  ['complete-duty', 'পূর্ণ-ডিউটি'], ['shared', 'শেয়ার্ড'], ['stay', 'অবস্থানকাল'], ['Stay', 'অবস্থানকাল'], ['external', 'বাহ্যিক'], ['External', 'বাহ্যিক'],
  ['complete', 'সম্পূর্ণ'], ['check', 'চেক'], ['connection', 'সংযোগ'], ['effective date', 'কার্যকর তারিখ'], ['time', 'সময়'], ['times', 'সময়'],
  ['setup', 'সেটআপ'], ['module', 'মডিউল'], ['Deploy', 'ডিপ্লয়'], ['deploy', 'ডিপ্লয়'], ['deployment', 'ডিপ্লয়মেন্ট'], ['views', 'ভিউ'], ['view', 'ভিউ'],
  ['Documentation', 'ডকুমেন্টেশন'], ['split', 'ভাগ'], ['non-manual', 'ম্যানুয়াল নয় এমন'], ['read', 'পড়া'], ['stored procedure', 'স্টোরড প্রসিডিউর'],
  ['progress', 'অগ্রগতি'], ['current', 'বর্তমান'], ['Home-office', 'হোম-অফিস'], ['Selected date', 'নির্বাচিত তারিখ'], ['Emp', 'কর্মী'], ['Employer', 'নিয়োগকর্তা'],
  ['reload', 'পুনরায় লোড'], ['Admin', 'অ্যাডমিন'], ['save', 'সেভ'], ['Old', 'পুরনো'], ['rule', 'নিয়ম'], ['analysis', 'বিশ্লেষণ'], ['usage', 'ব্যবহার'], ['Usage', 'ব্যবহার'],
  ['counts', 'গণনা'], ['early', 'আগে'], ['unauthorized', 'অননুমোদিত'], ['records', 'রেকর্ড'], ['record', 'রেকর্ড'], ['object', 'অবজেক্ট'], ['Comparison', 'তুলনা'],
  ['receiver', 'রিসিভার'], ['per', 'প্রতি'], ['foreign key', 'ফরেন কী'], ['filter', 'ফিল্টার'], ['level', 'স্তর'], ['Master prompt', 'মাস্টার প্রম্পট'],
  ['dev/test', 'ডেভ/টেস্ট'], ['event', 'ইভেন্ট'], ['agent', 'এজেন্ট'], ['line', 'লাইন'], ['precedence', 'অগ্রাধিকার ক্রম'], ['dictionary', 'ডিকশনারি'],
  ['message', 'বার্তা'], ['balance', 'ব্যালেন্স'], ['Normal', 'সাধারণ'], ['method', 'মেথড'], ['Method', 'মেথড'], ['Grant OT', 'অনুমোদিত (Grant) OT'], ['serial', 'সিরিয়াল'],
  ['brand', 'ব্র্যান্ড'], ['profile', 'প্রোফাইল'], ['fields', 'ফিল্ড'], ['Loan', 'ঋণ'], ['sheet', 'শীট'], ['new', 'নতুন'], ['unreachable', 'কখনো চলে না'],
  ['concatenated', 'জোড়া লাগানো'], ['insert', 'ইনসার্ট'], ['invalidate', 'বাতিল (invalidate)'], ['Review', 'রিভিউ'], ['Debug', 'ডিবাগ'], ['both', 'দুটোই'],
  ['apply', 'প্রয়োগ'], ['Bank', 'ব্যাংক'], ['acceptable', 'গ্রহণযোগ্য'], ['Architecture', 'আর্কিটেকচার'], ['scalar function', 'স্কেলার ফাংশন'], ['function', 'ফাংশন'],
  ['Transaction rollback', 'ট্রানজ্যাকশন rollback'], ['version', 'সংস্করণ'], ['audit log', 'অডিট লগ'], ['format', 'ফরম্যাট'], ['translation', 'অনুবাদ'],
  ['name', 'নাম'], ['Description', 'বিবরণ'], ['card', 'কার্ড'], ['numbers', 'নম্বর'], ['brand', 'ব্র্যান্ড'], ['Bearer', 'Bearer'],
  ['Payslip', 'পে-স্লিপ'], ['payslip', 'পে-স্লিপ'], ['Application', 'আবেদন'], ['edit', 'এডিট'], ['block', 'ব্লক'], ['Server-side', 'সার্ভারে তৈরি'],
  ['Next', 'পরবর্তী'], ['next', 'পরবর্তী'], ['day', 'দিন'], ['days', 'দিন'], ['Day', 'দিন'], ['date', 'তারিখ'], ['Date', 'তারিখ'], ['dates', 'তারিখ'],
  ['month', 'মাস'], ['Month', 'মাস'], ['year', 'বছর'], ['hour', 'ঘণ্টা'], ['hours', 'ঘণ্টা'], ['minute', 'মিনিট'], ['minutes', 'মিনিট'],
  ['calendar', 'ক্যালেন্ডার'], ['range', 'পরিসর'], ['single', 'একক'], ['default', 'ডিফল্ট'], ['Default', 'ডিফল্ট'],
  ['and', 'এবং'], ['or', 'অথবা'], ['with', 'সহ'], ['without', 'ছাড়া'], ['only', 'শুধু'], ['not', 'না'], ['yes', 'হ্যাঁ'], ['Yes', 'হ্যাঁ'], ['No', 'না'], ['no', 'না'],
  ['found', 'পাওয়া গেছে'], ['missing', 'নেই'], ['create', 'তৈরি'], ['update', 'আপডেট'], ['list', 'তালিকা'], ['status/approval', 'অবস্থা/অনুমোদন'],
  ['Others', 'অন্যান্য'], ['Other', 'অন্যান্য'], ['other', 'অন্যান্য'], ['etc', 'ইত্যাদি'], ['else', 'অন্যথায়'], ['rate', 'হার'], ['Rate', 'হার'],
  ['Sorted', 'সাজানো'], ['sorted', 'সাজানো'], ['sort', 'সাজানো'], ['duplicate', 'ডুপ্লিকেট'], ['first punch', 'প্রথম পাঞ্চ'], ['last punch', 'শেষ পাঞ্চ'],
  ['Start event', 'শুরুর ঘটনা'], ['Steps', 'ধাপ'], ['Decision', 'সিদ্ধান্ত'], ['Role', 'ভূমিকা'],
  ['employees', 'কর্মী'], ['Contractual-Roster', 'চুক্তিভিত্তিক-রোস্টার'], ['Permanent-Roster', 'স্থায়ী-রোস্টার'], ['Worker-Roster', 'ওয়ার্কার-রোস্টার'],
  ['Backend-Regular', 'ব্যাকএন্ড-রেগুলার'], ['Permanent-Regular', 'স্থায়ী-রেগুলার'], ['Worker-Regular', 'ওয়ার্কার-রেগুলার'],
  ['Shift/roster found?', 'শিফট/রোস্টার পাওয়া গেছে?'], ['Full-day approved leave?', 'পূর্ণদিনের অনুমোদিত ছুটি?'],
  ['Special case Type 3?', 'বিশেষ ক্ষেত্র Type 3?'], ['Holiday?', 'সরকারি ছুটি?'], ['Weekend?', 'সাপ্তাহিক ছুটি?'], ['Punch found?', 'পাঞ্চ পাওয়া গেছে?'],
  ['no record', 'রেকর্ড তৈরি হয় না'], ['A default', 'A (ডিফল্ট)'], ['payable 1', 'বেতনযোগ্য 1'], ['by config', 'কনফিগ অনুযায়ী'],
];

const MAP = new Map();
G.forEach(([e, b]) => { if (!MAP.has(e.toLowerCase())) MAP.set(e.toLowerCase(), b); });
// exact-case overrides (where case changes meaning)
const CASE = new Map(G.map(([e, b]) => [e, b]));
const esc = s => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const keys = [...new Set(G.map(g => g[0]))].sort((a, b) => b.length - a.length);
const GLOSS = new RegExp('(?<![A-Za-z0-9])(?:' + keys.map(esc).join('|') + ')(?![A-Za-z0-9])', 'gi');

const CODE = new RegExp([
  String.raw`"[^"]*"|“[^”]*”`,
  String.raw`https?:\/\/[^\s,;]+`,
  String.raw`(?:~\/|\/api\/|\/hrms\/|CW-HRMS-(?:24|API|Mobile)\/|Controllers\/|Implementation\/|DatabaseScripts\/|classes\/|attendance\/|hrms\/|payroll\/)[^\s,;"“”]*`,
  String.raw`[\w\-\/]*\.(?:aspx|cs|sql|json|config|js|csproj|Master)\b(?::[\d\-]+)?`,
  String.raw`\b\w+="[^"]*"`,
  String.raw`\b\w+=\w+`,
  String.raw`\b\w*_\w*\b`,
  String.raw`\b[A-Za-z]\w*\.[A-Za-z]\w*(?:\.\w+)*\b`,
  String.raw`\b[A-Za-z0-9]*[a-z][A-Z][A-Za-z0-9]*\b`,
  String.raw`\b\w+\(\)`,
].join('|'), 'g');

const CS_ONLY = new Set(['Floor', 'No', 'Open', 'Old', 'Start']);
const residual = new Map();
function T(input) {
  if (input === null || input === undefined) return input;
  if (typeof input !== 'string') return input;
  const s = input;
  if (Object.prototype.hasOwnProperty.call(EXACT, s.trim())) return EXACT[s.trim()];
  const saved = [];
  let x = s.replace(CODE, m => { saved.push(m); return '' + (saved.length - 1) + ''; });
  x = x.replace(GLOSS, m => { if (CASE.has(m)) return CASE.get(m); const k = [...CS_ONLY].find(c => c.toLowerCase() === m.toLowerCase()); if (k && !G.some(g => g[0] === m)) return m; return MAP.get(m.toLowerCase()) ?? m; });
  // record residual english words for review
  x.replace(/(?<![A-Za-z0-9])[A-Za-z][a-z]{2,}(?![A-Za-z0-9])/g, w => { residual.set(w, (residual.get(w) || 0) + 1); return w; });
  return x.replace(/(\d+)/g, (_, i) => saved[+i]);
}
module.exports = { T, residual };
