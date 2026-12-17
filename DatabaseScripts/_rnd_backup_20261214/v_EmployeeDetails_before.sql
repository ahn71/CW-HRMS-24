CREATE VIEW dbo.v_EmployeeDetails
AS
SELECT dbo.Personnel_EmployeeInfo.EmpId, unit.UnitId, unit.UnitName, dbo.Personnel_EmployeeInfo.EmpName, dbo.Personnel_EmployeeInfo.EmpNameBn, dbo.Personnel_EmpCurrentStatus.DptId, dbo.HRD_Department.DptName, dbo.Personnel_EmpCurrentStatus.DsgId, 
             dbo.HRD_Designation.DsgName, dbo.Personnel_EmpCurrentStatus.EmpCardNo, dbo.Personnel_EmployeeInfo.EmpProximityNo, dbo.Personnel_EmpCurrentStatus.EmpStatus, dbo.Personnel_EmployeeInfo.EmpStartLunch, dbo.Personnel_EmployeeInfo.EmpEndLunch, 
             dbo.Personnel_EmployeeInfo.EmpShiftStartDate, dbo.Personnel_EmployeeInfo.EmpJoiningDate, dbo.Personnel_EmployeeInfo.EarnedLeave, dbo.Personnel_EmployeeInfo.EarnedLeaveEffectedFrom, dbo.Personnel_EmployeeInfo.BonusType, 
             dbo.Personnel_EmployeeInfo.EmpPicture, dbo.Personnel_EmpCurrentStatus.SalaryType, dbo.Personnel_EmpCurrentStatus.EmpPresentSalary, dbo.Personnel_EmpCurrentStatus.BasicSalary, dbo.Personnel_EmpCurrentStatus.HouseRent, 
             dbo.Personnel_EmpCurrentStatus.ConvenceAllownce, dbo.Personnel_EmpCurrentStatus.HolidayAllownce, dbo.Personnel_EmpCurrentStatus.TiffinAllownce, dbo.Personnel_EmpCurrentStatus.NightAllownce, dbo.Personnel_EmpCurrentStatus.AttendanceBonus, 
             dbo.Personnel_EmpCurrentStatus.SN, dbo.Personnel_EmpCurrentStatus.FoodAllownce, dbo.Personnel_EmpCurrentStatus.OthersAllownce, dbo.Personnel_EmployeeInfo.SignatureImage, dbo.Personnel_EmpCurrentStatus.LunchAllownce, 
             dbo.Personnel_EmpCurrentStatus.LunchCount, dbo.Personnel_EmpCurrentStatus.EmpTypeId, dbo.HRD_EmployeeType.EmpType, dbo.HRD_EmpStatus.EmpStatusName, dbo.Personnel_EmpPersonnal.BloodGroup, CONVERT(varchar(7), 
             dbo.Personnel_EmployeeInfo.EmpJoiningDate, 126) AS JoiningMonthYear, dbo.Personnel_EmpPersonnal.Age, dbo.Personnel_EmpCurrentStatus.Remarks, dbo.Personnel_EmpPersonnal.LastEdQualification, dbo.Personnel_EmpPersonnal.NoOfExperience, 
             dbo.Personnel_EmpCurrentStatus.ActiveSalary, dbo.Personnel_EmpCurrentStatus.IsActive, dbo.HRD_CompanyInfo.CompanyName, dbo.Personnel_EmpCurrentStatus.CompanyId, dbo.HRD_Shift.SftName, dbo.Personnel_EmpPersonnal.DateOfBirth, 
             dbo.Personnel_EmpPersonnal.Sex, dbo.Personnel_EmployeeInfo.Type, dbo.Personnel_EmpCurrentStatus.PreTechnicalAllownce, dbo.Personnel_EmpCurrentStatus.TechnicalAllownce, dbo.Personnel_EmployeeInfo.NickName, dbo.Personnel_EmpCurrentStatus.TypeOfChange, 
             dbo.Personnel_EmpPersonnal.RId, dbo.HRD_Religion.RName, dbo.Personnel_EmpCurrentStatus.EffectiveMonth, dbo.HRD_CompanyInfo.Address, HRD_District_1.DstName, dbo.Personnel_EmpAddress.PerCity, dbo.Personnel_EmpCurrentStatus.SftId, 
             dbo.Personnel_EmpCurrentStatus.ShiftTransferDate, dbo.Personnel_EmployeeInfo.ExpireDate, dbo.Personnel_EmpCurrentStatus.GId, dbo.HRD_Group.GName, dbo.Personnel_EmpCurrentStatus.SalaryCount, dbo.Personnel_EmpCurrentStatus.BankId, 
             dbo.Personnel_EmpCurrentStatus.PfMember, dbo.Personnel_EmpCurrentStatus.PfDate, dbo.Personnel_EmpCurrentStatus.PFAmount, dbo.Personnel_EmpCurrentStatus.EmpAccountNo, dbo.Personnel_EmpCurrentStatus.EmpJoinigSalary, 
             dbo.Personnel_EmpCurrentStatus.PreBasicSalary, dbo.Personnel_EmpCurrentStatus.PreFoodAllownce, dbo.Personnel_EmpCurrentStatus.PreConvenceAllownce, dbo.Personnel_EmpCurrentStatus.PreHouseRent, dbo.Personnel_EmpCurrentStatus.PreOthersAllownce, 
             dbo.Personnel_EmpCurrentStatus.PreHolidayAllownce, dbo.Personnel_EmpCurrentStatus.PreTiffinAllownce, dbo.Personnel_EmpCurrentStatus.PreNightAllownce, dbo.Personnel_EmpCurrentStatus.PreAttendanceBonus, dbo.Personnel_EmpCurrentStatus.PreLunchAllownce, 
             dbo.Personnel_EmpCurrentStatus.PreMedicalAllownce, dbo.Personnel_EmpCurrentStatus.MedicalAllownce, dbo.HRD_Designation.Medical, dbo.HRD_Designation.PF_Persent, dbo.HRD_Designation.HouseRent_Persent, dbo.HRD_Department.DptCode, 
             dbo.Personnel_EmpCurrentStatus.CustomOrdering, dbo.HRD_CompanyInfo.CompanyNameBangla, dbo.HRD_CompanyInfo.AddressBangla, dbo.HRD_Designation.DsgNameBn, dbo.HRD_Department.DptNameBn, dbo.HRD_Shift.SftNameBangla, 
             dbo.Personnel_EmpPersonnal.FatherNameBn, dbo.Personnel_EmpAddress.PerVillageBangla, dbo.Personnel_EmpAddress.PerPOBangla, dbo.HRDThanaInfo.ThaNameBangla, dbo.HRD_District.DstBangla, dbo.Personnel_EmpAddress.MobileNo, 
             dbo.Personnel_EmployeeInfo.RealProximityNo, dbo.Personnel_EmployeeInfo.PunchType, dbo.Personnel_EmpCurrentStatus.EmpDutyType, dbo.HRD_CompanyInfo.CompanyLogo, dbo.HRD_Religion.RNameBn, dbo.Personnel_EmpCurrentStatus.PreEmpDutyType, 
             dbo.Personnel_EmpCurrentStatus.OverTime, dbo.Personnel_EmployeeInfo.AuthorizedPerson, dbo.Personnel_EmpCurrentStatus.DormitoryRent, dbo.Personnel_EmpCurrentStatus.Tin, dbo.Personnel_EmpCurrentStatus.IncrementAmount, 
             dbo.Personnel_EmpCurrentStatus.DateofUpdate, dbo.Personnel_EmployeeInfo.IsTransferredToCompliance, dbo.Personnel_EmpCurrentStatus.IsSingleRateOT, dbo.Personnel_EmployeeInfo.WeekendType, dbo.Personnel_EmpPersonnal.EmpVisaNo, 
             dbo.Personnel_EmpCurrentStatus.GrdId, grd.GrdName, dbo.Personnel_EmpCurrentStatus.PreGrdId, pGrd.GrdName AS preGrdName, grd.GrdNameBangla, pGrd.GrdNameBangla AS preGrdNameBangla, dbo.Personnel_EmpCurrentStatus.PreIncomeTax, 
             dbo.Personnel_EmpCurrentStatus.IncomeTax, dbo.Personnel_EmpCurrentStatus.PayerBankId, dbo.Personnel_EmpPersonnal.MotherName, dbo.Personnel_EmpPersonnal.FatherName, dbo.Personnel_EmpPersonnal.NationIDCardNo, dbo.Personnel_EmpPersonnal.Nationality, 
             dbo.Personnel_EmployeeInfo.Weekend
