/*
    External Attendance Approval + External Attendance Report : userModules / userPermission
    ----------------------------------------------------------------------------------------
    Adds two child modules under the existing Attendance parent module (Url = 'attendance').
    The API builds the menu key as <parentUrl>/<childUrl>, so this produces:

      1) External Attendance Approval
           menu key : attendance/external-attendance-approval   (used in hrms/HRMS.Master)
           route    : hrms/attendance/external-attendance-approval
           page     : ~/hrms/attendance/AttendanceControlPanel/ExternalAttendanceApproval.aspx
           permissions
             View     see pending (status 0) external punches
             Approve  approve them  -> status 1 (counted by attendance processing)
             Reject   reject them   -> status 2 (never counted)

      2) External Attendance Report   (Approval Report / Rejection Report, ?type=approved | rejected)
           menu key : attendance/external-attendance-report
           route    : hrms/attendance/external-attendance-report
           page     : ~/hrms/attendance/AttendanceControlPanel/ExternalAttendanceReport.aspx
           permissions
             View     see both reports (who approved / rejected and when)

    The pages look the Approve / Reject permission up by module Url + PermissionName, so do not
    rename them. Both pages also limit employees to the user's data access level.

    Safe to run more than once: existing rows are skipped. IDs come from IDENTITY.

    HOW TO USE
      1. Run UpdateExternalPunchStatusForApproval.sql (marks old device punches as approved).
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

DECLARE @Modules TABLE (Seq int, ModuleName nvarchar(150), Url nvarchar(150), PhysicalLocation nvarchar(300));
INSERT INTO @Modules VALUES
    (1, N'External Attendance Approval', N'external-attendance-approval', N'~/hrms/attendance/AttendanceControlPanel/ExternalAttendanceApproval.aspx'),
    (2, N'External Attendance Report',   N'external-attendance-report',   N'~/hrms/attendance/AttendanceControlPanel/ExternalAttendanceReport.aspx');

DECLARE @Perms TABLE (ModuleSeq int, Seq int, PermissionName nvarchar(100));
INSERT INTO @Perms VALUES
    (1, 1, N'View'), (1, 2, N'Approve'), (1, 3, N'Reject'),
    (2, 1, N'View');

DECLARE @M int = 1, @MName nvarchar(150), @MUrl nvarchar(150), @MPath nvarchar(300);
DECLARE @P int, @PName nvarchar(100);
WHILE @M <= (SELECT MAX(Seq) FROM @Modules)
BEGIN
    SELECT @MName = ModuleName, @MUrl = Url, @MPath = PhysicalLocation FROM @Modules WHERE Seq = @M;

    SET @ChildId = NULL;
    SELECT @ChildId = ModuleID FROM userModules WHERE ParentID = @ParentId AND Url = @MUrl;
    IF @ChildId IS NULL
    BEGIN
        SET @ModOrder += 1;
        INSERT INTO userModules (ModuleName, ParentID, Url, PhysicalLocation, IsActive, Ordering, IconClass, CreatedAt, CreatedBy)
        VALUES (@MName, @ParentId, @MUrl, @MPath, 1, @ModOrder, NULL, @Now, @CreatedBy);
        SET @ChildId = SCOPE_IDENTITY();
    END

    SET @P = 1;
    WHILE @P <= (SELECT MAX(Seq) FROM @Perms WHERE ModuleSeq = @M)
    BEGIN
        SELECT @PName = PermissionName FROM @Perms WHERE ModuleSeq = @M AND Seq = @P;
        IF NOT EXISTS (SELECT 1 FROM userPermission WHERE ModuleID = @ChildId AND PermissionName = @PName)
        BEGIN
            SET @PermOrder += 1;
            INSERT INTO userPermission (PermissionName, Url, PhysicalLocation, Ordering, CreatedAt, CreatedBy, ModuleID, IsActive)
            VALUES (@PName, N'', N'', @PermOrder, @Now, @CreatedBy, @ChildId, 1);
        END
        SET @P += 1;
    END

    SET @M += 1;
END

COMMIT TRANSACTION;

/* result */
SELECT m.ModuleID, m.ModuleName, m.ParentID, m.Url, m.PhysicalLocation,
       STUFF((SELECT ',' + CAST(p.UserPermId AS varchar) + ':' + p.PermissionName
              FROM userPermission p WHERE p.ModuleID = m.ModuleID ORDER BY p.Ordering
              FOR XML PATH('')), 1, 1, '') AS Permissions
FROM userModules m
WHERE m.ParentID = @ParentId AND m.Url IN (N'external-attendance-approval', N'external-attendance-report');
