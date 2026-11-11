/*
    Asset + Gate Pass tables
    ------------------------
    Built from the CW-HRMS-API entity models (folder Entities/Asset) and their
    ApplicationDbContext configuration / EF migrations:
        20260913051035_create_asset_panelDb
        20260913061254_Add_GatePassTable
        20260916053555_Add_AssetRequestTable

    Tables: AssetItems, Suppliers, ServiceCenters, Assets, AssetAssignments,
            AssetTransactions, GatePasses, AssetRequests  (all in dbo)

    Change after those migrations: AssetTransactions.EmployeeId is nvarchar(50)
    (stores EmpId like '00000001'); an existing int column is converted below.

    Safe to run more than once: a table / index is only created if missing.

    HOW TO USE ON ANOTHER DATABASE
      1. Run this script first (creates the tables).
      2. Then run AddAssetModule.sql (Asset menu modules + permissions).
      3. Restart the API and the web app, give the permissions to roles, log in again.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

/* ---------- AssetItems ---------- */
IF OBJECT_ID(N'dbo.AssetItems', N'U') IS NULL
CREATE TABLE dbo.AssetItems (
    ItemId       int IDENTITY(1,1) NOT NULL CONSTRAINT PK_AssetItems PRIMARY KEY,
    CompanyId    nvarchar(max) NOT NULL,
    ItemName     nvarchar(max) NOT NULL,
    Category     nvarchar(max) NULL,
    Brand        nvarchar(max) NULL,
    Model        nvarchar(max) NULL,
    Unit         nvarchar(max) NULL,
    Description  nvarchar(max) NULL,
    IsActive     bit NOT NULL,
    CreatedAt    datetime2 NOT NULL,
    UpdatedAt    datetime2 NULL
);

/* ---------- Suppliers ---------- */
IF OBJECT_ID(N'dbo.Suppliers', N'U') IS NULL
CREATE TABLE dbo.Suppliers (
    SupplierId     int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Suppliers PRIMARY KEY,
    CompanyId      nvarchar(max) NOT NULL,
    SupplierName   nvarchar(max) NOT NULL,
    ContactPerson  nvarchar(max) NULL,
    Phone          nvarchar(max) NULL,
    Email          nvarchar(max) NULL,
    Address        nvarchar(max) NULL,
    IsActive       bit NOT NULL,
    CreatedAt      datetime2 NOT NULL,
    UpdatedAt      datetime2 NULL
);

/* ---------- ServiceCenters ---------- */
IF OBJECT_ID(N'dbo.ServiceCenters', N'U') IS NULL
CREATE TABLE dbo.ServiceCenters (
    ServiceCenterId    int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ServiceCenters PRIMARY KEY,
    CompanyId          nvarchar(max) NOT NULL,
    ServiceCenterName  nvarchar(max) NOT NULL,
    ContactPerson      nvarchar(max) NULL,
    Phone              nvarchar(max) NULL,
    Address            nvarchar(max) NULL,
    IsActive           bit NOT NULL,
    CreatedAt          datetime2 NOT NULL,
    UpdatedAt          datetime2 NULL
);

/* ---------- Assets ---------- */
IF OBJECT_ID(N'dbo.Assets', N'U') IS NULL
CREATE TABLE dbo.Assets (
    AssetId                      int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Assets PRIMARY KEY,
    CompanyId                    nvarchar(max) NOT NULL,
    AssetCode                    nvarchar(max) NOT NULL,
    ItemId                       int NOT NULL,
    SupplierId                   int NULL,
    SerialNo                     nvarchar(max) NULL,
    PurchaseDate                 datetime2 NULL,
    PurchasePrice                decimal(18,2) NULL,
    DepreciationPercentPerMonth  decimal(18,2) NULL,
    WarrantyStartDate            datetime2 NULL,
    WarrantyEndDate              datetime2 NULL,
    Status                       nvarchar(max) NOT NULL,
    Quantity                     int NOT NULL CONSTRAINT DF_Assets_Quantity DEFAULT (1),
    AvailableQty                 int NOT NULL CONSTRAINT DF_Assets_AvailableQty DEFAULT (1),
    Remarks                      nvarchar(max) NULL,
    CreatedAt                    datetime2 NOT NULL,
    UpdatedAt                    datetime2 NULL,
    CONSTRAINT FK_Assets_AssetItems_ItemId FOREIGN KEY (ItemId)
        REFERENCES dbo.AssetItems (ItemId) ON DELETE CASCADE,
    CONSTRAINT FK_Assets_Suppliers_SupplierId FOREIGN KEY (SupplierId)
        REFERENCES dbo.Suppliers (SupplierId)
);

