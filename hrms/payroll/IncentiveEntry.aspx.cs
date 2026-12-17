using System;

namespace SigmaERP.hrms.payroll
{
    // Payroll -> Incentive Entry.
    // Everything runs in the browser against CW-HRMS-API (api/Incentive/*), which checks the
    // page permissions (View / Add / Update / Delete) and the user's data access level.
    public partial class IncentiveEntry : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }
    }
}
