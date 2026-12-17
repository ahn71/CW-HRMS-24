using System;

namespace SigmaERP.hrms.attendance.AttendanceControlPanel
{
    // Attendance Control Panel -> App Attendance Control.
    // Everything runs in the browser against CW-HRMS-API (api/AttendanceControlPanel/*), which checks the
    // page permissions (View / Add / Update / Delete) and the user's data access level.
    public partial class AppAttendanceControl : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }
    }
}
