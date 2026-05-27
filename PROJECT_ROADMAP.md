# Project Roadmap: Incident Chronicles

This document tracks the engineering tasks, feature requests, and technical debt for the Incident Chronicles project, organized by priority.

## 🔴 High Priority (Immediate)

- [x] **Core: Dynamic Content Loading** - Implement JSON-based scenario seeding to SQLite.
- [x] **Observability: Distributed Trace Visualizer** - Build visual request flow for correlation IDs.
- [x] **Analytics: Operational Readiness Score** - Implement radar chart for TTD, MTTR, and Accuracy.
- [x] **Immersion: The War Room** - Add real-time chat feed and status page degradation.
- [ ] **EPIC: Scenario Expansion** - Complete the authoring of 100 scenarios in `assets/incidents.json`. (Progress: 5/100)

## 🟡 Medium Priority (Enhancements)

- [x] **Investigative Workflow: Evidence Notebook** - Add deep-linking for detected log IDs in notes.
- [x] **UX: Dark Mode Terminal Themes** - Add 'Matrix', 'Solarized', and 'Dracula' themes for the log console.
- [ ] **Gamification: Global Leaderboard** - Implement a mock (or real) global ranking system for Readiness Scores.
- [ ] **SRE: Chaos Monkey Simulation** - Add intermittent, non-critical faults during an investigation to test resilience.

## 🟢 Low Priority (Technical Debt / Polish)

- [x] **Testing: Unit Test Outcome Engine** - Ensure scoring logic is 100% covered.
- [ ] **CI/CD: Build Badges** - Integrate GitHub Actions for automated testing.
- [x] **Tech: Migration to WAL Mode** - Optimize SQLite performance for high-volume log simulations.
- [ ] **Docs: Architectural Deep Dive** - Expand README with sequence diagrams for the hypothesis engine.

---

*This roadmap is part of the project's engineering maturity demonstration for senior portfolios.*
