# PROMPT.md — VirtualLab Jr. Development Prompts

This file documents the primary development prompt and technical constraints used to build **VirtualLab Jr.** as an offline-first Progressive Web App (PWA).

## Core Objective

Build a complete, functional, modern, colourful, offline-first educational application named **VirtualLab Jr.** for school students to perform interactive science experiments digitally without physical laboratory equipment.

## Strict Technology Constraints

- **Allowed:** HTML5, CSS3, JavaScript (ES6+), Progressive Web App (PWA), Service Workers, IndexedDB, LocalStorage, SVG & CSS animations, Responsive Web Design.
- **Disallowed:** Flutter, Dart, Android Studio, Android SDK, Kotlin, Java Android development, Gradle-based native Android development.
- **Preservation rule:** Inspect the existing workspace first and preserve existing files (`test-application/` untouched).

## Functional Requirements Prompt Summary

1. **Design & Branding:** Blue, purple, and cyan palette; rounded cards; smooth transitions; mobile-first responsive layout (bottom nav on mobile, sidebar rail on desktop); dark mode toggle; custom app logo and maskable PNG icons; splash screen; welcome onboarding.
2. **Student Dashboard:** Greeting, student profile editing, available & completed counts, progress percentage ring, recently accessed experiments, quick navigation, offline status pill, and PWA install banner.
3. **Electrical Circuit Simulator:** Interactive SVG battery, wires, bulb, and switch with connect/disconnect, switch ON/OFF, complete/incomplete detection, animated current flow, bulb glow, live meters, explanations, reset, and save-to-notebook.
4. **Chemistry Experiments:** Three digital simulations — Vinegar & Baking Soda, Acid & Base pH Indicator, and Dissolving Substances in Water — with material selection, animations, equations, explanations, safety instructions, and simulation disclaimers.
5. **Plant Growth Simulator:** Interactive SVG plant with Water & Sunlight sliders, 6 growth stages, drought/waterlogged/low-light/scorching/optimal effects, photosynthesis O₂ bubbles, Day advance, Auto-Grow, and reset.
6. **Digital Lab Notebook:** Full IndexedDB CRUD (create, view, edit, delete, search, filter, validate, JSON export) persisting offline across reloads.
7. **Quiz & Learning Module:** 12 multiple-choice questions (4 choices each), instant validation, explanations, score calculation, results review, retry option, and saved quiz history.
8. **Student Progress:** Completed experiments, subject breakdowns, quiz scores, recent activity timeline, and 8 achievement badges.
9. **About Application:** App metadata, technologies used, offline/service worker status, educational disclaimer, and Android packaging note.
10. **Offline & Android Delivery:** Valid `manifest.json` (`VirtualLab Jr.` / `VirtualLab`), PNG icons including maskable variants, `service-worker.js` precaching, and PWABuilder TWA packaging instructions.

## Key Implementation Decisions

- Zero external CDN fonts or scripts so the app runs reliably offline from the first cached load.
- Generated a crisp square blue-purple-cyan app icon PNG and resized it locally into `72`, `96`, `128`, `144`, `152`, `192`, `384`, `512`, plus safe-zone padded `maskable-192` and `maskable-512` PNG icons.
- Implemented an automatic LocalStorage fallback inside `js/database.js` in case IndexedDB is unavailable in strict private-browsing contexts.
- Validated all JS syntax, manifest structure, PNG IHDR dimensions, precache asset existence, navigation targets, DOM ID integrity, offline-first purity, and HTTP 200 serving via local Node.js scripts.
