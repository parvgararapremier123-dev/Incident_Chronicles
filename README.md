# Incident Chronicles: The SRE & DevOps Simulator

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg?logo=flutter)](https://flutter.dev)
[![State Management](https://img.shields.io/badge/State_Management-Riverpod-blueviolet.svg)](https://riverpod.dev)
[![Database](https://img.shields.io/badge/Database-SQLite-informational.svg)](https://pub.dev/packages/sqflite)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**Incident Chronicles** is a gamified, cross-platform simulation engine designed to train and test Site Reliability Engineers (SREs), DevOps professionals, and Backend Developers. It simulates high-stakes production outages, challenging investigators to trace distributed request flows, tune infrastructure configurations, and resolve critical incidents under time pressure.

## 🚀 Core Features

- **Distributed Trace Visualizer:** Seamlessly transition from raw logs to a visual request flow across multiple microservices (e.g., Gateway → Auth → Cart) using correlation IDs.
- **Dynamic "War Room" Dashboard:** A highly immersive UI featuring a degrading System Status Page, a real-time scrolling company chat feed (simulating Slack/PagerDuty alerts), and live metrics charts (`fl_chart`).
- **Infrastructure Tuning:** Don't just patch the code; tune the system. Tweak variables like `DB Connection Pool Size` and `Cache TTL`. Sub-optimal configurations lead to persistent degradation, emphasizing the trade-offs of system performance.
- **Advanced SRE Analytics:** The proprietary Outcome Engine calculates professional metrics, including:
  - **MTTR (Mean Time To Recovery):** Overall resolution speed.
  - **TTD (Time To Detect):** How quickly the investigator accesses observability tools.
  - **Evidence Accuracy:** Evaluates forensic depth by validating pinned logs against the authored "critical path" of the incident.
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

## 📊 Operational Readiness Score

To drive retention and prove competency, the app calculates an aggregate **Readiness Score** presented via a Radar Chart on the user profile. The score evaluates:
- **Speed:** Based on MTTR.
- **Precision:** Frequency of choosing the *optimal* fix versus a temporary patch.
- **Breadth:** Mastery across different system tags (Database, Performance, Config).
- **Depth:** Forensic accuracy in pinning critical evidence logs.

## 📦 Getting Started

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/incident_chronicles.git
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

## 🧪 Testing

The architecture supports high-coverage testing:
- **Unit Tests:** For `OutcomeEngine` and `PostMortemGenerator`.
- **Widget Tests:** For critical UI components like the `TraceVisualizerScreen`.

```bash
flutter test
```

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
