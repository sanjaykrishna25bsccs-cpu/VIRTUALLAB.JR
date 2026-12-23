# VirtualLab Jr. — Interactive Virtual Science Laboratory

**Application Name:** VirtualLab Jr.  
**Short Name:** VirtualLab  
**Package / App ID:** `io.virtuallabjr.pwa`  
**Version:** `1.0.0`  
**Platform:** Progressive Web App (PWA) — Android-installable & TWA/PWABuilder ready  

---

## Problem Statement

Many school students lack safe, affordable, or continuous access to physical science laboratories, equipment, and chemicals. Hands-on learning is often restricted to textbook diagrams, limiting curiosity and practical understanding of fundamental concepts in physics, chemistry, and biology.

## Objectives

- Make school-level science learning **interactive, practical, engaging, and safe** through digital simulations.
- Eliminate hardware and chemical risks while encouraging experimentation and inquiry.
- Provide **offline-first access** after initial installation so students can learn without constant internet connectivity.
- Offer persistent local record-keeping so students can log observations, take quizzes, and track learning progress on their own device.

## Target Users

- School students (primarily Grades 4–10) studying foundational physics, chemistry, and biology.
- Teachers and parents looking for a safe, zero-cost virtual laboratory supplement.

## Main Features

1. **Splash & Welcome Onboarding**
   - Animated brand splash screen with gradient orbs and logo loader.
   - First-run student profile setup (name, grade/class, and scientist avatar) persisted in IndexedDB.
2. **Student Dashboard**
   - Personalized greeting, editable profile, circular learning progress ring, available vs. completed lab counts, notebook count, best quiz score, quick lab tiles, recently accessed experiments, and PWA install banner.
3. **Experiments Catalog**
   - Filterable list across Physics, Chemistry, and Biology with live completion badges and estimated duration.
4. **Electrical Circuit Simulator (SVG + JS)**
   - Interactive battery (9V), top wire (Wire A), bottom wire (Wire B), switch, and light bulb.
   - Click directly on diagram components or use toggle buttons to connect/disconnect.
   - Switch ON/OFF control, animated electron/current flow, glowing bulb, live voltage (`9.0 V`) and current (`0.45 A` / `0.00 A`) readings, complete/incomplete diagnostics, auto-connect, reset, and save-to-notebook shortcut.
5. **Chemistry Experiments Lab (3 Safe Digital Simulations)**
   - **Vinegar & Baking Soda Reaction:** Select materials (+ optional dish soap for foam), trigger animated CO₂ fizzing, expanding balloon, and endothermic temperature change (`−2°C`) with balanced equation `CH₃COOH + NaHCO₃ → CH₃COONa + H₂O + CO₂↑`.
   - **Acid & Base pH Indicator:** Test 6 everyday/simulated liquids with universal pH indicator and watch color transitions mapped onto a live pH 0–14 scale.
   - **Dissolving Substances in Water:** Compare salt, sugar, sand, and cooking oil in cold vs. warm water with stirring animation and solubility explanations.
   - Includes explicit digital-simulation disclaimers and real-world lab safety rules.
6. **Plant Growth Simulator (SVG + JS)**
   - Interactive garden illustration with adjustable Water (0–100%) and Sunlight (0–100%) sliders, Day progression, and Auto-Grow mode.
   - 6 growth stages: Seed → Germination → Sprout → Young Plant → Flowering → Mature Plant.
   - Realistic visual feedback for drought/wilting, overwatering, low sunlight (pale leaves), scorching, and healthy optimal growth with animated O₂ photosynthesis bubbles.
7. **Digital Lab Notebook (IndexedDB CRUD)**
   - Create, view, edit, delete (with confirmation), search, filter by subject, and export entries as JSON.
   - Inline validation and full offline persistence across reloads.
8. **Quiz & Learning Module**
   - 12 multiple-choice questions (4 per subject) with topic filtering, 4 options each, instant validation, scientific explanations, score ring, answer review, retry option, and saved score history.
