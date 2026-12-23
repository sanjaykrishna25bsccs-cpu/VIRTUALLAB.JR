/**
 * VirtualLab Jr. — IndexedDB Local Database Module
 * Offline-first persistence for student profile, experiment progress,
 * digital lab notebook entries, quiz scores, and recent activity.
 * Falls back cleanly to LocalStorage/in-memory if IndexedDB is unavailable.
 */

(function () {
  'use strict';

  const DB_NAME = 'VirtualLabJrDB';
  const DB_VERSION = 1;
  const STORES = {
    STUDENT: 'student',
    PROGRESS: 'progress',
    NOTEBOOK: 'notebook',
    QUIZ: 'quizScores',
    ACTIVITY: 'activity',
  };

  let dbInstance = null;
  let usingFallback = false;
  const memoryFallback = {
    student: {},
    progress: {},
    notebook: {},
    quizScores: [],
    activity: [],
  };

  function openDatabase() {
    if (dbInstance) return Promise.resolve(dbInstance);
    if (usingFallback) return Promise.resolve(null);

    return new Promise((resolve) => {
      if (!('indexedDB' in window)) {
        usingFallback = true;
        console.warn('[VirtualLabDB] IndexedDB not supported; using fallback.');
        resolve(null);
        return;
      }

      try {
        const request = window.indexedDB.open(DB_NAME, DB_VERSION);

        request.onupgradeneeded = (event) => {
          const db = event.target.result;

          if (!db.objectStoreNames.contains(STORES.STUDENT)) {
            db.createObjectStore(STORES.STUDENT, { keyPath: 'id' });
          }

          if (!db.objectStoreNames.contains(STORES.PROGRESS)) {
            db.createObjectStore(STORES.PROGRESS, { keyPath: 'experimentId' });
          }

          if (!db.objectStoreNames.contains(STORES.NOTEBOOK)) {
            const notebookStore = db.createObjectStore(STORES.NOTEBOOK, { keyPath: 'id' });
            notebookStore.createIndex('category', 'category', { unique: false });
            notebookStore.createIndex('updatedAt', 'updatedAt', { unique: false });
          }

          if (!db.objectStoreNames.contains(STORES.QUIZ)) {
            const quizStore = db.createObjectStore(STORES.QUIZ, { keyPath: 'id', autoIncrement: true });
            quizStore.createIndex('date', 'date', { unique: false });
          }

          if (!db.objectStoreNames.contains(STORES.ACTIVITY)) {
            const activityStore = db.createObjectStore(STORES.ACTIVITY, { keyPath: 'id', autoIncrement: true });
            activityStore.createIndex('timestamp', 'timestamp', { unique: false });
          }
        };

        request.onsuccess = (event) => {
          dbInstance = event.target.result;
          dbInstance.onversionchange = () => {
            dbInstance.close();
            dbInstance = null;
          };
          resolve(dbInstance);
        };

        request.onerror = () => {
          usingFallback = true;
          console.error('[VirtualLabDB] Open failed; falling back to memory/localStorage.');
          resolve(null);
        };

        request.onblocked = () => {
          console.warn('[VirtualLabDB] Open blocked by another tab.');
        };
      } catch (err) {
        usingFallback = true;
        console.error('[VirtualLabDB] Exception opening DB:', err);
        resolve(null);
      }
    });
  }

  function persistFallback() {
    try {
      localStorage.setItem('vl_db_fallback', JSON.stringify(memoryFallback));
    } catch (_) {
      // Storage may be full or disabled.
    }
  }

  function loadFallback() {
    try {
      const raw = localStorage.getItem('vl_db_fallback');
      if (raw) {
        const parsed = JSON.parse(raw);
        Object.assign(memoryFallback, parsed);
      }
    } catch (_) {
      // Ignore corrupt fallback.
    }
  }

  function txPromise(storeName, mode, operation) {
    return openDatabase().then((db) => {
      if (!db) {
        return operation(null);
      }
      return new Promise((resolve, reject) => {
        try {
          const tx = db.transaction(storeName, mode);
          const store = tx.objectStore(storeName);
          const result = operation(store);
          tx.oncomplete = () => resolve(result && result.__value !== undefined ? result.__value : result);
          tx.onerror = () => reject(tx.error || new Error('Transaction failed'));
          tx.onabort = () => reject(tx.error || new Error('Transaction aborted'));
        } catch (err) {
          reject(err);
        }
      });
    });
  }

  function reqToPromise(req) {
    return new Promise((resolve, reject) => {
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error);
    });
  }

  function getAllFromStore(storeName) {
    return openDatabase().then((db) => {
      if (!db) {
        const bucket = memoryFallback[storeName];
        return Array.isArray(bucket) ? bucket.slice() : Object.values(bucket || {});
      }
      return new Promise((resolve, reject) => {
        const tx = db.transaction(storeName, 'readonly');
        const store = tx.objectStore(storeName);
        const req = store.getAll();
        req.onsuccess = () => resolve(req.result || []);
        req.onerror = () => reject(req.error);
      });
    });
  }

  function getByKey(storeName, key) {
    return openDatabase().then((db) => {
      if (!db) {
        return memoryFallback[storeName] ? memoryFallback[storeName][key] || null : null;
      }
      return new Promise((resolve, reject) => {
        const tx = db.transaction(storeName, 'readonly');
        const store = tx.objectStore(storeName);
        const req = store.get(key);
        req.onsuccess = () => resolve(req.result || null);
        req.onerror = () => reject(req.error);
      });
    });
  }

  function putRecord(storeName, record) {
    return openDatabase().then((db) => {
      if (!db) {
        if (Array.isArray(memoryFallback[storeName])) {
          const item = Object.assign({}, record, { id: record.id || Date.now() + Math.floor(Math.random() * 1000) });
          memoryFallback[storeName].push(item);
          persistFallback();
          return item.id;
        }
        const key = record.id || record.experimentId;
        memoryFallback[storeName][key] = Object.assign({}, record);
        persistFallback();
        return key;
      }
      const tx = db.transaction(storeName, 'readwrite');
      const store = tx.objectStore(storeName);
      return reqToPromise(store.put(record));
    });
  }

  function deleteRecord(storeName, key) {
    return openDatabase().then((db) => {
      if (!db) {
        if (!Array.isArray(memoryFallback[storeName])) {
          delete memoryFallback[storeName][key];
          persistFallback();
        }
        return true;
      }
      return txPromise(storeName, 'readwrite', (store) => store.delete(key)).then(() => true);
    });
  }

  const LabDB = {
    STORES,
    init: async function () {
      loadFallback();
      const db = await openDatabase();
      return { ready: true, engine: db ? 'IndexedDB' : 'LocalStorage Fallback' };
    },

    getEngineName: function () {
      return usingFallback ? 'LocalStorage Fallback' : 'IndexedDB';
    },

    /* Student Profile */
    getStudent: async function () {
      const profile = await getByKey(STORES.STUDENT, 'primary');
      return (
        profile || {
          id: 'primary',
          name: 'Young Scientist',
          grade: 'Grade 7',
          avatar: '🧪',
          onboarded: false,
          updatedAt: new Date().toISOString(),
        }
      );
    },

    saveStudent: async function (profile) {
      const clean = {
        id: 'primary',
        name: String(profile.name || 'Young Scientist').trim().slice(0, 40) || 'Young Scientist',
        grade: String(profile.grade || 'Grade 7').trim().slice(0, 24) || 'Grade 7',
        avatar: profile.avatar || '🧪',
        onboarded: Boolean(profile.onboarded),
        updatedAt: new Date().toISOString(),
      };
      await putRecord(STORES.STUDENT, clean);
      return clean;
    },

    /* Experiment Progress */
    getAllProgress: async function () {
      const rows = await getAllFromStore(STORES.PROGRESS);
      const map = {};
      rows.forEach((r) => {
        map[r.experimentId] = r;
      });
      return map;
    },

    markExperimentVisited: async function (experimentId) {
      if (!experimentId) return null;
      const existing = (await getByKey(STORES.PROGRESS, experimentId)) || {
        experimentId,
        completed: false,
        visits: 0,
        completedAt: null,
      };
      const updated = {
        experimentId,
        completed: Boolean(existing.completed),
        visits: (existing.visits || 0) + 1,
        lastVisitedAt: new Date().toISOString(),
        completedAt: existing.completedAt || null,
      };
      await putRecord(STORES.PROGRESS, updated);
      return updated;
    },

    markExperimentCompleted: async function (experimentId, meta) {
      if (!experimentId) return { newlyCompleted: false };
      const existing = (await getByKey(STORES.PROGRESS, experimentId)) || {
        experimentId,
        completed: false,
        visits: 1,
        completedAt: null,
      };
      const newlyCompleted = !existing.completed;
      const updated = {
        experimentId,
        completed: true,
        visits: Math.max(1, existing.visits || 1),
        lastVisitedAt: new Date().toISOString(),
        completedAt: existing.completedAt || new Date().toISOString(),
        meta: meta || existing.meta || null,
      };
      await putRecord(STORES.PROGRESS, updated);
      return { newlyCompleted, record: updated };
    },

    /* Digital Lab Notebook CRUD */
    getAllNotes: async function () {
      const notes = await getAllFromStore(STORES.NOTEBOOK);
      return notes.sort((a, b) => new Date(b.updatedAt) - new Date(a.updatedAt));
    },

    saveNote: async function (note) {
      const title = String(note.experimentName || '').trim();
      const observation = String(note.observations || '').trim();
      const conclusion = String(note.conclusions || '').trim();

      if (!title) throw new Error('Please enter an experiment name.');
      if (!observation) throw new Error('Please enter your observations.');
      if (!conclusion) throw new Error('Please enter a conclusion.');

      const now = new Date().toISOString();
      const record = {
        id: note.id || 'note_' + Date.now() + '_' + Math.random().toString(36).slice(2, 7),
        experimentName: title.slice(0, 100),
        category: note.category || 'general',
        observations: observation.slice(0, 2000),
        conclusions: conclusion.slice(0, 1500),
        createdAt: note.createdAt || now,
        updatedAt: now,
      };
      await putRecord(STORES.NOTEBOOK, record);
      return record;
    },

    deleteNote: async function (noteId) {
      return deleteRecord(STORES.NOTEBOOK, noteId);
    },

    /* Quiz Scores */
    getQuizScores: async function () {
      const scores = await getAllFromStore(STORES.QUIZ);
      return scores.sort((a, b) => new Date(b.date) - new Date(a.date));
    },

    saveQuizScore: async function (entry) {
      const record = {
        category: entry.category || 'all',
        score: Number(entry.score) || 0,
        total: Number(entry.total) || 1,
        percentage: Math.round(((Number(entry.score) || 0) / Math.max(1, Number(entry.total) || 1)) * 100),
        date: new Date().toISOString(),
      };
      const id = await putRecord(STORES.QUIZ, record);
      record.id = id;
      return record;
    },

    /* Activity Timeline */
    getActivities: async function (limit = 20) {
      const rows = await getAllFromStore(STORES.ACTIVITY);
      return rows
        .sort((a, b) => new Date(b.timestamp) - new Date(a.timestamp))
        .slice(0, limit);
    },

    logActivity: async function (type, title, detail, icon) {
      const entry = {
        type: type || 'info',
        title: String(title || '').slice(0, 80),
        detail: String(detail || '').slice(0, 140),
        icon: icon || '✨',
        timestamp: new Date().toISOString(),
      };
      await putRecord(STORES.ACTIVITY, entry);
      return entry;
    },

    /* Clear all stores */
    clearAll: async function () {
      const db = await openDatabase();
      if (!db) {
        memoryFallback.student = {};
        memoryFallback.progress = {};
        memoryFallback.notebook = {};
        memoryFallback.quizScores = [];
        memoryFallback.activity = [];
        persistFallback();
        return true;
      }

      const names = Object.values(STORES);
      await Promise.all(
        names.map((storeName) => txPromise(storeName, 'readwrite', (store) => store.clear()))
      );
      return true;
    },
  };

  window.LabDB = LabDB;
})();
