/**
 * VirtualLab Jr. — Digital Lab Notebook (Full IndexedDB CRUD)
 * Supports creating, viewing, editing, deleting, searching, filtering,
 * and exporting experiment observations offline.
 */

(function () {
  'use strict';

  let searchQuery = '';
  let categoryFilter = 'all';

  const CATEGORY_META = {
    circuit: { label: '⚡ Circuit', badge: 'badge-blue' },
    chemistry: { label: '🧪 Chemistry', badge: 'badge-purple' },
    plant: { label: '🌱 Plant Growth', badge: 'badge-success' },
    general: { label: '🔬 General', badge: 'badge-cyan' },
  };

  function esc(str) {
    return window.DashboardModule.escapeHtml(str);
  }

  function formatDate(iso) {
    if (!iso) return '';
    return new Date(iso).toLocaleString(undefined, {
      month: 'short',
      day: 'numeric',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    });
  }

  function openEditor(prefill) {
    const data = prefill || {};
    const isEdit = Boolean(data.id);
    const presetNames = [
      'Electrical Circuit Simulator',
      'Vinegar and Baking Soda Reaction',
      'Acid & Base pH Indicator Test',
      'Dissolving Substances in Water',
      'Plant Growth Simulator',
    ];

    const html = `
      <form id="note-editor-form" novalidate>
        <div class="form-group">
          <label class="form-label" for="note-exp-name">Experiment Name *</label>
          <input id="note-exp-name" class="form-control" type="text" list="note-exp-presets" maxlength="100"
            value="${esc(data.experimentName || '')}" placeholder="e.g., Electrical Circuit Simulator" required />
          <datalist id="note-exp-presets">
            ${presetNames.map((n) => `<option value="${esc(n)}"></option>`).join('')}
          </datalist>
          <div class="form-error hidden" id="err-note-name"></div>
        </div>

        <div class="form-group">
          <label class="form-label" for="note-category">Subject / Category</label>
          <select id="note-category" class="form-control">
            <option value="circuit" ${data.category === 'circuit' ? 'selected' : ''}>⚡ Electrical Circuit</option>
            <option value="chemistry" ${data.category === 'chemistry' ? 'selected' : ''}>🧪 Chemistry</option>
            <option value="plant" ${data.category === 'plant' ? 'selected' : ''}>🌱 Plant Growth</option>
            <option value="general" ${!data.category || data.category === 'general' ? 'selected' : ''}>🔬 General Science</option>
          </select>
        </div>

        <div class="form-group">
          <label class="form-label" for="note-observations">Observations *</label>
          <textarea id="note-observations" class="form-control" maxlength="2000"
            placeholder="Describe what you changed and what you observed...">${esc(data.observations || '')}</textarea>
          <div class="form-error hidden" id="err-note-obs"></div>
        </div>

        <div class="form-group">
          <label class="form-label" for="note-conclusions">Conclusions *</label>
          <textarea id="note-conclusions" class="form-control" maxlength="1500"
            placeholder="What scientific idea did this experiment show?">${esc(data.conclusions || '')}</textarea>
          <div class="form-error hidden" id="err-note-conc"></div>
        </div>

        <div class="modal-actions">
          <button type="button" class="btn btn-secondary" data-modal-close>Cancel</button>
          <button type="submit" class="btn btn-primary">${isEdit ? 'Save Changes' : 'Save Observation'}</button>
        </div>
      </form>
    `;

    window.LabUI.openModal(isEdit ? 'Edit Lab Entry' : 'New Lab Observation', html);

    document.getElementById('note-editor-form').addEventListener('submit', async (e) => {
      e.preventDefault();
      const nameVal = document.getElementById('note-exp-name').value.trim();
      const catVal = document.getElementById('note-category').value;
      const obsVal = document.getElementById('note-observations').value.trim();
      const concVal = document.getElementById('note-conclusions').value.trim();

      let valid = true;
      const errName = document.getElementById('err-note-name');
      const errObs = document.getElementById('err-note-obs');
      const errConc = document.getElementById('err-note-conc');

      errName.classList.add('hidden');
      errObs.classList.add('hidden');
      errConc.classList.add('hidden');

      if (!nameVal) {
        errName.textContent = 'Experiment name is required.';
        errName.classList.remove('hidden');
        valid = false;
      }
      if (!obsVal) {
        errObs.textContent = 'Please record your observations.';
        errObs.classList.remove('hidden');
        valid = false;
      }
      if (!concVal) {
        errConc.textContent = 'Please write your conclusion.';
        errConc.classList.remove('hidden');
        valid = false;
      }
      if (!valid) return;

      try {
        await window.LabDB.saveNote({
          id: data.id || null,
          createdAt: data.createdAt || null,
          experimentName: nameVal,
          category: catVal,
          observations: obsVal,
          conclusions: concVal,
        });
        await window.LabDB.logActivity(
          'notebook',
          isEdit ? 'Updated Lab Note' : 'Saved Lab Observation',
          nameVal,
          '📓'
        );
        window.LabUI.closeModal();
        window.LabUI.toast(isEdit ? 'Observation updated!' : 'Saved to IndexedDB!', 'success');
        if (window.LabNav.getCurrent() === 'notebook') {
          render();
        }
      } catch (err) {
        window.LabUI.toast(err.message || 'Could not save note.', 'error');
      }
    });
  }

  function openViewModal(note) {
    const meta = CATEGORY_META[note.category] || CATEGORY_META.general;
    const html = `
      <div style="margin-bottom: 10px;">
        <span class="badge ${meta.badge}">${meta.label}</span>
        <span class="note-date" style="margin-left:8px;">Updated ${esc(formatDate(note.updatedAt))}</span>
      </div>
      <div class="card" style="background:var(--vl-surface-2); box-shadow:none; margin-bottom:12px;">
        <strong style="font-size:0.82rem; color:var(--vl-text-muted); text-transform:uppercase;">Observations</strong>
        <p style="margin:6px 0 0; white-space:pre-wrap; font-size:0.92rem;">${esc(note.observations)}</p>
      </div>
      <div class="card" style="background:var(--vl-surface-2); box-shadow:none;">
        <strong style="font-size:0.82rem; color:var(--vl-text-muted); text-transform:uppercase;">Conclusions</strong>
        <p style="margin:6px 0 0; white-space:pre-wrap; font-size:0.92rem;">${esc(note.conclusions)}</p>
      </div>
      <div class="modal-actions">
        <button type="button" class="btn btn-secondary" data-modal-close>Close</button>
        <button type="button" class="btn btn-primary" id="view-note-edit-btn">✏️ Edit Entry</button>
      </div>
    `;
    window.LabUI.openModal(note.experimentName, html);
    document.getElementById('view-note-edit-btn').addEventListener('click', () => openEditor(note));
  }

  function confirmDelete(note) {
    const html = `
      <p style="margin:0; font-size:0.92rem; color:var(--vl-text-secondary);">
        Delete your saved observation for <strong>${esc(note.experimentName)}</strong>? This cannot be undone.
      </p>
      <div class="modal-actions">
        <button type="button" class="btn btn-secondary" data-modal-close>Cancel</button>
        <button type="button" class="btn btn-danger-solid" id="confirm-del-note-btn">Delete Entry</button>
      </div>
    `;
    window.LabUI.openModal('Delete Lab Note?', html);
    document.getElementById('confirm-del-note-btn').addEventListener('click', async () => {
      await window.LabDB.deleteNote(note.id);
      window.LabUI.closeModal();
      window.LabUI.toast('Note deleted from device.', 'info');
      render();
    });
  }

  async function exportNotes() {
    const notes = await window.LabDB.getAllNotes();
    if (!notes.length) {
      window.LabUI.toast('No notes to export yet.', 'warning');
      return;
    }
    const blob = new Blob([JSON.stringify(notes, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'virtuallab-jr-notebook.json';
    document.body.appendChild(a);
    a.click();
    a.remove();
    URL.revokeObjectURL(url);
    window.LabUI.toast('Exported ' + notes.length + ' note(s) as JSON!', 'success');
  }

  async function render() {
    const container = document.getElementById('screen-notebook');
    if (!container) return;

    const allNotes = await window.LabDB.getAllNotes();
    const q = searchQuery.trim().toLowerCase();
    const filtered = allNotes.filter((n) => {
      const catMatch = categoryFilter === 'all' || n.category === categoryFilter;
      if (!catMatch) return false;
      if (!q) return true;
      return (
        n.experimentName.toLowerCase().includes(q) ||
        n.observations.toLowerCase().includes(q) ||
        n.conclusions.toLowerCase().includes(q) ||
        n.category.toLowerCase().includes(q)
      );
    });

    container.innerHTML = `
      <div class="lab-intro">
        <div>
          <h1>Digital Lab Notebook</h1>
          <p>${allNotes.length} record(s) stored offline in ${esc(window.LabDB.getEngineName())}</p>
        </div>
        <div style="display:flex; gap:8px; flex-wrap:wrap;">
          <button type="button" class="btn btn-secondary btn-sm" id="note-export-btn">⬇ Export</button>
          <button type="button" class="btn btn-primary btn-sm" id="note-new-btn">+ New Entry</button>
        </div>
      </div>

      <div class="notebook-toolbar">
        <div class="search-box">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><circle cx="11" cy="11" r="7"/><path d="M21 21l-4.35-4.35"/></svg>
          <input id="note-search-input" class="form-control" type="search" placeholder="Search experiments, observations, conclusions..." value="${esc(searchQuery)}" aria-label="Search notebook records" />
        </div>
      </div>

      <div class="filter-chips" id="note-filter-chips">
        ${[
          { id: 'all', label: 'All (' + allNotes.length + ')' },
          { id: 'circuit', label: '⚡ Circuit' },
          { id: 'chemistry', label: '🧪 Chemistry' },
          { id: 'plant', label: '🌱 Plant' },
          { id: 'general', label: '🔬 General' },
        ]
          .map(
            (c) => `<button type="button" class="chip ${categoryFilter === c.id ? 'active' : ''}" data-note-cat="${c.id}">${c.label}</button>`
          )
          .join('')}
      </div>

      <div id="notes-list-area">
        ${
          filtered.length
            ? `<div class="notes-grid">
                ${filtered
                  .map((note) => {
                    const meta = CATEGORY_META[note.category] || CATEGORY_META.general;
                    return `
                      <article class="note-card cat-${esc(note.category)}">
                        <div class="note-card-head">
                          <div>
                            <span class="badge ${meta.badge}" style="margin-bottom:6px;">${meta.label}</span>
                            <h3>${esc(note.experimentName)}</h3>
                          </div>
                        </div>
                        <span class="note-date">${esc(formatDate(note.updatedAt))}</span>
                        <p class="note-snippet"><strong>Observation:</strong> ${esc(note.observations.slice(0, 120))}${note.observations.length > 120 ? '…' : ''}</p>
                        <p class="note-snippet"><strong>Conclusion:</strong> ${esc(note.conclusions.slice(0, 100))}${note.conclusions.length > 100 ? '…' : ''}</p>
                        <div class="note-actions">
                          <button type="button" class="btn btn-secondary btn-sm" data-note-view="${esc(note.id)}">👁 View</button>
                          <button type="button" class="btn btn-secondary btn-sm" data-note-edit="${esc(note.id)}">✏️ Edit</button>
                          <button type="button" class="btn btn-danger btn-sm" data-note-del="${esc(note.id)}">🗑 Delete</button>
                        </div>
                      </article>
                    `;
                  })
                  .join('')}
              </div>`
            : `
              <div class="empty-state">
                <div class="empty-state-icon">📓</div>
                <h3>${allNotes.length ? 'No matching entries' : 'Your Lab Notebook is Empty'}</h3>
                <p>${allNotes.length ? 'Try a different search keyword or subject filter.' : 'Record your experiment observations and conclusions — they stay saved offline even after closing the app!'}</p>
                ${
                  allNotes.length
                    ? `<button type="button" class="btn btn-secondary btn-sm" id="note-clear-search-btn">Clear Search</button>`
                    : `<button type="button" class="btn btn-primary btn-sm" id="note-empty-new-btn">+ Create First Entry</button>`
                }
              </div>
            `
        }
      </div>
    `;

    document.getElementById('note-new-btn').addEventListener('click', () => openEditor());
    document.getElementById('note-export-btn').addEventListener('click', exportNotes);

    const emptyNew = document.getElementById('note-empty-new-btn');
    if (emptyNew) emptyNew.addEventListener('click', () => openEditor());

    const clearSearch = document.getElementById('note-clear-search-btn');
    if (clearSearch) {
      clearSearch.addEventListener('click', () => {
        searchQuery = '';
        categoryFilter = 'all';
        render();
      });
    }

    const searchInput = document.getElementById('note-search-input');
    searchInput.addEventListener('input', () => {
      searchQuery = searchInput.value;
      const pos = searchInput.selectionStart;
      render().then(() => {
        const nextInput = document.getElementById('note-search-input');
        if (nextInput) {
          nextInput.focus();
          nextInput.setSelectionRange(pos, pos);
        }
      });
    });

    document.getElementById('note-filter-chips').addEventListener('click', (e) => {
      const btn = e.target.closest('[data-note-cat]');
      if (!btn) return;
      categoryFilter = btn.dataset.noteCat;
      render();
    });

    const noteById = (id) => allNotes.find((n) => n.id === id);

    container.querySelectorAll('[data-note-view]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const n = noteById(btn.dataset.noteView);
        if (n) openViewModal(n);
      });
    });

    container.querySelectorAll('[data-note-edit]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const n = noteById(btn.dataset.noteEdit);
        if (n) openEditor(n);
      });
    });

    container.querySelectorAll('[data-note-del]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const n = noteById(btn.dataset.noteDel);
        if (n) confirmDelete(n);
      });
    });
  }

  window.NotebookModule = {
    render,
    openEditor,
  };
})();
