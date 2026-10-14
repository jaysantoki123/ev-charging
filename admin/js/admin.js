/**
 * VoltCharge Admin Web Portal - Interactive Engine
 * Handles view switching, live table searching, filtering, modal forms,
 * CSV export, dynamic charts, and toast notifications.
 */

document.addEventListener('DOMContentLoaded', () => {
  initNavigation();
  initTableSearchAndFilters();
  initModals();
  initChartFilters();
  initProfileForm();
});

// ==========================================================================
// Navigation & View Switching
// ==========================================================================
function initNavigation() {
  const navLinks = document.querySelectorAll('.nav-link[data-view]');
  const viewSections = document.querySelectorAll('.view-section');
  const pageTitleEl = document.getElementById('currentPageTitle');
  const breadcrumbEl = document.getElementById('currentBreadcrumb');

  const titles = {
    'dashboard': { title: 'Dashboard Overview', breadcrumb: 'Dashboard / Overview' },
    'stations': { title: 'Station Management', breadcrumb: 'Management / Charging Stations' },
    'chargers': { title: 'Charger Fleet', breadcrumb: 'Hardware / Chargers & EVSE' },
    'bookings': { title: 'Booking Management', breadcrumb: 'Reservations / Slot Bookings' },
    'users': { title: 'User Management', breadcrumb: 'Platform / Accounts & EV Drivers' },
    'payments': { title: 'Payment Management', breadcrumb: 'Financials / Revenue & Payouts' },
    'reviews': { title: 'Review Management', breadcrumb: 'Feedback / Station Ratings' },
    'profile': { title: 'Admin Settings & Profile', breadcrumb: 'System / Security & Credentials' }
  };

  navLinks.forEach(link => {
    link.addEventListener('click', (e) => {
      e.preventDefault();
      const targetView = link.getAttribute('data-view');
      switchView(targetView);
    });
  });

  // Check URL hash if present
  const hash = window.location.hash.replace('#', '');
  if (hash && document.getElementById(`view-${hash}`)) {
    switchView(hash);
  }

  function switchView(viewName) {
    // Update active nav link
    navLinks.forEach(l => {
      if (l.getAttribute('data-view') === viewName) {
        l.classList.add('active');
      } else {
        l.classList.remove('active');
      }
    });

    // Update visible view section
    viewSections.forEach(section => {
      if (section.id === `view-${viewName}`) {
        section.classList.add('active');
      } else {
        section.classList.remove('active');
      }
    });

    // Update header labels
    if (titles[viewName]) {
      if (pageTitleEl) pageTitleEl.textContent = titles[viewName].title;
      if (breadcrumbEl) breadcrumbEl.textContent = titles[viewName].breadcrumb;
    }

    // Update URL hash without scroll
    history.replaceState(null, null, `#${viewName}`);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  // Global view switch helper
  window.navigateToView = switchView;
}

// ==========================================================================
// Live Table Search & Filter System
// ==========================================================================
function initTableSearchAndFilters() {
  const searchInputs = document.querySelectorAll('[data-table-search]');
  searchInputs.forEach(input => {
    const tableId = input.getAttribute('data-table-search');
    const table = document.getElementById(tableId);
    if (!table) return;

    input.addEventListener('input', () => {
      const query = input.value.toLowerCase().trim();
      filterTable(table, query);
    });
  });

  const selectFilters = document.querySelectorAll('[data-table-filter]');
  selectFilters.forEach(select => {
    const tableId = select.getAttribute('data-table-filter');
    const table = document.getElementById(tableId);
    if (!table) return;

    select.addEventListener('change', () => {
      const filterVal = select.value.toLowerCase().trim();
      const rows = table.querySelectorAll('tbody tr');
      rows.forEach(row => {
        if (filterVal === 'all' || !filterVal) {
          row.style.display = '';
        } else {
          const rowText = row.textContent.toLowerCase();
          row.style.display = rowText.includes(filterVal) ? '' : 'none';
        }
      });
    });
  });
}

function filterTable(table, query) {
  const rows = table.querySelectorAll('tbody tr');
  let matchCount = 0;
  rows.forEach(row => {
    const rowText = row.innerText.toLowerCase();
    if (!query || rowText.includes(query)) {
      row.style.display = '';
      matchCount++;
    } else {
      row.style.display = 'none';
    }
  });
}

// ==========================================================================
// Interactive Modals (Add Station, Add Charger, Reply Review)
// ==========================================================================
function initModals() {
  const modalOverlays = document.querySelectorAll('.modal-overlay');
  modalOverlays.forEach(overlay => {
    overlay.addEventListener('click', (e) => {
      if (e.target === overlay) closeModal(overlay.id);
    });
  });

  const closeBtns = document.querySelectorAll('.modal-close, [data-modal-close]');
  closeBtns.forEach(btn => {
    btn.addEventListener('click', () => {
      const modal = btn.closest('.modal-overlay');
      if (modal) closeModal(modal.id);
    });
  });

  // Add Station Form
  const addStationForm = document.getElementById('addStationForm');
  if (addStationForm) {
    addStationForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const name = document.getElementById('stationNameInput').value;
      const city = document.getElementById('stationCityInput').value;
      const power = document.getElementById('stationPowerInput').value;
      const ports = document.getElementById('stationPortsInput').value;

      addNewStationRow(name, city, power, ports);
      closeModal('modalAddStation');
      addStationForm.reset();
      showToast(`Station "${name}" successfully registered!`);
    });
  }

  // Add Charger Form
  const addChargerForm = document.getElementById('addChargerForm');
  if (addChargerForm) {
    addChargerForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const id = document.getElementById('chargerIdInput').value;
      const station = document.getElementById('chargerStationSelect').value;
      const type = document.getElementById('chargerTypeSelect').value;
      const kw = document.getElementById('chargerKwInput').value;

      addNewChargerRow(id, station, type, kw);
      closeModal('modalAddCharger');
      addChargerForm.reset();
      showToast(`Charger ${id} added to ${station}!`);
    });
  }
}