/* ---------- AssetAssignments ---------- */
IF OBJECT_ID(N'dbo.AssetAssignments', N'U') IS NULL
CREATE TABLE dbo.AssetAssignments (
    AssignmentId          bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_AssetAssignments PRIMARY KEY,
    CompanyId             nvarchar(max) NOT NULL,
    AssetId               int NOT NULL,
    EmpId                 nvarchar(max) NULL,
    IssueDate             datetime2 NOT NULL,
    ReceivedConfirmation  bit NOT NULL,
    Quantity              int NOT NULL CONSTRAINT DF_AssetAssignments_Quantity DEFAULT (1),
    Status                nvarchar(30) NOT NULL CONSTRAINT DF_AssetAssignments_Status DEFAULT (N'Pending'),
    ReceivedDate          datetime2 NULL,
    Remarks               nvarchar(max) NULL,
    CreatedAt             datetime2 NOT NULL,
    CONSTRAINT FK_AssetAssignments_Assets_AssetId FOREIGN KEY (AssetId)
        REFERENCES dbo.Assets (AssetId) ON DELETE CASCADE
);

/* ---------- AssetTransactions ---------- */
IF OBJECT_ID(N'dbo.AssetTransactions', N'U') IS NULL
CREATE TABLE dbo.AssetTransactions (
    TransactionId       bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_AssetTransactions PRIMARY KEY,
    CompanyId           nvarchar(50) NOT NULL,
    AssetId             int NOT NULL,
    EmployeeId          nvarchar(50) NULL,   -- EmpId, e.g. '00000001'
    TransactionType     nvarchar(50) NOT NULL,
    Quantity            int NOT NULL CONSTRAINT DF_AssetTransactions_Quantity DEFAULT (1),
    AssignmentId        bigint NULL,          -- Return: the assignment it closes
    TransactionDate     datetime2 NOT NULL,
    AssetCondition      nvarchar(100) NULL,
    ReceivedByEmpId     nvarchar(50) NULL,   -- Return: employee who took the asset back
    Location            nvarchar(200) NULL,  -- Return: where it is kept (e.g. IT Store)
    HandledBy           int NULL,            -- user id who recorded it
    Problem             nvarchar(1000) NULL,
    ServiceCenterId     int NULL,
    ExpectedReturnDate  datetime2 NULL,
    ActualReturnDate    datetime2 NULL,  -- Service: received back (Service Done)
    StoreReturnDate     datetime2 NULL,  -- Service: back in the store (Returned to Store)
    ReplacementAssetId  int NULL,
    ReplacementDate     datetime2 NULL,
    Status              nvarchar(50) NULL,
    Remarks             nvarchar(1000) NULL,
    CreatedAt           datetime2 NOT NULL,
    CONSTRAINT FK_AssetTransactions_Assets_AssetId FOREIGN KEY (AssetId)
        REFERENCES dbo.Assets (AssetId),
    CONSTRAINT FK_AssetTransactions_Assets_ReplacementAssetId FOREIGN KEY (ReplacementAssetId)
        REFERENCES dbo.Assets (AssetId),
    CONSTRAINT FK_AssetTransactions_ServiceCenters_ServiceCenterId FOREIGN KEY (ServiceCenterId)
        REFERENCES dbo.ServiceCenters (ServiceCenterId)
);

