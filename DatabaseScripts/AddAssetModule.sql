/*
    Asset module -> userModules / userPermission
    ------------------------------------------------
    Creates a top-level "Asset" parent module (Url = 'asset') and one child module
    per asset page. The API builds the menu key as  <parentUrl>/<childUrl>, so the
    children below produce the keys used in hrms/HRMS.Master and userdashboard.aspx
    (asset/list, asset/item-setup, ... , asset/supplier-service-center, asset/gatepass-gate)
    and the routes hrms/asset/<childUrl>.

    Each child also gets permission rows (View / Add / Update / Delete,
    View / Approve / Reject, or View / Gate Out / Gate In for the Gate Desk)
    so it can be ticked on a role in Access Control ->
    User Roles. Roles store permission ids (userRoles.Permissions).

    Safe to run more than once: existing rows are skipped. ModuleID / UserPermId
    come from IDENTITY, so the ids differ per database - nothing here is hard-coded.

    HOW TO USE ON ANOTHER DATABASE
      1. Run CreateAssetTables.sql first (asset + gate pass tables).
      2. Run this script. Change @CreatedBy below if user id 1 is not your admin.
      3. Restart the API + web app (routes are registered at startup),
         give the new permissions to roles (Access Control > User Roles), log in again.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @CreatedBy int = 1;
DECLARE @Now datetime2 = SYSDATETIME();
DECLARE @ParentId int;
DECLARE @ModOrder int = (SELECT ISNULL(MAX(Ordering), 0) FROM userModules);
DECLARE @PermOrder int = (SELECT ISNULL(MAX(Ordering), 0) FROM userPermission);

/* ---------- Parent: Asset ---------- */
SELECT @ParentId = ModuleID FROM userModules WHERE ParentID = 0 AND Url = 'asset';
IF @ParentId IS NULL
BEGIN
    SET @ModOrder += 1;
    INSERT INTO userModules (ModuleName, ParentID, Url, PhysicalLocation, IsActive, Ordering, IconClass, CreatedAt, CreatedBy)
    VALUES (N'Asset', 0, N'asset', N'~/hrms/asset/AssetList.aspx', 1, @ModOrder, NULL, @Now, @CreatedBy);
    SET @ParentId = SCOPE_IDENTITY();
END

/* ---------- Children ---------- */
DECLARE @Children TABLE (Seq int, ModuleName nvarchar(200), Url nvarchar(200), PhysicalLocation nvarchar(300), PermSet varchar(10));
INSERT INTO @Children VALUES
 ( 1, N'Asset List',                 N'list',                 N'~/hrms/asset/AssetList.aspx',                'CRUD'),
 ( 2, N'Asset Item Setup',           N'item-setup',           N'~/hrms/asset/AssetItemSetup.aspx',           'CRUD'),
 ( 3, N'Asset Assignment',           N'assignment',           N'~/hrms/asset/AssetAssignment.aspx',          'CRUD'),
 ( 4, N'Asset Service',              N'service',              N'~/hrms/asset/AssetService.aspx',             'CRUD'),
 ( 5, N'Asset Report',               N'report',               N'~/hrms/asset/AssetReport.aspx',              'VIEW'),
 ( 6, N'Gate Pass Entry',            N'gatepass-entry',       N'~/hrms/asset/GatePassEntry.aspx',            'CRUD'),
 ( 7, N'Gate Pass Approval',         N'gatepass-approval',    N'~/hrms/asset/GatePassApproval.aspx',         'APPROVE'),
 ( 8, N'Gate Pass History',          N'gatepass-history',     N'~/hrms/asset/GatePassHistory.aspx',          'VIEW'),
 ( 9, N'Asset Recognition Approval', N'recognition-approval', N'~/hrms/asset/AssetRecognitionApproval.aspx', 'APPROVE'),
 (10, N'Asset Request',              N'request',              N'~/hrms/asset/AssetRequest.aspx',             'CRUD'),
 (11, N'Asset Request Approval',     N'request-approval',     N'~/hrms/asset/AssetRequestApproval.aspx',     'APPROVE'),
 (12, N'Asset Receive',              N'my-assets',            N'~/hrms/asset/MyAssets.aspx',                 'VIEW'),
 (13, N'Supplier & Service Center',  N'supplier-service-center', N'~/hrms/asset/SupplierServiceCenter.aspx', 'CRUD'),
 (14, N'Gate Desk',                  N'gatepass-gate',        N'~/hrms/asset/GatePassGate.aspx',             'GATE');

