/**
 * VirtualLab Jr. — Quiz & Learning Module
 * Multiple-choice questions based on all lab experiments,
 * instant answer validation, explanations, scoring, review,
 * retry option, and IndexedDB score persistence.
 */

(function () {
  'use strict';

  const QUESTIONS = [
    {
      id: 'q1',
      category: 'circuit',
      question: 'When does a light bulb turn ON in a simple electrical circuit?',
      options: [
        'When the switch is OFF (open)',
        'When all components form a complete closed loop and the switch is ON',
        'When only the battery is connected',
        'When one wire is removed',
      ],
      answer: 1,
      explanation: 'Electricity can only flow through an unbroken closed path from the battery, through the bulb, and back to the battery.',
    },
    {
      id: 'q2',
      category: 'circuit',
      question: 'What is the main role of a switch in an electrical circuit?',
      options: [
        'To store electricity like a battery',
        'To produce light directly',
        'To safely open or close the path of electric current',
        'To increase the battery voltage',
      ],
      answer: 2,
      explanation: 'A switch breaks the circuit when turned OFF (stopping current) and reconnects it when turned ON.',
    },
    {
      id: 'q3',
      category: 'circuit',
      question: 'Which component supplies electrical energy in our circuit simulator?',
      options: ['The connecting wire', 'The plastic switch cover', 'The 9V battery', 'The glass dome'],
      answer: 2,
      explanation: 'The battery converts chemical energy into electrical energy, pushing charges through the circuit.',
    },
    {
      id: 'q4',
      category: 'circuit',
      question: 'If the circuit loop is broken, what is the electric current reading?',
      options: ['0.00 A (no current)', '9.00 A', '100 A', '0.45 A'],
      answer: 0,
      explanation: 'An open circuit stops charge flow completely, so the current drops to 0.00 A.',
    },
    {
      id: 'q5',
      category: 'chemistry',
      question: 'Which gas is released when vinegar reacts with baking soda?',
      options: ['Oxygen (O₂)', 'Carbon dioxide (CO₂)', 'Nitrogen (N₂)', 'Helium (He)'],
      answer: 1,
      explanation: 'Acetic acid in vinegar reacts with sodium bicarbonate in baking soda to release fizzing CO₂ gas bubbles.',
    },
    {
      id: 'q6',
      category: 'chemistry',
      question: 'On the universal pH scale (0–14), what is the pH of pure distilled water?',
      options: ['pH 2 (Strong Acid)', 'pH 5 (Weak Acid)', 'pH 7 (Neutral)', 'pH 12 (Strong Base)'],
      answer: 2,
      explanation: 'Pure water is neutral with a pH of 7 — it is neither acidic nor basic.',
    },
    {
      id: 'q7',
      category: 'chemistry',
      question: 'Which liquid is an example of an acid that turns universal indicator red or orange?',
      options: ['Lemon juice', 'Soap solution', 'Baking soda water', 'Distilled water'],
      answer: 0,
      explanation: 'Lemon juice contains citric acid, giving it a low pH around 2.',
    },
    {
      id: 'q8',
      category: 'chemistry',
      question: 'What happens when cooking oil is mixed with water?',
      options: [
        'It dissolves completely',
        'It sinks to the bottom like sand',
        'It floats as a separate layer because it is immiscible and less dense',
        'It produces carbon dioxide bubbles',
      ],
      answer: 2,
      explanation: 'Oil and water do not mix (immiscible). Because oil is less dense than water, it floats on top.',
    },
    {
      id: 'q9',
      category: 'plant',
      question: 'Which two key variables did we adjust in the Plant Growth Simulator?',
      options: ['Sound and wind', 'Water and sunlight', 'Electricity and magnets', 'Salt and vinegar'],
      answer: 1,
      explanation: 'Plants need balanced water and sunlight to carry out photosynthesis and grow healthily.',
    },
    {
      id: 'q10',
      category: 'plant',
      question: 'What gas do healthy green plants release during photosynthesis?',
      options: ['Carbon monoxide', 'Oxygen (O₂)', 'Neon', 'Hydrogen'],
      answer: 1,
      explanation: 'During photosynthesis, plants use sunlight, water, and CO₂ to make glucose and release oxygen (O₂).',
    },
    {
      id: 'q11',
      category: 'plant',
      question: 'What happens to a plant if it receives too little water?',
      options: [
        'Its flowers grow twice as fast',
        'Its leaves droop and wilt',
        'It glows like a light bulb',
        'It turns into a seed instantly',
      ],
      answer: 1,
      explanation: 'Water keeps plant cells firm and transports nutrients; without enough water, the plant wilts.',
    },
    {
      id: 'q12',
      category: 'plant',
      question: 'Why do leaves look pale yellow-green when kept in very low sunlight?',
      options: [
        'Because sunlight powers chlorophyll for healthy green photosynthesis',
        'Because clouds wash away the colour',
        'Because pots absorb the green colour',
        'Because seeds only grow in complete darkness',
      ],
      answer: 0,
      explanation: 'Sunlight drives chlorophyll production and photosynthesis. Without enough light, plants grow weak and pale.',
    },
  ];

  let selectedCategory = 'all';
  let session = null;

  function esc(str) {
    return window.DashboardModule.escapeHtml(str);
  }

  function startQuiz(category) {
    selectedCategory = category || selectedCategory;
    const pool =
      selectedCategory === 'all'
        ? QUESTIONS.slice()
        : QUESTIONS.filter((q) => q.category === selectedCategory);

    session = {
      category: selectedCategory,
      questions: pool,
      index: 0,
      score: 0,
      selectedOption: null,
      answers: [],
      finished: false,
    };
    render();
  }

  async function selectOption(optIndex) {
    if (!session || session.selectedOption !== null || session.finished) return;
    const q = session.questions[session.index];
    session.selectedOption = optIndex;
    const isCorrect = optIndex === q.answer;
    if (isCorrect) session.score += 1;

    session.answers.push({
      question: q.question,
      chosen: q.options[optIndex],
      correct: q.options[q.answer],
      isCorrect,
      explanation: q.explanation,
    });

    render();
  }

  async function nextQuestion() {
    if (!session) return;
    if (session.index + 1 >= session.questions.length) {
      session.finished = true;
      const saved = await window.LabDB.saveQuizScore({
        category: session.category,
        score: session.score,
        total: session.questions.length,
      });
      await window.LabDB.logActivity(
        'quiz',
        'Completed Science Quiz',
        `Scored ${saved.score}/${saved.total} (${saved.percentage}%)`,
        '🏆'
      );
      window.LabUI.toast(`Quiz finished! Score: ${saved.percentage}%`, saved.percentage >= 70 ? 'success' : 'info');
    } else {
      session.index += 1;
      session.selectedOption = null;
    }
    render();
  }

  async function render() {
    const container = document.getElementById('screen-quiz');
    if (!container) return;

    const history = await window.LabDB.getQuizScores();

    if (!session) {
      const best = history.length ? Math.max(...history.map((h) => h.percentage)) : null;
      container.innerHTML = `
        <div class="quiz-container">
          <div class="lab-intro">
            <div>
              <h1>Quiz & Learning Module</h1>
              <p>Challenge yourself with experiment-based multiple-choice questions.</p>
            </div>
            ${best !== null ? `<span class="badge badge-success">Best Score: ${best}%</span>` : ''}
          </div>

          <div class="card" style="text-align:center; padding: 26px 20px;">
            <div style="font-size:3rem; margin-bottom:8px;">🧠</div>
            <h2 style="margin:0 0 6px;">Ready to Test Your Science Skills?</h2>
            <p style="margin:0 0 18px; color:var(--vl-text-secondary); font-size:0.9rem;">
              Pick a quiz topic below. Instant feedback and clear scientific explanations appear after every answer!
            </p>

            <div class="filter-chips" style="justify-content:center;" id="quiz-cat-chips">
              ${[
                { id: 'all', label: '🌟 Full Lab Quiz (12)' },
                { id: 'circuit', label: '⚡ Circuits (4)' },
                { id: 'chemistry', label: '🧪 Chemistry (4)' },
                { id: 'plant', label: '🌱 Plants (4)' },
              ]
                .map(
                  (c) => `<button type="button" class="chip ${selectedCategory === c.id ? 'active' : ''}" data-quiz-cat="${c.id}">${c.label}</button>`
                )
                .join('')}
            </div>

            <button type="button" class="btn btn-primary" id="quiz-start-btn" style="min-width:200px;">Start Quiz →</button>
          </div>

          ${
            history.length
              ? `
                <div class="section-header"><h2>Recent Quiz Attempts</h2></div>
                <div class="recent-list">
                  ${history
                    .slice(0, 5)
                    .map(
                      (h) => `
                        <div class="recent-item" style="cursor:default;">
                          <div class="recent-item-icon">${h.percentage >= 75 ? '🥇' : h.percentage >= 50 ? '🎯' : '📘'}</div>
                          <div class="recent-item-body">
                            <strong>${esc(h.category === 'all' ? 'Full Lab Quiz' : h.category.toUpperCase() + ' Quiz')}</strong>
                            <span>${new Date(h.date).toLocaleDateString()} • ${h.score}/${h.total} correct</span>
                          </div>
                          <span class="badge ${h.percentage >= 75 ? 'badge-success' : h.percentage >= 50 ? 'badge-warning' : 'badge-danger'}">${h.percentage}%</span>
                        </div>
                      `
                    )
                    .join('')}
                </div>
              `
              : ''
          }
        </div>
      `;

      document.getElementById('quiz-cat-chips').addEventListener('click', (e) => {
        const btn = e.target.closest('[data-quiz-cat]');
        if (!btn) return;
        selectedCategory = btn.dataset.quizCat;
        render();
      });

      document.getElementById('quiz-start-btn').addEventListener('click', () => startQuiz(selectedCategory));
      return;
    }

    if (session.finished) {
      const total = session.questions.length;
      const pct = Math.round((session.score / total) * 100);
      const feedback =
        pct === 100
          ? 'Perfect Score! You are a true VirtualLab Jr. Scientist!'
          : pct >= 75
          ? 'Awesome job! You really understand how these experiments work.'
          : pct >= 50
          ? 'Good effort! Replay a simulator and try again to beat your score.'
          : 'Keep exploring! Check the explanations below and try the quiz again.';

      container.innerHTML = `
        <div class="quiz-container">
          <div class="card quiz-result-hero">
            <div class="quiz-score-circle">
              <strong>${pct}%</strong>
              <span>${session.score}/${total} Correct</span>
            </div>
            <h2 style="margin:0 0 6px;">Quiz Complete!</h2>
            <p style="margin:0 0 18px; color:var(--vl-text-secondary); font-size:0.92rem;">${feedback}</p>
            <div style="display:flex; justify-content:center; gap:10px; flex-wrap:wrap;">
              <button type="button" class="btn btn-primary" id="quiz-retry-btn">↻ Retry Quiz</button>
              <button type="button" class="btn btn-secondary" id="quiz-topics-btn">Choose Topic</button>
              <button type="button" class="btn btn-secondary" data-nav="progress">View Progress</button>
            </div>
          </div>

          <div class="section-header"><h2>Answer Review</h2></div>
          ${session.answers
            .map(
              (a, i) => `
                <div class="quiz-review-item">
                  <div style="display:flex; justify-content:space-between; gap:8px; margin-bottom:4px;">
                    <strong>Q${i + 1}. ${esc(a.question)}</strong>
                    <span class="badge ${a.isCorrect ? 'badge-success' : 'badge-danger'}">${a.isCorrect ? '✓ Correct' : '✕ Wrong'}</span>
                  </div>
                  <div style="color:var(--vl-text-secondary);">
                    Your answer: <strong>${esc(a.chosen)}</strong>
                    ${!a.isCorrect ? `<br/>Correct answer: <strong style="color:var(--vl-success);">${esc(a.correct)}</strong>` : ''}
                  </div>
                  <div style="margin-top:6px; font-size:0.82rem; color:var(--vl-text-muted);">💡 ${esc(a.explanation)}</div>
                </div>
              `
            )
            .join('')}
        </div>
      `;

      document.getElementById('quiz-retry-btn').addEventListener('click', () => startQuiz(session.category));
      document.getElementById('quiz-topics-btn').addEventListener('click', () => {
        session = null;
        render();
      });
      return;
    }

    const q = session.questions[session.index];
    const progressPct = Math.round(((session.index + (session.selectedOption !== null ? 1 : 0)) / session.questions.length) * 100);
    const letters = ['A', 'B', 'C', 'D'];

    container.innerHTML = `
      <div class="quiz-container">
        <div class="quiz-header-bar">
          <span>Question ${session.index + 1} of ${session.questions.length}</span>
          <span class="badge badge-purple">Score: ${session.score}</span>
          <button type="button" class="section-link" id="quiz-exit-btn">Exit</button>
        </div>
        <div class="progress-track">
          <div class="progress-fill" style="width:${progressPct}%"></div>
        </div>

        <article class="quiz-question-card">
          <span class="badge badge-cyan">${esc(q.category.toUpperCase())}</span>
          <h2 class="quiz-question-text">${esc(q.question)}</h2>

          <div class="quiz-options">
            ${q.options
              .map((opt, idx) => {
                let cls = 'quiz-option';
                if (session.selectedOption !== null) {
                  if (idx === q.answer) cls += ' correct';
                  else if (idx === session.selectedOption) cls += ' wrong';
                }
                return `
                  <button type="button" class="${cls}" data-quiz-opt="${idx}" ${session.selectedOption !== null ? 'disabled' : ''}>
                    <span class="quiz-option-letter">${letters[idx]}</span>
                    <span>${esc(opt)}</span>
                  </button>
                `;
              })
              .join('')}
          </div>

          ${
            session.selectedOption !== null
              ? `
                <div class="callout ${session.selectedOption === q.answer ? 'callout-success' : 'callout-danger'} quiz-explanation">
                  <span class="callout-icon">${session.selectedOption === q.answer ? '✅' : '❌'}</span>
                  <div>
                    <strong>${session.selectedOption === q.answer ? 'Correct Answer!' : 'Not quite!'}</strong><br/>
                    ${esc(q.explanation)}
                  </div>
                </div>
                <div style="margin-top:16px; display:flex; justify-content:flex-end;">
                  <button type="button" class="btn btn-primary" id="quiz-next-btn">
                    ${session.index + 1 >= session.questions.length ? 'Finish & See Score →' : 'Next Question →'}
                  </button>
                </div>
              `
              : ''
          }
        </article>
      </div>
    `;

    container.querySelectorAll('[data-quiz-opt]').forEach((btn) => {
      btn.addEventListener('click', () => selectOption(Number(btn.dataset.quizOpt)));
    });

    const nextBtn = document.getElementById('quiz-next-btn');
    if (nextBtn) nextBtn.addEventListener('click', nextQuestion);

    document.getElementById('quiz-exit-btn').addEventListener('click', () => {
      session = null;
      render();
    });
  }

  window.QuizModule = {
    render,
  };
})();
