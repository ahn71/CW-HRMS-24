/*
    TMC : columns the login API needs (API migrations 20240910045439, 20240910072609,
    20240922180758 - 20240923064517, 20240923103937)

    Adds nullable columns and sets the data access level of the Super Admin role.
    Safe to run more than once: existing columns are skipped.
    Take a backup first and check that the right database is selected.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 15000;
BEGIN TRANSACTION;

IF COL_LENGTH('dbo.users', 'IsApprovingAuthority') IS NULL
    ALTER TABLE dbo.users ADD IsApprovingAuthority bit NULL;
IF COL_LENGTH('dbo.users', 'UserImage') IS NULL
    ALTER TABLE dbo.users ADD UserImage nvarchar(200) NULL;
IF COL_LENGTH('dbo.users', 'DataAccessPermission') IS NULL
    ALTER TABLE dbo.users ADD DataAccessPermission nvarchar(max) NULL;
-- 1 = Only Me, 2 = Own Department, 3 = All, 4 = Custom (set per role on the User Roles page)
IF COL_LENGTH('dbo.userRoles', 'DataAccessLevel') IS NULL
    ALTER TABLE dbo.userRoles ADD DataAccessLevel int NULL;

-- Login fails while a role has no level: give Super Admin 'All' (only if still empty)
EXEC('UPDATE dbo.userRoles SET DataAccessLevel = 3 WHERE UserRoleName = N''Super Admin'' AND DataAccessLevel IS NULL');

COMMIT TRANSACTION;

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE (TABLE_NAME = 'users' AND COLUMN_NAME IN ('IsApprovingAuthority', 'UserImage', 'DataAccessPermission'))
   OR (TABLE_NAME = 'userRoles' AND COLUMN_NAME = 'DataAccessLevel');