/* ---------- Upgrade: AssetTransactions.EmployeeId int -> nvarchar(50) ----------
   Older databases created this column as int, which dropped the EmpId leading zeros
   ('00000001' was saved as 1). Convert it and restore the 8-digit EmpId format. */
IF EXISTS (SELECT 1 FROM sys.columns
           WHERE object_id = OBJECT_ID(N'dbo.AssetTransactions') AND name = 'EmployeeId'
             AND system_type_id = TYPE_ID('int'))
BEGIN
    IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetTransactions_CompanyId_EmployeeId' AND object_id = OBJECT_ID('dbo.AssetTransactions'))
        DROP INDEX IX_AssetTransactions_CompanyId_EmployeeId ON dbo.AssetTransactions;

    EXEC (N'ALTER TABLE dbo.AssetTransactions ALTER COLUMN EmployeeId nvarchar(50) NULL;');
    EXEC (N'UPDATE dbo.AssetTransactions
            SET EmployeeId = RIGHT(''00000000'' + EmployeeId, 8)
            WHERE EmployeeId IS NOT NULL AND LEN(EmployeeId) < 8;');
    -- the index is re-created in the index section below
END

/* ---------- Upgrade: return receiver / location columns on AssetTransactions ---------- */
IF OBJECT_ID(N'dbo.AssetTransactions', N'U') IS NOT NULL AND COL_LENGTH('dbo.AssetTransactions', 'ReceivedByEmpId') IS NULL
    ALTER TABLE dbo.AssetTransactions ADD ReceivedByEmpId nvarchar(50) NULL;
IF OBJECT_ID(N'dbo.AssetTransactions', N'U') IS NOT NULL AND COL_LENGTH('dbo.AssetTransactions', 'Location') IS NULL
    ALTER TABLE dbo.AssetTransactions ADD Location nvarchar(200) NULL;
IF OBJECT_ID(N'dbo.AssetTransactions', N'U') IS NOT NULL AND COL_LENGTH('dbo.AssetTransactions', 'HandledBy') IS NULL
    ALTER TABLE dbo.AssetTransactions ADD HandledBy int NULL;

/* ---------- Upgrade: quantity-based stock + employee acceptance + request types ----------
   Old databases had one asset = one piece. Existing rows become quantity 1:
   - Assets: AvailableQty 1 when Available, else 0
   - AssetAssignments: Returned unless it is the asset's current assignment; current = Received / Pending
   - old Return transactions put the asset back in stock -> Restocked */
IF OBJECT_ID(N'dbo.Assets', N'U') IS NOT NULL AND COL_LENGTH('dbo.Assets', 'Quantity') IS NULL
BEGIN
    ALTER TABLE dbo.Assets ADD Quantity int NOT NULL CONSTRAINT DF_Assets_Quantity DEFAULT (1),
                               AvailableQty int NOT NULL CONSTRAINT DF_Assets_AvailableQty DEFAULT (1);
    EXEC (N'UPDATE dbo.Assets SET AvailableQty = CASE WHEN Status = N''Available'' THEN 1 ELSE 0 END;');
END
IF OBJECT_ID(N'dbo.AssetAssignments', N'U') IS NOT NULL AND COL_LENGTH('dbo.AssetAssignments', 'Quantity') IS NULL
BEGIN
    ALTER TABLE dbo.AssetAssignments ADD Quantity int NOT NULL CONSTRAINT DF_AssetAssignments_Quantity DEFAULT (1),
                                         Status nvarchar(30) NOT NULL CONSTRAINT DF_AssetAssignments_Status DEFAULT (N'Pending');
    EXEC (N'
        UPDATE aa SET Status =
            CASE WHEN a.Status = N''Assigned'' AND aa.AssignmentId = (SELECT TOP 1 x.AssignmentId FROM dbo.AssetAssignments x
                       WHERE x.AssetId = aa.AssetId ORDER BY x.IssueDate DESC, x.AssignmentId DESC)
                 THEN CASE WHEN aa.ReceivedConfirmation = 1 THEN N''Received'' ELSE N''Pending'' END
                 ELSE N''Returned'' END
        FROM dbo.AssetAssignments aa JOIN dbo.Assets a ON a.AssetId = aa.AssetId;');
END
IF OBJECT_ID(N'dbo.AssetTransactions', N'U') IS NOT NULL AND COL_LENGTH('dbo.AssetTransactions', 'Quantity') IS NULL
BEGIN
    ALTER TABLE dbo.AssetTransactions ADD Quantity int NOT NULL CONSTRAINT DF_AssetTransactions_Quantity DEFAULT (1),
                                          AssignmentId bigint NULL;
    EXEC (N'UPDATE dbo.AssetTransactions SET Status = N''Restocked'' WHERE TransactionType = N''Return'';');
END
IF OBJECT_ID(N'dbo.AssetRequests', N'U') IS NOT NULL AND COL_LENGTH('dbo.AssetRequests', 'RequestType') IS NULL
    ALTER TABLE dbo.AssetRequests ADD RequestType nvarchar(20) NOT NULL CONSTRAINT DF_AssetRequests_RequestType DEFAULT (N'New'),
                                      ReplaceAssignmentId bigint NULL,
                                      AssignmentId bigint NULL;

/* ---------- Upgrade: service list statuses ----------
   Service: In Service -> Service Done (received back, ReceivedByEmpId) -> Returned to Store (StoreReturnDate, stock +).
   Old "Completed" service rows were already put back in stock -> Returned to Store. */
IF OBJECT_ID(N'dbo.AssetTransactions', N'U') IS NOT NULL AND COL_LENGTH('dbo.AssetTransactions', 'StoreReturnDate') IS NULL
BEGIN
    ALTER TABLE dbo.AssetTransactions ADD StoreReturnDate datetime2 NULL;
    EXEC (N'UPDATE dbo.AssetTransactions SET Status = N''Returned to Store'', StoreReturnDate = ActualReturnDate
            WHERE TransactionType = N''Service'' AND Status = N''Completed'';');
END

/* ---------- AssetNotifications (asset bell + browser notifications, one row per recipient user) ---------- */
IF OBJECT_ID(N'dbo.AssetNotifications', N'U') IS NULL
CREATE TABLE dbo.AssetNotifications (
    NotificationId  bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_AssetNotifications PRIMARY KEY,
    CompanyId       nvarchar(50) NOT NULL,
    UserId          int NOT NULL,             -- users.UserId
    Type            nvarchar(50) NOT NULL,    -- RequestNew, RequestApproved, RequestRejected, AssetAssigned, WarrantyExpiring
    Title           nvarchar(200) NOT NULL,
    Message         nvarchar(2000) NOT NULL,
    Link            nvarchar(300) NULL,
    RefKey          nvarchar(100) NULL,       -- de-duplication, e.g. warranty:2026-11-11
    IsRead          bit NOT NULL CONSTRAINT DF_AssetNotifications_IsRead DEFAULT (0),
    CreatedAt       datetime2 NOT NULL,
    ReadAt          datetime2 NULL
);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetNotifications_UserId_IsRead' AND object_id = OBJECT_ID('dbo.AssetNotifications'))
    CREATE INDEX IX_AssetNotifications_UserId_IsRead ON dbo.AssetNotifications (UserId, IsRead);

/* ---------- GatePasses ---------- */
IF OBJECT_ID(N'dbo.GatePasses', N'U') IS NULL
CREATE TABLE dbo.GatePasses (
    GatePassId          bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_GatePasses PRIMARY KEY,
    CompanyId           nvarchar(50) NOT NULL,
    GatePassNo          nvarchar(50) NOT NULL,
    GatePassDateTime    datetime2 NOT NULL,
    EmpId               nvarchar(450) NULL,
    VisitorName         nvarchar(max) NULL,
    VisitorContact      nvarchar(max) NULL,
    DptId               nvarchar(max) NULL,
    ItemName            nvarchar(200) NOT NULL,
    Quantity            int NOT NULL,
    AssetId             int NULL,
    SerialNo            nvarchar(max) NULL,
    Purpose             nvarchar(500) NOT NULL,
    Destination         nvarchar(200) NOT NULL,
    VehicleNo           nvarchar(50) NULL,
    DeliveryReturnType  nvarchar(30) NOT NULL,
    Status              nvarchar(30) NOT NULL,
    Remarks             nvarchar(1000) NULL,
    RequestedBy         int NOT NULL,
    RequestDate         datetime2 NOT NULL,
    ApprovedBy          int NULL,
    ApprovalDate        datetime2 NULL,
    ApprovalRemarks     nvarchar(1000) NULL,
    GateOutTime         datetime2 NULL,
    GateOutBy           int NULL,
    GateInTime          datetime2 NULL,
    GateInBy            int NULL,
    CreatedAt           datetime2 NOT NULL,
    UpdatedAt           datetime2 NULL,
    CONSTRAINT FK_GatePasses_Assets_AssetId FOREIGN KEY (AssetId)
        REFERENCES dbo.Assets (AssetId)
);

/* ---------- AssetRequests ---------- */
IF OBJECT_ID(N'dbo.AssetRequests', N'U') IS NULL
CREATE TABLE dbo.AssetRequests (
    RequestId     bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_AssetRequests PRIMARY KEY,
    CompanyId     nvarchar(50) NOT NULL,
    EmpId         nvarchar(50) NOT NULL,
    ItemId        int NOT NULL,
    Quantity      int NOT NULL,
    Reason        nvarchar(1000) NOT NULL,
    RequestType   nvarchar(20) NOT NULL CONSTRAINT DF_AssetRequests_RequestType DEFAULT (N'New'),
    ReplaceAssignmentId bigint NULL,
    AssignmentId  bigint NULL,
    Status        nvarchar(30) NOT NULL,
    StatusName    nvarchar(30) NOT NULL,
    RequestDate   datetime2 NOT NULL,
    AdminRemarks  nvarchar(1000) NULL,
    DecidedBy     int NULL,
    DecidedDate   datetime2 NULL,
    CreatedAt     datetime2 NOT NULL,
    UpdatedAt     datetime2 NULL,
    CONSTRAINT FK_AssetRequests_AssetItems_ItemId FOREIGN KEY (ItemId)
        REFERENCES dbo.AssetItems (ItemId)
);

/* ---------- Indexes (same names as EF) ---------- */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Assets_ItemId' AND object_id = OBJECT_ID('dbo.Assets'))
    CREATE INDEX IX_Assets_ItemId ON dbo.Assets (ItemId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Assets_SupplierId' AND object_id = OBJECT_ID('dbo.Assets'))
    CREATE INDEX IX_Assets_SupplierId ON dbo.Assets (SupplierId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetAssignments_AssetId' AND object_id = OBJECT_ID('dbo.AssetAssignments'))
    CREATE INDEX IX_AssetAssignments_AssetId ON dbo.AssetAssignments (AssetId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetTransactions_AssetId' AND object_id = OBJECT_ID('dbo.AssetTransactions'))
    CREATE INDEX IX_AssetTransactions_AssetId ON dbo.AssetTransactions (AssetId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetTransactions_ReplacementAssetId' AND object_id = OBJECT_ID('dbo.AssetTransactions'))
    CREATE INDEX IX_AssetTransactions_ReplacementAssetId ON dbo.AssetTransactions (ReplacementAssetId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetTransactions_ServiceCenterId' AND object_id = OBJECT_ID('dbo.AssetTransactions'))
    CREATE INDEX IX_AssetTransactions_ServiceCenterId ON dbo.AssetTransactions (ServiceCenterId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetTransactions_CompanyId_AssetId' AND object_id = OBJECT_ID('dbo.AssetTransactions'))
    CREATE INDEX IX_AssetTransactions_CompanyId_AssetId ON dbo.AssetTransactions (CompanyId, AssetId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetTransactions_CompanyId_EmployeeId' AND object_id = OBJECT_ID('dbo.AssetTransactions'))
    CREATE INDEX IX_AssetTransactions_CompanyId_EmployeeId ON dbo.AssetTransactions (CompanyId, EmployeeId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetTransactions_CompanyId_ReplacementAssetId' AND object_id = OBJECT_ID('dbo.AssetTransactions'))
    CREATE INDEX IX_AssetTransactions_CompanyId_ReplacementAssetId ON dbo.AssetTransactions (CompanyId, ReplacementAssetId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetTransactions_CompanyId_ServiceCenterId' AND object_id = OBJECT_ID('dbo.AssetTransactions'))
    CREATE INDEX IX_AssetTransactions_CompanyId_ServiceCenterId ON dbo.AssetTransactions (CompanyId, ServiceCenterId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetTransactions_CompanyId_TransactionDate' AND object_id = OBJECT_ID('dbo.AssetTransactions'))
    CREATE INDEX IX_AssetTransactions_CompanyId_TransactionDate ON dbo.AssetTransactions (CompanyId, TransactionDate);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_GatePasses_AssetId' AND object_id = OBJECT_ID('dbo.GatePasses'))
    CREATE INDEX IX_GatePasses_AssetId ON dbo.GatePasses (AssetId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_GatePasses_CompanyId_EmpId' AND object_id = OBJECT_ID('dbo.GatePasses'))
    CREATE INDEX IX_GatePasses_CompanyId_EmpId ON dbo.GatePasses (CompanyId, EmpId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_GatePasses_CompanyId_GatePassDateTime' AND object_id = OBJECT_ID('dbo.GatePasses'))
    CREATE INDEX IX_GatePasses_CompanyId_GatePassDateTime ON dbo.GatePasses (CompanyId, GatePassDateTime);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_GatePasses_CompanyId_GatePassNo' AND object_id = OBJECT_ID('dbo.GatePasses'))
    CREATE UNIQUE INDEX IX_GatePasses_CompanyId_GatePassNo ON dbo.GatePasses (CompanyId, GatePassNo);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_GatePasses_CompanyId_Status' AND object_id = OBJECT_ID('dbo.GatePasses'))
    CREATE INDEX IX_GatePasses_CompanyId_Status ON dbo.GatePasses (CompanyId, Status);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetRequests_CompanyId_EmpId' AND object_id = OBJECT_ID('dbo.AssetRequests'))
    CREATE INDEX IX_AssetRequests_CompanyId_EmpId ON dbo.AssetRequests (CompanyId, EmpId);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetRequests_CompanyId_Status' AND object_id = OBJECT_ID('dbo.AssetRequests'))
    CREATE INDEX IX_AssetRequests_CompanyId_Status ON dbo.AssetRequests (CompanyId, Status);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AssetRequests_ItemId' AND object_id = OBJECT_ID('dbo.AssetRequests'))
    CREATE INDEX IX_AssetRequests_ItemId ON dbo.AssetRequests (ItemId);

COMMIT TRANSACTION;

/* result */
SELECT t.name AS TableName,
       (SELECT COUNT(*) FROM sys.columns c WHERE c.object_id = t.object_id) AS Columns,
       (SELECT COUNT(*) FROM sys.indexes i WHERE i.object_id = t.object_id AND i.type > 0) AS Indexes,
       (SELECT COUNT(*) FROM sys.foreign_keys f WHERE f.parent_object_id = t.object_id) AS ForeignKeys
FROM sys.tables t
WHERE t.name IN ('AssetItems','Suppliers','ServiceCenters','Assets','AssetAssignments','AssetTransactions','GatePasses','AssetRequests')
ORDER BY t.name;
