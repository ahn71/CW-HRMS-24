/*
    Manually Monthly Count -> userModules / userPermission
    ------------------------------------------------------
    Adds a child module "Manually Monthly Count" under the existing Attendance
    parent module (Url = 'attendance'). The API builds the menu key as
    <parentUrl>/<childUrl>, so this produces:

        menu key : attendance/manually-monthly   (used in hrms/HRMS.Master)
        route    : hrms/attendance/manually-monthly
        page     : ~/attendance/manual_attendance_monthly.aspx

    Permission rows View / Add are created so the page can be ticked
    on a role in Access Control -> User Roles.

    Safe to run more than once: existing rows are skipped. IDs come from IDENTITY,
    so nothing here is hard-coded.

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

SELECT @ParentId = ModuleID FROM userModules WHERE ParentID = 0 AND Url = N'attendance';
IF @ParentId IS NULL
    THROW 50001, 'Attendance parent module (Url = ''attendance'') was not found.', 1;

SELECT @ChildId = ModuleID FROM userModules WHERE ParentID = @ParentId AND Url = N'manually-monthly';
IF @ChildId IS NULL
BEGIN
    SET @ModOrder += 1;
    INSERT INTO userModules (ModuleName, ParentID, Url, PhysicalLocation, IsActive, Ordering, IconClass, CreatedAt, CreatedBy)
    VALUES (N'Manually Monthly Count', @ParentId, N'manually-monthly', N'~/attendance/manual_attendance_monthly.aspx', 1, @ModOrder, NULL, @Now, @CreatedBy);
    SET @ChildId = SCOPE_IDENTITY();
END

DECLARE @PermNames TABLE (Seq int, PermissionName nvarchar(100));
INSERT INTO @PermNames VALUES (1, N'View'), (2, N'Add');

DECLARE @P int = 1, @PName nvarchar(100);
WHILE @P <= 2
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
