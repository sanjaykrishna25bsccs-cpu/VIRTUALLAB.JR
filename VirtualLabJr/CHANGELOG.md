# Changelog — VirtualLab Jr. (PWA)

All notable changes and verified testing results for **VirtualLab Jr.** are documented below. No fabricated build or test claims are included.

---

## [1.0.0] - 2026-12-23

### Added
- **Project Structure & Preservation:** Created the standalone `VirtualLabJr/` PWA directory while preserving the pre-existing `test-application/` Flutter project untouched.
- **Branding & PWA Icons:**
  - Created custom vector logo `assets/icons/logo.svg` and illustration `assets/illustrations/science-lab.svg`.
  - Generated square blue-purple-cyan app icon artwork and produced 10 valid PNG icons (`72`, `96`, `128`, `144`, `152`, `192`, `384`, `512`, `maskable-192`, `maskable-512`) plus `assets/images/app-logo.png`.
- **PWA Manifest & Service Worker:**
  - Added `manifest.json` configured with `name: "VirtualLab Jr."`, `short_name: "VirtualLab"`, `display: "standalone"`, `theme_color: "#4F46E5"`, 10 icons, and 4 quick-launch shortcuts.
  - Added `service-worker.js` (`virtuallab-jr-v1.0.0`) precaching all 30 local HTML, CSS, JS, JSON, SVG, and PNG assets with cache-first offline serving and navigation fallback.
- **Design System & Responsive Shell:**
  - Built `css/style.css`, `css/dashboard.css`, `css/experiments.css`, and `css/responsive.css` with a blue, purple, and cyan educational palette, dark mode support (`LocalStorage`), safe-area insets, mobile bottom navigation, desktop sidebar rail, modals, and toasts.
  - Implemented all 10 required screens in `index.html` plus first-run Welcome Onboarding overlay.
- **Offline Storage & Routing:**
  - Implemented `js/database.js` (`VirtualLabJrDB` IndexedDB v1 with `student`, `progress`, `notebook`, `quizScores`, and `activity` stores, plus graceful LocalStorage fallback).
  - Implemented `js/navigation.js` hash-based router syncing top bar, back button, bottom nav, and desktop sidebar.
- **Dashboard & Experiments Catalog (`js/dashboard.js`):**
  - Personalized welcome hero, circular progress ring, stats cards, quick lab tiles, recently accessed list, editable student profile modal, and subject-filterable catalog.
- **Interactive Science Simulators:**
  - `js/circuit.js`: Interactive SVG Electrical Circuit Simulator (battery, Wire A, Wire B, switch, bulb, animated current flow, bulb glow, live meters, diagnostics, auto-connect, reset, and save-to-notebook).
  - `js/chemistry.js`: Three animated SVG simulations — Vinegar & Baking Soda reaction, Acid & Base universal pH indicator (0–14 scale), and Dissolving Substances in cold/warm water — with safety checklists and digital simulation notices.
  - `js/plant.js`: Interactive SVG Plant Growth Simulator with Water/Sunlight sliders, 6 stages, wilt/overwater/low-light/scorch/optimal feedback, photosynthesis O₂ bubbles, Day advance, and Auto-Grow mode.
- **Learning Tools & App Shell:**
  - `js/notebook.js`: Full IndexedDB CRUD notebook with search, subject filtering, inline validation, view/edit modals, delete confirmation, and JSON export.
  - `js/quiz.js`: 12 multiple-choice science questions across Physics, Chemistry, and Biology with instant feedback, explanations, results review, retry option, and saved score history.
  - `js/progress.js`: Live completion metrics, subject breakdowns, quiz history, real activity timeline, 8 dynamic achievement badges, and reset-all-data confirmation.
  - `js/app.js`: Bootstrapper, shared catalog, theme toggle, network status indicator, `beforeinstallprompt` install banner, Service Worker registration, and About screen.
- **Documentation:** Added `README.md`, `PROMPT.md`, and `CHANGELOG.md`.

