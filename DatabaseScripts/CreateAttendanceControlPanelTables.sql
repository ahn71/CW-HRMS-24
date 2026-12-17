/*
    Attendance Control Panel -> App Attendance Control : tables
    ------------------------------------------------------------
    Built from the CW-HRMS-API entities in Entities/Attendance:
        AttendanceGeoArea.cs   -> dbo.AttendanceGeoAreas      (areas: center point + radius in meters)
        AttendanceAppUser.cs   -> dbo.AttendanceAppUsers      (employees who may use the app, one per company)
                               -> dbo.AttendanceAppUserAreas  (which areas each of them may give attendance in)

    The app will send latitude / longitude with a punch; the API can then check that the point is
    inside one of the employee's active areas (distance to center <= RadiusMeters).

    Safe to run more than once: a table / index is only created if missing.

    HOW TO USE
      1. Run this script.
      2. Run AddAttendanceControlPanelModule.sql (menu module + permissions).
      3. Restart the API and the web app, give the permissions to roles, log in again.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

/* ---------- AttendanceGeoAreas ---------- */
IF OBJECT_ID(N'dbo.AttendanceGeoAreas', N'U') IS NULL
CREATE TABLE dbo.AttendanceGeoAreas (
    AreaId        int IDENTITY(1,1) NOT NULL CONSTRAINT PK_AttendanceGeoAreas PRIMARY KEY,
    CompanyId     nvarchar(20)  NOT NULL,
    AreaName      nvarchar(150) NOT NULL,
    Address       nvarchar(500) NULL,
    Latitude      decimal(10,7) NOT NULL,
    Longitude     decimal(10,7) NOT NULL,
    RadiusMeters  int NOT NULL CONSTRAINT DF_AttendanceGeoAreas_Radius DEFAULT (100),
    IsActive      bit NOT NULL CONSTRAINT DF_AttendanceGeoAreas_IsActive DEFAULT (1),
    CreatedAt     datetime2 NOT NULL CONSTRAINT DF_AttendanceGeoAreas_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CreatedBy     int NULL,
    UpdatedAt     datetime2 NULL,
    UpdatedBy     int NULL
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AttendanceGeoAreas_CompanyId' AND object_id = OBJECT_ID(N'dbo.AttendanceGeoAreas'))
CREATE INDEX IX_AttendanceGeoAreas_CompanyId ON dbo.AttendanceGeoAreas (CompanyId);

/* ---------- AttendanceAppUsers ---------- */
IF OBJECT_ID(N'dbo.AttendanceAppUsers', N'U') IS NULL
CREATE TABLE dbo.AttendanceAppUsers (
    AppUserId     int IDENTITY(1,1) NOT NULL CONSTRAINT PK_AttendanceAppUsers PRIMARY KEY,
    CompanyId     nvarchar(20) NOT NULL,
    EmpId         nvarchar(50) NOT NULL,
    IsAppEnabled  bit NOT NULL CONSTRAINT DF_AttendanceAppUsers_IsAppEnabled DEFAULT (1),
    Remarks       nvarchar(500) NULL,
    CreatedAt     datetime2 NOT NULL CONSTRAINT DF_AttendanceAppUsers_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CreatedBy     int NULL,
    UpdatedAt     datetime2 NULL,
    UpdatedBy     int NULL
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_AttendanceAppUsers_Company_Emp' AND object_id = OBJECT_ID(N'dbo.AttendanceAppUsers'))
CREATE UNIQUE INDEX UX_AttendanceAppUsers_Company_Emp ON dbo.AttendanceAppUsers (CompanyId, EmpId);

/* ---------- AttendanceAppUserAreas ---------- */
IF OBJECT_ID(N'dbo.AttendanceAppUserAreas', N'U') IS NULL
CREATE TABLE dbo.AttendanceAppUserAreas (
    Id         int IDENTITY(1,1) NOT NULL CONSTRAINT PK_AttendanceAppUserAreas PRIMARY KEY,
    AppUserId  int NOT NULL CONSTRAINT FK_AttendanceAppUserAreas_AppUser
                   FOREIGN KEY REFERENCES dbo.AttendanceAppUsers (AppUserId) ON DELETE CASCADE,
    AreaId     int NOT NULL CONSTRAINT FK_AttendanceAppUserAreas_Area
                   FOREIGN KEY REFERENCES dbo.AttendanceGeoAreas (AreaId)   -- an area in use cannot be deleted
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_AttendanceAppUserAreas_User_Area' AND object_id = OBJECT_ID(N'dbo.AttendanceAppUserAreas'))
CREATE UNIQUE INDEX UX_AttendanceAppUserAreas_User_Area ON dbo.AttendanceAppUserAreas (AppUserId, AreaId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AttendanceAppUserAreas_AreaId' AND object_id = OBJECT_ID(N'dbo.AttendanceAppUserAreas'))
CREATE INDEX IX_AttendanceAppUserAreas_AreaId ON dbo.AttendanceAppUserAreas (AreaId);

COMMIT TRANSACTION;

SELECT name, create_date FROM sys.tables
WHERE name IN (N'AttendanceGeoAreas', N'AttendanceAppUsers', N'AttendanceAppUserAreas');
