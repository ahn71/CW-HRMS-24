CREATE VIEW [dbo].[v_Payroll_Punishment]
AS
SELECT        dbo.Payroll_Punishment.PSN, dbo.Payroll_Punishment.CompanyId, dbo.Payroll_Punishment.EmpId, dbo.Payroll_Punishment.PName, 
                         dbo.Payroll_Punishment.PAmount, dbo.Payroll_Punishment.MonthName, dbo.Personnel_EmployeeInfo.EmpName, dbo.HRD_CompanyInfo.CompanyName, 
                         dbo.Personnel_EmployeeInfo.EmpCardNo
FROM            dbo.Payroll_Punishment INNER JOIN
                         dbo.Personnel_EmployeeInfo ON dbo.Payroll_Punishment.EmpId = dbo.Personnel_EmployeeInfo.EmpId INNER JOIN
                         dbo.HRD_CompanyInfo ON dbo.Payroll_Punishment.CompanyId = dbo.HRD_CompanyInfo.CompanyId