function openModal(modalId) {
  const modal = document.getElementById(modalId);
  if (modal) modal.classList.add('open');
}

function closeModal(modalId) {
  const modal = document.getElementById(modalId);
  if (modal) modal.classList.remove('open');
}

window.openModal = openModal;
window.closeModal = closeModal;

// ==========================================================================
// Dynamic Row Ingestion (Simulated Persistence)
// ==========================================================================
function addNewStationRow(name, city, power, ports) {
  const table = document.getElementById('stationsTable');
  if (!table) return;
  const tbody = table.querySelector('tbody');
  const newRow = document.createElement('tr');
  const stationId = `ST-${Math.floor(1000 + Math.random() * 9000)}`;

  newRow.innerHTML = `
    <td><strong>#${stationId}</strong></td>
    <td>
      <div style="font-weight: 600;">${name}</div>
      <div style="font-size: 11.5px; color: #64748B;">${city}</div>
    </td>
    <td><span class="badge badge-active">${ports} Connectors</span></td>
    <td><strong>${power} kW</strong></td>
    <td>0% (New)</td>
    <td><span class="badge badge-active"><span class="badge-dot-indicator"></span> Online</span></td>
    <td>
      <div class="table-actions">
        <button class="btn-table-action" title="View Details" onclick="showToast('Viewing ${name}')"><svg viewBox="0 0 24 24" width="14" height="14" fill="currentColor"><path d="M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z"/></svg></button>
        <button class="btn-table-action delete" title="Decommission" onclick="this.closest('tr').remove(); showToast('Station removed');"><svg viewBox="0 0 24 24" width="14" height="14" fill="currentColor"><path d="M6 19c0 1.1.9 2 2 2h8c1.1 0 2-.9 2-2V7H6v12zM19 4h-3.5l-1-1h-5l-1 1H5v2h14V4z"/></svg></button>
      </div>
    </td>
  `;
  tbody.insertBefore(newRow, tbody.firstChild);
}

