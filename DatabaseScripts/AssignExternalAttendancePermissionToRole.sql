/*
    External Attendance Approval / Report : give the permissions to a user role
    ---------------------------------------------------------------------------
    Run AddExternalAttendanceApprovalModule.sql first (it creates the modules + permissions).

    This script adds the new permission ids to userRoles.Permissions of the role(s) you list below.
    Ids already in the role are not added again, and the list keeps its [ ] brackets if it had them,
    so it is safe to run more than once.

    Pick which permissions to give with the @Give... flags:
      Approval page : View / Approve / Reject
      Report page   : View   (Approval Report + Rejection Report)

    After running: the users of that role must log out and log in again.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

/* ======== CHANGE HERE ======== */
DECLARE @Roles TABLE (UserRoleID int PRIMARY KEY);
INSERT INTO @Roles VALUES (1);          -- role id(s), e.g. (1),(3)   -> see: SELECT UserRoleID, * FROM userRoles

DECLARE @GiveApprovalView    bit = 1;
DECLARE @GiveApprovalApprove bit = 1;
DECLARE @GiveApprovalReject  bit = 1;
DECLARE @GiveReportView      bit = 1;
/* ============================= */

DECLARE @ParentId int = (SELECT ModuleID FROM userModules WHERE ParentID = 0 AND Url = N'attendance');

DECLARE @PermIds TABLE (UserPermId int PRIMARY KEY);
INSERT INTO @PermIds (UserPermId)
SELECT p.UserPermId
FROM userPermission p
INNER JOIN userModules m ON m.ModuleID = p.ModuleID
WHERE m.ParentID = @ParentId
  AND (   (m.Url = N'external-attendance-approval' AND p.PermissionName = N'View'    AND @GiveApprovalView    = 1)
       OR (m.Url = N'external-attendance-approval' AND p.PermissionName = N'Approve' AND @GiveApprovalApprove = 1)
       OR (m.Url = N'external-attendance-approval' AND p.PermissionName = N'Reject'  AND @GiveApprovalReject  = 1)
       OR (m.Url = N'external-attendance-report'   AND p.PermissionName = N'View'    AND @GiveReportView      = 1));

IF NOT EXISTS (SELECT 1 FROM @PermIds)
    THROW 50002, 'No permission found. Run AddExternalAttendanceApprovalModule.sql first.', 1;

BEGIN TRANSACTION;

DECLARE @RoleId int, @Perm nvarchar(max), @List nvarchar(max), @Bracket bit, @Id int;

DECLARE role_cur CURSOR LOCAL FAST_FORWARD FOR SELECT UserRoleID FROM @Roles;
OPEN role_cur;
FETCH NEXT FROM role_cur INTO @RoleId;
WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT @Perm = ISNULL(LTRIM(RTRIM(Permissions)), N'') FROM userRoles WHERE UserRoleID = @RoleId;

    IF @@ROWCOUNT = 0
        PRINT 'Role ' + CAST(@RoleId AS varchar) + ' not found - skipped.';
    ELSE
    BEGIN
        SET @Bracket = CASE WHEN LEFT(@Perm, 1) = N'[' THEN 1 ELSE 0 END;
        SET @List = REPLACE(REPLACE(REPLACE(@Perm, N'[', N''), N']', N''), N' ', N'');

        DECLARE perm_cur CURSOR LOCAL FAST_FORWARD FOR SELECT UserPermId FROM @PermIds ORDER BY UserPermId;
        OPEN perm_cur;
        FETCH NEXT FROM perm_cur INTO @Id;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF N',' + @List + N',' NOT LIKE N'%,' + CAST(@Id AS nvarchar(20)) + N',%'
                SET @List = CASE WHEN @List = N'' THEN CAST(@Id AS nvarchar(20)) ELSE @List + N',' + CAST(@Id AS nvarchar(20)) END;
            FETCH NEXT FROM perm_cur INTO @Id;
        END
        CLOSE perm_cur; DEALLOCATE perm_cur;

        UPDATE userRoles
        SET Permissions = CASE WHEN @Bracket = 1 THEN N'[' + @List + N']' ELSE @List END
        WHERE UserRoleID = @RoleId;
    END

    FETCH NEXT FROM role_cur INTO @RoleId;
END
CLOSE role_cur; DEALLOCATE role_cur;

COMMIT TRANSACTION;

/* result */
SELECT p.UserPermId, m.ModuleName, p.PermissionName FROM @PermIds x
INNER JOIN userPermission p ON p.UserPermId = x.UserPermId
INNER JOIN userModules m ON m.ModuleID = p.ModuleID
ORDER BY p.UserPermId;

SELECT r.UserRoleID, r.Permissions FROM userRoles r WHERE r.UserRoleID IN (SELECT UserRoleID FROM @Roles);
