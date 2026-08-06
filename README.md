# Incident Chronicles: The SRE & DevOps Simulator

[![CI](https://github.com/yourusername/incident_chronicles/actions/workflows/ci.yml/badge.svg)](https://github.com/yourusername/incident_chronicles/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg?logo=flutter)](https://flutter.dev)
[![State Management](https://img.shields.io/badge/State_Management-Riverpod-blueviolet.svg)](https://riverpod.dev)
[![Database](https://img.shields.io/badge/Database-SQLite-informational.svg)](https://pub.dev/packages/sqflite)
[![Platforms](https://img.shields.io/badge/Platforms-iOS%20%7C%20Android-success.svg)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

> **Content library:** 100 authored incidents across 10 progressively harder seasons, each with correlated logs, competing hypotheses, tunable infrastructure, and a season-ending boss.

**Incident Chronicles** is a gamified, cross-platform simulation engine designed to train and test Site Reliability Engineers (SREs), DevOps professionals, and Backend Developers. It simulates high-stakes production outages, challenging investigators to trace distributed request flows, tune infrastructure configurations, and resolve critical incidents under time pressure.

## 🚀 Core Features

- **Distributed Trace Visualizer:** Seamlessly transition from raw logs to a visual request flow across multiple microservices (e.g., Gateway → Auth → Cart) using correlation IDs.
- **Dynamic "War Room" Dashboard:** A highly immersive UI featuring a degrading System Status Page, a real-time scrolling company chat feed (simulating Slack/PagerDuty alerts), and live metrics charts (`fl_chart`).
- **Infrastructure Tuning:** Don't just patch the code; tune the system. Tweak variables like `DB Connection Pool Size` and `Cache TTL`. Sub-optimal configurations lead to persistent degradation, emphasizing the trade-offs of system performance.
- **Advanced SRE Analytics:** The proprietary Outcome Engine calculates professional metrics, including:
  - **MTTR (Mean Time To Recovery):** Overall resolution speed.
  - **TTD (Time To Detect):** How quickly the investigator accesses observability tools.
  - **Evidence Accuracy:** Evaluates forensic depth by validating pinned logs against the authored "critical path" of the incident.
- **Global Readiness Leaderboard:** Ranks the investigator against a roster of competitors by a composite operational-readiness score derived from their real attempt history — climb from "Junior Investigator" toward the top of the board.
- **Chaos Monkey Mode:** Intermittent, non-critical faults (network jitter, cache flushes, noisy neighbours) are injected mid-investigation to test composure under realistic, imperfect conditions.
- **Offline-First Content Loading:** Scenarios, correlated log datasets, and multi-phase metrics are dynamically hydrated into a local SQLite database from a scalable JSON schema, enabling offline training.

## 🛠 Technical Architecture

This application is built with engineering maturity in mind, emphasizing clean separation of concerns and robust state management.

### 1. State Management (Riverpod)
`flutter_riverpod` was chosen over other solutions for its compile-time safety, powerful dependency injection, and advanced capabilities like `FutureProvider.family` (used extensively for caching parameterized queries like trace logs) and `StateNotifier` (used for the real-time simulation timer and config state).

### 2. Data Layer (SQLite Offline-First)
The app uses `sqflite` to manage a complex relational schema. It normalizes entities (Users, Incidents, Logs, Metrics, Hypotheses, Configs) to allow complex querying, such as calculating aggregate operational readiness scores based on past attempts.

### 3. Clean Architecture
Code is strictly organized by feature (`/lib/features/logs`, `/lib/features/incidents`), and further divided into `presentation` (UI), `domain` (business logic/engines), and `data` (repositories/models). This modularity ensures the `OutcomeEngine` can be unit-tested in isolation from the Flutter framework.

### 4. Routing
Declarative routing using `go_router` handles deep linking and parameter passing (e.g., `/incident/:id/trace/:correlationId`), enabling a seamless, web-friendly navigation structure.

## 🧭 Architectural Deep Dive

### Content Hydration Pipeline

Scenario content lives in a single versioned asset (`assets/incidents.json`) and is hydrated into a normalized SQLite schema on first launch. Rich, nested fields that have no dedicated columns — infra `configs`, `criticalLogIds`, and `affectedServices` — are persisted as JSON-encoded columns and rehydrated by the repository, so the full `Incident` aggregate reaches the UI and the scoring engine intact.

```mermaid
sequenceDiagram
    participant App as main()
    participant DBP as DatabaseProvider
    participant Bundle as rootBundle (assets)
    participant Loader as ContentLoader
    participant SQLite as SQLite (WAL)
    participant Repo as SeasonRepository
    participant UI as SeasonSelectorScreen

    App->>DBP: watch(databaseProvider)
    DBP->>SQLite: openDatabase(version: 7)
    alt first launch / version bump
        SQLite-->>DBP: onCreate
        DBP->>SQLite: CREATE TABLEs (schema)
        DBP->>Loader: seedDatabase(db)
        Loader->>Bundle: loadString('assets/incidents.json')
        Bundle-->>Loader: raw JSON (100 incidents)
        Loader->>SQLite: INSERT seasons/tags/badges/incidents/logs/…
        Note over Loader,SQLite: configs, criticalLogIds &<br/>affectedServices stored as JSON columns
    end
    DBP-->>App: Database ready
    UI->>Repo: getSeasonsWithIncidents()
    Repo->>SQLite: SELECT incidents + tags
    SQLite-->>Repo: rows (JSON-encoded columns)
    Repo->>Repo: decode JSON → Incident.fromJson()
    Repo-->>UI: List<Season> (fully hydrated)
```

### Investigation → Hypothesis → Outcome Engine

An investigation is a small state machine spread across Riverpod providers: a running timer captures MTTR, the first observability action captures TTD, pinned logs feed **Evidence Accuracy**, and infra sliders feed **Infra Optimality**. At resolution, the framework-free `OutcomeEngine` combines these into a score, and the result is persisted back to update the user's XP, mastery, and — transitively — their leaderboard rank.

```mermaid
sequenceDiagram
    participant User
    participant Dash as IncidentDashboard
    participant Timer as timerProvider
    participant Logs as LogViewer / EvidencePanel
    participant Infra as infraConfigProvider
    participant Flow as HypothesisFlowScreen
    participant Engine as OutcomeEngine
    participant Repo as UserRepository
    participant Board as leaderboardProvider

    User->>Dash: Open incident
    Dash->>Timer: start() (MTTR clock)
    User->>Logs: Inspect & pin critical logs
    Note over Logs: first access → TTD captured
    User->>Infra: Tune DB pool / cache TTL / timeouts
    User->>Flow: Select hypothesis + fix
    Flow->>Engine: calculateOutcome(incident, pinnedLogs,<br/>userConfigs, fix, times…)
    Engine->>Engine: evidence % · infra optimality ·<br/>hypothesis/fix correctness
    Engine-->>Flow: OutcomeResult (status, score, XP)
    Flow->>Repo: saveAttemptAndUpdateMastery(...)
    Repo->>Repo: persist attempt, XP, per-tag mastery
    Repo-->>Board: stats change → readiness recomputed
    Board-->>User: Updated rank on leaderboard
```

## 📊 Operational Readiness Score

To drive retention and prove competency, the app calculates an aggregate **Readiness Score** presented via a Radar Chart on the user profile. The score evaluates:
- **Speed:** Based on MTTR.
- **Precision:** Frequency of choosing the *optimal* fix versus a temporary patch.
- **Breadth:** Mastery across different system tags (Database, Performance, Config).
- **Depth:** Forensic accuracy in pinning critical evidence logs.

## 📦 Getting Started

**Target platforms:** iOS and Android. (The app also runs on desktop for development — `main.dart` transparently switches to the `sqflite_common_ffi` database factory on Windows/Linux/macOS.)

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/incident_chronicles.git
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run on a connected device or emulator:
   ```bash
   flutter run
   ```
4. Build a release artifact:
   ```bash
   flutter build apk      # Android
   flutter build ipa      # iOS (requires macOS + Xcode)
   ```

## 🧪 Testing

Coverage is anchored on deterministic, framework-light layers so the suite runs offline and without flakiness:
- **Unit Tests:** The `OutcomeEngine` scoring matrix and the leaderboard readiness-score formula.
- **Integration Tests:** The content pipeline — asset JSON → `ContentLoader` seeding → `SeasonRepository` rehydration — including cross-reference validation across all 100 authored scenarios.
- **Widget Tests:** Self-contained UI components (e.g. the `XPBar`).

> Full app-boot is intentionally exercised through the content-pipeline integration test rather than a `flutter test` boot harness, because booting the whole app pulls in networked `google_fonts` and the off-clock FFI database — that belongs in `integration_test/` on a real device.

```bash
flutter test
```

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