FROM   dbo.HRD_Group RIGHT OUTER JOIN
             dbo.Personnel_EmployeeInfo INNER JOIN
             dbo.Personnel_EmpCurrentStatus ON dbo.Personnel_EmployeeInfo.EmpId = dbo.Personnel_EmpCurrentStatus.EmpId INNER JOIN
             dbo.HRD_Department ON dbo.Personnel_EmpCurrentStatus.DptId = dbo.HRD_Department.DptId INNER JOIN
             dbo.HRD_Designation ON dbo.Personnel_EmpCurrentStatus.DsgId = dbo.HRD_Designation.DsgId INNER JOIN
             dbo.HRD_EmployeeType ON dbo.Personnel_EmpCurrentStatus.EmpTypeId = dbo.HRD_EmployeeType.EmpTypeId INNER JOIN
             dbo.HRD_EmpStatus ON dbo.Personnel_EmpCurrentStatus.EmpStatus = dbo.HRD_EmpStatus.EmpStatus INNER JOIN
             dbo.HRD_CompanyInfo ON dbo.Personnel_EmployeeInfo.CompanyId = dbo.HRD_CompanyInfo.CompanyId LEFT OUTER JOIN
             dbo.HRD_Shift ON dbo.Personnel_EmpCurrentStatus.SftId = dbo.HRD_Shift.SftId LEFT OUTER JOIN
             dbo.HRDGrade AS pGrd ON dbo.Personnel_EmpCurrentStatus.PreGrdId = pGrd.GradeID LEFT OUTER JOIN
             dbo.HRDGrade AS grd ON dbo.Personnel_EmpCurrentStatus.GrdId = grd.GradeID ON dbo.HRD_Group.GId = dbo.Personnel_EmpCurrentStatus.GId LEFT OUTER JOIN
             dbo.HRDThanaInfo INNER JOIN
             dbo.HRD_District ON dbo.HRDThanaInfo.DstId = dbo.HRD_District.DstId RIGHT OUTER JOIN
             dbo.HRD_District AS HRD_District_1 RIGHT OUTER JOIN
             dbo.Personnel_EmpAddress ON HRD_District_1.DstId = dbo.Personnel_EmpAddress.PerCity ON dbo.HRDThanaInfo.ThaId = dbo.Personnel_EmpAddress.PerThanaId ON dbo.Personnel_EmployeeInfo.EmpId = dbo.Personnel_EmpAddress.EmpId LEFT OUTER JOIN
             dbo.HRD_Religion INNER JOIN
             dbo.Personnel_EmpPersonnal ON dbo.HRD_Religion.RId = dbo.Personnel_EmpPersonnal.RId ON dbo.Personnel_EmployeeInfo.EmpId = dbo.Personnel_EmpPersonnal.EmpId LEFT OUTER JOIN
             dbo.HRDUnits AS unit ON dbo.Personnel_EmpCurrentStatus.UnitId = unit.UnitId

