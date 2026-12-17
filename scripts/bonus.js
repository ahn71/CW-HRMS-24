// Shared by the bonus and advance pages
var bonusToastTimer;

// Same call and "type->text" format as showMessage of the old master page
function bonusMessage(message, messageType) {
    var parts = String(message).split('->');
    var type = parts.length > 1 ? $.trim(parts.shift()) : messageType;
    if (type === 'erroe') type = 'error';
    var $box = $('#taxToast');
    if (!$box.length)
        $box = $('<div id="taxToast" class="tax-toast" role="status" aria-live="polite"></div>').appendTo('body');
    $box.removeClass('is-success is-warning is-error').addClass('is-' + (type || 'info')).text($.trim(parts.join('->'))).stop(true, true).show();
    clearTimeout(bonusToastTimer);
    bonusToastTimer = setTimeout(function () { $box.fadeOut(); }, type === 'success' ? 5000 : 15000);
}

// ready at once, because the server may call it while the page is still loading
window.showMessage = bonusMessage;

// The code-behind puts these on every grid row. The hover colour comes from the CSS.
function SetMouseOver() { }
function SetMouseOut() { }

function goToNewTabandWindow(url) { window.open(url); }

function bonusShowServerMessage() {
    var $msg = $('#lblMessage');
    if ($.trim($msg.text()).length > 1) {
        bonusMessage($msg.text(), '');
        $msg.text('');
    }
}

$(window).on('load', function () {
    // message.js of the HRMS master page defines another showMessage, so ours is set after it
    window.showMessage = bonusMessage;
    bonusShowServerMessage();
    if (window.Sys && Sys.WebForms)
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(bonusShowServerMessage);
});
