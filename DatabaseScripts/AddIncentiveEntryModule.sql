/*
    Payroll -> Incentive Entry : userModules / userPermission
    ---------------------------------------------------------
    Adds a child module "Incentive Entry" under the existing Payroll > Salary module
    (Url = 'salary', the same parent as KPI Configuration). The API builds the menu key as
    <direct parent Url>/<child Url>, so this produces:

        menu key : salary/incentive-entry   (used in hrms/HRMS.Master)
        route    : hrms/salary/incentive-entry
        page     : ~/hrms/payroll/IncentiveEntry.aspx

    Permissions (tick them on a role in Access Control -> User Roles):
        View    see the incentive list
        Add     import from Excel, add a single incentive
        Update  edit / bulk update (an import that replaces a saved amount also needs it)
        Delete  delete / bulk delete

    The API (api/Incentive/...) enforces these, and also limits the employees to the user's
    data access level.

    Safe to run more than once: existing rows are skipped. IDs come from IDENTITY.

    HOW TO USE
      1. Run CreateIncentiveTable.sql first.
      2. Run this script. Change @CreatedBy below if user id 1 is not your admin.
      3. Restart the API + web app (routes are registered at startup).
      4. Give the new permissions to roles (Access Control > User Roles), log in again.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @CreatedBy int = 1;
DECLARE @Now datetime2 = SYSDATETIME();
DECLARE @ParentId int, @ChildId int;
DECLARE @ModOrder int = (SELECT ISNULL(MAX(Ordering), 0) FROM userModules);
DECLARE @PermOrder int = (SELECT ISNULL(MAX(Ordering), 0) FROM userPermission);

/* The menu key is <direct parent Url>/<page Url>, so the parent is the module with Url = 'salary'.
   It is usually nested (Payroll > Salary), so ParentID is not 0. Take the parent of the existing
   KPI Configuration page (key salary/kpi-configuration); if that is missing, any module with Url 'salary'. */
SELECT TOP 1 @ParentId = p.ModuleID
FROM userModules c
JOIN userModules p ON p.ModuleID = c.ParentID
WHERE c.Url = N'kpi-configuration' AND p.Url = N'salary';

IF @ParentId IS NULL
    SELECT TOP 1 @ParentId = m.ModuleID
    FROM userModules m
    WHERE m.Url = N'salary'
    ORDER BY (SELECT COUNT(*) FROM userModules x WHERE x.ParentID = m.ModuleID) DESC, m.ModuleID;

IF @ParentId IS NULL
    THROW 50001, 'Salary module (Url = ''salary'') was not found. Run: SELECT ModuleID, ModuleName, ParentID, Url FROM userModules WHERE Url LIKE ''%salary%'' OR Url LIKE ''%kpi%''', 1;

SELECT @ChildId = ModuleID FROM userModules WHERE ParentID = @ParentId AND Url = N'incentive-entry';
IF @ChildId IS NULL
BEGIN
    SET @ModOrder += 1;
    INSERT INTO userModules (ModuleName, ParentID, Url, PhysicalLocation, IsActive, Ordering, IconClass, CreatedAt, CreatedBy)
    VALUES (N'Incentive Entry', @ParentId, N'incentive-entry', N'~/hrms/payroll/IncentiveEntry.aspx', 1, @ModOrder, NULL, @Now, @CreatedBy);
    SET @ChildId = SCOPE_IDENTITY();
END

DECLARE @PermNames TABLE (Seq int, PermissionName nvarchar(100));
INSERT INTO @PermNames VALUES (1, N'View'), (2, N'Add'), (3, N'Update'), (4, N'Delete');

DECLARE @P int = 1, @PName nvarchar(100);
WHILE @P <= 4
BEGIN
    SELECT @PName = PermissionName FROM @PermNames WHERE Seq = @P;
    IF NOT EXISTS (SELECT 1 FROM userPermission WHERE ModuleID = @ChildId AND PermissionName = @PName)
    BEGIN
        SET @PermOrder += 1;
        INSERT INTO userPermission (PermissionName, Url, PhysicalLocation, Ordering, CreatedAt, CreatedBy, ModuleID, IsActive)
        VALUES (@PName, N'', N'', @PermOrder, @Now, @CreatedBy, @ChildId, 1);
    END
    SET @P += 1;
END

COMMIT TRANSACTION;

/* result */
SELECT m.ModuleID, m.ModuleName, m.ParentID, m.Url, m.PhysicalLocation,
       STUFF((SELECT ',' + CAST(p.UserPermId AS varchar) + ':' + p.PermissionName
              FROM userPermission p WHERE p.ModuleID = m.ModuleID ORDER BY p.Ordering
              FOR XML PATH('')), 1, 1, '') AS Permissions
FROM userModules m
WHERE m.ModuleID = @ChildId;
