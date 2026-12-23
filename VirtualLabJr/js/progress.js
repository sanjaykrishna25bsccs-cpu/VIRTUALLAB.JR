/**
 * VirtualLab Jr. — Student Progress, Achievement Badges & Activity Timeline
 */

(function () {
  'use strict';

  function esc(str) {
    return window.DashboardModule.escapeHtml(str);
  }

  function computeBadges(stats) {
    return [
      {
        icon: '⚡',
        title: 'First Spark',
        desc: 'Complete the Electrical Circuit Simulator',
        unlocked: stats.circuitDone,
      },
      {
        icon: '🫧',
        title: 'Bubble Chemist',
        desc: 'Run the Vinegar & Baking Soda reaction',
        unlocked: stats.vinegarDone,
      },
      {
        icon: '🌈',
        title: 'pH Detective',
        desc: 'Test a sample with pH indicator',
        unlocked: stats.indicatorDone,
      },
      {
        icon: '🧂',
        title: 'Solution Expert',
        desc: 'Complete the Dissolving Substances lab',
        unlocked: stats.dissolveDone,
      },
      {
        icon: '🌱',
        title: 'Green Thumb',
        desc: 'Grow a healthy virtual plant',
        unlocked: stats.plantDone,
      },
      {
        icon: '📓',
        title: 'Diligent Scientist',
        desc: 'Save at least 2 Lab Notebook entries',
        unlocked: stats.notesCount >= 2,
      },
      {
        icon: '🧠',
        title: 'Quiz Whiz',
        desc: 'Score 75% or higher on a quiz',
        unlocked: stats.bestQuiz >= 75,
      },
      {
        icon: '🏆',
        title: 'Lab Champion',
        desc: 'Complete all 5 science experiments',
        unlocked: stats.completedCount >= stats.totalExperiments,
      },
    ];
  }

  async function render() {
    const container = document.getElementById('screen-progress');
    if (!container) return;

    const [student, progressMap, notes, quizScores, activities] = await Promise.all([
      window.LabDB.getStudent(),
      window.LabDB.getAllProgress(),
      window.LabDB.getAllNotes(),
      window.LabDB.getQuizScores(),
      window.LabDB.getActivities(15),
    ]);

    const catalog = window.EXPERIMENTS_CATALOG || [];
    const totalExperiments = catalog.length;
    const completedCount = catalog.filter((e) => progressMap[e.id] && progressMap[e.id].completed).length;
    const overallPct = totalExperiments ? Math.round((completedCount / totalExperiments) * 100) : 0;

    const physicsDone = catalog.filter((e) => e.category === 'physics' && progressMap[e.id] && progressMap[e.id].completed).length;
    const physicsTotal = catalog.filter((e) => e.category === 'physics').length;

    const chemDone = catalog.filter((e) => e.category === 'chemistry' && progressMap[e.id] && progressMap[e.id].completed).length;
    const chemTotal = catalog.filter((e) => e.category === 'chemistry').length;

    const bioDone = catalog.filter((e) => e.category === 'biology' && progressMap[e.id] && progressMap[e.id].completed).length;
    const bioTotal = catalog.filter((e) => e.category === 'biology').length;

    const bestQuiz = quizScores.length ? Math.max(...quizScores.map((q) => q.percentage)) : 0;

    const badges = computeBadges({
      circuitDone: Boolean(progressMap['circuit-basic'] && progressMap['circuit-basic'].completed),
      vinegarDone: Boolean(progressMap['chem-vinegar'] && progressMap['chem-vinegar'].completed),
      indicatorDone: Boolean(progressMap['chem-indicator'] && progressMap['chem-indicator'].completed),
      dissolveDone: Boolean(progressMap['chem-dissolve'] && progressMap['chem-dissolve'].completed),
      plantDone: Boolean(progressMap['plant-growth'] && progressMap['plant-growth'].completed),
      notesCount: notes.length,
      bestQuiz,
      completedCount,
      totalExperiments,
    });
    const unlockedCount = badges.filter((b) => b.unlocked).length;

    container.innerHTML = `
      <div class="lab-intro">
        <div>
          <h1>Student Progress</h1>
          <p>${esc(student.avatar)} ${esc(student.name)} • ${esc(student.grade)} • Saved locally on device</p>
        </div>
        <button type="button" class="btn btn-danger btn-sm" id="progress-reset-all-btn">Reset Data</button>
      </div>

      <section class="stats-grid">
        <div class="stat-card">
          <div class="stat-icon green">✅</div>
          <div>
            <div class="stat-value">${completedCount}/${totalExperiments}</div>
            <div class="stat-label">Experiments</div>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon blue">📈</div>
          <div>
            <div class="stat-value">${overallPct}%</div>
            <div class="stat-label">Lab Mastery</div>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon purple">🏅</div>
          <div>
            <div class="stat-value">${unlockedCount}/${badges.length}</div>
            <div class="stat-label">Badges</div>
          </div>
        </div>
        <div class="stat-card">
          <div class="stat-icon amber">🧠</div>
          <div>
            <div class="stat-value">${quizScores.length ? bestQuiz + '%' : '—'}</div>
            <div class="stat-label">Best Quiz</div>
          </div>
        </div>
      </section>

      <div class="lab-layout">
        <div class="card">
          <h2 class="card-title">Subject Breakdown</h2>
          <p class="card-subtitle" style="margin-bottom:14px;">Track your mastery across Physics, Chemistry, Biology, and Quizzes.</p>

          <div class="breakdown-row">
            <div class="breakdown-label"><span>⚡ Physics (Circuits)</span><span>${physicsDone}/${physicsTotal}</span></div>
            <div class="progress-track"><div class="progress-fill" style="width:${physicsTotal ? (physicsDone / physicsTotal) * 100 : 0}%"></div></div>
          </div>
          <div class="breakdown-row">
            <div class="breakdown-label"><span>🧪 Chemistry Reactions</span><span>${chemDone}/${chemTotal}</span></div>
            <div class="progress-track"><div class="progress-fill chem" style="width:${chemTotal ? (chemDone / chemTotal) * 100 : 0}%"></div></div>
          </div>
          <div class="breakdown-row">
            <div class="breakdown-label"><span>🌱 Biology (Plant Growth)</span><span>${bioDone}/${bioTotal}</span></div>
            <div class="progress-track"><div class="progress-fill success" style="width:${bioTotal ? (bioDone / bioTotal) * 100 : 0}%"></div></div>
          </div>
          <div class="breakdown-row">
            <div class="breakdown-label"><span>🧠 Best Quiz Score</span><span>${bestQuiz}%</span></div>
            <div class="progress-track"><div class="progress-fill warning" style="width:${bestQuiz}%"></div></div>
          </div>
        </div>

        <div class="card">
          <h2 class="card-title">Quiz History</h2>
          <p class="card-subtitle" style="margin-bottom:12px;">${quizScores.length} quiz attempt(s) saved offline.</p>
          ${
            quizScores.length
              ? `<div class="recent-list">
                  ${quizScores
                    .slice(0, 5)
                    .map(
                      (q) => `
                        <div class="recent-item" style="cursor:default;">
                          <div class="recent-item-icon">${q.percentage >= 75 ? '🏆' : '📝'}</div>
                          <div class="recent-item-body">
                            <strong>${esc(q.category === 'all' ? 'Full Lab Quiz' : q.category.toUpperCase() + ' Quiz')}</strong>
                            <span>${q.score}/${q.total} • ${new Date(q.date).toLocaleDateString()}</span>
                          </div>
                          <span class="badge ${q.percentage >= 75 ? 'badge-success' : 'badge-warning'}">${q.percentage}%</span>
                        </div>
                      `
                    )
                    .join('')}
                </div>`
              : `
                <p style="margin:0; font-size:0.86rem; color:var(--vl-text-muted);">No quiz attempts yet. Take your first science quiz to record scores!</p>
                <button type="button" class="btn btn-primary btn-sm" style="margin-top:12px;" data-nav="quiz">Take Quiz →</button>
              `
          }
        </div>
      </div>

      <div class="section-header"><h2>Achievement Badges</h2></div>
      <section class="badges-grid">
        ${badges
          .map(
            (b) => `
              <div class="badge-tile ${b.unlocked ? 'unlocked' : 'locked'}">
                <div class="badge-tile-icon">${b.icon}</div>
                <strong>${esc(b.title)}</strong>
                <span>${esc(b.desc)}</span>
              </div>
            `
          )
          .join('')}
      </section>

      <div class="section-header"><h2>Recent Activity</h2></div>
      <section class="card">
        ${
          activities.length
            ? `<div class="timeline-list">
                ${activities
                  .map(
                    (act) => `
                      <div class="timeline-item">
                        <span class="timeline-dot"></span>
                        <div>
                          <strong>${esc(act.icon)} ${esc(act.title)}</strong>
                          <div>${esc(act.detail)}</div>
                          <span class="timeline-time">${esc(window.DashboardModule.formatRelativeTime(act.timestamp))}</span>
                        </div>
                      </div>
                    `
                  )
                  .join('')}
              </div>`
            : `<p style="margin:0; font-size:0.88rem; color:var(--vl-text-muted);">No recorded activity yet. Complete an experiment or save a lab note to see it here!</p>`
        }
      </section>
    `;

    document.getElementById('progress-reset-all-btn').addEventListener('click', () => {
      window.LabUI.openModal(
        'Reset All Local Data?',
        `
          <p style="margin:0; font-size:0.9rem; color:var(--vl-text-secondary);">
            This will clear your profile, completed experiments, lab notebook entries, quiz scores, and activity history from this device.
          </p>
          <div class="modal-actions">
            <button type="button" class="btn btn-secondary" data-modal-close>Cancel</button>
            <button type="button" class="btn btn-danger-solid" id="confirm-wipe-btn">Yes, Reset Everything</button>
          </div>
        `
      );
      document.getElementById('confirm-wipe-btn').addEventListener('click', async () => {
        await window.LabDB.clearAll();
        window.CircuitLab.resetVisitFlag();
        window.LabUI.closeModal();
        window.LabUI.toast('All local data cleared.', 'info');
        const fresh = await window.LabDB.getStudent();
        window.DashboardModule.setupWelcomeScreen(fresh, () => {
          window.LabNav.go('home');
        });
      });
    });
  }

  window.ProgressModule = {
    render,
  };
})();