9. **Student Progress Screen**
   - Completion totals, subject breakdown progress bars, quiz attempt history, real activity timeline, 8 dynamically unlocked achievement badges, and reset-all-data control.
10. **About Application Screen**
    - App details, package ID, technologies used, storage engine & service worker status, educational simulation notice, and PWA install guide.

## Technologies Used

- **HTML5** (semantic markup, accessible ARIA roles)
- **CSS3** (custom properties, gradients, grid/flexbox, light/dark themes, keyframe animations)
- **JavaScript (ES6+)** (modular IIFE architecture, async/await, event delegation)
- **Progressive Web App (PWA)** (`manifest.json`, shortcuts, maskable icons, `beforeinstallprompt`)
- **Service Worker** (offline-first precaching of all 30 app assets)
- **IndexedDB** (`VirtualLabJrDB` with 5 object stores + automatic LocalStorage fallback)
- **LocalStorage** (theme preference and fallback persistence)
- **Inline SVG & CSS Animations** (interactive simulations and crisp icons — **zero external CDN dependencies**)

No Flutter, Dart, Android Studio, Android SDK, Kotlin, Java Android, or Gradle is used in `VirtualLabJr/`.  
*(Note: The separate existing `test-application/` directory in the parent repository was preserved untouched.)*

## Project Architecture

```text
VirtualLabJr/
├── index.html                    # App shell, splash, navigation & all 10 screen containers
├── manifest.json                 # PWA manifest (VirtualLab Jr. / VirtualLab, icons, shortcuts)
├── service-worker.js             # Offline-first precache & fetch handler (30 assets)
├── README.md                     # Project overview, testing & PWABuilder APK instructions
├── PROMPT.md                     # Development prompt & engineering requirements log
├── CHANGELOG.md                  # Actual development & verification changelog
├── assets/
│   ├── icons/                    # Generated PNG icons (72–512 + maskable) & logo.svg
│   ├── images/                   # app-logo.png (512x512)
│   └── illustrations/            # science-lab.svg
├── css/
│   ├── style.css                 # Design tokens, splash, shell, buttons, forms, modals, toasts
│   ├── dashboard.css             # Dashboard, catalog, notebook, quiz, progress & about styles
│   ├── experiments.css           # Circuit, chemistry & plant simulator visuals & animations
│   └── responsive.css            # Mobile-first breakpoints, desktop sidebar & reduced motion
└── js/
    ├── database.js               # IndexedDB wrapper (student, progress, notebook, quiz, activity)
    ├── navigation.js             # Hash-based SPA router for all screens
    ├── dashboard.js              # Welcome screen, profile editor, dashboard & experiments list
    ├── circuit.js                # Interactive SVG electrical circuit simulator
    ├── chemistry.js              # 3 interactive SVG chemistry simulations
    ├── plant.js                  # Interactive SVG plant growth simulator
    ├── notebook.js               # Digital lab notebook CRUD, search, filter & JSON export
    ├── quiz.js                   # 12-question MCQ quiz with explanations & history
    ├── progress.js               # Progress metrics, 8 achievement badges & activity timeline
    └── app.js                    # Bootstrap, theme toggle, toasts, modals, SW & install prompt
```

## Technical Workflow

1. Browser loads `index.html`, restores saved theme (`vl_theme`), and registers `service-worker.js`.
2. Service worker precaches all 30 local HTML, CSS, JS, JSON, SVG, and PNG files into cache `virtuallab-jr-v1.0.0`.
3. `LabDB.init()` opens IndexedDB (`VirtualLabJrDB`, version 1) with stores `student`, `progress`, `notebook`, `quizScores`, and `activity`.
4. Splash screen smoothly transitions to Welcome Onboarding (first visit) or directly to the Home Dashboard.
5. Hash router (`LabNav`) switches between screens, syncs mobile bottom navigation / desktop sidebar, and triggers each module's `render()`.
6. Simulations write visit/completion state and activity events to IndexedDB in real time.

## Running & Testing Locally

Because Service Workers require HTTP/HTTPS (not `file://`), serve `VirtualLabJr/` with any static server:

