/*
    Payroll menu : the two pages were swapped in userModules
        Promotion Entry Panel (Url salary-promotion) opened common-increment.aspx
        Common Increment      (Url salary-increment) opened promotion-entry.aspx

    Url holds only the page's own part; the API adds the parent ("salary/").
    Changes only rows that are still swapped, so it is safe to run more than once.

    HOW TO USE
      1. Run this script. The result must show each page with its own file.
      2. Restart the web app (routes are registered at startup).
*/
SET NOCOUNT ON;

UPDATE userModules
SET PhysicalLocation = CASE Url
        WHEN 'salary-promotion' THEN '~/hrms/payroll/promotion-entry.aspx'
        ELSE '~/hrms/payroll/common-increment.aspx'
    END
WHERE (Url = 'salary-promotion' AND PhysicalLocation = '~/hrms/payroll/common-increment.aspx')
   OR (Url = 'salary-increment' AND PhysicalLocation = '~/hrms/payroll/promotion-entry.aspx');

SELECT ModuleID, ModuleName, Url, PhysicalLocation
FROM userModules
WHERE Url IN ('salary-promotion', 'salary-increment');
