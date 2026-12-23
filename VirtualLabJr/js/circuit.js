/**
 * VirtualLab Jr. — Interactive Electrical Circuit Simulator (SVG + JS)
 * Students can connect/disconnect the battery, wires, switch, and bulb,
 * toggle power ON/OFF, inspect complete/incomplete states, and watch
 * animated current flow and bulb glow when the circuit is closed.
 */

(function () {
  'use strict';

  const state = {
    battery: true,
    wireTop: false,
    wireBottom: false,
    bulb: true,
    switchPlaced: true,
    switchOn: false,
  };

  let initialized = false;

  function evaluateCircuit() {
    const missing = [];
    if (!state.battery) missing.push('Battery (9V)');
    if (!state.wireTop) missing.push('Top connecting wire');
    if (!state.wireBottom) missing.push('Bottom connecting wire');
    if (!state.bulb) missing.push('Light bulb');
    if (!state.switchPlaced) missing.push('Switch');

    if (missing.length > 0) {
      return {
        isComplete: false,
        title: 'Incomplete Circuit',
        badge: 'OPEN CIRCUIT',
        badgeClass: 'badge-warning',
        calloutClass: 'callout-warning',
        voltage: state.battery ? '9.0 V' : '0.0 V',
        current: '0.00 A',
        message: 'Missing or disconnected: ' + missing.join(', ') + '. Tap the glowing dashed spots on the diagram or use the component buttons to connect them.',
      };
    }

    if (!state.switchOn) {
      return {
        isComplete: false,
        title: 'All Components Connected — Switch is OFF',
        badge: 'SWITCH OFF',
        badgeClass: 'badge-blue',
        calloutClass: 'callout-info',
        voltage: '9.0 V',
        current: '0.00 A',
        message: 'Great job connecting every part! Because the switch is open (OFF), there is a gap in the loop so electrons cannot flow. Flip the switch ON to close the circuit!',
      };
    }

    return {
      isComplete: true,
      title: 'Complete Closed Circuit! 💡',
      badge: 'COMPLETE CIRCUIT',
      badgeClass: 'badge-success',
      calloutClass: 'callout-success',
      voltage: '9.0 V',
      current: '0.45 A',
      message: 'Electric current flows continuously from the battery through the closed switch and the bulb filament, producing light and warmth, then returns to the battery!',
    };
  }

  function buildCircuitSVG(status) {
    const flowing = status.isComplete;
    const wireColor = flowing ? '#06B6D4' : '#3B82F6';
    const openStroke = '#94A3B8';

    return `
      <svg viewBox="0 0 560 320" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Interactive electrical circuit diagram">
        <defs>
          <radialGradient id="bulbGlowGrad" cx="50%" cy="50%" r="50%">
            <stop offset="0%" stop-color="#FEF08A" stop-opacity="0.98"/>
            <stop offset="35%" stop-color="#FDE047" stop-opacity="0.65"/>
            <stop offset="70%" stop-color="#F59E0B" stop-opacity="0.18"/>
            <stop offset="100%" stop-color="#F59E0B" stop-opacity="0"/>
          </radialGradient>
          <linearGradient id="batteryBody" x1="0%" y1="0%" x2="0%" y2="100%">
            <stop offset="0%" stop-color="#2563EB"/>
            <stop offset="65%" stop-color="#4F46E5"/>
            <stop offset="100%" stop-color="#7C3AED"/>
          </linearGradient>
          <linearGradient id="glassGrad" x1="0%" y1="0%" x2="100%" y2="100%">
            <stop offset="0%" stop-color="${flowing ? '#FEF9C3' : '#E2E8F0'}"/>
            <stop offset="100%" stop-color="${flowing ? '#FACC15' : '#CBD5E1'}"/>
          </linearGradient>
        </defs>

        <!-- Subtle Lab Workbench Grid -->
        <pattern id="labGrid" width="28" height="28" patternUnits="userSpaceOnUse">
          <path d="M 28 0 L 0 0 0 28" fill="none" stroke="rgba(99,102,241,0.1)" stroke-width="1"/>
        </pattern>
        <rect width="560" height="320" fill="url(#labGrid)"/>

        <!-- Left & Right fixed vertical posts -->
        <line x1="90" y1="80" x2="90" y2="240" stroke="${state.battery ? wireColor : openStroke}" stroke-width="6" stroke-linecap="round"/>
        <line x1="470" y1="80" x2="470" y2="240" stroke="${state.bulb ? wireColor : openStroke}" stroke-width="6" stroke-linecap="round"/>

        <!-- TOP WIRE (clickable) -->
        <g class="circuit-node" data-circuit-toggle="wireTop" role="button" tabindex="0" aria-label="Toggle top connecting wire">
          <rect x="115" y="54" width="330" height="52" rx="14" fill="transparent"/>
          ${
            state.wireTop
              ? `
                <line x1="90" y1="80" x2="470" y2="80" stroke="${wireColor}" stroke-width="7" stroke-linecap="round"/>
                ${flowing ? `<line x1="90" y1="80" x2="470" y2="80" stroke="#FEF08A" stroke-width="4" stroke-linecap="round" class="wire-flow"/>` : ''}
                <rect x="234" y="42" width="92" height="22" rx="11" fill="#10B981"/>
                <text x="280" y="57" text-anchor="middle" font-size="11" font-weight="700" fill="#FFFFFF">Wire A: ON</text>
              `
              : `
                <line x1="90" y1="80" x2="210" y2="80" stroke="${openStroke}" stroke-width="5" stroke-dasharray="8 6"/>
                <line x1="350" y1="80" x2="470" y2="80" stroke="${openStroke}" stroke-width="5" stroke-dasharray="8 6"/>
                <rect x="215" y="64" width="130" height="32" rx="16" fill="#FEF3C7" stroke="#F59E0B" stroke-width="2" stroke-dasharray="5 3"/>
                <text x="280" y="84" text-anchor="middle" font-size="12" font-weight="700" fill="#B45309">+ Connect Wire A</text>
              `
          }
        </g>

        <!-- BOTTOM WIRE LEFT & RIGHT (clickable) -->
        <g class="circuit-node" data-circuit-toggle="wireBottom" role="button" tabindex="0" aria-label="Toggle bottom connecting wire">
          <rect x="108" y="216" width="110" height="48" rx="12" fill="transparent"/>
          <rect x="342" y="216" width="118" height="48" rx="12" fill="transparent"/>
          ${
            state.wireBottom
              ? `
                <line x1="90" y1="240" x2="225" y2="240" stroke="${wireColor}" stroke-width="7" stroke-linecap="round"/>
                <line x1="335" y1="240" x2="470" y2="240" stroke="${wireColor}" stroke-width="7" stroke-linecap="round"/>
                ${
                  flowing
                    ? `
                      <line x1="470" y1="240" x2="335" y2="240" stroke="#FEF08A" stroke-width="4" stroke-linecap="round" class="wire-flow"/>
                      <line x1="225" y1="240" x2="90" y2="240" stroke="#FEF08A" stroke-width="4" stroke-linecap="round" class="wire-flow"/>
                    `
                    : ''
                }
                <rect x="116" y="256" width="84" height="22" rx="11" fill="#10B981"/>
                <text x="158" y="271" text-anchor="middle" font-size="11" font-weight="700" fill="#FFFFFF">Wire B: ON</text>
              `
              : `
                <line x1="90" y1="240" x2="225" y2="240" stroke="${openStroke}" stroke-width="5" stroke-dasharray="8 6"/>
                <line x1="335" y1="240" x2="470" y2="240" stroke="${openStroke}" stroke-width="5" stroke-dasharray="8 6"/>
                <rect x="108" y="254" width="118" height="28" rx="14" fill="#FEF3C7" stroke="#F59E0B" stroke-width="2" stroke-dasharray="5 3"/>
                <text x="167" y="272" text-anchor="middle" font-size="11" font-weight="700" fill="#B45309">+ Connect Wire B</text>
              `
          }
        </g>

        <!-- Current animation vertical legs -->
        ${
          flowing
            ? `
              <line x1="470" y1="80" x2="470" y2="240" stroke="#FEF08A" stroke-width="4" stroke-linecap="round" class="wire-flow"/>
              <line x1="90" y1="240" x2="90" y2="80" stroke="#FEF08A" stroke-width="4" stroke-linecap="round" class="wire-flow"/>
            `
            : ''
        }

        <!-- Terminal Joints -->
        <circle cx="90" cy="80" r="6" fill="#0F172A"/>
        <circle cx="470" cy="80" r="6" fill="#0F172A"/>
        <circle cx="90" cy="240" r="6" fill="#0F172A"/>
        <circle cx="470" cy="240" r="6" fill="#0F172A"/>

        <!-- BATTERY (left) -->
        <g class="circuit-node" data-circuit-toggle="battery" role="button" tabindex="0" aria-label="Toggle battery">
          ${
            state.battery
              ? `
                <rect x="64" y="122" width="52" height="78" rx="10" fill="url(#batteryBody)" stroke="#1E1B4B" stroke-width="2.5"/>
                <rect x="78" y="112" width="24" height="11" rx="3" fill="#F59E0B"/>
                <text x="90" y="146" text-anchor="middle" font-size="16" font-weight="900" fill="#FDE047">+</text>
                <text x="90" y="166" text-anchor="middle" font-size="12" font-weight="800" fill="#FFFFFF">9V</text>
                <text x="90" y="189" text-anchor="middle" font-size="18" font-weight="900" fill="#FFFFFF">−</text>
                <text x="90" y="216" text-anchor="middle" font-size="11" font-weight="700" fill="#475569">Battery</text>
              `
              : `
                <rect x="60" y="118" width="60" height="84" rx="12" fill="#FEF3C7" stroke="#F59E0B" stroke-width="2.5" stroke-dasharray="6 4"/>
                <text x="90" y="156" text-anchor="middle" font-size="11" font-weight="800" fill="#B45309">+ Add</text>
                <text x="90" y="172" text-anchor="middle" font-size="11" font-weight="800" fill="#B45309">Battery</text>
              `
          }
        </g>

        <!-- BULB (right) -->
        <g class="circuit-node" data-circuit-toggle="bulb" role="button" tabindex="0" aria-label="Toggle light bulb">
          ${
            state.bulb
              ? `
                ${flowing ? `<circle cx="470" cy="152" r="76" fill="url(#bulbGlowGrad)" class="bulb-glow-anim"/>` : ''}
                <!-- Glass dome -->
                <circle cx="470" cy="152" r="32" fill="url(#glassGrad)" stroke="${flowing ? '#F59E0B' : '#64748B'}" stroke-width="2.8"/>
                <!-- Filament -->
                <path d="M461 174 L461 154 L466 146 L470 154 L474 146 L479 154 L479 174" fill="none" stroke="${flowing ? '#EA580C' : '#64748B'}" stroke-width="2.6" stroke-linejoin="round"/>
                <!-- Screw base -->
                <rect x="455" y="178" width="30" height="20" rx="5" fill="#475569"/>
                <line x1="455" y1="184" x2="485" y2="184" stroke="#94A3B8" stroke-width="2"/>
                <line x1="455" y1="190" x2="485" y2="190" stroke="#94A3B8" stroke-width="2"/>
                <circle cx="470" cy="201" r="6" fill="#334155"/>
                ${
                  flowing
                    ? `
                      <g stroke="#F59E0B" stroke-width="3" stroke-linecap="round">
                        <line x1="470" y1="100" x2="470" y2="112"/>
                        <line x1="420" y1="152" x2="432" y2="152"/>
                        <line x1="508" y1="152" x2="520" y2="152"/>
                        <line x1="433" y1="115" x2="442" y2="124"/>
                        <line x1="498" y1="124" x2="507" y2="115"/>
                      </g>
                    `
                    : ''
                }
                <text x="470" y="224" text-anchor="middle" font-size="11" font-weight="700" fill="#475569">${flowing ? 'LIT 💡' : 'Bulb'}</text>
              `
              : `
                <rect x="438" y="122" width="64" height="74" rx="14" fill="#FEF3C7" stroke="#F59E0B" stroke-width="2.5" stroke-dasharray="6 4"/>
                <text x="470" y="156" text-anchor="middle" font-size="11" font-weight="800" fill="#B45309">+ Add</text>
                <text x="470" y="172" text-anchor="middle" font-size="11" font-weight="800" fill="#B45309">Bulb</text>
              `
          }
        </g>

        <!-- SWITCH (bottom center) -->
        <g class="circuit-node" data-circuit-toggle="switchState" role="button" tabindex="0" aria-label="Toggle switch ON or OFF">
          <rect x="220" y="206" width="120" height="72" rx="14" fill="transparent"/>
          ${
            state.switchPlaced
              ? `
                <rect x="225" y="226" width="110" height="28" rx="14" fill="#E2E8F0" stroke="#64748B" stroke-width="2"/>
                <circle cx="242" cy="240" r="8" fill="${state.switchOn ? '#10B981' : '#EF4444'}"/>
                <circle cx="318" cy="240" r="8" fill="${state.switchOn ? '#10B981' : '#64748B'}"/>
                <!-- Switch arm -->
                <line x1="242" y1="240" x2="${state.switchOn ? 318 : 302}" y2="${state.switchOn ? 240 : 206}" stroke="${state.switchOn ? '#059669' : '#DC2626'}" stroke-width="7" stroke-linecap="round"/>
                <circle cx="${state.switchOn ? 318 : 302}" cy="${state.switchOn ? 240 : 206}" r="5" fill="#FFFFFF" stroke="${state.switchOn ? '#059669' : '#DC2626'}" stroke-width="2"/>
                <text x="280" y="274" text-anchor="middle" font-size="12" font-weight="800" fill="${state.switchOn ? '#059669' : '#DC2626'}">
                  Switch: ${state.switchOn ? 'ON (Closed)' : 'OFF (Open)'}
                </text>
              `
              : `
                <rect x="222" y="222" width="116" height="36" rx="14" fill="#FEF3C7" stroke="#F59E0B" stroke-width="2.5" stroke-dasharray="6 4"/>
                <text x="280" y="244" text-anchor="middle" font-size="11" font-weight="800" fill="#B45309">+ Add Switch</text>
              `
          }
        </g>

        <!-- Electron flow indicator legend -->
        <g transform="translate(178, 128)">
          <rect width="204" height="58" rx="14" fill="rgba(255,255,255,0.9)" stroke="${flowing ? '#10B981' : '#CBD5E1'}" stroke-width="1.5"/>
          <text x="102" y="24" text-anchor="middle" font-size="12" font-weight="800" fill="${flowing ? '#047857' : '#475569'}">
            ${flowing ? '⚡ Current Flowing!' : '⏸ No Current Flow'}
          </text>
          <text x="102" y="42" text-anchor="middle" font-size="11" font-weight="600" fill="#64748B">
            ${flowing ? '9.0 V • 0.45 A • Bulb ON' : 'Complete the loop & flip ON'}
          </text>
        </g>
      </svg>
    `;
  }

  async function render() {
    const container = document.getElementById('screen-circuit');
    if (!container) return;

    if (!initialized) {
      initialized = true;
      await window.LabDB.markExperimentVisited('circuit-basic');
    }

    const status = evaluateCircuit();
    const allConnected = state.battery && state.wireTop && state.wireBottom && state.bulb && state.switchPlaced;

    container.innerHTML = `
      <div class="lab-intro">
        <div>
          <h1>Electrical Circuit Simulator</h1>
          <p>Tap diagram components or use the panel below to build a closed circuit.</p>
        </div>
        <span class="badge ${status.badgeClass}">${status.badge}</span>
      </div>

      <div class="callout callout-info" style="margin-bottom: 14px;">
        <span class="callout-icon">⚠️</span>
        <div><strong>Digital Simulation:</strong> This interactive diagram safely simulates low-voltage DC electricity. Never experiment with household mains power!</div>
      </div>

      <div class="lab-layout">
        <div class="sim-stage">
          <div class="sim-svg-wrap" id="circuit-svg-wrap">
            ${buildCircuitSVG(status)}
          </div>

          <div class="sim-status-strip">
            <div>
              <strong style="font-size:0.9rem;">${status.title}</strong>
            </div>
            <div class="sim-meters">
              <span>⚡ ${status.voltage}</span>
              <span>🔌 ${status.current}</span>
            </div>
          </div>

          <div class="callout ${status.calloutClass}" style="margin-top: 12px;">
            <span class="callout-icon">${status.isComplete ? '✅' : '💡'}</span>
            <div>${status.message}</div>
          </div>
        </div>

        <div class="card">
          <div class="card-header">
            <div>
              <h2 class="card-title">Circuit Components</h2>
              <p class="card-subtitle">Connect all 5 parts, then switch ON.</p>
            </div>
          </div>

          <div class="component-toggles">
            <button type="button" class="comp-btn ${state.battery ? 'connected' : ''}" data-comp="battery">
              <span>🔋 Battery 9V</span>
              <span class="comp-state">${state.battery ? 'ON' : 'OFF'}</span>
            </button>
            <button type="button" class="comp-btn ${state.bulb ? 'connected' : ''}" data-comp="bulb">
              <span>💡 Light Bulb</span>
              <span class="comp-state">${state.bulb ? 'ON' : 'OFF'}</span>
            </button>
            <button type="button" class="comp-btn ${state.wireTop ? 'connected' : ''}" data-comp="wireTop">
              <span>〰️ Wire A (Top)</span>
              <span class="comp-state">${state.wireTop ? 'ON' : 'OFF'}</span>
            </button>
            <button type="button" class="comp-btn ${state.wireBottom ? 'connected' : ''}" data-comp="wireBottom">
              <span>〰️ Wire B (Bot)</span>
              <span class="comp-state">${state.wireBottom ? 'ON' : 'OFF'}</span>
            </button>
            <button type="button" class="comp-btn ${state.switchPlaced ? 'connected' : ''}" data-comp="switchPlaced" style="grid-column: 1 / -1;">
              <span>🎚️ Control Switch</span>
              <span class="comp-state">${state.switchPlaced ? 'CONNECTED' : 'REMOVED'}</span>
            </button>
          </div>

          <button type="button" class="switch-toggle-btn ${state.switchOn && state.switchPlaced ? 'is-on' : ''}" id="circuit-power-btn" ${!state.switchPlaced ? 'disabled' : ''}>
            <span>${state.switchOn ? '🟢 Switch is ON — Tap to Turn OFF' : '⚪ Switch is OFF — Tap to Turn ON'}</span>
          </button>

          <div class="sim-actions">
            <button type="button" class="btn btn-primary btn-sm" id="circuit-auto-build-btn">⚡ Auto-Connect All</button>
            <button type="button" class="btn btn-secondary btn-sm" id="circuit-reset-btn">↺ Reset</button>
            <button type="button" class="btn btn-secondary btn-sm" id="circuit-save-note-btn">📓 Save Observation</button>
          </div>

          <hr style="border:none; border-top:1px solid var(--vl-border); margin:16px 0;" />
          <h3 style="margin:0 0 6px; font-size:0.95rem;">How It Works</h3>
          <p style="margin:0; font-size:0.84rem; color:var(--vl-text-secondary); line-height:1.5;">
            A bulb lights up only when electricity has an unbroken path called a <strong>closed circuit</strong>.
            The battery pushes charges through Wire A, into the bulb filament (turning electrical energy into light),
            through the closed switch, and back along Wire B to the battery.
          </p>
          ${
            allConnected && status.isComplete
              ? `<div class="badge badge-success" style="margin-top:10px;">🏅 Experiment Complete & Saved!</div>`
              : ''
          }
        </div>
      </div>
    `;

    bindEvents(container, status);

    if (status.isComplete) {
      const res = await window.LabDB.markExperimentCompleted('circuit-basic', { lastVoltage: '9.0V' });
      if (res && res.newlyCompleted) {
        await window.LabDB.logActivity('experiment', 'Completed Circuit Simulator', 'Built a closed circuit and lit the bulb!', '⚡');
        window.LabUI.toast('Circuit Simulator completed! Progress saved.', 'success');
      }
    }
  }

  function toggleKey(key) {
    if (key === 'switchState') {
      if (!state.switchPlaced) {
        state.switchPlaced = true;
      } else {
        state.switchOn = !state.switchOn;
      }
    } else if (Object.prototype.hasOwnProperty.call(state, key)) {
      state[key] = !state[key];
      if (key === 'switchPlaced' && !state.switchPlaced) {
        state.switchOn = false;
      }
    }
    render();
  }

  function bindEvents(container, status) {
    container.querySelectorAll('[data-circuit-toggle]').forEach((el) => {
      el.addEventListener('click', () => toggleKey(el.dataset.circuitToggle));
      el.addEventListener('keydown', (e) => {
        if (e.key === 'Enter' || e.key === ' ') {
          e.preventDefault();
          toggleKey(el.dataset.circuitToggle);
        }
      });
    });

    container.querySelectorAll('[data-comp]').forEach((btn) => {
      btn.addEventListener('click', () => toggleKey(btn.dataset.comp));
    });

    const powerBtn = document.getElementById('circuit-power-btn');
    if (powerBtn) {
      powerBtn.addEventListener('click', () => {
        if (!state.switchPlaced) return;
        state.switchOn = !state.switchOn;
        render();
      });
    }

    const autoBtn = document.getElementById('circuit-auto-build-btn');
    if (autoBtn) {
      autoBtn.addEventListener('click', () => {
        state.battery = true;
        state.wireTop = true;
        state.wireBottom = true;
        state.bulb = true;
        state.switchPlaced = true;
        state.switchOn = true;
        window.LabUI.toast('All circuit components connected!', 'info');
        render();
      });
    }

    const resetBtn = document.getElementById('circuit-reset-btn');
    if (resetBtn) {
      resetBtn.addEventListener('click', () => {
        state.battery = true;
        state.wireTop = false;
        state.wireBottom = false;
        state.bulb = true;
        state.switchPlaced = true;
        state.switchOn = false;
        render();
      });
    }

    const saveNoteBtn = document.getElementById('circuit-save-note-btn');
    if (saveNoteBtn) {
      saveNoteBtn.addEventListener('click', () => {
        window.NotebookModule.openEditor({
          experimentName: 'Electrical Circuit Simulator',
          category: 'circuit',
          observations: status.isComplete
            ? 'All components (battery, wires, switch, bulb) were connected and the switch was turned ON. The bulb lit up brightly at 9.0V and 0.45A.'
            : 'The circuit was incomplete (' + status.title + '). Current remained at 0.00A and the bulb did not light.',
          conclusions: status.isComplete
            ? 'Electric current flows only through a complete, closed circuit loop.'
            : 'Any gap or open switch stops electric current from reaching the bulb.',
        });
      });
    }
  }

  window.CircuitLab = {
    render,
    resetVisitFlag: () => { initialized = false; },
  };
})();
