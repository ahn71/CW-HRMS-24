/*
    External Attendance Approval / Report : location from latitude + longitude
    ---------------------------------------------------------------------------
    eaLocHtml(loc, tag)  -> markup for one location (IN / OUT tag, address, map pin)
    eaGeoFill()          -> after the table is drawn: turns every coordinate on the page into an address
    eaGeoText(loc)       -> address (or coordinates until it is known), for Excel / Print

    Addresses come from OpenStreetMap Nominatim (reverse geocoding), one request per second as its
    usage policy asks, and are cached in the browser (localStorage) so a place is looked up only once.
    Until the address arrives (or if the lookup fails) the coordinates are shown.
*/
var eaGeo = (function () {
    var KEY = 'eaGeoCache_v1', MAX = 3000;
    var cache = {};
    try { cache = JSON.parse(localStorage.getItem(KEY) || '{}') || {}; } catch (e) { cache = {}; }
    return { cache: cache, queue: [], queued: {}, failed: {}, running: false, KEY: KEY, MAX: MAX };
})();

function eaGeoEsc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
        return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
}

// "23.81034,90.41254" (about 11 m), or '' when the point is missing / invalid
function eaGeoKey(loc) {
    if (!loc) return '';
    var lat = parseFloat(loc.lat), lng = parseFloat(loc.lng);
    if (isNaN(lat) || isNaN(lng) || Math.abs(lat) > 90 || Math.abs(lng) > 180 || (lat === 0 && lng === 0)) return '';
    return lat.toFixed(4) + ',' + lng.toFixed(4);
}

function eaGeoCoords(loc) {
    var k = eaGeoKey(loc);
    return k ? k.replace(',', ', ') : '';
}

// address if known, else coordinates, else the geo-fence area name
function eaGeoText(loc) {
    if (!loc) return '';
    var k = eaGeoKey(loc);
    if (k && eaGeo.cache[k]) return eaGeo.cache[k];
    return k ? eaGeoCoords(loc) : (loc.area || '');
}

function eaGeoMapLink(loc) {
    var k = eaGeoKey(loc);
    if (!k) return '';
    return '<a class="ea-map" target="_blank" rel="noopener" title="Open in map" href="https://www.google.com/maps?q=' +
        encodeURIComponent(k) + '">&#x1F4CD;</a>';
}

function eaLocHtml(loc, tag) {
    if (!loc) return '';
    var k = eaGeoKey(loc), known = k && eaGeo.cache[k];
    var main = known ? eaGeo.cache[k] : (k ? eaGeoCoords(loc) : (loc.area || '-'));
    var title = [known ? eaGeo.cache[k] : '', k ? 'Lat, Lng: ' + eaGeoCoords(loc) : '', loc.area ? 'Area: ' + loc.area : '', loc.info || '']
        .filter(function (x, i, a) { return x && a.indexOf(x) === i; }).join('\n');
    return '<div>' + (tag ? '<span class="tag ' + tag + '">' + tag.toUpperCase() + '</span>' : '') +
        '<span class="ea-geo"><span class="name' + (k && !known ? ' ea-geo-wait' : '') + '"' + (k ? ' data-geo="' + k + '"' : '') +
        ' title="' + eaGeoEsc(title) + '">' + eaGeoEsc(main) + '</span>' +
        (k ? '<small>' + eaGeoEsc(eaGeoCoords(loc)) + '</small>' : '') + '</span>' + eaGeoMapLink(loc) + '</div>';
}

// short, readable address from a Nominatim result
function eaGeoShort(j) {
    var a = (j && j.address) || {}, parts = [];
    var first = a.amenity || a.building || a.shop || a.office || a.house_name || '';
    var road = a.road ? ((a.house_number ? a.house_number + ' ' : '') + a.road) : '';
    [first, road, a.neighbourhood || a.quarter || a.suburb || a.village || a.hamlet,
        a.city_district || a.town || a.city || a.municipality || a.county, a.state_district || a.state]
        .forEach(function (p) { if (p && parts.indexOf(p) < 0) parts.push(p); });
    if (parts.length) return parts.slice(0, 4).join(', ');
    return j && j.display_name ? j.display_name.split(',').slice(0, 4).join(',').trim() : '';
}

function eaGeoSave() {
    try {
        var keys = Object.keys(eaGeo.cache);
        if (keys.length > eaGeo.MAX) keys.slice(0, keys.length - eaGeo.MAX).forEach(function (k) { delete eaGeo.cache[k]; });
        localStorage.setItem(eaGeo.KEY, JSON.stringify(eaGeo.cache));
    } catch (e) { }
}

function eaGeoPaint(k) {
    var text = eaGeo.cache[k], els = document.querySelectorAll('[data-geo="' + k + '"]');
    for (var i = 0; i < els.length; i++) {
        els[i].classList.remove('ea-geo-wait');
        if (text) {
            els[i].textContent = text;
            els[i].title = text + '\n' + els[i].title.replace(text + '\n', '');
        }
    }
}

// look up every coordinate on the page that has no address yet
function eaGeoFill() {
    var els = document.querySelectorAll('[data-geo]');
    for (var i = 0; i < els.length; i++) {
        var k = els[i].getAttribute('data-geo');
        if (eaGeo.cache[k]) { eaGeoPaint(k); continue; }
        if (eaGeo.failed[k]) { els[i].classList.remove('ea-geo-wait'); continue; }
        if (!eaGeo.queued[k]) { eaGeo.queued[k] = true; eaGeo.queue.push(k); }
    }
    if (!eaGeo.running) eaGeoNext();
}

function eaGeoNext() {
    var k = eaGeo.queue.shift();
    if (!k) { eaGeo.running = false; return; }
    eaGeo.running = true;
    // still on the page? (the user may have moved to another page of results)
    if (!document.querySelector('[data-geo="' + k + '"]')) { delete eaGeo.queued[k]; eaGeoNext(); return; }
    var ll = k.split(',');
    $.ajax({
        url: 'https://nominatim.openstreetmap.org/reverse', dataType: 'json', timeout: 10000,
        data: { format: 'jsonv2', lat: ll[0], lon: ll[1], zoom: 18, addressdetails: 1, 'accept-language': 'en' },
        success: function (j) {
            var text = eaGeoShort(j);
            if (text) { eaGeo.cache[k] = text; eaGeoSave(); } else eaGeo.failed[k] = true;
        },
        error: function () { eaGeo.failed[k] = true; },
        complete: function () {
            delete eaGeo.queued[k];
            eaGeoPaint(k);
            setTimeout(eaGeoNext, 1100);   // Nominatim: at most 1 request per second
        }
    });
}
