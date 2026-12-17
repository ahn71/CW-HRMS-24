<%@ Control Language="C#" ClassName="TaxNav" %>
<script runat="server">
    public string Title { get; set; }
    public string Subtitle { get; set; }
    public string Icon { get; set; }
    public string Active { get; set; }

    // url, icon, text
    private static readonly string[][] Links =
    {
        new[] { "vat-tax-root/vat-tax-allowance", "fa-sliders-h", "Allowance" },
        new[] { "vat-tax-root/rate", "fa-percent", "Tax Rates" },
        new[] { "vat-tax-root/tax-free", "fa-shield-alt", "Tax Free" },
        new[] { "vat-tax-root/rebatable-rate-set", "fa-hand-holding-usd", "Rebate Rates" },
        new[] { "vat-tax-root/years-setup", "fa-calendar-alt", "Tax Years" },
        new[] { "vat-tax-root/investment", "fa-piggy-bank", "Investment" },
        new[] { "vat-tax/process", "fa-cogs", "Process" },
        new[] { "vat-tax/report", "fa-file-invoice-dollar", "Reports" }
    };

    private static bool IsRouteExists(string url)
    {
        foreach (System.Web.Routing.RouteBase item in System.Web.Routing.RouteTable.Routes)
        {
            System.Web.Routing.Route route = item as System.Web.Routing.Route;
            if (route != null && string.Equals(route.Url, "hrms/" + url, StringComparison.OrdinalIgnoreCase))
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
<nav class="tax-nav" aria-label="VAT and Tax">
    <% foreach (string[] link in Links) { if (IsRouteExists(link[0])) { %>
    <a href="/hrms/<%= link[0] %>" class="<%= link[0] == Active ? "is-active" : "" %>"><i class="fas <%= link[1] %>"></i><%= link[2] %></a>
    <% } } %>
</nav>