```powershell
# Option A: Using Node.js (npx serve)
cd VirtualLabJr
npx serve .

# Option B: Using Python (if installed)
cd VirtualLabJr
python -m http.server 8080
```

Then open `http://localhost:8080` (or the port printed by `serve`) in Chrome or Edge.

### Manual Test Checklist
- **Navigation:** Switch across Home, Experiments, Circuit, Chemistry, Plant, Notebook, Quiz, Progress, and About.
- **Circuit:** Toggle Battery, Wire A, Wire B, Bulb, Switch; verify bulb glows only when all parts are connected and Switch is ON.
- **Chemistry:** Run Vinegar & Baking Soda (+ Dish Soap), test pH Indicator across Acid/Neutral/Base samples, test Dissolving with Cold/Warm water.
- **Plant:** Slide Water & Sunlight below 25% (wilt/pale), above 86% (waterlogged), and into optimal 40–80% / 45–85%; press Next Day & Auto-Grow.
- **Notebook:** Create, search, filter, view, edit, delete, refresh page, confirm IndexedDB keeps data, and export JSON.
- **Quiz:** Complete a topic or full 12-question quiz, verify score & explanations, retry, confirm saved in Progress.
- **Offline:** In Chrome DevTools → Application → Service Workers check **Offline**, reload the page, and verify all simulators, notebook, and quiz continue working.

## Live Deployment & Generated Android APK

- **Public HTTPS Website URL:** https://eclectic-sorbet-d2828a.netlify.app
- **Installable Android APK:** `VirtualLabJr/apk/VirtualLabJr-1.0.0.apk` (`3,558,262` bytes / `3.39 MB`)
  - **SHA-256:** `F0ED98C875F565166B74552FFBD1CE63154902E4F85E25235C0145F8285E6C34`
  - **Package ID:** `io.virtuallabjr.pwa`
  - **Built via:** PWABuilder CloudAPK (Trusted Web Activity) — **zero Flutter, Android Studio, or local Android SDK used**
- **Google Play Store Bundle (AAB):** `VirtualLabJr/apk/VirtualLabJr-1.0.0.aab` (`3,640,329` bytes / `3.47 MB`)
  - **SHA-256:** `985DD6E58312B5EEB318C769565898AB85BAEDE86B405C4B52B67E8DC020DE80`
- **Digital Asset Links:** Generated and saved at `VirtualLabJr/.well-known/assetlinks.json` (redeploy the folder to Netlify if you want the Android app to hide the browser URL bar in fullscreen TWA mode).
- **Signing Keystore:** Stored locally at `VirtualLabJr/apk/pwabuilder-package/signing.keystore` (gitignored — keep safe for future updates; do **not** commit credentials).

### Installing & Testing the APK on Android

1. Copy `VirtualLabJr/apk/VirtualLabJr-1.0.0.apk` to your Android phone (USB cable, Google Drive, or WhatsApp/email).
2. Tap the `.apk` file on your phone.
3. If Android asks, enable **Allow from this source / Install unknown apps** for your file manager or browser.
4. Tap **Install**, then open **VirtualLab** from your app drawer.
5. On first launch (while online), the Service Worker caches all 30 assets locally; afterwards, all core labs, the Digital Lab Notebook, and the Quiz work offline.

### Rebuild / Redeploy Instructions (PWABuilder)

If you ever update the app on HTTPS hosting, you can regenerate the APK via https://www.pwabuilder.com/:

1. Redeploy `VirtualLabJr/` to Netlify (or GitHub Pages / Cloudflare Pages).
2. Open https://www.pwabuilder.com/, enter your HTTPS URL, and click **Start**.
3. Click **Package for stores → Android** (`io.virtuallabjr.pwa`, `VirtualLab Jr.`, `VirtualLab`, `1.0.0`).
4. Download the package ZIP containing the updated `.apk`, `.aab`, and `assetlinks.json`.

## Safety Disclaimer

All experiments in VirtualLab Jr. are **digital educational simulations**. They demonstrate scientific concepts safely and are **not** real physical laboratory experiments. Never handle or mix unknown household chemicals without adult or teacher supervision.
