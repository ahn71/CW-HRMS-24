<%@ Control Language="C#" ClassName="BonusNav" %>
<script runat="server">
    public string Title { get; set; }
    public string Subtitle { get; set; }
    public string Icon { get; set; }
    public string Active { get; set; }

    // route, compliance page (empty: not shown to compliance users), icon, text
    private static readonly string[][] Links =
    {
        new[] { "bonus/bonus-setup", "/payroll/bonus_setupc.aspx", "fa-money-check-alt", "Setup" },
        new[] { "bonus/bonus-month-setup", "/payroll/bonus_month_setupc.aspx", "fa-calendar-alt", "Month Setup" },
        new[] { "bonus/bonus-process", "/payroll/bonus_generationc.aspx", "fa-cogs", "Process" },
        new[] { "bonus/bonus-inc-dec", "", "fa-exchange-alt", "Increase / Decrease" },
        new[] { "bonus/bonus-report", "/payroll/bonus_sheet_Reportc.aspx", "fa-receipt", "Bonus Sheet" },
        new[] { "bonus/bonus-summary", "", "fa-chart-pie", "Summary" },
        new[] { "bonus/bonus-miss-report", "", "fa-user-times", "Miss Sheet" }
    };

    private bool IsCompliance
    {
        get
        {
            HttpCookie cookie = Request.Cookies["userInfo"];
            return cookie != null && cookie["__IsCompliance__"] == "True";
        }
    }

    // the page address for this user, or an empty text when the link must not be shown
    private string UrlOf(string[] link)
    {
        foreach (System.Web.Routing.RouteBase item in System.Web.Routing.RouteTable.Routes)
        {
            System.Web.Routing.Route route = item as System.Web.Routing.Route;
            if (route != null && route.Url != null && route.Url.ToLower().Contains(link[0]))
                return IsCompliance ? link[1] : "/hrms/" + link[0];
        }
        return "";
    }
</script>
<div class="asset-hero">
    <div class="asset-hero__row">
        <div class="asset-hero__left">
            <div class="asset-hero__icon"><i class="fas <%= Icon %>"></i></div>
            <div>
                <h4 class="asset-hero__title"><%= Title %></h4>
                <p class="asset-hero__subtitle"><%= Subtitle %></p>
            </div>
        </div>
    </div>
</div>
<nav class="tax-nav" aria-label="Bonus">
    <a href="<%= IsCompliance ? "/payroll/bonus_index.aspx" : (Session["__bonusURl__"] ?? "/hrms/bonus") %>"><i class="fas fa-th-large"></i>Bonus</a>
    <% foreach (string[] link in Links) { string url = UrlOf(link); if (url != "") { %>
    <a href="<%= url %>" class="<%= link[0] == Active ? "is-active" : "" %>"><i class="fas <%= link[2] %>"></i><%= link[3] %></a>
    <% } } %>
</nav>
