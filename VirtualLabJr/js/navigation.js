/**
 * VirtualLab Jr. — Client-Side Hash Navigation Router
 * Manages all 10 screens, active nav states, back history, and lifecycle hooks.
 */

(function () {
  'use strict';

  const SCREEN_META = {
    home: { title: 'VirtualLab Jr.', subtitle: 'Interactive Science Lab', primary: true },
    experiments: { title: 'Experiments', subtitle: 'Explore interactive modules', primary: true },
    circuit: { title: 'Circuit Simulator', subtitle: 'Physics & Electricity', primary: false, parent: 'experiments' },
    chemistry: { title: 'Chemistry Lab', subtitle: 'Simulated Reactions', primary: false, parent: 'experiments' },
    plant: { title: 'Plant Growth', subtitle: 'Biology & Photosynthesis', primary: false, parent: 'experiments' },
    notebook: { title: 'Lab Notebook', subtitle: 'IndexedDB Observations', primary: true },
    quiz: { title: 'Science Quiz', subtitle: 'Test Your Knowledge', primary: true },
    progress: { title: 'My Progress', subtitle: 'Badges & Activity', primary: true },
    about: { title: 'About VirtualLab Jr.', subtitle: 'Offline Educational PWA', primary: false, parent: 'home' },
  };

  const listeners = new Map();
  let currentScreen = 'home';

  function normalizeScreen(raw) {
    const clean = String(raw || '').replace(/^#\/?/, '').trim().toLowerCase();
    return SCREEN_META[clean] ? clean : 'home';
  }

  function applyScreenUI(screenId) {
    currentScreen = screenId;
    const meta = SCREEN_META[screenId] || SCREEN_META.home;

    // Show/hide screen sections
    document.querySelectorAll('.screen').forEach((el) => {
      const isMatch = el.dataset.screen === screenId;
      el.classList.toggle('active', isMatch);
    });

    // Update topbar
    const titleEl = document.getElementById('topbar-title');
    const subEl = document.getElementById('topbar-subtitle');
    const backBtn = document.getElementById('topbar-back-btn');
    if (titleEl) titleEl.textContent = meta.title;
    if (subEl) subEl.textContent = meta.subtitle;
    if (backBtn) {
      backBtn.classList.toggle('hidden', Boolean(meta.primary));
      backBtn.dataset.target = meta.parent || 'home';
    }

    // Update bottom nav active state
    document.querySelectorAll('.bottom-nav-item').forEach((btn) => {
      const target = btn.dataset.nav;
      const active =
        target === screenId ||
        (target === 'experiments' && ['circuit', 'chemistry', 'plant'].includes(screenId));
      btn.classList.toggle('active', active);
      btn.setAttribute('aria-current', active ? 'page' : 'false');
    });

    // Update sidebar active state
    document.querySelectorAll('.sidebar-link').forEach((btn) => {
      const active = btn.dataset.nav === screenId;
      btn.classList.toggle('active', active);
      btn.setAttribute('aria-current', active ? 'page' : 'false');
    });

    // Scroll to top smoothly
    window.scrollTo({ top: 0, behavior: 'instant' });

    // Notify module listener
    const cb = listeners.get(screenId);
    if (typeof cb === 'function') {
      cb();
    }
  }

  const LabNav = {
    META: SCREEN_META,

    getCurrent: function () {
      return currentScreen;
    },

    onEnter: function (screenId, callback) {
      listeners.set(screenId, callback);
    },

    go: function (screenId, options) {
      const target = normalizeScreen(screenId);
      const opts = options || {};
      if (window.location.hash !== '#' + target) {
        if (opts.replace) {
          history.replaceState(null, '', '#' + target);
        } else {
          window.location.hash = '#' + target;
        }
      }
      applyScreenUI(target);

      if (opts.chemTab && target === 'chemistry' && window.ChemistryLab) {
        window.ChemistryLab.selectExperiment(opts.chemTab);
      }
    },

    init: function () {
      // Delegate all [data-nav] clicks
      document.addEventListener('click', (event) => {
        const trigger = event.target.closest('[data-nav]');
        if (!trigger) return;
        const target = trigger.dataset.nav;
        if (!target) return;
        event.preventDefault();
        const chemTab = trigger.dataset.chemTab || null;
        LabNav.go(target, { chemTab });
      });

      // Topbar back button
      const backBtn = document.getElementById('topbar-back-btn');
      if (backBtn) {
        backBtn.addEventListener('click', () => {
          LabNav.go(backBtn.dataset.target || 'home');
        });
      }

      // Hash change support
      window.addEventListener('hashchange', () => {
        const target = normalizeScreen(window.location.hash);
        applyScreenUI(target);
      });

      const initial = normalizeScreen(window.location.hash);
      applyScreenUI(initial);
    },
  };

  window.LabNav = LabNav;
})();
