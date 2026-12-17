-- Adjustment (Payroll_Punishment) : add AdjustmentType column and expose it (with EmpProximityNo) in v_Payroll_Punishment.
-- Used by payroll/Punishment_OthersPay.aspx (manual entry + Excel import). Safe to run more than once.

IF COL_LENGTH('dbo.Payroll_Punishment', 'AdjustmentType') IS NULL
BEGIN
    ALTER TABLE dbo.Payroll_Punishment ADD AdjustmentType varchar(20) NULL;
END
GO

-- Rows saved before this column existed were all deductions.
UPDATE dbo.Payroll_Punishment SET AdjustmentType = 'Deduction' WHERE AdjustmentType IS NULL;
GO

ALTER VIEW [dbo].[v_Payroll_Punishment]
AS
SELECT        dbo.Payroll_Punishment.PSN, dbo.Payroll_Punishment.CompanyId, dbo.Payroll_Punishment.EmpId, dbo.Payroll_Punishment.PName,
                         dbo.Payroll_Punishment.PAmount, dbo.Payroll_Punishment.MonthName, dbo.Payroll_Punishment.AdjustmentType,
                         dbo.Personnel_EmployeeInfo.EmpName, dbo.HRD_CompanyInfo.CompanyName,
                         dbo.Personnel_EmployeeInfo.EmpCardNo, dbo.Personnel_EmployeeInfo.EmpProximityNo
FROM            dbo.Payroll_Punishment INNER JOIN
                         dbo.Personnel_EmployeeInfo ON dbo.Payroll_Punishment.EmpId = dbo.Personnel_EmployeeInfo.EmpId INNER JOIN
                         dbo.HRD_CompanyInfo ON dbo.Payroll_Punishment.CompanyId = dbo.HRD_CompanyInfo.CompanyId
GO
