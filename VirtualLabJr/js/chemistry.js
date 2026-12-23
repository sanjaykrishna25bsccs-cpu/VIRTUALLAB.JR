/**
 * VirtualLab Jr. — Interactive Chemistry Experiments Lab (SVG + JS)
 * 3 Safe Digital Simulations:
 *   1. Vinegar & Baking Soda Reaction (Gas Evolution)
 *   2. Acid & Base pH Indicator Simulation (Red Cabbage / Universal Indicator)
 *   3. Dissolving Substances in Water (Solubility & Temperature)
 */

(function () {
  'use strict';

  let activeTab = 'vinegar';

  // Experiment 1 state: Vinegar + Baking Soda
  const vinegarState = {
    hasVinegar: true,
    hasBakingSoda: false,
    hasSoap: false,
    reacted: false,
  };

  // Experiment 2 state: Acid & Base Indicator
  const PH_SUBSTANCES = [
    { id: 'lemon', name: 'Lemon Juice', ph: 2.0, type: 'Strong Acid', color: '#EF4444', liquidRaw: '#FEF08A', emoji: '🍋', note: 'Contains citric acid, giving lemons their sour taste.' },
    { id: 'vinegar', name: 'Vinegar', ph: 3.0, type: 'Weak Acid', color: '#F97316', liquidRaw: '#FDE68A', emoji: '🫙', note: 'Acetic acid solution commonly used in cooking and cleaning.' },
    { id: 'water', name: 'Distilled Water', ph: 7.0, type: 'Neutral', color: '#22C55E', liquidRaw: '#DBEAFE', emoji: '💧', note: 'Pure water is neither acidic nor basic (pH 7).' },
    { id: 'baking', name: 'Baking Soda Water', ph: 8.5, type: 'Weak Base', color: '#06B6D4', liquidRaw: '#E2E8F0', emoji: '🥄', note: 'Sodium bicarbonate forms a mildly alkaline solution.' },
    { id: 'soap', name: 'Soap Solution', ph: 9.5, type: 'Base', color: '#3B82F6', liquidRaw: '#E0E7FF', emoji: '🧼', note: 'Soaps are basic and feel slippery because they dissolve oils.' },
    { id: 'cleaner', name: 'Simulated Bleach (Safe)', ph: 12.0, type: 'Strong Base', color: '#7C3AED', liquidRaw: '#F3E8FF', emoji: '🧴', note: 'Strongly alkaline cleaners must NEVER be handled or mixed in real life.' },
  ];

  const indicatorState = {
    substanceId: 'lemon',
    indicatorAdded: false,
  };

  // Experiment 3 state: Dissolving Substances
  const SOLUTES = [
    { id: 'salt', name: 'Table Salt', kind: 'soluble', color: '#FFFFFF', waterTint: '#BAE6FD', emoji: '🧂', desc: 'Salt ions separate and mix evenly among water molecules, creating a clear homogeneous solution.' },
    { id: 'sugar', name: 'Sugar', kind: 'soluble', color: '#FDE68A', waterTint: '#FEF3C7', emoji: '🍬', desc: 'Sugar dissolves smoothly in water; warm water speeds up dissolving because molecules move faster!' },
    { id: 'sand', name: 'Fine Sand', kind: 'insoluble', color: '#D97706', waterTint: '#DBEAFE', emoji: '🏖️', desc: 'Sand does not dissolve in water. Its heavy particles sink to the bottom, forming a suspension.' },
    { id: 'oil', name: 'Cooking Oil', kind: 'immiscible', color: '#FACC15', waterTint: '#DBEAFE', emoji: '🛢️', desc: 'Oil and water do not mix! Oil is less dense and hydrophobic, so it floats as a separate layer on top.' },
  ];

  const dissolveState = {
    soluteId: 'salt',
    warmWater: false,
    stirred: false,
  };

  function selectExperiment(tabId) {
    if (['vinegar', 'indicator', 'dissolve'].includes(tabId)) {
      activeTab = tabId;
      render();
    }
  }

  function buildVinegarSVG() {
    const { hasVinegar, hasBakingSoda, hasSoap, reacted } = vinegarState;
    const liquidColor = reacted ? (hasSoap ? '#C4B5FD' : '#E0F2FE') : hasVinegar ? '#FDE68A' : '#E2E8F0';
    const balloonScale = reacted ? (hasSoap ? 1.0 : 1.32) : 0.65;
    const tempText = reacted ? '20°C (−2°C Endothermic)' : '22°C (Room Temp)';

    return `
      <svg viewBox="0 0 480 280" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Vinegar and baking soda chemical reaction beaker">
        <rect width="480" height="280" fill="rgba(124,58,237,0.05)"/>
        <!-- Lab table -->
        <rect x="0" y="232" width="480" height="48" fill="#CBD5E1"/>
        <rect x="0" y="226" width="480" height="10" fill="#94A3B8"/>

        <!-- Expanding Gas Balloon -->
        ${
          !hasSoap
            ? `
              <g transform="translate(240, 74) scale(${balloonScale})" style="transition: transform 0.65s cubic-bezier(0.22,1,0.36,1);">
                <ellipse cx="0" cy="-24" rx="22" ry="28" fill="${reacted ? '#06B6D4' : '#A78BFA'}" opacity="0.9"/>
                <ellipse cx="-7" cy="-32" rx="6" ry="9" fill="#FFFFFF" opacity="0.35"/>
                <text x="0" y="-20" text-anchor="middle" font-size="11" font-weight="800" fill="#FFFFFF">${reacted ? 'CO₂' : ''}</text>
              </g>
            `
            : ''
        }

        <!-- Conical Flask -->
        <path d="M216 74 L264 74 L259 124 L308 214 C312 222 307 228 298 228 L182 228 C173 228 168 222 172 214 L221 124 Z" fill="rgba(255,255,255,0.85)" stroke="#475569" stroke-width="3.5"/>

        <!-- Liquid inside flask -->
        ${
          hasVinegar
            ? `<path d="M196 172 L284 172 L305 213 C308 219 304 224 297 224 L183 224 C176 224 172 219 175 213 Z" fill="${liquidColor}" style="transition: fill 0.5s ease;"/>`
            : ''
        }

        <!-- Baking soda pile -->
        ${
          hasBakingSoda && !reacted
            ? `<ellipse cx="240" cy="218" rx="34" ry="8" fill="#FFFFFF" stroke="#CBD5E1"/>`
            : ''
        }

        <!-- Fizzing Bubbles & Foam when reacted -->
        ${
          reacted
            ? `
              <g class="foam-puff">
                <circle cx="208" cy="166" r="14" fill="#FFFFFF" opacity="0.92"/>
                <circle cx="228" cy="158" r="18" fill="#FFFFFF" opacity="0.95"/>
                <circle cx="250" cy="162" r="16" fill="#FFFFFF" opacity="0.92"/>
                <circle cx="272" cy="168" r="13" fill="#FFFFFF" opacity="0.9"/>
                ${
                  hasSoap
                    ? `
                      <circle cx="224" cy="134" r="16" fill="#EDE9FE"/>
                      <circle cx="246" cy="126" r="18" fill="#DDD6FE"/>
                      <circle cx="238" cy="96" r="15" fill="#F5F3FF"/>
                      <circle cx="242" cy="64" r="16" fill="#EDE9FE"/>
                      <circle cx="222" cy="52" r="12" fill="#FFFFFF"/>
                      <circle cx="262" cy="54" r="13" fill="#FFFFFF"/>
                    `
                    : ''
                }
              </g>
              <g>
                <circle cx="215" cy="204" r="5" fill="#FFFFFF" class="bubble-rise" style="animation-delay:0s"/>
                <circle cx="236" cy="212" r="6" fill="#FFFFFF" class="bubble-rise" style="animation-delay:0.35s"/>
                <circle cx="258" cy="200" r="4.5" fill="#FFFFFF" class="bubble-rise" style="animation-delay:0.7s"/>
                <circle cx="244" cy="196" r="5.5" fill="#FFFFFF" class="bubble-rise" style="animation-delay:1.05s"/>
                <circle cx="226" cy="208" r="4" fill="#FFFFFF" class="bubble-rise" style="animation-delay:0.55s"/>
              </g>
            `
            : ''
        }

        <!-- Flask Rim -->
        <rect x="208" y="68" width="64" height="10" rx="5" fill="#FFFFFF" stroke="#475569" stroke-width="3"/>

        <!-- Glass highlight -->
        <path d="M226 88 L224 128 L187 205" fill="none" stroke="#FFFFFF" stroke-width="4" stroke-linecap="round" opacity="0.65"/>

        <!-- Thermometer Card -->
        <g transform="translate(20, 22)">
          <rect width="152" height="58" rx="12" fill="rgba(255,255,255,0.92)" stroke="#CBD5E1"/>
          <text x="12" y="23" font-size="11" font-weight="800" fill="#475569">🌡️ TEMPERATURE</text>
          <text x="12" y="43" font-size="12" font-weight="700" fill="${reacted ? '#0891B2' : '#0F172A'}">${tempText}</text>
        </g>

        <!-- Gas Sensor Card -->
        <g transform="translate(324, 22)">
          <rect width="136" height="58" rx="12" fill="rgba(255,255,255,0.92)" stroke="#CBD5E1"/>
          <text x="12" y="23" font-size="11" font-weight="800" fill="#475569">💨 CO₂ GAS</text>
          <text x="12" y="43" font-size="12" font-weight="800" fill="${reacted ? '#059669' : '#64748B'}">${reacted ? 'HIGH (Fizzing!)' : 'None yet'}</text>
        </g>
      </svg>
    `;
  }

  function buildIndicatorSVG(substance) {
    const color = indicatorState.indicatorAdded ? substance.color : substance.liquidRaw;

    return `
      <svg viewBox="0 0 480 280" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Acid and base indicator beaker simulation">
        <rect width="480" height="280" fill="rgba(37,99,235,0.05)"/>
        <rect x="0" y="232" width="480" height="48" fill="#CBD5E1"/>
        <rect x="0" y="226" width="480" height="10" fill="#94A3B8"/>

        <!-- Dropper -->
        <g transform="translate(226, 20)">
          <rect x="6" y="0" width="16" height="20" rx="8" fill="#7C3AED"/>
          <rect x="10" y="18" width="8" height="32" rx="3" fill="#E2E8F0" stroke="#475569" stroke-width="2"/>
          <polygon points="10,50 18,50 14,62" fill="#E2E8F0" stroke="#475569" stroke-width="1.5"/>
          ${
            indicatorState.indicatorAdded
              ? `<circle cx="14" cy="70" r="5" fill="#7C3AED" class="drop-fall"/>`
              : ''
          }
        </g>

        <!-- Wide Beaker -->
        <rect x="172" y="114" width="136" height="114" rx="12" fill="rgba(255,255,255,0.82)" stroke="#475569" stroke-width="3.5"/>
        <!-- Liquid -->
        <rect x="176" y="148" width="128" height="76" rx="8" fill="${color}" style="transition: fill 0.65s ease;"/>
        <!-- Measurement lines -->
        <g stroke="rgba(15,23,42,0.28)" stroke-width="2">
          <line x1="184" y1="160" x2="206" y2="160"/>
          <line x1="184" y1="180" x2="198" y2="180"/>
          <line x1="184" y1="200" x2="206" y2="200"/>
        </g>
        <!-- Highlight -->
        <rect x="284" y="124" width="8" height="88" rx="4" fill="#FFFFFF" opacity="0.5"/>

        <!-- Status badge inside SVG -->
        <g transform="translate(22, 24)">
          <rect width="160" height="62" rx="12" fill="rgba(255,255,255,0.92)" stroke="#CBD5E1"/>
          <text x="12" y="24" font-size="11" font-weight="800" fill="#475569">TEST SAMPLE</text>
          <text x="12" y="45" font-size="12" font-weight="800" fill="#0F172A">${substance.emoji} ${substance.name}</text>
        </g>

        <g transform="translate(308, 24)">
          <rect width="150" height="62" rx="12" fill="rgba(255,255,255,0.92)" stroke="${indicatorState.indicatorAdded ? substance.color : '#CBD5E1'}" stroke-width="2"/>
          <text x="12" y="24" font-size="11" font-weight="800" fill="#475569">pH READING</text>
          <text x="12" y="45" font-size="13" font-weight="900" fill="${indicatorState.indicatorAdded ? substance.color : '#64748B'}">
            ${indicatorState.indicatorAdded ? `pH ${substance.ph.toFixed(1)} (${substance.type})` : 'Add Indicator'}
          </text>
        </g>
      </svg>
    `;
  }

  function buildDissolveSVG(solute) {
    const { warmWater, stirred } = dissolveState;
    const isDissolved = stirred && solute.kind === 'soluble';
    const waterColor = isDissolved ? solute.waterTint : warmWater ? '#BAE6FD' : '#DBEAFE';

    let particles = '';
    if (solute.kind === 'oil') {
      particles = stirred
        ? `
          <rect x="176" y="138" width="128" height="16" rx="6" fill="#FACC15" opacity="0.9"/>
          <circle cx="204" cy="158" r="5" fill="#FACC15" opacity="0.75"/>
          <circle cx="268" cy="156" r="4" fill="#FACC15" opacity="0.75"/>
        `
        : `<rect x="176" y="138" width="128" height="18" rx="6" fill="#FACC15" opacity="0.92"/>`;
    } else if (solute.kind === 'sand') {
      particles = Array.from({ length: 16 })
        .map((_, i) => {
          const x = 186 + (i * 19) % 108;
          const y = stirred ? 210 - (i % 3) * 8 : 216;
          return `<circle cx="${x}" cy="${y}" r="4.5" fill="#B45309"/>`;
        })
        .join('');
    } else {
      // Salt or Sugar
      if (isDissolved) {
        particles = Array.from({ length: 14 })
          .map((_, i) => {
            const x = 188 + (i * 23) % 104;
            const y = 150 + (i * 17) % 64;
            return `<circle cx="${x}" cy="${y}" r="2.2" fill="${solute.color}" opacity="0.55"/>`;
          })
          .join('');
      } else {
        particles = Array.from({ length: 12 })
          .map((_, i) => {
            const x = 200 + (i * 13) % 80;
            const y = 216 - (i % 2) * 5;
            return `<circle cx="${x}" cy="${y}" r="4" fill="${solute.color}" stroke="#94A3B8" stroke-width="0.6"/>`;
          })
          .join('');
      }
    }

    return `
      <svg viewBox="0 0 480 280" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Dissolving substances in water beaker">
        <rect width="480" height="280" fill="rgba(6,182,212,0.05)"/>
        <rect x="0" y="232" width="480" height="48" fill="#CBD5E1"/>
        <rect x="0" y="226" width="480" height="10" fill="#94A3B8"/>

        <!-- Glass Stirring Rod -->
        <line x1="${stirred ? 268 : 254}" y1="68" x2="${stirred ? 218 : 230}" y2="202" stroke="#64748B" stroke-width="7" stroke-linecap="round" opacity="0.7" style="transition: all 0.45s ease;"/>

        <!-- Beaker -->
        <rect x="172" y="114" width="136" height="114" rx="12" fill="rgba(255,255,255,0.82)" stroke="#475569" stroke-width="3.5"/>
        <!-- Water -->
        <rect x="176" y="138" width="128" height="86" rx="8" fill="${waterColor}" style="transition: fill 0.6s ease;"/>

        <!-- Warm water steam waves -->
        ${
          warmWater
            ? `
              <g fill="none" stroke="#94A3B8" stroke-width="2.5" stroke-linecap="round" opacity="0.75">
                <path d="M206 106 Q200 94 208 82"/>
                <path d="M240 102 Q246 90 238 78"/>
                <path d="M274 106 Q268 94 276 82"/>
              </g>
            `
            : ''
        }

        ${particles}

        <g transform="translate(22, 24)">
          <rect width="152" height="58" rx="12" fill="rgba(255,255,255,0.92)" stroke="#CBD5E1"/>
          <text x="12" y="23" font-size="11" font-weight="800" fill="#475569">WATER TEMP</text>
          <text x="12" y="43" font-size="12" font-weight="800" fill="${warmWater ? '#EA580C' : '#0284C7'}">${warmWater ? '🔥 Warm (55°C)' : '❄️ Cold (15°C)'}</text>
        </g>

        <g transform="translate(310, 24)">
          <rect width="150" height="58" rx="12" fill="rgba(255,255,255,0.92)" stroke="#CBD5E1"/>
          <text x="12" y="23" font-size="11" font-weight="800" fill="#475569">RESULT</text>
          <text x="12" y="43" font-size="12" font-weight="800" fill="${solute.kind === 'soluble' ? '#059669' : '#B45309'}">
            ${!stirred ? 'Not stirred yet' : solute.kind === 'soluble' ? 'Dissolved!' : solute.kind === 'immiscible' ? 'Floats on top' : 'Sinks (Insoluble)'}
          </text>
        </g>
      </svg>
    `;
  }

  function renderVinegarPanel() {
    const canReact = vinegarState.hasVinegar && vinegarState.hasBakingSoda;
    return {
      svg: buildVinegarSVG(),
      controls: `
        <h2 class="card-title">Select Materials</h2>
        <p class="card-subtitle">Choose vinegar and baking soda (optional: add dish soap for foam!).</p>
        <div class="material-grid">
          <button type="button" class="material-btn ${vinegarState.hasVinegar ? 'selected' : ''}" data-vin-mat="hasVinegar">
            <span class="material-dot" style="background:#FDE047"></span> Vinegar (Acid)
          </button>
          <button type="button" class="material-btn ${vinegarState.hasBakingSoda ? 'selected' : ''}" data-vin-mat="hasBakingSoda">
            <span class="material-dot" style="background:#FFFFFF"></span> Baking Soda (Base)
          </button>
          <button type="button" class="material-btn ${vinegarState.hasSoap ? 'selected' : ''}" data-vin-mat="hasSoap" style="grid-column:1/-1;">
            <span class="material-dot" style="background:#A78BFA"></span> Dish Soap (Optional — captures CO₂ as foam!)
          </button>
        </div>

        <div class="sim-actions">
          <button type="button" class="btn btn-primary" id="chem-start-vinegar" ${!canReact ? 'disabled' : ''}>▶ Start Reaction</button>
          <button type="button" class="btn btn-secondary btn-sm" id="chem-reset-vinegar">↺ Reset</button>
          <button type="button" class="btn btn-secondary btn-sm" id="chem-note-vinegar">📓 Save Note</button>
        </div>

        <div class="equation-box">CH₃COOH + NaHCO₃ → CH₃COONa + H₂O + CO₂↑</div>

        <div class="callout ${vinegarState.reacted ? 'callout-success' : 'callout-info'}">
          <span class="callout-icon">${vinegarState.reacted ? '🎉' : 'ℹ️'}</span>
          <div>
            <strong>${vinegarState.reacted ? 'Observation: Fizzing Gas Produced!' : 'Ready to React'}</strong><br/>
            ${
              vinegarState.reacted
                ? `Adding baking soda (a base) to vinegar (an acid) triggers an <strong>endothermic acid-base reaction</strong>. Carbon dioxide (CO₂) gas bubbles out rapidly${vinegarState.hasSoap ? ' and creates thick violet foam with soap!' : ' and inflates the balloon!'}`
                : 'Select both <strong>Vinegar</strong> and <strong>Baking Soda</strong>, then tap <strong>Start Reaction</strong>.'
            }
          </div>
        </div>
      `,
    };
  }

  function renderIndicatorPanel() {
    const substance = PH_SUBSTANCES.find((s) => s.id === indicatorState.substanceId) || PH_SUBSTANCES[0];
    const pointerLeft = ((substance.ph / 14) * 100).toFixed(1);
    return {
      svg: buildIndicatorSVG(substance),
      controls: `
        <h2 class="card-title">Choose a Test Substance</h2>
        <p class="card-subtitle">Select any sample, then add the universal pH indicator.</p>
        <div class="material-grid">
          ${PH_SUBSTANCES.map(
            (s) => `
              <button type="button" class="material-btn ${s.id === indicatorState.substanceId ? 'selected' : ''}" data-ph-sub="${s.id}">
                <span>${s.emoji}</span> ${s.name}
              </button>
            `
          ).join('')}
        </div>

        <div class="sim-actions">
          <button type="button" class="btn btn-primary" id="chem-add-indicator">💧 Add pH Indicator</button>
          <button type="button" class="btn btn-secondary btn-sm" id="chem-reset-indicator">↺ Reset</button>
          <button type="button" class="btn btn-secondary btn-sm" id="chem-note-indicator">📓 Save Note</button>
        </div>

        <div style="margin-top: 14px;">
          <strong style="font-size:0.84rem;">Universal pH Scale (0 = Acid • 7 = Neutral • 14 = Base)</strong>
          <div class="ph-scale-bar">
            ${indicatorState.indicatorAdded ? `<div class="ph-pointer" style="left:${pointerLeft}%"></div>` : ''}
          </div>
          <div class="ph-labels">
            <span>0 Acidic</span><span>7 Neutral</span><span>14 Basic</span>
          </div>
        </div>

        <div class="callout ${indicatorState.indicatorAdded ? 'callout-success' : 'callout-info'}" style="margin-top:12px;">
          <span class="callout-icon">${indicatorState.indicatorAdded ? '🌈' : '🧪'}</span>
          <div>
            <strong>${indicatorState.indicatorAdded ? `${substance.name} is ${substance.type} (pH ${substance.ph.toFixed(1)})` : 'Waiting for Indicator'}</strong><br/>
            ${indicatorState.indicatorAdded ? substance.note : 'Tap <strong>Add pH Indicator</strong> to see how the liquid changes colour based on acidity or alkalinity.'}
          </div>
        </div>
      `,
    };
  }

  function renderDissolvePanel() {
    const solute = SOLUTES.find((s) => s.id === dissolveState.soluteId) || SOLUTES[0];
    return {
      svg: buildDissolveSVG(solute),
      controls: `
        <h2 class="card-title">Pick a Substance to Mix</h2>
        <p class="card-subtitle">Test solubility in cold vs. warm water and stir the beaker.</p>
        <div class="material-grid">
          ${SOLUTES.map(
            (s) => `
              <button type="button" class="material-btn ${s.id === dissolveState.soluteId ? 'selected' : ''}" data-solute="${s.id}">
                <span>${s.emoji}</span> ${s.name}
              </button>
            `
          ).join('')}
        </div>

        <div style="display:flex; gap:8px; margin: 10px 0;">
          <button type="button" class="chip ${!dissolveState.warmWater ? 'active' : ''}" data-water-temp="cold">❄️ Cold Water</button>
          <button type="button" class="chip ${dissolveState.warmWater ? 'active' : ''}" data-water-temp="warm">🔥 Warm Water</button>
        </div>

        <div class="sim-actions">
          <button type="button" class="btn btn-primary" id="chem-stir-btn">🥄 Stir Mixture</button>
          <button type="button" class="btn btn-secondary btn-sm" id="chem-reset-dissolve">↺ Reset</button>
          <button type="button" class="btn btn-secondary btn-sm" id="chem-note-dissolve">📓 Save Note</button>
        </div>

        <div class="callout ${dissolveState.stirred ? (solute.kind === 'soluble' ? 'callout-success' : 'callout-warning') : 'callout-info'}" style="margin-top:12px;">
          <span class="callout-icon">${dissolveState.stirred ? '🔍' : '💧'}</span>
          <div>
            <strong>${dissolveState.stirred ? `${solute.name}: ${solute.kind === 'soluble' ? 'Soluble!' : solute.kind === 'immiscible' ? 'Immiscible (Floats)' : 'Insoluble (Sinks)'}` : 'Ready to Stir'}</strong><br/>
            ${dissolveState.stirred ? solute.desc : 'Choose water temperature and tap <strong>Stir Mixture</strong> to observe what happens to the particles.'}
          </div>
        </div>
      `,
    };
  }

  async function render() {
    const container = document.getElementById('screen-chemistry');
    if (!container) return;

    const expIdMap = {
      vinegar: 'chem-vinegar',
      indicator: 'chem-indicator',
      dissolve: 'chem-dissolve',
    };
    await window.LabDB.markExperimentVisited(expIdMap[activeTab]);

    const panel =
      activeTab === 'vinegar'
        ? renderVinegarPanel()
        : activeTab === 'indicator'
        ? renderIndicatorPanel()
        : renderDissolvePanel();

    container.innerHTML = `
      <div class="lab-intro">
        <div>
          <h1>Chemistry Experiments Lab</h1>
          <p>Select materials, trigger reactions, and learn the science safely.</p>
        </div>
      </div>

      <div class="callout callout-warning" style="margin-bottom: 14px;">
        <span class="callout-icon">🧪</span>
        <div>
          <strong>Digital Simulation Only:</strong> These experiments are safe, animated computer simulations — not real physical laboratory experiments. Never mix unknown household chemicals!
        </div>
      </div>

      <div class="chem-tabs" role="tablist" aria-label="Chemistry experiments">
        <button type="button" role="tab" aria-selected="${activeTab === 'vinegar'}" class="chem-tab ${activeTab === 'vinegar' ? 'active' : ''}" data-chem-select="vinegar">
          <span>🫧</span>Vinegar & Soda
        </button>
        <button type="button" role="tab" aria-selected="${activeTab === 'indicator'}" class="chem-tab ${activeTab === 'indicator' ? 'active' : ''}" data-chem-select="indicator">
          <span>🌈</span>pH Indicator
        </button>
        <button type="button" role="tab" aria-selected="${activeTab === 'dissolve'}" class="chem-tab ${activeTab === 'dissolve' ? 'active' : ''}" data-chem-select="dissolve">
          <span>🧂</span>Dissolving
        </button>
      </div>

      <div class="lab-layout">
        <div class="sim-stage">
          <div class="sim-svg-wrap">${panel.svg}</div>

          <div class="card" style="margin-top:14px; background:var(--vl-surface-2); box-shadow:none;">
            <h3 style="margin:0; font-size:0.92rem;">🥽 Safety Instructions (For Real-World Labs)</h3>
            <ul class="safety-list">
              <li>Always wear safety goggles when conducting hands-on science activities.</li>
              <li>Never taste, inhale directly, or touch chemical substances with bare hands.</li>
              <li>Ask a teacher or parent before trying safe kitchen-science demonstrations.</li>
            </ul>
          </div>
        </div>

        <div class="card">
          ${panel.controls}
        </div>
      </div>
    `;

    bindEvents(container);
  }

  function bindEvents(container) {
    container.querySelectorAll('[data-chem-select]').forEach((btn) => {
      btn.addEventListener('click', () => {
        activeTab = btn.dataset.chemSelect;
        render();
      });
    });

    // Vinegar events
    container.querySelectorAll('[data-vin-mat]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const key = btn.dataset.vinMat;
        vinegarState[key] = !vinegarState[key];
        vinegarState.reacted = false;
        render();
      });
    });

    const startVin = document.getElementById('chem-start-vinegar');
    if (startVin) {
      startVin.addEventListener('click', async () => {
        if (!vinegarState.hasVinegar || !vinegarState.hasBakingSoda) return;
        vinegarState.reacted = true;
        const res = await window.LabDB.markExperimentCompleted('chem-vinegar');
        if (res && res.newlyCompleted) {
          await window.LabDB.logActivity('experiment', 'Completed Vinegar & Baking Soda Lab', 'Observed CO₂ gas evolution!', '🫧');
          window.LabUI.toast('Experiment completed & saved!', 'success');
        }
        render();
      });
    }

    const resetVin = document.getElementById('chem-reset-vinegar');
    if (resetVin) {
      resetVin.addEventListener('click', () => {
        vinegarState.hasVinegar = true;
        vinegarState.hasBakingSoda = false;
        vinegarState.hasSoap = false;
        vinegarState.reacted = false;
        render();
      });
    }

    const noteVin = document.getElementById('chem-note-vinegar');
    if (noteVin) {
      noteVin.addEventListener('click', () => {
        window.NotebookModule.openEditor({
          experimentName: 'Vinegar and Baking Soda Reaction',
          category: 'chemistry',
          observations: vinegarState.reacted
            ? 'Mixing vinegar and baking soda caused rapid fizzing bubbles, cooled the flask slightly (~2°C drop), and produced CO₂ gas.'
            : 'Prepared vinegar and baking soda materials in the digital flask.',
          conclusions: 'An acid reacts with a base carbonate to release carbon dioxide gas (CO₂), water, and a salt.',
        });
      });
    }

    // Indicator events
    container.querySelectorAll('[data-ph-sub]').forEach((btn) => {
      btn.addEventListener('click', () => {
        indicatorState.substanceId = btn.dataset.phSub;
        indicatorState.indicatorAdded = false;
        render();
      });
    });

    const addInd = document.getElementById('chem-add-indicator');
    if (addInd) {
      addInd.addEventListener('click', async () => {
        indicatorState.indicatorAdded = true;
        const sub = PH_SUBSTANCES.find((s) => s.id === indicatorState.substanceId);
        const res = await window.LabDB.markExperimentCompleted('chem-indicator');
        if (res && res.newlyCompleted) {
          await window.LabDB.logActivity('experiment', 'Completed pH Indicator Lab', `Tested ${sub ? sub.name : 'sample'} on the pH scale!`, '🌈');
          window.LabUI.toast('pH Indicator Lab completed!', 'success');
        }
        render();
      });
    }

    const resetInd = document.getElementById('chem-reset-indicator');
    if (resetInd) {
      resetInd.addEventListener('click', () => {
        indicatorState.indicatorAdded = false;
        render();
      });
    }

    const noteInd = document.getElementById('chem-note-indicator');
    if (noteInd) {
      noteInd.addEventListener('click', () => {
        const sub = PH_SUBSTANCES.find((s) => s.id === indicatorState.substanceId) || PH_SUBSTANCES[0];
        window.NotebookModule.openEditor({
          experimentName: 'Acid & Base pH Indicator Test',
          category: 'chemistry',
          observations: `Added universal pH indicator to ${sub.name}. It measured pH ${sub.ph.toFixed(1)} (${sub.type}).`,
          conclusions: 'Acids have a pH below 7 (red/orange), neutral water is pH 7 (green), and bases have a pH above 7 (cyan/blue/purple).',
        });
      });
    }

    // Dissolving events
    container.querySelectorAll('[data-solute]').forEach((btn) => {
      btn.addEventListener('click', () => {
        dissolveState.soluteId = btn.dataset.solute;
        dissolveState.stirred = false;
        render();
      });
    });

    container.querySelectorAll('[data-water-temp]').forEach((btn) => {
      btn.addEventListener('click', () => {
        dissolveState.warmWater = btn.dataset.waterTemp === 'warm';
        render();
      });
    });

    const stirBtn = document.getElementById('chem-stir-btn');
    if (stirBtn) {
      stirBtn.addEventListener('click', async () => {
        dissolveState.stirred = true;
        const solute = SOLUTES.find((s) => s.id === dissolveState.soluteId);
        const res = await window.LabDB.markExperimentCompleted('chem-dissolve');
        if (res && res.newlyCompleted) {
          await window.LabDB.logActivity('experiment', 'Completed Dissolving Lab', `Tested ${solute ? solute.name : 'substance'} in water!`, '🧂');
          window.LabUI.toast('Dissolving Lab completed!', 'success');
        }
        render();
      });
    }

    const resetDis = document.getElementById('chem-reset-dissolve');
    if (resetDis) {
      resetDis.addEventListener('click', () => {
        dissolveState.stirred = false;
        dissolveState.warmWater = false;
        render();
      });
    }

    const noteDis = document.getElementById('chem-note-dissolve');
    if (noteDis) {
      noteDis.addEventListener('click', () => {
        const solute = SOLUTES.find((s) => s.id === dissolveState.soluteId) || SOLUTES[0];
        window.NotebookModule.openEditor({
          experimentName: 'Dissolving Substances in Water',
          category: 'chemistry',
          observations: `Stirred ${solute.name} in ${dissolveState.warmWater ? 'warm' : 'cold'} water. Result: ${solute.kind}.`,
          conclusions: solute.desc,
        });
      });
    }
  }

  window.ChemistryLab = {
    render,
    selectExperiment,
  };
})();
