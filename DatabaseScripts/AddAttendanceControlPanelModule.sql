/*
    Attendance Control Panel -> App Attendance Control : userModules / userPermission
    ----------------------------------------------------------------------------------
    Adds a child module under the existing Attendance parent module (Url = 'attendance').
    The API builds the menu key as <parentUrl>/<childUrl>, so this produces:

        menu key : attendance/app-attendance-control   (used in hrms/HRMS.Master)
        route    : hrms/attendance/app-attendance-control
        page     : ~/hrms/attendance/AttendanceControlPanel/AppAttendanceControl.aspx

    Permissions (tick them on a role in Access Control -> User Roles):
        View    see the page, employees and areas
        Add     create areas, give employees app access + areas
        Update  edit areas, change employees' areas, enable / disable app attendance
        Delete  delete unused areas, remove employees' app setup

    The API enforces these (api/AttendanceControlPanel/...), and also limits the employees to the
    user's data access level (all / own department / permitted departments / own record).

    Safe to run more than once: existing rows are skipped. IDs come from IDENTITY.

    HOW TO USE
      1. Run CreateAttendanceControlPanelTables.sql first.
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

SELECT @ParentId = ModuleID FROM userModules WHERE ParentID = 0 AND Url = N'attendance';
IF @ParentId IS NULL
    THROW 50001, 'Attendance parent module (Url = ''attendance'') was not found.', 1;

SELECT @ChildId = ModuleID FROM userModules WHERE ParentID = @ParentId AND Url = N'app-attendance-control';
IF @ChildId IS NULL
BEGIN
    SET @ModOrder += 1;
    INSERT INTO userModules (ModuleName, ParentID, Url, PhysicalLocation, IsActive, Ordering, IconClass, CreatedAt, CreatedBy)
    VALUES (N'App Attendance Control', @ParentId, N'app-attendance-control',
            N'~/hrms/attendance/AttendanceControlPanel/AppAttendanceControl.aspx', 1, @ModOrder, NULL, @Now, @CreatedBy);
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