function addNewChargerRow(id, station, type, kw) {
  const table = document.getElementById('chargersTable');
  if (!table) return;
  const tbody = table.querySelector('tbody');
  const newRow = document.createElement('tr');

  newRow.innerHTML = `
    <td><strong>#${id}</strong></td>
    <td>${station}</td>
    <td><span class="badge badge-charging">${type}</span></td>
    <td><strong>${kw} kW</strong></td>
    <td>Available</td>
    <td><span class="badge badge-active"><span class="badge-dot-indicator"></span> Available</span></td>
    <td>
      <div class="table-actions">
        <button class="btn-table-action" onclick="showToast('Telemetry OK for ${id}')"><svg viewBox="0 0 24 24" width="14" height="14" fill="currentColor"><path d="M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z"/></svg></button>
        <button class="btn-table-action delete" onclick="this.closest('tr').remove(); showToast('Charger removed');"><svg viewBox="0 0 24 24" width="14" height="14" fill="currentColor"><path d="M6 19c0 1.1.9 2 2 2h8c1.1 0 2-.9 2-2V7H6v12zM19 4h-3.5l-1-1h-5l-1 1H5v2h14V4z"/></svg></button>
      </div>
    </td>
  `;
  tbody.insertBefore(newRow, tbody.firstChild);
}

// ==========================================================================
// Chart Period Filters
// ==========================================================================
function initChartFilters() {
  const filterPills = document.querySelectorAll('.filter-pill');
  const bars = document.querySelectorAll('.bar-pill');

  const dataset = {
    '7D': [45, 68, 85, 60, 92, 100, 75],
    '30D': [70, 80, 65, 90, 88, 95, 82],
    '1Y': [50, 60, 75, 85, 95, 90, 100]
  };

  filterPills.forEach(pill => {
    pill.addEventListener('click', () => {
      filterPills.forEach(p => p.classList.remove('active'));
      pill.classList.add('active');

      const range = pill.getAttribute('data-range') || '7D';
      const values = dataset[range] || dataset['7D'];

      bars.forEach((bar, idx) => {
        if (values[idx]) {
          bar.style.height = `${values[idx]}%`;
        }
      });
      showToast(`Showing analytics for period: ${pill.textContent}`);
    });
  });
}

// ==========================================================================
// Profile Form Submission
// ==========================================================================
function initProfileForm() {
  const profileForm = document.getElementById('adminProfileForm');
  if (profileForm) {
    profileForm.addEventListener('submit', (e) => {
      e.preventDefault();
      showToast('Admin Profile & Security preferences saved successfully!');
    });
  }
}

// ==========================================================================
// CSV Export Functionality
// ==========================================================================
function exportTableToCSV(tableId, filename = 'voltcharge_export.csv') {
  const table = document.getElementById(tableId);
  if (!table) return;

  const rows = table.querySelectorAll('tr');
  const csvLines = [];

  rows.forEach(row => {
    const cols = row.querySelectorAll('th, td');
    const rowData = [];
    cols.forEach(col => {
      // Exclude action buttons column
      if (col.querySelector('.table-actions')) return;
      let text = col.innerText.replace(/(\r\n|\n|\r)/gm, ' ').replace(/"/g, '""').trim();
      rowData.push(`"${text}"`);
    });
    if (rowData.length > 0) {
      csvLines.push(rowData.join(','));
    }
  });

  const csvBlob = new Blob([csvLines.join('\n')], { type: 'text/csv;charset=utf-8;' });
  const downloadLink = document.createElement('a');
  downloadLink.href = URL.createObjectURL(csvBlob);
  downloadLink.setAttribute('download', filename);
  document.body.appendChild(downloadLink);
  downloadLink.click();
  document.body.removeChild(downloadLink);

  showToast(`Exported ${filename} successfully!`);
}
window.exportTableToCSV = exportTableToCSV;

// ==========================================================================
// Toast Notifications
// ==========================================================================
function showToast(message, type = 'success') {
  let container = document.querySelector('.toast-container');
  if (!container) {
    container = document.createElement('div');
    container.className = 'toast-container';
    document.body.appendChild(container);
  }

  const toast = document.createElement('div');
  toast.className = 'toast';
  toast.innerHTML = `
    <svg viewBox="0 0 24 24" width="18" height="18" fill="#10B981"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg>
    <span>${message}</span>
  `;

  container.appendChild(toast);

  setTimeout(() => {
    toast.style.opacity = '0';
    toast.style.transform = 'translateX(100%)';
    toast.style.transition = 'all 0.3s ease';
    setTimeout(() => toast.remove(), 300);
  }, 3500);
}
window.showToast = showToast;
