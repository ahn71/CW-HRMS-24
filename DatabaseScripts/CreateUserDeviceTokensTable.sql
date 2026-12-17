/*
    Mobile app push notifications : device tokens
    ------------------------------------------------------------
    Built from the CW-HRMS-API entity Entities/Users/UserDeviceToken.cs -> dbo.UserDeviceTokens

    The mobile app registers its Firebase (FCM) token after login (POST api/Device/register) and
    removes it on logout. The API sends push notifications to every token of the target users.

    Safe to run more than once: the table / indexes are only created if missing.

    HOW TO USE
      1. Run this script on the HRMS database.
      2. Restart the API.
*/
SET NOCOUNT ON;

IF OBJECT_ID(N'dbo.UserDeviceTokens', N'U') IS NULL
CREATE TABLE dbo.UserDeviceTokens (
    Id          bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_UserDeviceTokens PRIMARY KEY,
    UserId      int           NOT NULL,
    CompanyId   nvarchar(20)  NOT NULL,
    Token       nvarchar(500) NOT NULL,
    Platform    nvarchar(20)  NOT NULL CONSTRAINT DF_UserDeviceTokens_Platform DEFAULT (N'android'),
    CreatedAt   datetime2     NOT NULL CONSTRAINT DF_UserDeviceTokens_CreatedAt DEFAULT (SYSDATETIME()),
    LastSeenAt  datetime2     NOT NULL CONSTRAINT DF_UserDeviceTokens_LastSeenAt DEFAULT (SYSDATETIME())
);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_UserDeviceTokens_Token' AND object_id = OBJECT_ID(N'dbo.UserDeviceTokens'))
CREATE UNIQUE INDEX UX_UserDeviceTokens_Token ON dbo.UserDeviceTokens (Token);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_UserDeviceTokens_UserId' AND object_id = OBJECT_ID(N'dbo.UserDeviceTokens'))
CREATE INDEX IX_UserDeviceTokens_UserId ON dbo.UserDeviceTokens (UserId);
GO
