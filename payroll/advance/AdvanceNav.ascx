<%@ Control Language="C#" ClassName="AdvanceNav" %>
<script runat="server">
    public string Title { get; set; }
    public string Subtitle { get; set; }
    public string Icon { get; set; }
    public string Active { get; set; }

    // route, icon, text
    private static readonly string[][] Links =
    {
        new[] { "advance/advance", "fa-hand-holding-usd", "Current Advance" },
        new[] { "advance/adv-monthly-installment", "fa-calendar-day", "Monthly Installment" },
        new[] { "advance/advance-report", "fa-file-alt", "Reports" },
        new[] { "advance/list", "fa-list-alt", "Advance List" }
    };

    private static bool IsRouteExists(string url)
    {
        foreach (System.Web.Routing.RouteBase item in System.Web.Routing.RouteTable.Routes)
        {
            System.Web.Routing.Route route = item as System.Web.Routing.Route;
            if (route != null && route.Url != null && route.Url.ToLower().Contains(url))
                return true;
        }
        return false;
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
<nav class="tax-nav" aria-label="Advance">
    <a href="<%= Session["__topMenuAdvance__"] ?? "/hrms/advance" %>"><i class="fas fa-th-large"></i>Advance</a>
    <% foreach (string[] link in Links) { if (IsRouteExists(link[0])) { %>
    <a href="/hrms/<%= link[0] %>" class="<%= link[0] == Active ? "is-active" : "" %>"><i class="fas <%= link[1] %>"></i><%= link[2] %></a>
    <% } } %>
</nav>
