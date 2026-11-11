<%@ Page Title="" Language="C#" MasterPageFile="~/hrms/HRMS.Master" AutoEventWireup="true" CodeBehind="SupplierServiceCenter.aspx.cs" Inherits="SigmaERP.hrms.asset.SupplierServiceCenter" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .ssc-form { display: none; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="asset-page mt-1">
        <div class="container-fluid">

            <div class="asset-hero">
                <div class="asset-hero__row">
                    <div class="asset-hero__left">
                        <div class="asset-hero__icon"><i class="fas fa-truck-loading"></i></div>
                        <div>
                            <h4 class="asset-hero__title">Supplier &amp; Service Center</h4>
                            <p class="asset-hero__subtitle">Suppliers you buy assets from, and service centers you send them to for repair</p>
                        </div>
                    </div>
                </div>
            </div>

            <ul class="nav asset-tabs" id="sscTabs" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link active" id="tab-supplier-btn" data-bs-toggle="tab" data-bs-target="#tab-supplier" type="button" role="tab">
                        <i class="fas fa-truck"></i> Supplier
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="tab-servicecenter-btn" data-bs-toggle="tab" data-bs-target="#tab-servicecenter" type="button" role="tab">
                        <i class="fas fa-tools"></i> Service Center
                    </button>
                </li>
            </ul>

            <div class="tab-content">

                <!-- ================= Supplier ================= -->
                <div class="tab-pane fade show active" id="tab-supplier" role="tabpanel">
                    <div class="d-flex justify-content-end mb-2">
                        <button type="button" class="btn-asset-toggle" id="supplier-toggle" onclick="SSC.toggle('supplier');">
                            <i class="fas fa-plus"></i> <span>Add Supplier</span>
                        </button>
                    </div>

                    <div class="asset-card ssc-form" id="supplier-form">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-truck"></i> <span id="supplier-formTitle">Add Supplier</span></h6>
                        </div>
                        <div class="asset-card__body">
                            <input type="hidden" id="supplier-id" />
                            <div class="row g-3">
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Supplier Name <span class="required-star">*</span></label>
                                    <input type="text" id="supplier-name" class="form-control" placeholder="e.g. Star Tech Ltd." />
                                    <span class="text-danger" id="supplier-nameError"></span>
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Contact Person</label>
                                    <input type="text" id="supplier-contactPerson" class="form-control" />
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Phone</label>
                                    <input type="text" id="supplier-phone" class="form-control" />
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Email</label>
                                    <input type="email" id="supplier-email" class="form-control" />
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Status</label>
                                    <div class="pt-2">
                                        <div class="form-check form-switch">
                                            <input class="form-check-input" type="checkbox" role="switch" id="supplier-isActive" checked>
                                            <label class="form-check-label" for="supplier-isActive">Active</label>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-12">
                                    <label class="form-label">Address</label>
                                    <textarea id="supplier-address" class="form-control" rows="2"></textarea>
                                </div>
                            </div>
                            <div class="d-flex gap-2 mt-25">
                                <button type="button" class="btn-asset-primary" onclick="SSC.save('supplier');">
                                    <i class="fas fa-save"></i> <span id="supplier-saveText">Save Supplier</span>
                                </button>
                                <button type="button" class="btn-asset-outline" onclick="SSC.clear('supplier');">
                                    <i class="fas fa-undo"></i> Reset
                                </button>
                            </div>
                        </div>
                    </div>

                    <div class="asset-card">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-list-ul"></i> Supplier List</h6>
                            <div id="supplier-filter"></div>
                        </div>
                        <div class="asset-card__body">
                            <table class="table mb-0 packagesTable table-borderless adv-table" id="supplier-table"></table>
                        </div>
                    </div>
                </div>

                <!-- ================= Service Center ================= -->
                <div class="tab-pane fade" id="tab-servicecenter" role="tabpanel">
                    <div class="d-flex justify-content-end mb-2">
                        <button type="button" class="btn-asset-toggle" id="servicecenter-toggle" onclick="SSC.toggle('servicecenter');">
                            <i class="fas fa-plus"></i> <span>Add Service Center</span>
                        </button>
                    </div>

                    <div class="asset-card ssc-form" id="servicecenter-form">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-tools"></i> <span id="servicecenter-formTitle">Add Service Center</span></h6>
                        </div>
                        <div class="asset-card__body">
                            <input type="hidden" id="servicecenter-id" />
                            <div class="row g-3">
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Service Center Name <span class="required-star">*</span></label>
                                    <input type="text" id="servicecenter-name" class="form-control" placeholder="e.g. Dell Service Point" />
                                    <span class="text-danger" id="servicecenter-nameError"></span>
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Contact Person</label>
                                    <input type="text" id="servicecenter-contactPerson" class="form-control" />
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Phone</label>
                                    <input type="text" id="servicecenter-phone" class="form-control" />
                                </div>
                                <div class="col-lg-4 col-md-6">
                                    <label class="form-label">Status</label>
                                    <div class="pt-2">
                                        <div class="form-check form-switch">
                                            <input class="form-check-input" type="checkbox" role="switch" id="servicecenter-isActive" checked>
                                            <label class="form-check-label" for="servicecenter-isActive">Active</label>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-12">
                                    <label class="form-label">Address</label>
                                    <textarea id="servicecenter-address" class="form-control" rows="2"></textarea>
                                </div>
                            </div>
                            <div class="d-flex gap-2 mt-25">
                                <button type="button" class="btn-asset-primary" onclick="SSC.save('servicecenter');">
                                    <i class="fas fa-save"></i> <span id="servicecenter-saveText">Save Service Center</span>
                                </button>
                                <button type="button" class="btn-asset-outline" onclick="SSC.clear('servicecenter');">
                                    <i class="fas fa-undo"></i> Reset
                                </button>
                            </div>
                        </div>
                    </div>

                    <div class="asset-card">
                        <div class="asset-card__header">
                            <h6><i class="fas fa-list-ul"></i> Service Center List</h6>
                            <div id="servicecenter-filter"></div>
                        </div>
                        <div class="asset-card__body">
                            <table class="table mb-0 packagesTable table-borderless adv-table" id="servicecenter-table"></table>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>

    <script>
        var rootUrl = '<%= Session["__RootUrl__"]%>';
        var CompanyID = '<%= Session["__GetCompanyId__"]%>';
        var token = '<%= Session["__UserToken__"] %>';

        // Supplier and Service Center work the same way; only the API name, the id/name
        // fields and the extra Email column differ.
        var SSC = (function () {
            var cfg = {
                supplier: {
                    api: 'Supplier', idField: 'supplierId', nameField: 'supplierName',
                    label: 'Supplier', hasEmail: true
                },
                servicecenter: {
                    api: 'ServiceCenter', idField: 'serviceCenterId', nameField: 'serviceCenterName',
                    label: 'Service Center', hasEmail: false
                }
            };
            var rows = { supplier: [], servicecenter: [] };

            function el(key, part) { return $('#' + key + '-' + part); }

            // own ajax so the API message (e.g. "used by assets, cannot be deleted") is shown
            function send(method, url, body) {
                return new Promise(function (resolve, reject) {
                    $.ajax({
                        url: url, type: method, dataType: 'json', contentType: 'application/json',
                        headers: { 'Authorization': 'Bearer ' + token },
                        data: body ? JSON.stringify(body) : undefined,
                        success: resolve,
                        error: function (xhr) {
                            var msg = 'Something went wrong.';
                            try { msg = JSON.parse(xhr.responseText).message || msg; } catch (e) { }
                            reject(msg);
                        }
                    });
                });
            }

            function load(key) {
                var c = cfg[key];
                send('GET', `${rootUrl}/api/${c.api}/list?companyId=${CompanyID}`)
                    .then(function (res) { rows[key] = (res && res.data) || []; bind(key); })
                    .catch(function (msg) { console.error(c.label + ' load error:', msg); rows[key] = []; bind(key); });
            }

            function bind(key) {
                var c = cfg[key], data = rows[key], $t = el(key, 'table');
                if ($t.data('footable')) $t.data('footable').destroy();
                $t.html('');
                el(key, 'filter').empty();
                $t.closest('.asset-card__body').find('.asset-empty').remove();

                if (!data.length) {
                    $t.after(`<div class="asset-empty"><i class="fas fa-inbox"></i>No ${c.label.toLowerCase()} found. Click "Add ${c.label}" to create one.</div>`);
                    return;
                }

                data.forEach(function (r, i) {
                    r.sl = i + 1;
                    r.name = r[c.nameField];
                    r.statusBadge = r.isActive
                        ? '<span class="asset-badge asset-badge-active">Active</span>'
                        : '<span class="asset-badge asset-badge-inactive">Inactive</span>';
                    r.action = `<div class="actions">
                        <a href="javascript:void(0)" data-id="${r[c.idField]}" class="edit-btn" title="Edit"><i class="uil uil-edit"></i></a>
                        <a href="javascript:void(0)" data-id="${r[c.idField]}" class="delete-btn" title="Delete"><i class="uil uil-trash-alt"></i></a>
                    </div>`;
                });

                var cols = [
                    { name: 'sl', title: 'SL', type: 'number', breakpoints: 'xs sm', className: 'userDatatable-content' },
                    { name: 'name', title: c.label + ' Name', className: 'userDatatable-content' },
                    { name: 'contactPerson', title: 'Contact Person', className: 'userDatatable-content' },
                    { name: 'phone', title: 'Phone', className: 'userDatatable-content' }
                ];
                if (c.hasEmail) cols.push({ name: 'email', title: 'Email', breakpoints: 'xs sm', className: 'userDatatable-content' });
                cols.push(
                    { name: 'address', title: 'Address', breakpoints: 'xs sm md', className: 'userDatatable-content' },
                    { name: 'statusBadge', title: 'Status', type: 'html', className: 'userDatatable-content' },
                    { name: 'action', title: 'Action', type: 'html', sortable: false, filterable: false, className: 'userDatatable-content' }
                );

                try {
                    $t.footable({
                        columns: cols, rows: data, sorting: true,
                        filtering: { enabled: true, placeholder: 'Search...', containers: '#' + key + '-filter' },
                        paging: { enabled: true, size: 10 }
                    });
                } catch (e) { console.error('Footable init error:', e); }

                $t.off('click', '.edit-btn').on('click', '.edit-btn', function () { edit(key, $(this).data('id')); });
                $t.off('click', '.delete-btn').on('click', '.delete-btn', function () { remove(key, $(this).data('id')); });
            }

            function setFormOpen(key, open) {
                var c = cfg[key], $f = el(key, 'form'), $btn = el(key, 'toggle');
                if (open) {
                    $f.slideDown(150);
                    $btn.find('span').text('Close');
                    $btn.find('i').removeClass('fa-plus').addClass('fa-times');
                } else {
                    $f.slideUp(150);
                    $btn.find('span').text('Add ' + c.label);
                    $btn.find('i').removeClass('fa-times').addClass('fa-plus');
                    clear(key);
                }
            }

            function toggle(key) { setFormOpen(key, !el(key, 'form').is(':visible')); }

            function clear(key) {
                var c = cfg[key];
                ['id', 'name', 'contactPerson', 'phone', 'email', 'address'].forEach(function (p) { el(key, p).val(''); });
                el(key, 'isActive').prop('checked', true);
                el(key, 'nameError').html('');
                el(key, 'formTitle').text('Add ' + c.label);
                el(key, 'saveText').text('Save ' + c.label);
            }

            function edit(key, id) {
                var c = cfg[key];
                var r = rows[key].find(function (x) { return x[c.idField] == id; });
                if (!r) return;
                clear(key);
                el(key, 'id').val(id);
                el(key, 'name').val(r[c.nameField]);
                el(key, 'contactPerson').val(r.contactPerson);
                el(key, 'phone').val(r.phone);
                el(key, 'email').val(r.email);
                el(key, 'address').val(r.address);
                el(key, 'isActive').prop('checked', !!r.isActive);
                el(key, 'formTitle').text('Edit ' + c.label);
                el(key, 'saveText').text('Update ' + c.label);
                setFormOpen(key, true);
                $('html, body').animate({ scrollTop: el(key, 'form').offset().top - 100 }, 300);
            }

            function save(key) {
                var c = cfg[key];
                var name = el(key, 'name').val().trim();
                if (!name) {
                    el(key, 'nameError').html(c.label + ' Name is required.');
                    el(key, 'name').focus();
                    return;
                }
                el(key, 'nameError').html('');

                var body = {
                    companyId: CompanyID,
                    contactPerson: el(key, 'contactPerson').val().trim(),
                    phone: el(key, 'phone').val().trim(),
                    address: el(key, 'address').val().trim(),
                    isActive: el(key, 'isActive').is(':checked')
                };
                body[c.nameField] = name;
                if (c.hasEmail) body.email = el(key, 'email').val().trim();

                var id = el(key, 'id').val();
                var req = id
                    ? send('PUT', `${rootUrl}/api/${c.api}/update/${id}`, body)
                    : send('POST', `${rootUrl}/api/${c.api}/create`, body);

                req.then(function () {
                    Swal.fire({ icon: 'success', title: id ? 'Updated' : 'Saved', text: `${c.label} ${id ? 'updated' : 'created'} successfully.` })
                        .then(function () { setFormOpen(key, false); load(key); });
                }).catch(function (msg) {
                    Swal.fire({ icon: 'warning', title: 'Warning', text: msg });
                });
            }

            function remove(key, id) {
                var c = cfg[key];
                Swal.fire({
                    title: 'Are you sure?', text: `Delete this ${c.label.toLowerCase()}?`, icon: 'warning',
                    showCancelButton: true, confirmButtonColor: '#3085d6', cancelButtonColor: '#d33', confirmButtonText: 'Yes, delete it!'
                }).then(function (result) {
                    if (!result.isConfirmed) return;
                    send('DELETE', `${rootUrl}/api/${c.api}/delete/${id}`)
                        .then(function () {
                            Swal.fire({ icon: 'success', title: 'Deleted!', text: `${c.label} deleted successfully.` })
                                .then(function () { load(key); });
                        })
                        .catch(function (msg) {
                            // e.g. 409: still used by assets / service records -> set it Inactive instead
                            Swal.fire({ icon: 'warning', title: 'Cannot delete', text: msg });
                        });
                });
            }

            return { load: load, toggle: toggle, clear: clear, save: save };
        })();

        $(document).ready(function () {
            SSC.load('supplier');
            SSC.load('servicecenter');
            if (window.location.hash === '#service-center') {
                $('#tab-servicecenter-btn').trigger('click');
            }
        });
    </script>

    <script src="../assets/theme_assets/js/apiHelper.js"></script>
    <script src="../assets/theme_assets/js/loadCompany.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</asp:Content>