DECLARE @PermNames TABLE (PermSet varchar(10), Seq int, PermissionName nvarchar(100));
INSERT INTO @PermNames VALUES
 ('CRUD', 1, N'View'), ('CRUD', 2, N'Add'), ('CRUD', 3, N'Update'), ('CRUD', 4, N'Delete'),
 ('APPROVE', 1, N'View'), ('APPROVE', 2, N'Approve'), ('APPROVE', 3, N'Reject'),
 ('VIEW', 1, N'View'),
 ('GATE', 1, N'View'), ('GATE', 2, N'Gate Out'), ('GATE', 3, N'Gate In');

DECLARE @Seq int = 1, @Max int = (SELECT MAX(Seq) FROM @Children);
DECLARE @Name nvarchar(200), @Url nvarchar(200), @Loc nvarchar(300), @Set varchar(10), @ChildId int;

WHILE @Seq <= @Max
BEGIN
    SELECT @Name = ModuleName, @Url = Url, @Loc = PhysicalLocation, @Set = PermSet FROM @Children WHERE Seq = @Seq;
    SET @ChildId = NULL;
    SELECT @ChildId = ModuleID FROM userModules WHERE ParentID = @ParentId AND Url = @Url;

    IF @ChildId IS NULL
    BEGIN
        SET @ModOrder += 1;
        INSERT INTO userModules (ModuleName, ParentID, Url, PhysicalLocation, IsActive, Ordering, IconClass, CreatedAt, CreatedBy)
        VALUES (@Name, @ParentId, @Url, @Loc, 1, @ModOrder, NULL, @Now, @CreatedBy);
        SET @ChildId = SCOPE_IDENTITY();
    END

    /* permission rows (same convention as existing ones: Url / PhysicalLocation = '') */
    DECLARE @P int = 1, @PMax int = (SELECT MAX(Seq) FROM @PermNames WHERE PermSet = @Set), @PName nvarchar(100);
    WHILE @P <= @PMax
    BEGIN
        SELECT @PName = PermissionName FROM @PermNames WHERE PermSet = @Set AND Seq = @P;
        IF NOT EXISTS (SELECT 1 FROM userPermission WHERE ModuleID = @ChildId AND PermissionName = @PName)
        BEGIN
            SET @PermOrder += 1;
            INSERT INTO userPermission (PermissionName, Url, PhysicalLocation, Ordering, CreatedAt, CreatedBy, ModuleID, IsActive)
            VALUES (@PName, N'', N'', @PermOrder, @Now, @CreatedBy, @ChildId, 1);
        END
        SET @P += 1;
    END

    SET @Seq += 1;
END

/* the employee page is now "Asset Receive" (accept assets sent by the admin) */
UPDATE userModules SET ModuleName = N'Asset Receive', UpdatedAt = @Now
WHERE ParentID = @ParentId AND Url = N'my-assets' AND ModuleName <> N'Asset Receive';

/* Asset Receive (MyAssets.aspx) also as a page permission under the Asset parent, like other
   pages in this system (e.g. Attendance -> Attendance log): it shows in the permission list and
   registers the route  hrms/asset/my-assets  (key asset/my-assets) from userPermission.Url. */
IF NOT EXISTS (SELECT 1 FROM userPermission WHERE ModuleID = @ParentId AND Url = N'my-assets')
BEGIN
    SET @PermOrder += 1;
    INSERT INTO userPermission (PermissionName, Url, PhysicalLocation, Ordering, CreatedAt, CreatedBy, ModuleID, IsActive)
    VALUES (N'Asset Receive (My Assets)', N'my-assets', N'~/hrms/asset/MyAssets.aspx', @PermOrder, @Now, @CreatedBy, @ParentId, 1);
END

COMMIT TRANSACTION;

/* result */
SELECT m.ModuleID, m.ModuleName, m.ParentID, m.Url, m.PhysicalLocation, m.Ordering,
       STUFF((SELECT ',' + CAST(p.UserPermId AS varchar) + ':' + p.PermissionName
              FROM userPermission p WHERE p.ModuleID = m.ModuleID ORDER BY p.Ordering
              FOR XML PATH('')), 1, 1, '') AS Permissions
FROM userModules m
WHERE m.ModuleID = @ParentId OR m.ParentID = @ParentId
ORDER BY m.Ordering;
