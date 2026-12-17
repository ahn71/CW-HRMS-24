-- Month Setup: employee types saved together are kept as JSON on every row of the group, e.g. [1,3]
-- Each employee type still has its own row in tblMonthSetup (EmptypeId), this column only links them for edit.
IF COL_LENGTH('dbo.tblMonthSetup', 'EmpTypeGroup') IS NULL
BEGIN
    ALTER TABLE dbo.tblMonthSetup ADD EmpTypeGroup NVARCHAR(500) NULL;
END
GO
