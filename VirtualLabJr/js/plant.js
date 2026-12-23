/**
 * VirtualLab Jr. — Interactive Plant Growth Simulator (SVG + JS)
 * Students adjust Water & Sunlight levels, advance days or auto-grow,
 * observe 6 plant growth stages, and see real biological effects of
 * insufficient water, overwatering, low sunlight, or optimal conditions.
 */

(function () {
  'use strict';

  const STAGES = [
    { id: 1, name: 'Seed', minGrowth: 0 },
    { id: 2, name: 'Germination', minGrowth: 15 },
    { id: 3, name: 'Sprout', minGrowth: 32 },
    { id: 4, name: 'Young Plant', minGrowth: 54 },
    { id: 5, name: 'Flowering', minGrowth: 76 },
    { id: 6, name: 'Mature Plant', minGrowth: 94 },
  ];

  const state = {
    water: 60,
    sunlight: 65,
    day: 1,
    growth: 18,
    health: 88,
  };

  let autoTimer = null;

  function getStage(growth) {
    let stage = STAGES[0];
    STAGES.forEach((s) => {
      if (growth >= s.minGrowth) stage = s;
    });
    return stage;
  }

  function analyzeConditions() {
    const { water, sunlight } = state;
    if (water < 25 && sunlight < 25) {
      return {
        status: 'Critical — Needs Water & Sunlight',
        badge: 'badge-danger',
        callout: 'callout-danger',
        growthDelta: 0.5,
        healthDelta: -10,
        message: 'Without enough water and sunlight, photosynthesis stops and the plant cannot grow.',
        visual: 'wilt-pale',
      };
    }
    if (water < 25) {
      return {
        status: 'Dry — Insufficient Water',
        badge: 'badge-warning',
        callout: 'callout-warning',
        growthDelta: 1.5,
        healthDelta: -8,
        message: 'The soil is too dry! Leaves begin to droop because water carries minerals and keeps cells firm.',
        visual: 'wilt',
      };
    }
    if (water > 86) {
      return {
        status: 'Waterlogged — Too Much Water',
        badge: 'badge-warning',
        callout: 'callout-warning',
        growthDelta: 2,
        healthDelta: -6,
        message: 'Excess water pushes air out of the soil, stressing the roots and slowing growth.',
        visual: 'flood',
      };
    }
    if (sunlight < 25) {
      return {
        status: 'Shaded — Insufficient Sunlight',
        badge: 'badge-warning',
        callout: 'callout-warning',
        growthDelta: 2,
        healthDelta: -7,
        message: 'Leaves look pale yellow-green because plants need sunlight to power chlorophyll and make food.',
        visual: 'pale',
      };
    }
    if (sunlight > 90 && water < 42) {
      return {
        status: 'Scorching — Hot Sun & Low Water',
        badge: 'badge-danger',
        callout: 'callout-danger',
        growthDelta: 2,
        healthDelta: -7,
        message: 'Intense sunlight causes water to evaporate quickly. Increase water to protect the leaves!',
        visual: 'wilt',
      };
    }
    return {
      status: 'Healthy Optimal Growth! 🌿',
      badge: 'badge-success',
      callout: 'callout-success',
      growthDelta: 14,
      healthDelta: 6,
      message: 'Perfect balance of water and sunlight! Photosynthesis is active and releasing oxygen (O₂).',
      visual: 'healthy',
    };
  }

  function buildPlantSVG(stage, cond) {
    const sunOpacity = Math.max(0.18, state.sunlight / 100);
    const skyLight = state.sunlight < 25 ? '#94A3B8' : state.sunlight < 50 ? '#BAE6FD' : '#7DD3FC';
    const soilColor = state.water < 25 ? '#B4835A' : state.water > 85 ? '#3E2723' : '#6D4C41';
    const leafColor =
      cond.visual === 'pale' || cond.visual === 'wilt-pale'
        ? '#C5E1A5'
        : cond.visual === 'wilt'
        ? '#9CCC65'
        : '#22C55E';
    const leafDark = cond.visual === 'pale' ? '#AED581' : '#15803D';
    const stemHeight = Math.round(14 + (state.growth / 100) * 112);
    const topY = 228 - stemHeight;
    const droop = cond.visual === 'wilt' || cond.visual === 'wilt-pale' ? 14 : 0;

    // Raindrops scaled by water slider
    const dropCount = state.water >= 40 ? Math.min(8, Math.round(state.water / 12)) : 0;
    const rainDrops = Array.from({ length: dropCount })
      .map((_, i) => {
        const x = 115 + i * 24;
        const delay = (i * 0.17).toFixed(2);
        return `<path d="M${x} 54 C${x - 4} 62 ${x - 4} 66 ${x} 66 C${x + 4} 66 ${x + 4} 62 ${x} 54 Z" fill="#38BDF8" class="rain-drop" style="animation-delay:${delay}s"/>`;
      })
      .join('');

    // Photosynthesis O2 bubbles when healthy & stage >= 3
    const o2Bubbles =
      cond.visual === 'healthy' && stage.id >= 3
        ? `
          <g class="o2-float">
            <circle cx="164" cy="${topY + 20}" r="8" fill="rgba(255,255,255,0.88)"/>
            <text x="164" y="${topY + 23}" text-anchor="middle" font-size="7" font-weight="900" fill="#0284C7">O₂</text>
          </g>
          <g class="o2-float" style="animation-delay:1.2s">
            <circle cx="242" cy="${topY + 12}" r="8" fill="rgba(255,255,255,0.88)"/>
            <text x="242" y="${topY + 15}" text-anchor="middle" font-size="7" font-weight="900" fill="#0284C7">O₂</text>
          </g>
        `
        : '';

    return `
      <svg viewBox="0 0 400 300" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Virtual plant growth illustration">
        <defs>
          <linearGradient id="skyGrad" x1="0%" y1="0%" x2="0%" y2="100%">
            <stop offset="0%" stop-color="${skyLight}"/>
            <stop offset="100%" stop-color="#F0F9FF"/>
          </linearGradient>
        </defs>

        <!-- Sky -->
        <rect width="400" height="300" fill="url(#skyGrad)"/>

        <!-- Soft Cloud -->
        <g fill="#FFFFFF" opacity="${state.sunlight < 40 ? 0.92 : 0.68}">
          <circle cx="76" cy="54" r="18"/>
          <circle cx="96" cy="48" r="22"/>
          <circle cx="118" cy="56" r="16"/>
          <rect x="74" y="54" width="46" height="18" rx="9"/>
        </g>

        <!-- Sun -->
        <g opacity="${sunOpacity}">
          <g class="sun-spin">
            ${Array.from({ length: 8 })
              .map((_, i) => {
                const a = (i * 45 * Math.PI) / 180;
                const x1 = 332 + Math.cos(a) * 30;
                const y1 = 58 + Math.sin(a) * 30;
                const x2 = 332 + Math.cos(a) * 42;
                const y2 = 58 + Math.sin(a) * 42;
                return `<line x1="${x1.toFixed(1)}" y1="${y1.toFixed(1)}" x2="${x2.toFixed(1)}" y2="${y2.toFixed(1)}" stroke="#F59E0B" stroke-width="4" stroke-linecap="round"/>`;
              })
              .join('')}
          </g>
          <circle cx="332" cy="58" r="23" fill="#FDE047" stroke="#F59E0B" stroke-width="2.5"/>
        </g>

        <!-- Raindrops -->
        ${rainDrops}

        <!-- Garden Ground -->
        <rect x="0" y="232" width="400" height="68" fill="#86EFAC"/>
        <ellipse cx="200" cy="240" rx="140" ry="18" fill="${soilColor}"/>
        ${
          state.water > 86
            ? `<ellipse cx="200" cy="239" rx="112" ry="8" fill="#38BDF8" opacity="0.55"/>`
            : ''
        }

        <!-- Terracotta Pot -->
        <path d="M138 236 L262 236 L248 292 L152 292 Z" fill="#EA580C" stroke="#C2410C" stroke-width="2"/>
        <rect x="130" y="226" width="140" height="16" rx="6" fill="#F97316" stroke="#C2410C" stroke-width="2"/>
        <ellipse cx="200" cy="234" rx="58" ry="6" fill="${soilColor}"/>

        <!-- Growing Plant -->
        <g class="${stage.id >= 3 && cond.visual === 'healthy' ? 'plant-sway' : ''}">
          ${
            stage.id === 1
              ? `
                <!-- Seed buried lightly in soil -->
                <ellipse cx="200" cy="232" rx="10" ry="7" fill="#D97706" stroke="#92400E" stroke-width="2"/>
                <path d="M196 232 Q200 227 204 232" stroke="#FEF3C7" stroke-width="1.5" fill="none"/>
              `
              : `
                <!-- Stem -->
                <path d="M200 232 Q${200 + droop * 0.4} ${232 - stemHeight * 0.5} ${200 + droop * 0.25} ${topY}" fill="none" stroke="${leafDark}" stroke-width="${Math.min(10, 4 + stage.id)}" stroke-linecap="round"/>

                <!-- First pair of leaves (Stage 2+) -->
                <path d="M200 ${232 - stemHeight * 0.45} C164 ${224 - stemHeight * 0.55 + droop} 150 ${202 - stemHeight * 0.5 + droop} 162 ${194 - stemHeight * 0.45 + droop} C178 ${196 - stemHeight * 0.4 + droop} 192 ${212 - stemHeight * 0.45} 200 ${232 - stemHeight * 0.45} Z" fill="${leafColor}" stroke="${leafDark}" stroke-width="1.5"/>
                <path d="M200 ${232 - stemHeight * 0.45} C236 ${224 - stemHeight * 0.55 + droop} 250 ${202 - stemHeight * 0.5 + droop} 238 ${194 - stemHeight * 0.45 + droop} C222 ${196 - stemHeight * 0.4 + droop} 208 ${212 - stemHeight * 0.45} 200 ${232 - stemHeight * 0.45} Z" fill="${leafColor}" stroke="${leafDark}" stroke-width="1.5"/>

                ${
                  stage.id >= 3
                    ? `
                      <!-- Second pair of larger leaves -->
                      <path d="M200 ${topY + 24} C156 ${topY + 14 + droop} 140 ${topY - 8 + droop} 156 ${topY - 14 + droop} C174 ${topY - 12 + droop} 192 ${topY + 6} 200 ${topY + 24} Z" fill="${leafColor}" stroke="${leafDark}" stroke-width="1.5"/>
                      <path d="M200 ${topY + 24} C244 ${topY + 14 + droop} 260 ${topY - 8 + droop} 244 ${topY - 14 + droop} C226 ${topY - 12 + droop} 208 ${topY + 6} 200 ${topY + 24} Z" fill="${leafColor}" stroke="${leafDark}" stroke-width="1.5"/>
                    `
                    : ''
                }

                ${
                  stage.id >= 4
                    ? `
                      <!-- Upper crown leaves -->
                      <ellipse cx="${200 - 16}" cy="${topY + 2 + droop * 0.5}" rx="18" ry="10" transform="rotate(-24 ${200 - 16} ${topY + 2})" fill="${leafColor}" stroke="${leafDark}" stroke-width="1.5"/>
                      <ellipse cx="${200 + 16}" cy="${topY + 2 + droop * 0.5}" rx="18" ry="10" transform="rotate(24 ${200 + 16} ${topY + 2})" fill="${leafColor}" stroke="${leafDark}" stroke-width="1.5"/>
                    `
                    : ''
                }

                ${
                  stage.id >= 5
                    ? `
                      <!-- Blooming Flower -->
                      <g transform="translate(${200 + droop * 0.25}, ${topY - 4})">
                        <circle cx="0" cy="-14" r="10" fill="#F472B6"/>
                        <circle cx="13" cy="-4" r="10" fill="#A855F7"/>
                        <circle cx="8" cy="11" r="10" fill="#F472B6"/>
                        <circle cx="-8" cy="11" r="10" fill="#A855F7"/>
                        <circle cx="-13" cy="-4" r="10" fill="#F472B6"/>
                        <circle cx="0" cy="0" r="8" fill="#FDE047"/>
                      </g>
                    `
                    : ''
                }

                ${
                  stage.id >= 6
                    ? `
                      <!-- Side bud flowers for mature plant -->
                      <circle cx="152" cy="${topY - 12}" r="7" fill="#EC4899"/>
                      <circle cx="152" cy="${topY - 12}" r="3" fill="#FDE047"/>
                      <circle cx="248" cy="${topY - 12}" r="7" fill="#7C3AED"/>
                      <circle cx="248" cy="${topY - 12}" r="3" fill="#FDE047"/>
                    `
                    : ''
                }
              `
          }
        </g>

        ${o2Bubbles}

        <!-- Day & Stage Pill -->
        <g transform="translate(14, 14)">
          <rect width="144" height="32" rx="16" fill="rgba(255,255,255,0.9)" stroke="#CBD5E1"/>
          <text x="72" y="21" text-anchor="middle" font-size="12" font-weight="800" fill="#0F172A">Day ${state.day} • ${stage.name}</text>
        </g>
      </svg>
    `;
  }

  function stopAutoGrow() {
    if (autoTimer) {
      clearInterval(autoTimer);
      autoTimer = null;
    }
  }

  async function advanceDay() {
    const cond = analyzeConditions();
    state.day += 1;
    state.growth = Math.max(0, Math.min(100, Math.round(state.growth + cond.growthDelta)));
    state.health = Math.max(10, Math.min(100, Math.round(state.health + cond.healthDelta)));

    if (state.growth >= 54) {
      const res = await window.LabDB.markExperimentCompleted('plant-growth', { maxGrowth: state.growth, day: state.day });
      if (res && res.newlyCompleted) {
        await window.LabDB.logActivity('experiment', 'Completed Plant Growth Simulator', `Grew a healthy plant to ${getStage(state.growth).name} stage!`, '🌱');
        window.LabUI.toast('Plant Growth Lab completed!', 'success');
      }
    }

    if (state.growth >= 100) {
      stopAutoGrow();
      window.LabUI.toast('Your plant reached Mature Stage! 🌸', 'success');
    }

    render();
  }

  async function render() {
    const container = document.getElementById('screen-plant');
    if (!container) return;

    await window.LabDB.markExperimentVisited('plant-growth');
    const stage = getStage(state.growth);
    const cond = analyzeConditions();

    container.innerHTML = `
      <div class="lab-intro">
        <div>
          <h1>Plant Growth Simulator</h1>
          <p>Balance water and sunlight to grow a healthy flowering plant.</p>
        </div>
        <span class="badge ${cond.badge}">Stage ${stage.id}/6: ${stage.name}</span>
      </div>

      <div class="lab-layout">
        <div class="sim-stage">
          <div class="sim-svg-wrap">
            ${buildPlantSVG(stage, cond)}
          </div>

          <div class="sim-status-strip">
            <div style="flex:1; min-width:140px;">
              <div style="display:flex; justify-content:space-between; font-size:0.78rem; font-weight:700; margin-bottom:4px;">
                <span>Growth Progress</span><span>${state.growth}%</span>
              </div>
              <div class="progress-track"><div class="progress-fill success" style="width:${state.growth}%"></div></div>
            </div>
            <div style="flex:1; min-width:140px;">
              <div style="display:flex; justify-content:space-between; font-size:0.78rem; font-weight:700; margin-bottom:4px;">
                <span>Plant Health</span><span>${state.health}%</span>
              </div>
              <div class="progress-track"><div class="progress-fill ${state.health >= 65 ? 'success' : state.health >= 40 ? 'warning' : 'danger'}" style="width:${state.health}%"></div></div>
            </div>
          </div>

          <div class="stage-pills" aria-label="Growth stages">
            ${STAGES.map((s) => {
              const cls = s.id === stage.id ? 'current' : state.growth >= s.minGrowth ? 'reached' : '';
              return `<span class="stage-pill ${cls}">${s.id}. ${s.name}</span>`;
            }).join('')}
          </div>
        </div>

        <div class="card">
          <h2 class="card-title">Environment Controls</h2>
          <p class="card-subtitle">Aim for Water 40–80% & Sunlight 45–85% for optimal growth.</p>

          <div class="slider-group" style="margin-top: 14px;">
            <div class="slider-header">
              <label for="plant-water-slider">💧 Water Level</label>
              <span class="slider-value" id="plant-water-val">${state.water}%</span>
            </div>
            <input id="plant-water-slider" class="lab-slider water" type="range" min="0" max="100" value="${state.water}" />
          </div>

          <div class="slider-group">
            <div class="slider-header">
              <label for="plant-sun-slider">☀️ Sunlight Level</label>
              <span class="slider-value" id="plant-sun-val">${state.sunlight}%</span>
            </div>
            <input id="plant-sun-slider" class="lab-slider sun" type="range" min="0" max="100" value="${state.sunlight}" />
          </div>

          <div class="sim-actions">
            <button type="button" class="btn btn-primary" id="plant-next-day-btn">⏭ Next Day</button>
            <button type="button" class="btn btn-secondary btn-sm" id="plant-auto-btn">${autoTimer ? '⏸ Pause Grow' : '▶ Auto-Grow'}</button>
            <button type="button" class="btn btn-secondary btn-sm" id="plant-reset-btn">↺ Reset</button>
            <button type="button" class="btn btn-secondary btn-sm" id="plant-note-btn">📓 Save Note</button>
          </div>

          <div class="callout ${cond.callout}" style="margin-top:14px;">
            <span class="callout-icon">${cond.visual === 'healthy' ? '🌿' : '⚠️'}</span>
            <div>
              <strong>${cond.status}</strong><br/>
              ${cond.message}
            </div>
          </div>

          <div class="equation-box">6CO₂ + 6H₂O + Sunlight → C₆H₁₂O₆ + 6O₂</div>
          <p style="margin:0; font-size:0.84rem; color:var(--vl-text-secondary); line-height:1.5;">
            Plants use <strong>sunlight</strong> energy in green chlorophyll leaves to combine carbon dioxide and
            <strong>water</strong> into glucose (plant food), releasing oxygen we breathe!
          </p>
        </div>
      </div>
    `;

    bindEvents();
  }

  function bindEvents() {
    const waterSlider = document.getElementById('plant-water-slider');
    const sunSlider = document.getElementById('plant-sun-slider');

    if (waterSlider) {
      waterSlider.addEventListener('input', () => {
        state.water = Number(waterSlider.value);
        document.getElementById('plant-water-val').textContent = state.water + '%';
      });
      waterSlider.addEventListener('change', () => render());
    }

    if (sunSlider) {
      sunSlider.addEventListener('input', () => {
        state.sunlight = Number(sunSlider.value);
        document.getElementById('plant-sun-val').textContent = state.sunlight + '%';
      });
      sunSlider.addEventListener('change', () => render());
    }

    const nextBtn = document.getElementById('plant-next-day-btn');
    if (nextBtn) nextBtn.addEventListener('click', advanceDay);

    const autoBtn = document.getElementById('plant-auto-btn');
    if (autoBtn) {
      autoBtn.addEventListener('click', () => {
        if (autoTimer) {
          stopAutoGrow();
          render();
        } else {
          autoTimer = setInterval(advanceDay, 1100);
          render();
        }
      });
    }

    const resetBtn = document.getElementById('plant-reset-btn');
    if (resetBtn) {
      resetBtn.addEventListener('click', () => {
        stopAutoGrow();
        state.water = 60;
        state.sunlight = 65;
        state.day = 1;
        state.growth = 18;
        state.health = 88;
        render();
      });
    }

    const noteBtn = document.getElementById('plant-note-btn');
    if (noteBtn) {
      noteBtn.addEventListener('click', () => {
        const stage = getStage(state.growth);
        const cond = analyzeConditions();
        window.NotebookModule.openEditor({
          experimentName: 'Plant Growth Simulator',
          category: 'plant',
          observations: `Day ${state.day} — Water: ${state.water}%, Sunlight: ${state.sunlight}%. Stage: ${stage.name} (${state.growth}% growth, ${state.health}% health). Status: ${cond.status}.`,
          conclusions: cond.message,
        });
      });
    }
  }

  window.PlantLab = {
    render,
    stopAutoGrow,
  };
})();
