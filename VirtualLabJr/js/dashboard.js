/**
 * VirtualLab Jr. — Student Dashboard, Welcome Screen & Experiments Catalog
 */

(function () {
  'use strict';

  const AVATARS = ['🧪', '🧑‍🔬', '🚀', '⚡', '🌱', '🔭', '🧬', '🤖'];
  let activeExpFilter = 'all';

  function formatRelativeTime(iso) {
    if (!iso) return 'Just now';
    const diffMs = Date.now() - new Date(iso).getTime();
    const mins = Math.floor(diffMs / 60000);
    if (mins < 1) return 'Just now';
    if (mins < 60) return mins + ' min ago';
    const hrs = Math.floor(mins / 60);
    if (hrs < 24) return hrs + 'h ago';
    const days = Math.floor(hrs / 24);
    if (days === 1) return 'Yesterday';
    return days + ' days ago';
  }

  function escapeHtml(str) {
    return String(str || '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function buildProgressRing(percent) {
    const r = 24;
    const c = 2 * Math.PI * r;
    const clamped = Math.max(0, Math.min(100, percent));
    const offset = c - (clamped / 100) * c;
    return `
      <div class="progress-ring-wrap" aria-label="Progress ${clamped}%">
        <svg viewBox="0 0 60 60">
          <circle cx="30" cy="30" r="${r}" fill="none" stroke="rgba(255,255,255,0.22)" stroke-width="6"></circle>
          <circle cx="30" cy="30" r="${r}" fill="none" stroke="#67e8f9" stroke-width="6"
            stroke-linecap="round" stroke-dasharray="${c.toFixed(1)}" stroke-dashoffset="${offset.toFixed(1)}"
            style="transition: stroke-dashoffset 0.6s ease;"></circle>
        </svg>
        <div class="progress-ring-label">${clamped}%</div>
      </div>
    `;
  }

  function renderProfileModal(student, onSaved) {
    let selectedAvatar = student.avatar || '🧪';
    const html = `
      <form id="profile-edit-form" novalidate>
        <div class="form-group">
          <label class="form-label" for="profile-name-input">Student Name</label>
          <input id="profile-name-input" class="form-control" type="text" maxlength="40" value="${escapeHtml(student.name)}" placeholder="Enter your name" required />
          <div class="form-error hidden" id="profile-name-error"></div>
        </div>
        <div class="form-group">
          <label class="form-label" for="profile-grade-input">Grade / Class</label>
          <select id="profile-grade-input" class="form-control">
            ${['Grade 4', 'Grade 5', 'Grade 6', 'Grade 7', 'Grade 8', 'Grade 9', 'Grade 10'].map(
              (g) => `<option value="${g}" ${student.grade === g ? 'selected' : ''}>${g}</option>`
            ).join('')}
          </select>
        </div>
        <div class="form-group">
          <span class="form-label">Choose Lab Avatar</span>
          <div class="avatar-picker" id="modal-avatar-picker">
            ${AVATARS.map(
              (av) => `<button type="button" class="avatar-option ${av === selectedAvatar ? 'selected' : ''}" data-avatar="${av}" aria-label="Avatar ${av}">${av}</button>`
            ).join('')}
          </div>
        </div>
        <div class="modal-actions">
          <button type="button" class="btn btn-secondary" data-modal-close>Cancel</button>
          <button type="submit" class="btn btn-primary">Save Profile</button>
        </div>
      </form>
    `;

    window.LabUI.openModal('Edit Student Profile', html);

    const picker = document.getElementById('modal-avatar-picker');
    if (picker) {
      picker.addEventListener('click', (e) => {
        const btn = e.target.closest('[data-avatar]');
        if (!btn) return;
        selectedAvatar = btn.dataset.avatar;
        picker.querySelectorAll('.avatar-option').forEach((b) => b.classList.remove('selected'));
        btn.classList.add('selected');
      });
    }

    const form = document.getElementById('profile-edit-form');
    if (form) {
      form.addEventListener('submit', async (e) => {
        e.preventDefault();
        const nameVal = document.getElementById('profile-name-input').value.trim();
        const errEl = document.getElementById('profile-name-error');
        if (!nameVal) {
          errEl.textContent = 'Please enter a student name.';
          errEl.classList.remove('hidden');
          return;
        }
        errEl.classList.add('hidden');
        const gradeVal = document.getElementById('profile-grade-input').value;
        const saved = await window.LabDB.saveStudent({
          name: nameVal,
          grade: gradeVal,
          avatar: selectedAvatar,
          onboarded: true,
        });
        window.LabUI.closeModal();
        window.LabUI.toast('Profile saved locally!', 'success');
        if (onSaved) onSaved(saved);
      });
    }
  }

  async function renderDashboard() {
    const container = document.getElementById('screen-home');
    if (!container) return;

    const [student, progressMap, notes, quizScores] = await Promise.all([
      window.LabDB.getStudent(),
      window.LabDB.getAllProgress(),
      window.LabDB.getAllNotes(),
      window.LabDB.getQuizScores(),
    ]);

    const catalog = window.EXPERIMENTS_CATALOG || [];
    const totalExperiments = catalog.length;
    const completedCount = catalog.filter((exp) => progressMap[exp.id] && progressMap[exp.id].completed).length;
    const pct = totalExperiments > 0 ? Math.round((completedCount / totalExperiments) * 100) : 0;
    const bestQuiz = quizScores.length ? Math.max(...quizScores.map((q) => q.percentage)) : null;

    // Recently accessed experiments
    const recentExps = catalog
      .filter((exp) => progressMap[exp.id] && progressMap[exp.id].lastVisitedAt)
      .sort((a, b) => new Date(progressMap[b.id].lastVisitedAt) - new Date(progressMap[a.id].lastVisitedAt))
      .slice(0, 3);

    const greetingHour = new Date().getHours();
    const greeting =
      greetingHour < 12 ? 'Good morning' : greetingHour < 17 ? 'Good afternoon' : 'Good evening';

    container.innerHTML = `
      <div id="install-banner-slot"></div>

      <section class="hero-card">
        <div class="hero-top">
          <div class="hero-greeting">
            <span class="hero-eyebrow">🎓 ${escapeHtml(student.grade)} • Offline Lab Ready</span>
            <h1>${greeting}, ${escapeHtml(student.name)}!</h1>
            <p>Explore safe, hands-on digital science experiments right on your device.</p>
          </div>
          <button type="button" class="profile-avatar-btn" id="dash-edit-profile-btn" title="Edit Student Profile" aria-label="Edit student profile">
            ${escapeHtml(student.avatar)}
          </button>
        </div>

        <div class="hero-progress">
          ${buildProgressRing(pct)}
          <div class="hero-progress-text">
            <strong>Learning Progress: ${completedCount} of ${totalExperiments} Completed</strong>
            <span>${pct === 100 ? 'Amazing! You completed every lab experiment!' : 'Complete experiments and record observations to earn badges.'}</span>
          </div>
          <button type="button" class="btn btn-sm" style="background: rgba(255,255,255,0.22); color:#fff; border:1px solid rgba(255,255,255,0.3);" data-nav="progress">
            Details
          </button>
        </div>
      </section>

      <section class="stats-grid" aria-label="Student statistics">
        <div class="stat-card">
          <div class="stat-icon blue">🔬</div>
          <div>
            <div class="stat-value">${totalExperiments}</div>
            <div class="stat-label">Available Labs</div>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon green">✅</div>
          <div>
            <div class="stat-value">${completedCount}</div>
            <div class="stat-label">Completed</div>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon purple">📓</div>
          <div>
            <div class="stat-value">${notes.length}</div>
            <div class="stat-label">Lab Notes</div>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon cyan">🏆</div>
          <div>
            <div class="stat-value">${bestQuiz !== null ? bestQuiz + '%' : '—'}</div>
            <div class="stat-label">Best Quiz</div>
          </div>
        </div>
      </section>

      <div class="section-header">
        <h2>Quick Lab Access</h2>
        <button type="button" class="section-link" data-nav="experiments">All Labs →</button>
      </div>
      <section class="quick-grid">
        <button type="button" class="quick-tile physics" data-nav="circuit">
          <div class="quick-tile-emoji">⚡</div>
          <div>
            <strong>Circuits</strong>
            <span>Build & switch ON</span>
          </div>
        </button>
        <button type="button" class="quick-tile chemistry" data-nav="chemistry">
          <div class="quick-tile-emoji">🧪</div>
          <div>
            <strong>Chemistry</strong>
            <span>3 safe reactions</span>
          </div>
        </button>
        <button type="button" class="quick-tile biology" data-nav="plant">
          <div class="quick-tile-emoji">🌱</div>
          <div>
            <strong>Plant Growth</strong>
            <span>Water & sunlight</span>
          </div>
        </button>
        <button type="button" class="quick-tile quiz" data-nav="quiz">
          <div class="quick-tile-emoji">🧠</div>
          <div>
            <strong>Science Quiz</strong>
            <span>Test your skills</span>
          </div>
        </button>
      </section>

      <div class="section-header">
        <h2>Recently Accessed</h2>
        <button type="button" class="section-link" data-nav="notebook">Lab Notebook →</button>
      </div>
      <section class="recent-list">
        ${
          recentExps.length
            ? recentExps
                .map((exp) => {
                  const prog = progressMap[exp.id];
                  return `
                    <button type="button" class="recent-item" data-nav="${exp.screen}" ${exp.chemTab ? `data-chem-tab="${exp.chemTab}"` : ''}>
                      <div class="recent-item-icon">${exp.icon}</div>
                      <div class="recent-item-body">
                        <strong>${escapeHtml(exp.title)}</strong>
                        <span>${escapeHtml(exp.categoryLabel)} • ${formatRelativeTime(prog.lastVisitedAt)}</span>
                      </div>
                      <span class="badge ${prog.completed ? 'badge-success' : 'badge-blue'}">
                        ${prog.completed ? '✓ Done' : 'Continue'}
                      </span>
                    </button>
                  `;
                })
                .join('')
            : `
              <div class="empty-state">
                <div class="empty-state-icon">🧭</div>
                <h3>Start Your First Experiment</h3>
                <p>Open any interactive simulator above to begin tracking your progress offline.</p>
                <button type="button" class="btn btn-primary btn-sm" data-nav="experiments">Browse Experiments</button>
              </div>
            `
        }
      </section>
    `;

    // Re-attach install banner if browser supports install prompt
    if (window.LabUI && window.LabUI.renderInstallBanner) {
      window.LabUI.renderInstallBanner();
    }

    const editBtn = document.getElementById('dash-edit-profile-btn');
    if (editBtn) {
      editBtn.addEventListener('click', () => {
        renderProfileModal(student, () => renderDashboard());
      });
    }
  }

  async function renderExperiments() {
    const container = document.getElementById('screen-experiments');
    if (!container) return;

    const progressMap = await window.LabDB.getAllProgress();
    const catalog = window.EXPERIMENTS_CATALOG || [];
    const filtered =
      activeExpFilter === 'all'
        ? catalog
        : catalog.filter((exp) => exp.category === activeExpFilter);

    const completedTotal = catalog.filter((exp) => progressMap[exp.id] && progressMap[exp.id].completed).length;

    container.innerHTML = `
      <div class="lab-intro">
        <div>
          <h1>Virtual Experiments</h1>
          <p>${completedTotal} of ${catalog.length} experiments completed • Works 100% offline</p>
        </div>
        <button type="button" class="btn btn-secondary btn-sm" data-nav="notebook">📓 Open Notebook</button>
      </div>

      <div class="callout callout-info" style="margin-bottom: 14px;">
        <span class="callout-icon">🛡️</span>
        <div>
          <strong>Digital Safety First:</strong> Every experiment in VirtualLab Jr. is an educational simulation designed to teach real science safely without physical chemicals or live electricity.
        </div>
      </div>

      <div class="filter-chips" id="exp-filter-chips" role="tablist" aria-label="Filter experiments by subject">
        ${[
          { id: 'all', label: 'All (' + catalog.length + ')' },
          { id: 'physics', label: '⚡ Physics' },
          { id: 'chemistry', label: '🧪 Chemistry' },
          { id: 'biology', label: '🌱 Biology' },
        ]
          .map(
            (chip) => `<button type="button" role="tab" aria-selected="${activeExpFilter === chip.id}" class="chip ${activeExpFilter === chip.id ? 'active' : ''}" data-exp-filter="${chip.id}">${chip.label}</button>`
          )
          .join('')}
      </div>

      <div class="experiment-grid">
        ${filtered
          .map((exp) => {
            const prog = progressMap[exp.id];
            const isDone = Boolean(prog && prog.completed);
            return `
              <article class="experiment-card">
                <div class="exp-card-top">
                  <div class="exp-card-icon ${exp.category}">${exp.icon}</div>
                  <div class="exp-card-info">
                    <h3>${escapeHtml(exp.title)}</h3>
                    <p>${escapeHtml(exp.description)}</p>
                  </div>
                </div>
                <div class="exp-card-meta">
                  <div class="exp-card-badges">
                    <span class="badge ${exp.badgeClass}">${escapeHtml(exp.categoryLabel)}</span>
                    <span class="badge badge-cyan">${escapeHtml(exp.duration)}</span>
                    ${isDone ? '<span class="badge badge-success">✓ Completed</span>' : '<span class="badge badge-warning">Pending</span>'}
                  </div>
                </div>
                <button type="button" class="btn ${isDone ? 'btn-secondary' : 'btn-primary'} btn-block btn-sm"
                  data-nav="${exp.screen}" ${exp.chemTab ? `data-chem-tab="${exp.chemTab}"` : ''}>
                  ${isDone ? 'Replay Simulation' : 'Start Experiment'} →
                </button>
              </article>
            `;
          })
          .join('')}
      </div>
    `;

    const chips = document.getElementById('exp-filter-chips');
    if (chips) {
      chips.addEventListener('click', (e) => {
        const btn = e.target.closest('[data-exp-filter]');
        if (!btn) return;
        activeExpFilter = btn.dataset.expFilter;
        renderExperiments();
      });
    }
  }

  function setupWelcomeScreen(student, onComplete) {
    const welcome = document.getElementById('welcome-screen');
    if (!welcome) {
      onComplete(student);
      return;
    }

    let selectedAvatar = student.avatar || '🧪';
    welcome.innerHTML = `
      <div class="welcome-card">
        <div class="welcome-brand">
          <img src="./assets/icons/icon-192.png" alt="VirtualLab Jr. icon" />
        </div>
        <h1>Welcome to VirtualLab Jr.</h1>
        <p class="lead">Your safe, interactive offline science laboratory for circuits, chemistry, and plant biology.</p>

        <div class="welcome-features">
          <div class="welcome-feature"><span>⚡</span>Circuits</div>
          <div class="welcome-feature"><span>🧪</span>Chemistry</div>
          <div class="welcome-feature"><span>🌱</span>Plants</div>
        </div>

        <form id="welcome-form" novalidate>
          <div class="form-group">
            <label class="form-label" for="welcome-name-input">What should we call you?</label>
            <input id="welcome-name-input" class="form-control" type="text" maxlength="40"
              placeholder="e.g., Maya, Arjun, Sam..." value="${student.onboarded ? escapeHtml(student.name) : ''}" />
            <div class="form-error hidden" id="welcome-name-error"></div>
          </div>

          <div class="form-group">
            <label class="form-label" for="welcome-grade-select">Your Grade / Class</label>
            <select id="welcome-grade-select" class="form-control">
              ${['Grade 4', 'Grade 5', 'Grade 6', 'Grade 7', 'Grade 8', 'Grade 9', 'Grade 10'].map(
                (g) => `<option value="${g}" ${student.grade === g ? 'selected' : ''}>${g}</option>`
              ).join('')}
            </select>
          </div>

          <div class="form-group">
            <span class="form-label" style="text-align:center;">Pick Your Scientist Avatar</span>
            <div class="avatar-picker" id="welcome-avatar-picker">
              ${AVATARS.map(
                (av) => `<button type="button" class="avatar-option ${av === selectedAvatar ? 'selected' : ''}" data-avatar="${av}" aria-label="Avatar ${av}">${av}</button>`
              ).join('')}
            </div>
          </div>

          <button type="submit" class="btn btn-primary btn-block">Enter My Virtual Lab →</button>
          <button type="button" class="btn btn-secondary btn-block btn-sm" id="welcome-skip-btn" style="margin-top:8px;">
            Continue as Guest
          </button>
        </form>
      </div>
    `;

    welcome.classList.remove('hidden');

    const picker = document.getElementById('welcome-avatar-picker');
    picker.addEventListener('click', (e) => {
      const btn = e.target.closest('[data-avatar]');
      if (!btn) return;
      selectedAvatar = btn.dataset.avatar;
      picker.querySelectorAll('.avatar-option').forEach((b) => b.classList.remove('selected'));
      btn.classList.add('selected');
    });

    const finish = async (name, grade) => {
      const saved = await window.LabDB.saveStudent({
        name: name || 'Young Scientist',
        grade: grade || 'Grade 7',
        avatar: selectedAvatar,
        onboarded: true,
      });
      await window.LabDB.logActivity('welcome', 'Joined VirtualLab Jr.', `${saved.name} (${saved.grade}) started exploring!`, '🎉');
      welcome.classList.add('hidden');
      onComplete(saved);
    };

    document.getElementById('welcome-form').addEventListener('submit', (e) => {
      e.preventDefault();
      const input = document.getElementById('welcome-name-input');
      const err = document.getElementById('welcome-name-error');
      const val = input.value.trim();
      if (!val) {
        err.textContent = 'Please enter your name or tap "Continue as Guest".';
        err.classList.remove('hidden');
        input.focus();
        return;
      }
      err.classList.add('hidden');
      finish(val, document.getElementById('welcome-grade-select').value);
    });

    document.getElementById('welcome-skip-btn').addEventListener('click', () => {
      finish('Young Scientist', document.getElementById('welcome-grade-select').value);
    });
  }

  window.DashboardModule = {
    renderDashboard,
    renderExperiments,
    renderProfileModal,
    setupWelcomeScreen,
    formatRelativeTime,
    escapeHtml,
  };
})();