### Verification Results (Actual Executed Checks — Node.js v26.15.1)
- **JavaScript Syntax (`node --check`):** Passed for all 11 JS files (`app.js`, `chemistry.js`, `circuit.js`, `dashboard.js`, `database.js`, `navigation.js`, `notebook.js`, `plant.js`, `progress.js`, `quiz.js`, `service-worker.js`).
- **Manifest & Icon Verification:** Passed — valid `manifest.json` with `name="VirtualLab Jr."`, `short_name="VirtualLab"`, `display="standalone"`, 4 shortcuts, and 10 PNG icons whose actual IHDR dimensions match declared sizes.
- **Service Worker Precache Audit:** Passed — 30/30 precache entries exist on disk.
- **HTML & Reference Audit:** Passed — 21/21 local references verified, all 10 screens present (`splash`, `home`, `experiments`, `circuit`, `chemistry`, `plant`, `notebook`, `quiz`, `progress`, `about`).
- **Navigation, DOM & Offline Purity Audit:** Passed — 26/26 `data-nav` targets valid, 85/85 `getElementById` calls match defined IDs, 0 non-SVG external URLs, 0 Flutter/Dart/Kotlin/Java/Gradle files inside `VirtualLabJr/`.
- **Local HTTP Server Smoke Test:** Passed — 30/30 precached assets returned HTTP `200 OK` with proper MIME types.
- **Existing Code Preservation:** Confirmed `test-application/Source-Code/pubspec.yaml` remains untouched.

### Deployment & Android APK Build (Verified — 2026-12-23)
- **Netlify HTTPS Deployment:** Deployed `VirtualLabJr/` (34 files) to https://eclectic-sorbet-d2828a.netlify.app (`netlify.toml` and `_headers` configured). Verified public `HTTP 200` on `/index.html`, `/manifest.json` (`application/manifest+json`), `/service-worker.js` (`Service-Worker-Allowed: /`), `/assets/icons/icon-512.png`, and `/assets/icons/icon-maskable-512.png`.
- **PWABuilder CloudAPK Build:** Submitted job `googleplaypackagejob:eclectic-sorbet-d2828a.netlify.app:49a34d0e-a97d-4587-92fc-c2b60046b2e7` via PWABuilder's async queue (`/enqueuePackageJob`), downloaded the signed archive via `/downloadPackageZip` (`6.35 MB`, magic bytes `504b0304`), and extracted it into `VirtualLabJr/apk/pwabuilder-package/`.
- **Verified APK Artifact:** `VirtualLabJr/apk/VirtualLabJr-1.0.0.apk` (`3,558,262` bytes / `3.39 MB`, SHA-256: `F0ED98C875F565166B74552FFBD1CE63154902E4F85E25235C0145F8285E6C34`). Confirmed `AndroidManifest.xml`, `classes.dex`, `resources.arsc`, `META-INF/MANIFEST.MF`, `META-INF/MY-KEY-A.SF`, and `META-INF/MY-KEY-A.RSA` are present.
- **Verified AAB Artifact:** `VirtualLabJr/apk/VirtualLabJr-1.0.0.aab` (`3,640,329` bytes / `3.47 MB`, SHA-256: `985DD6E58312B5EEB318C769565898AB85BAEDE86B405C4B52B67E8DC020DE80`).
- **Digital Asset Links & Git Hygiene:** Saved `VirtualLabJr/.well-known/assetlinks.json` and added `signing.keystore`, `signing-key-info.txt`, and `pwabuilder-android-package.zip` to `VirtualLabJr/.gitignore`.

### Known Limitations / Optional Follow-Up
- **Interactive Browser E2E & On-Device APK Install Check:** Manual device installation and Chrome DevTools Offline testing were not executed from this session; see `README.md` for the verification checklist.
- **Fullscreen TWA Verification:** Redeploy `VirtualLabJr/` once more to publish `.well-known/assetlinks.json` onto Netlify if you want Android Chrome to hide the URL bar when launching the installed APK.
