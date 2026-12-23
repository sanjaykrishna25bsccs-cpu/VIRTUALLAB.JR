/**
 * VirtualLab Jr. — Application Bootstrap, Shared UI Helpers,
 * Theme Management, PWA Install Prompt, Service Worker & About Screen
 */

(function () {
  'use strict';

  const EXPERIMENTS_CATALOG = [
    {
      id: 'circuit-basic',
      title: 'Electrical Circuit Simulator',
      category: 'physics',
      categoryLabel: 'Physics',
      badgeClass: 'badge-blue',
      duration: '5 min',
      icon: '⚡',
      screen: 'circuit',
      description: 'Connect a battery, wires, switch, and bulb to build a complete closed circuit and light it up!',
    },
    {
      id: 'chem-vinegar',
      title: 'Vinegar & Baking Soda Reaction',
      category: 'chemistry',
      categoryLabel: 'Chemistry',
      badgeClass: 'badge-purple',
      duration: '5 min',
      icon: '🫧',
      screen: 'chemistry',
      chemTab: 'vinegar',
      description: 'Mix an acid and a base safely to observe fizzing carbon dioxide gas and temperature change.',
    },
    {
      id: 'chem-indicator',
      title: 'Acid & Base pH Indicator',
      category: 'chemistry',
      categoryLabel: 'Chemistry',
      badgeClass: 'badge-purple',
      duration: '6 min',
      icon: '🌈',
      screen: 'chemistry',
      chemTab: 'indicator',
      description: 'Test everyday liquids with universal pH indicator to see rainbow colour changes from acid to base.',
    },
    {
      id: 'chem-dissolve',
      title: 'Dissolving Substances in Water',
      category: 'chemistry',
      categoryLabel: 'Chemistry',
      badgeClass: 'badge-purple',
      duration: '5 min',
      icon: '🧂',
      screen: 'chemistry',
      chemTab: 'dissolve',
      description: 'Test salt, sugar, sand, and oil in cold vs. warm water to discover solubility and density.',
    },
    {
      id: 'plant-growth',
      title: 'Plant Growth Simulator',
      category: 'biology',
      categoryLabel: 'Biology',
      badgeClass: 'badge-success',
      duration: '6 min',
      icon: '🌱',
      screen: 'plant',
      description: 'Adjust water and sunlight across 6 growth stages to learn how photosynthesis keeps plants alive.',
    },
  ];

  window.EXPERIMENTS_CATALOG = EXPERIMENTS_CATALOG;

  let deferredInstallPrompt = null;
  let swStatusText = 'Checking…';

  /* Toast Notification System */
  function toast(message, type) {
    const container = document.getElementById('toast-container');
    if (!container) return;
    const el = document.createElement('div');
    el.className = 'toast ' + (type || 'info');
    el.setAttribute('role', 'status');
    const icon = type === 'success' ? '✅' : type === 'warning' ? '⚠️' : type === 'error' ? '❌' : 'ℹ️';
    el.textContent = icon + ' ' + message;
    container.appendChild(el);
    setTimeout(() => {
      el.style.opacity = '0';
      el.style.transform = 'translateY(8px)';
      el.style.transition = 'opacity 0.25s ease, transform 0.25s ease';
      setTimeout(() => el.remove(), 260);
    }, 3000);
  }

  /* Reusable Modal System */
  function openModal(title, bodyHtml) {
    closeModal();
    const backdrop = document.createElement('div');
    backdrop.className = 'modal-backdrop';
    backdrop.id = 'active-modal-backdrop';
    backdrop.innerHTML = `
      <div class="modal-card" role="dialog" aria-modal="true" aria-labelledby="active-modal-title">
        <div class="modal-header">
          <h3 id="active-modal-title">${window.DashboardModule.escapeHtml(title)}</h3>
          <button type="button" class="icon-btn" data-modal-close aria-label="Close modal">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M18 6L6 18M6 6l12 12"/></svg>
          </button>
        </div>
        <div class="modal-body">${bodyHtml}</div>
      </div>
    `;
    document.body.appendChild(backdrop);

    backdrop.addEventListener('click', (e) => {
      if (e.target === backdrop || e.target.closest('[data-modal-close]')) {
        closeModal();
      }
    });
  }

  function closeModal() {
    const existing = document.getElementById('active-modal-backdrop');
    if (existing) existing.remove();
  }

  /* Theme Preference (LocalStorage) */
  function applyTheme(theme) {
    const mode = theme === 'dark' ? 'dark' : 'light';
    document.documentElement.setAttribute('data-theme', mode);
    try {
      localStorage.setItem('vl_theme', mode);
    } catch (_) {}
    const iconEl = document.getElementById('theme-toggle-icon');
    if (iconEl) {
      iconEl.innerHTML =
        mode === 'dark'
          ? '<circle cx="12" cy="12" r="5"/><path d="M12 1v2M12 21v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M1 12h2M21 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42"/>'
          : '<path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>';
    }
  }

  function toggleTheme() {
    const current = document.documentElement.getAttribute('data-theme') || 'light';
    applyTheme(current === 'dark' ? 'light' : 'dark');
  }

  /* Online/Offline Network Indicator */
  function updateNetworkPill() {
    const pill = document.getElementById('network-status-pill');
    const text = document.getElementById('network-status-text');
    if (!pill || !text) return;
    const online = navigator.onLine;
    pill.classList.toggle('offline', !online);
    text.textContent = online ? 'Online' : 'Offline';
  }

  /* PWA Install Banner */
  function renderInstallBanner() {
    const slot = document.getElementById('install-banner-slot');
    if (!slot) return;
    if (!deferredInstallPrompt) {
      slot.innerHTML = '';
      return;
    }
    slot.innerHTML = `
      <div class="install-banner">
        <div class="install-banner-text">
          <strong>📲 Install VirtualLab Jr.</strong>
          <span>Add to your home screen for quick offline access!</span>
        </div>
        <button type="button" class="btn-install-now" id="pwa-install-trigger">Install</button>
      </div>
    `;
    const btn = document.getElementById('pwa-install-trigger');
    if (btn) btn.addEventListener('click', triggerInstall);
  }

  async function triggerInstall() {
    if (!deferredInstallPrompt) {
      toast('To install: open your browser menu and select "Add to Home screen" or "Install app".', 'info');
      return;
    }
    deferredInstallPrompt.prompt();
    const choice = await deferredInstallPrompt.userChoice;
    if (choice.outcome === 'accepted') {
      toast('VirtualLab Jr. installed!', 'success');
    }
    deferredInstallPrompt = null;
    renderInstallBanner();
  }

  /* About Screen */
  function renderAbout() {
    const container = document.getElementById('screen-about');
    if (!container) return;

    const standalone =
      window.matchMedia('(display-mode: standalone)').matches || window.navigator.standalone === true;

    container.innerHTML = `
      <section class="about-hero">
        <img class="about-logo" src="./assets/icons/icon-192.png" alt="VirtualLab Jr. Logo" />
        <h1>VirtualLab Jr.</h1>
        <p>Interactive Offline-First Virtual Science Laboratory for School Students</p>
      </section>

      <div class="card" style="margin-bottom:14px;">
        <h2 class="card-title">About This Project</h2>
        <p style="font-size:0.9rem; color:var(--vl-text-secondary); margin:8px 0 0; line-height:1.55;">
          <strong>VirtualLab Jr.</strong> empowers school students to perform interactive physics, chemistry, and biology experiments digitally — making science practical, engaging, accessible, and safe without physical lab equipment.
        </p>

        <div class="info-kv">
          <div class="info-kv-box"><small>App Name</small><strong>VirtualLab Jr.</strong></div>
          <div class="info-kv-box"><small>Short Name</small><strong>VirtualLab</strong></div>
          <div class="info-kv-box"><small>Package ID</small><strong>io.virtuallabjr.pwa</strong></div>
          <div class="info-kv-box"><small>Version</small><strong>1.0.0</strong></div>
          <div class="info-kv-box"><small>Storage Engine</small><strong>${window.LabDB.getEngineName()}</strong></div>
          <div class="info-kv-box"><small>Service Worker</small><strong>${swStatusText}</strong></div>
        </div>
      </div>

      <div class="card" style="margin-bottom:14px;">
        <h2 class="card-title">Technologies Used</h2>
        <div class="tech-tags">
          <span class="badge badge-blue">HTML5</span>
          <span class="badge badge-purple">CSS3</span>
          <span class="badge badge-cyan">JavaScript (ES6+)</span>
          <span class="badge badge-success">PWA & Manifest</span>
          <span class="badge badge-blue">Service Worker</span>
          <span class="badge badge-purple">IndexedDB</span>
          <span class="badge badge-cyan">LocalStorage</span>
          <span class="badge badge-warning">SVG Animations</span>
        </div>
      </div>

      <div class="callout callout-warning" style="margin-bottom:14px;">
        <span class="callout-icon">🛡️</span>
        <div>
          <strong>Educational Simulation Notice:</strong> All experiments in VirtualLab Jr. are safe digital models built strictly for learning concepts. They are not substitutes for supervised physical science labs.
        </div>
      </div>

      <div class="card">
        <h2 class="card-title">Android Installation & PWA Status</h2>
        <p style="font-size:0.86rem; color:var(--vl-text-secondary); margin:6px 0 12px;">
          Install Status: <strong>${standalone ? 'Installed as App ✅' : 'Running in Browser'}</strong><br/>
          Ready for cloud-based Android APK packaging via <strong>PWABuilder (Trusted Web Activity)</strong> after hosting over HTTPS.
        </p>
        <button type="button" class="btn btn-primary btn-sm" id="about-install-btn">📲 Install App / Guide</button>
      </div>
    `;

    document.getElementById('about-install-btn').addEventListener('click', triggerInstall);
  }

  /* Service Worker Registration */
  function registerServiceWorker() {
    if (!('serviceWorker' in navigator)) {
      swStatusText = 'Not Supported';
      return;
    }
    if (!['https:', 'http:'].includes(window.location.protocol)) {
      swStatusText = 'Needs HTTP/HTTPS';
      return;
    }
    navigator.serviceWorker
      .register('./service-worker.js')
      .then((reg) => {
        swStatusText = reg.active ? 'Active (Offline Ready)' : 'Registered';
        reg.addEventListener('updatefound', () => {
          const worker = reg.installing;
          if (!worker) return;
          worker.addEventListener('statechange', () => {
            if (worker.state === 'installed' && navigator.serviceWorker.controller) {
              toast('Update cached! Refresh to use the latest version.', 'info');
            }
          });
        });
      })
      .catch((err) => {
        swStatusText = 'Registration Failed';
        console.warn('[SW] Registration failed:', err);
      });
  }

  window.LabUI = {
    toast,
    openModal,
    closeModal,
    renderInstallBanner,
    triggerInstall,
  };

  /* Bootstrap */
  async function initApp() {
    // Theme restore
    try {
      const savedTheme = localStorage.getItem('vl_theme');
      if (savedTheme) applyTheme(savedTheme);
    } catch (_) {}

    const themeBtn = document.getElementById('theme-toggle-btn');
    if (themeBtn) themeBtn.addEventListener('click', toggleTheme);

    // Network pill
    updateNetworkPill();
    window.addEventListener('online', () => {
      updateNetworkPill();
      toast('Back online!', 'success');
    });
    window.addEventListener('offline', () => {
      updateNetworkPill();
      toast('You are offline. All core labs still work!', 'warning');
    });

    // Install prompt event
    window.addEventListener('beforeinstallprompt', (e) => {
      e.preventDefault();
      deferredInstallPrompt = e;
      renderInstallBanner();
    });

    // Register Service Worker
    registerServiceWorker();

    // Initialize IndexedDB
    await window.LabDB.init();

    // Register screen enter listeners
    window.LabNav.onEnter('home', () => window.DashboardModule.renderDashboard());
    window.LabNav.onEnter('experiments', () => window.DashboardModule.renderExperiments());
    window.LabNav.onEnter('circuit', () => window.CircuitLab.render());
    window.LabNav.onEnter('chemistry', () => window.ChemistryLab.render());
    window.LabNav.onEnter('plant', () => window.PlantLab.render());
    window.LabNav.onEnter('notebook', () => window.NotebookModule.render());
    window.LabNav.onEnter('quiz', () => window.QuizModule.render());
    window.LabNav.onEnter('progress', () => window.ProgressModule.render());
    window.LabNav.onEnter('about', () => renderAbout());

    // Stop auto-grow timer when leaving plant screen
    window.addEventListener('hashchange', () => {
      if (window.LabNav.getCurrent() !== 'plant' && window.PlantLab) {
        window.PlantLab.stopAutoGrow();
      }
    });

    // Initialize router
    window.LabNav.init();

    // Close modals with Escape
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') closeModal();
    });

    // Splash screen dismissal + Welcome screen check
    const splash = document.getElementById('splash-screen');
    const skipBtn = document.getElementById('splash-skip-btn');
    const student = await window.LabDB.getStudent();

    let splashDismissed = false;
    const dismissSplash = () => {
      if (splashDismissed) return;
      splashDismissed = true;
      if (splash) splash.classList.add('fade-out');
      if (!student.onboarded) {
        window.DashboardModule.setupWelcomeScreen(student, () => {
          window.DashboardModule.renderDashboard();
        });
      }
    };

    if (skipBtn) skipBtn.addEventListener('click', dismissSplash);
    setTimeout(dismissSplash, 1650);
  }

  document.addEventListener('DOMContentLoaded', initApp);
})();
