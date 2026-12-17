/*
    v_EmployeeDetails : add PunchSource (Personnel_EmployeeInfo.PunchSource)
    ------------------------------------------------------------------------
    Used by personnel/employee_list.aspx (list, Excel export / import).
    Personnel_EmployeeInfo.PunchSource comes from the API EF migration
    20260922103230_add_column_punchSOurceonEmployeeinfotable.

    The view differs a little between databases, so this script does not replace it with a
    fixed text: it takes the database's own definition, appends the column to the select list
    (just before the first FROM) and runs it as ALTER VIEW.

    Safe to run more than once: nothing happens when the view already has PunchSource.
*/
SET NOCOUNT ON;

IF COL_LENGTH('dbo.Personnel_EmployeeInfo', 'PunchSource') IS NULL
    THROW 50001, 'dbo.Personnel_EmployeeInfo.PunchSource was not found. Run the API migrations first.', 1;

IF COL_LENGTH('dbo.v_EmployeeDetails', 'PunchSource') IS NULL
BEGIN
    DECLARE @def nvarchar(max) = OBJECT_DEFINITION(OBJECT_ID(N'dbo.v_EmployeeDetails'));
    IF @def IS NULL
        THROW 50002, 'dbo.v_EmployeeDetails was not found.', 1;

    DECLARE @create int = PATINDEX(N'%CREATE%VIEW%', @def);
    DECLARE @ws nvarchar(10) = N' ' + CHAR(9) + CHAR(10) + CHAR(13);
    DECLARE @from int = PATINDEX(N'%[' + @ws + N']FROM[' + @ws + N']%', @def);
    IF @create = 0 OR @from = 0 OR @from < @create
        THROW 50003, 'Could not find CREATE VIEW / FROM in the definition of dbo.v_EmployeeDetails.', 1;

    -- append the column before FROM (do this first: the CREATE -> ALTER change shifts positions)
    SET @def = STUFF(@def, @from, 0, N', dbo.Personnel_EmployeeInfo.PunchSource');
    SET @def = STUFF(@def, @create, 6, N'ALTER');

    EXEC sys.sp_executesql @def;
    PRINT 'v_EmployeeDetails: PunchSource added.';
END
ELSE
    PRINT 'v_EmployeeDetails already has PunchSource - nothing to do.';
GO
