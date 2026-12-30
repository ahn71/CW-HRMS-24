/*
    TMC : show User Roles, User and Leave Authority in the Access Control menu

    1. userModules  : Url of User Roles / User changed to what hrms/HRMS.Master looks for
                      (user-roles -> user/roles, user -> users)
    2. userPermission: a View permission for Leave Authority (it had none, so it was never listed)
    3. The permission is added to the active package and to the role(s) used by Super Admin users
    4. Table UserApprovalAuthorityPanels, used by the Leave Authority page and the leave API.
       tblLeaveAuthorityAccessControl is kept: older leave pages still use it.

    Safe to run more than once. Take a backup first. Log in again afterwards.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 15000;
BEGIN TRANSACTION;

DECLARE @Root int = (SELECT TOP 1 ModuleID FROM dbo.userModules WHERE ParentID = 0 AND Url = 'access-control');
IF @Root IS NULL THROW 50001, 'Access Control module (Url = access-control) was not found.', 1;

UPDATE dbo.userModules SET Url = 'user/roles' WHERE ParentID = @Root AND Url = 'user-roles' AND PhysicalLocation = '~/hrms/userRoles.aspx';
UPDATE dbo.userModules SET Url = 'users'      WHERE ParentID = @Root AND Url = 'user'       AND PhysicalLocation = '~/hrms/user.aspx';

DECLARE @Module int = (SELECT TOP 1 ModuleID FROM dbo.userModules WHERE ParentID = @Root AND Url = 'leave-authority');
IF @Module IS NULL THROW 50002, 'Leave Authority module was not found.', 1;

DECLARE @Perm int = (SELECT TOP 1 UserPermId FROM dbo.userPermission WHERE ModuleID = @Module AND PermissionName = 'View');
IF @Perm IS NULL
BEGIN
    INSERT INTO dbo.userPermission (PermissionName, Url, PhysicalLocation, Ordering, IsActive, CreatedAt, CreatedBy, ModuleID)
    SELECT 'View', '', '', ISNULL(MAX(Ordering), 0) + 1, 1, SYSDATETIME(), 1, @Module FROM dbo.userPermission;
    SET @Perm = SCOPE_IDENTITY();
END;

DECLARE @P varchar(12) = CAST(@Perm AS varchar(12));

-- The stored lists can have spaces or line breaks (also after the last bracket), so clean them before appending
UPDATE s
SET Features = LEFT(c.List, LEN(c.List) - 1) + ',' + @P + ']'
FROM dbo.userPackagesSetup s
CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(REPLACE(s.Features, ' ', ''), CHAR(13), ''), CHAR(10), ''), CHAR(9), '') AS List) c
WHERE s.IsActive = 1 AND c.List LIKE '[[]%[0-9]]'
  AND CHARINDEX(',' + @P + ',', REPLACE(REPLACE(c.List, '[', ','), ']', ',')) = 0;

UPDATE r
SET Permissions = LEFT(c.List, LEN(c.List) - 1) + ',' + @P + ']'
FROM dbo.userRoles r
CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(REPLACE(r.Permissions, ' ', ''), CHAR(13), ''), CHAR(10), ''), CHAR(9), '') AS List) c
WHERE r.UserRoleName = N'Super Admin' AND c.List LIKE '[[]%[0-9]]'
  AND EXISTS (SELECT 1 FROM dbo.users u WHERE u.UserRoleID = r.UserRoleId)
  AND CHARINDEX(',' + @P + ',', REPLACE(REPLACE(c.List, '[', ','), ']', ',')) = 0;
IF OBJECT_ID('dbo.UserApprovalAuthorityPanels') IS NULL
    CREATE TABLE dbo.UserApprovalAuthorityPanels
    (
        CompanyID         varchar(4)    NULL,
        SL                int           IDENTITY(1,1) NOT NULL,
        EmpID             varchar(50)   NULL,
        AuthorityID       int           NULL,
        AuthorityPosition smallint      NULL,
        AuthorityAction   smallint      NULL,
        IsDirectApprove   bit           NULL,
        ApprovalFor       nvarchar(max) NULL
    );

COMMIT TRANSACTION;

SELECT m.ModuleID, m.ModuleName, m.Url, m.PhysicalLocation, COUNT(p.UserPermId) AS Permissions, @Perm AS LeaveAuthorityPermission
FROM dbo.userModules m LEFT JOIN dbo.userPermission p ON p.ModuleID = m.ModuleID
WHERE m.ParentID = @Root
GROUP BY m.ModuleID, m.ModuleName, m.Url, m.PhysicalLocation;