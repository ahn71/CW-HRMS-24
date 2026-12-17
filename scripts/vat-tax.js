// Shared by the VAT & Tax pages
var taxToastTimer;
function taxMessage(message, type) {
    var $box = $('#taxToast');
    if (!$box.length)
        $box = $('<div id="taxToast" class="tax-toast" role="status" aria-live="polite"></div>').appendTo('body');
    $box.removeClass('is-success is-warning is-error').addClass('is-' + type).text(message).stop(true, true).show();
    clearTimeout(taxToastTimer);
    taxToastTimer = setTimeout(function () { $box.fadeOut(); }, type === 'success' ? 5000 : 12000);
}

// every [data-required] box must have a value, every [data-number] box a number
function taxValidate() {
    var ok = true;
    $('.tax-page [data-required], .tax-page [data-number]').each(function () {
        if (this.disabled)
            return true;
        var value = $.trim($(this).val());
        var name = $(this).attr('data-number') || $(this).attr('data-required');
        var missing = value === '' && this.hasAttribute('data-required');
        var notNumber = value !== '' && this.hasAttribute('data-number') && !/^\d+(\.\d+)?$/.test(value);
        if (missing || notNumber) {
            taxMessage((missing ? 'Please enter: ' : 'Please enter a valid number for: ') + name, 'warning');
            $(this).focus();
            ok = false;
            return false;
        }
    });
    return ok;
}

function goToNewTabandWindow(url) { window.open(url); }

function taxInit() {
    var $msg = $('#lblMessage');
    var parts = $.trim($msg.text()).split('->');
    if (parts.length > 1) {
        taxMessage($.trim(parts.slice(1).join('->')), parts[0]);
        $msg.text('');
    }
    // select2 is loaded at the end of the master page
    if ($.fn.select2)
        $('.tax-page select.tax-search').not('.select2-hidden-accessible').select2();
}

$(window).on('load', function () {
    taxInit();
    if (window.Sys && Sys.WebForms)
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function (sender, args) {
            if (args.get_error()) {
                taxMessage(args.get_error().message, 'error');
                args.set_errorHandled(true);
            }
            taxInit();
        });
});
