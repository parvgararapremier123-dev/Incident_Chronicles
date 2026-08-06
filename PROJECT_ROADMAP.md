# Project Roadmap: Incident Chronicles

This document tracks the engineering tasks, feature requests, and technical debt for the Incident Chronicles project, organized by priority.

## 🔴 High Priority (Immediate)

- [x] **Core: Dynamic Content Loading** - Implement JSON-based scenario seeding to SQLite.
- [x] **Observability: Distributed Trace Visualizer** - Build visual request flow for correlation IDs.
- [x] **Analytics: Operational Readiness Score** - Implement radar chart for TTD, MTTR, and Accuracy.
- [x] **Immersion: The War Room** - Add real-time chat feed and status page degradation.
- [x] **EPIC: Scenario Expansion** - Complete the authoring of 100 scenarios in `assets/incidents.json`. (Progress: 100/100, across 10 seasons with season-boss incidents)

## 🟡 Medium Priority (Enhancements)

- [x] **Investigative Workflow: Evidence Notebook** - Add deep-linking for detected log IDs in notes.
- [x] **UX: Dark Mode Terminal Themes** - Add 'Matrix', 'Solarized', and 'Dracula' themes for the log console.
- [x] **Gamification: Global Leaderboard** - Mock global ranking blended with the user's real readiness score (`/leaderboard`, reachable from the profile).
- [x] **SRE: Chaos Monkey Simulation** - Intermittent, non-critical faults injected during an investigation (`chaos_monkey_provider`, wired into the dashboard).

## 🟢 Low Priority (Technical Debt / Polish)

- [x] **Testing: Unit Test Outcome Engine** - Scoring logic covered; suite rebuilt against the current engine API.
- [x] **CI/CD: Build Badges** - GitHub Actions workflow (`.github/workflows/ci.yml`: analyze + test + Android/iOS builds) with a status badge in the README.
- [x] **Tech: Migration to WAL Mode** - Optimize SQLite performance for high-volume log simulations.
- [x] **Docs: Architectural Deep Dive** - README sequence diagrams for the content-hydration pipeline and the hypothesis/outcome engine.

## 🔧 Engineering Notes (this iteration)

- **Data-pipeline fix:** `configs`, `criticalLogIds`, and `affectedServices` are now persisted (JSON-encoded columns) and rehydrated by `SeasonRepository`; previously they were dropped on seeding, silently disabling infra tuning and evidence-accuracy scoring. Schema bumped to v7.
- **Boss incidents:** `isBoss` / `skillCategory` are now seeded, so season-ending boss incidents render distinctly on the season map.
- **Mobile build:** Android NDK pinned to `27.0.12077973` to satisfy `sqflite_android` / `path_provider_android`; debug APK builds clean.

---

*This roadmap is part of the project's engineering maturity demonstration for senior portfolios.*
