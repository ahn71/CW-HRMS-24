/*
    Payroll -> Incentive Entry : table
    ----------------------------------
    Built from the CW-HRMS-API entity Entities/Payroll/PayrollIncentive.cs -> dbo.Payroll_Incentive

    One incentive amount per employee per date (unique CompanyId + EmpId + IncentiveDate).
    EmpId is Personnel_EmployeeInfo.EmpId; the Excel gives the proximity number and the API
    matches it to the employee.

    Safe to run more than once: the table / index is only created if missing.

    HOW TO USE
      1. Run this script.
      2. Run AddIncentiveEntryModule.sql (menu module + permissions).
      3. Restart the API and the web app, give the permissions to roles, log in again.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID(N'dbo.Payroll_Incentive', N'U') IS NULL
CREATE TABLE dbo.Payroll_Incentive (
    Id             int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Payroll_Incentive PRIMARY KEY,
    CompanyId      nvarchar(20)  NOT NULL,
    EmpId          nvarchar(50)  NOT NULL,
    IncentiveDate  date          NOT NULL,
    Amount         decimal(18,2) NOT NULL,
    Remarks        nvarchar(500) NULL,
    CreatedAt      datetime2     NOT NULL CONSTRAINT DF_Payroll_Incentive_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CreatedBy      int NULL,
    UpdatedAt      datetime2 NULL,
    UpdatedBy      int NULL
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Payroll_Incentive_Company_Emp_Date' AND object_id = OBJECT_ID(N'dbo.Payroll_Incentive'))
CREATE UNIQUE INDEX UX_Payroll_Incentive_Company_Emp_Date ON dbo.Payroll_Incentive (CompanyId, EmpId, IncentiveDate);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Payroll_Incentive_Company_Date' AND object_id = OBJECT_ID(N'dbo.Payroll_Incentive'))
CREATE INDEX IX_Payroll_Incentive_Company_Date ON dbo.Payroll_Incentive (CompanyId, IncentiveDate) INCLUDE (EmpId, Amount);

COMMIT TRANSACTION;
