/*
    External Attendance Approval : existing data of tblAttExternalPunchRecords
    -------------------------------------------------------------------------
    status : 0 pending, 1 approved, 2 rejected, 3 deleted.
    From now on attendance processing (web + API) counts only status 1 (and NULL, rows from before
    the column existed). Until now every row was counted, so existing device rows must be marked
    approved, or re-processing an old date would lose their punches.

      a) status NULL                                         -> 1   (rows older than the status column)
      b) status 0, PunchSource is not 'App'                  -> 1   (biometric / device punches: the API
                                                                     now saves new ones as 1 too)
      c) status 2, Note 'Sync Unauthorized Punch',
         nobody rejected it (ApprovedBy NULL)                -> 1   (synced device punches: the sync now
                                                                     saves them as 1, since 2 means rejected)
      App punches still at status 0 stay pending: they show on External Attendance Approval.

    OPTIONAL (block d, commented out): approve the old app punches before a cut-off date, so that
    re-processing an old month gives the same result as before. Set @Cutoff and un-comment it.

    Safe to run more than once.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

/* a */
UPDATE tblAttExternalPunchRecords SET status = 1
WHERE status IS NULL;
PRINT CONCAT('a) NULL -> approved            : ', @@ROWCOUNT);

/* b */
UPDATE tblAttExternalPunchRecords SET status = 1
WHERE status = 0 AND ISNULL(PunchSource, '') <> 'App';
PRINT CONCAT('b) device pending -> approved  : ', @@ROWCOUNT);

/* c */
UPDATE tblAttExternalPunchRecords SET status = 1
WHERE status = 2 AND ApprovedBy IS NULL AND Note = 'Sync Unauthorized Punch';
PRINT CONCAT('c) synced punches -> approved  : ', @@ROWCOUNT);

/* d (optional) */
-- DECLARE @Cutoff datetime = '2026-12-01';   -- app punches before this date are approved
-- UPDATE tblAttExternalPunchRecords SET status = 1
-- WHERE status = 0 AND PunchSource = 'App' AND PunchTime < @Cutoff;
-- PRINT CONCAT('d) old app punches -> approved : ', @@ROWCOUNT);

/* index for the approval page and the processing filter */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tblAttExternalPunchRecords_status_PunchTime'
                                            AND object_id = OBJECT_ID(N'dbo.tblAttExternalPunchRecords'))
    CREATE INDEX IX_tblAttExternalPunchRecords_status_PunchTime
        ON dbo.tblAttExternalPunchRecords (status, PunchTime) INCLUDE (EmpId);

COMMIT TRANSACTION;

SELECT status, ISNULL(PunchSource, '(none)') AS PunchSource, COUNT(*) AS Punches
FROM tblAttExternalPunchRecords
GROUP BY status, PunchSource
ORDER BY status, PunchSource;
