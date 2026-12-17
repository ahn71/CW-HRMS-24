/*
    Settings -> Holiday Allowance Setting : userModules / userPermission
    --------------------------------------------------------------------
    Adds a child module under the top level Settings module (Url = 'settings'):

        menu key : settings/holiday-allowance-setting   (already used in hrms/HRMS.Master)
        route    : hrms/settings/holiday-allowance-setting
        page     : ~/payroll/HolidayAllowence.aspx

    Safe to run more than once: existing rows are skipped. IDs come from IDENTITY.

    HOW TO USE
      1. Run this script. Change @CreatedBy below if user id 1 is not your admin.
      2. Restart the API + web app (routes are registered at startup).
      3. Give the new permissions to roles (Access Control > User Roles), log in again.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @CreatedBy int = 1;
DECLARE @Now datetime2 = SYSDATETIME();
DECLARE @ParentId int, @ChildId int;
DECLARE @ModOrder int = (SELECT ISNULL(MAX(Ordering), 0) FROM userModules);
DECLARE @PermOrder int = (SELECT ISNULL(MAX(Ordering), 0) FROM userPermission);

SELECT TOP 1 @ParentId = ModuleID FROM userModules WHERE ParentID = 0 AND Url = N'settings' ORDER BY ModuleID;
IF @ParentId IS NULL
    THROW 50001, 'Settings module (ParentID = 0, Url = ''settings'') was not found.', 1;

SELECT @ChildId = ModuleID FROM userModules WHERE ParentID = @ParentId AND Url = N'holiday-allowance-setting';
IF @ChildId IS NULL
BEGIN
    INSERT INTO userModules (ModuleName, ParentID, Url, PhysicalLocation, IsActive, Ordering, IconClass, CreatedAt, CreatedBy)
    VALUES (N'Holiday Allowance Setting', @ParentId, N'holiday-allowance-setting', N'~/payroll/HolidayAllowence.aspx', 1, @ModOrder + 1, NULL, @Now, @CreatedBy);
    SET @ChildId = SCOPE_IDENTITY();
END

INSERT INTO userPermission (PermissionName, Url, PhysicalLocation, Ordering, CreatedAt, CreatedBy, ModuleID, IsActive)
SELECT n.PermissionName, N'', N'', @PermOrder + n.Seq, @Now, @CreatedBy, @ChildId, 1
FROM (VALUES (1, N'View'), (2, N'Add'), (3, N'Update'), (4, N'Delete')) n (Seq, PermissionName)
WHERE NOT EXISTS (SELECT 1 FROM userPermission p WHERE p.ModuleID = @ChildId AND p.PermissionName = n.PermissionName)
ORDER BY n.Seq;

COMMIT TRANSACTION;

/* result */
SELECT m.ModuleID, m.ModuleName, m.ParentID, m.Url, m.PhysicalLocation, p.UserPermId, p.PermissionName
FROM userModules m
JOIN userPermission p ON p.ModuleID = m.ModuleID
WHERE m.ModuleID = @ChildId
ORDER BY p.Ordering;
