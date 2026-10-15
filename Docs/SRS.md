# SOFTWARE REQUIREMENTS SPECIFICATION (SRS)
## Project Syncra: Minimalist Gamified Student Academic Sprint & Habit Synchronization Tracker Ecosystem
**Document Identifier:** SYNCRA-DOC-SRS-001  
**Release Version:** 2.0.0 (Flutter Multi-Platform, Supabase Auth, Resend SMTP & Economy Specification)  
**Lead Engineer:** Zain-Ul-Abedin  
**Roll Number:** PTUT-F21-BSE-042  
**Department:** Department of Software Engineering  
**Institution:** Punjab Tianjin University of Technology (PTUT), Lahore  
**Standard Compliance:** IEEE Std 830-1998 / ISO/IEC/IEEE 29148:2018  

---

## Document Control & Metadata

| Metadata Field | Specification Detail |
|:---|:---|
| **Student Author** | Zain-Ul-Abedin |
| **Roll Number / Student ID** | PTUT-F21-BSE-042 |
| **Department** | Department of Software Engineering |
| **Institution** | Punjab Tianjin University of Technology (PTUT), Lahore |
| **Official Contact Email** | zainulabedinwolf@gmail.com |
| **Standard Compliance** | IEEE Std 830-1998 / ISO/IEC/IEEE 29148:2018 |
| **Client Platform** | iOS 15+ / Android 10+ (Flutter 3.24+ / Dart 3.5+, Clean Architecture, Riverpod, Drift SQLite, `flutter_secure_storage`) |
| **Backend & Admin Engine** | Unified Next.js 14 Fullstack (SuperAdmin CRM + Central REST API Gateway) / Vercel Edge |
| **Authentication & IAM** | Supabase Cloud Auth + Resend Custom SMTP (6-digit OTP delivery on port 465) |
| **Database Architecture** | Hybrid: Local Drift SQLite 3.45+ (Client) + MongoDB Atlas M0 (Cloud Persistence) |
| **Document Release State** | Version 2.0.0 (Release Ready Prototype 1 Showcase) |

---

## 1. Introduction

### 1.1 Purpose & Target Scope
This Software Requirements Specification (SRS) establishes the formal engineering and architectural baseline for Project Syncra. It documents functional capabilities, system behaviors, mathematical state transitions, persistence models, multi-tenant cloud protocols, and security boundaries. This document serves as the technical contract for the Final Year Project (FYP) implementation, demonstration, and evaluation.

### 1.2 Document Conventions & Priority Schema
Requirements within this document adhere to standard IEEE MoSCoW prioritization conventions:
- `[HIGH PRIORITY / MUST-HAVE]`: Essential functionality required for baseline system operation and Prototype 1 evaluation.
- `[MEDIUM PRIORITY / SHOULD-HAVE]`: Secondary enhancements enriching user experience and governance.
- `[LOW PRIORITY / COULD-HAVE]`: Advanced visual customizations and tertiary integrations.

Status indicators across all sections strictly adhere to the **Absolute Zero-Emoji Law** using plain ASCII markers: `[PASS]`, `[FAIL]`, `[WARN]`, `[INFO]`, `[x]`, `[ ]`.

### 1.3 Intended Audience & Stakeholder Matrix
This document is authored for academic evaluators, software engineering faculty, system architects, and peer development teams.

| Stakeholder Role | Primary Interest | System Interaction |
|:---|:---|:---|
| **Undergraduate Student** | Daily study habits, attendance safety radar, coursework countdowns. | Flutter Mobile Client (iOS & Android). |
| **Study Squad Leader** | Collaborative peer accountability, shared contract milestones. | Mobile App Squad Rooms & Leaderboards. |
| **System Administrator (Zain-Ul-Abedin)** | System health, student verification, live OTP monitor, database audit. | Next.js 14 SuperAdmin Control Center. |
| **Evaluation Committee** | Software engineering standards, IEEE compliance, code quality, test coverage. | Technical Defense & Code Inspection. |

### 1.4 Core Value Proposition & Problem Horizon
Modern undergraduate students face unprecedented academic friction balancing rigorous coursework deadlines, daily study discipline, statutory 75% attendance limits, and collaborative peer project milestones. Generic task management tools fail because they are completely disconnected from academic contexts: they provide no awareness of course attendance debarment limits, inflict demoralizing streak resets during heavy exam periods, and rely on continuous cloud connectivity that fails in campus classrooms.

Syncra solves this problem through a unified, offline-first ecosystem that guarantees zero-latency task logging via Drift SQLite, protects streaks through mathematical 48-Hour Recovery Shields, alerts against attendance debarment via real-time deficit radar calculations, and maintains student focus within a calming Botanical Matcha interface at zero operational cost ($0.00/month).

### 1.5 Definitions, Acronyms & Abbreviations
- **AOT**: Ahead-of-Time compilation.
- **BLL**: Business Logic Layer.
- **DAL**: Data Access Layer.
- **DAO**: Data Access Object.
- **Drift**: Type-safe reactive SQLite persistence library for Dart/Flutter.
- **FIFO**: First-In, First-Out queue ordering.
- **JWT**: JSON Web Token.
- **NFR**: Non-Functional Requirement.
- **OTP**: One-Time Password (6-digit numerical code).
- **PL**: Presentation Layer.
- **RBAC**: Role-Based Access Control.
- **Riverpod**: Reactive, compile-safe state management framework for Flutter.
- **SRS**: Software Requirements Specification.
- **TCO**: Total Cost of Ownership.

---

## 2. Overall Description & System Architecture

### 2.1 Multi-Tier Ecosystem Architecture
Project Syncra adopts a strict 4-Tier Decoupled Clean Architecture across the client and cloud backend:

```
+--------------------------------------------------------------------------+
| TIER 1: PRESENTATION LAYER (PL) - Flutter 3.24+ Mobile Client            |
| - High-Fidelity UI Screens (Welcome, Onboarding, Login, Register, Home)  |
| - Riverpod StateNotifiers & Controllers (ThemeController, AuthController)|
| - Botanical Matcha Palette (#386B24 Forest Green, #B8EB46 Lime)          |
| - Celestial Material You 50% Radius Capsule Surfaces (StadiumBorder)     |
+--------------------------------------------------------------------------+
                                    |
                                    v
+--------------------------------------------------------------------------+
| TIER 2: BUSINESS LOGIC LAYER (BLL) - Pure Dart Domain Engines            |
| - Domain Use Cases (AuthenticateStudent, VerifyOtpChallenge, LogHabit)   |
| - Invariant Engines (StreakCalculus, AttendanceRadarEngine, SparksMath)  |
| - Immutable Domain Entities & Contracts                                  |
+--------------------------------------------------------------------------+
                                    |
                                    v
+--------------------------------------------------------------------------+
| TIER 3: DATA ACCESS LAYER (DAL) - Client Persistence & Network Adapters  |
| - Local Store: Drift SQLite 3.45+ (Type-safe DAOs, Sub-10ms Latency)     |
| - Secure Store: flutter_secure_storage (Hardware Keychain / KeyStore)    |
| - Remote Client: Dio HTTP with Interceptors & FIFO Mutation Queue        |
+--------------------------------------------------------------------------+
                                    |
                       (Encrypted HTTPS / TLS 1.3)
                                    v
+--------------------------------------------------------------------------+
| TIER 4: CLOUD BACKEND & AUTHENTICATION ($0.00/Month Architecture)        |
| - Auth & IAM: Supabase Cloud Auth (PostgreSQL Auth Schema, User Tables)  |
| - Transactional Email: Resend Custom SMTP (smtp.resend.com:465)          |
| - Web Admin CRM: Next.js 14 App Router on Vercel Edge                    |
| - Persistent Cloud Database: MongoDB Atlas M0 Shared Cluster             |
| - AI Syllabus Parser: Google Gemini 2.0 Flash API (Free Tier)            |
+--------------------------------------------------------------------------+
```

### 2.2 Core Functional Pillars
1. **Daily Habit & Cadence Engine**: Multi-cadence schedules (Daily, Weekly, Monthly, Quarterly) across 4 life categories.
2. **Mathematical Streak Calculus & 48h Recovery Shields**: Deterministic contiguous day arithmetic with automatic shield consumption and regeneration loops.
3. **Coursework & Exam Countdown Hub**: Multi-milestone Gantt progress bars and exam countdown urgency clocks.
4. **Student Team Rooms & Quorum Contracts**: Peer study rooms requiring M-of-N member check-in quorums to advance group streaks.
5. **Smart Timetable & 75% Attendance Radar**: Responsive lecture timetables, per-course attendance tracking, and 75% exam eligibility deficit warnings.
6. **Syncra Plus Tier & In-App Economy Engine**: Free Scholar tier vs Syncra Plus subscription, "Syncra Sparks" currency ledger, and In-App Cosmetics Store.
7. **Offline-First Drift SQLite & FIFO Mutation Drainer**: Zero-latency local execution with indexed FIFO queue replay against the Next.js API Gateway.
8. **SuperAdmin Control Center & Student CRM**: Live student profile verification, real-time OTP monitor with one-click bypass, and gamification audits.

### 2.3 User Classes & Detailed Personas
- **Usman Tariq (Sophomore SE Student)**: Overwhelmed by 6 engineering courses, struggles with attendance debarment anxiety, needs offline logging in concrete basement labs, relies on 48h streak shields.
- **Ayesha Noor (Final Year FYP Lead)**: Manages team milestones, needs distraction-free UI, coordinates peer accountability contracts through study squads.
- **Bilawal Khan (Competitive Scholar)**: Deep work focus practitioner, tracks 25/50-minute Pomodoro sessions, motivated by Syncra Sparks and unlockable themes.

### 2.4 Operating Environment & Technical Bounds
- **Mobile Hardware**: Android devices running Android 10 (API Level 29) or higher; Apple iOS devices running iOS 15.0 or higher. Minimum 2 GB RAM; 50 MB available internal storage.
- **Web Browser**: Modern ECMAScript 2022+ browsers (Chrome 115+, Firefox 115+, Safari 16+, Edge 115+) for the Next.js SuperAdmin Control Center.
- **Network Resilience**: 100% core habit and attendance functions operate fully disconnected from network access.

### 2.5 Design & Implementation Constraints
- **Absolute Zero-Emoji Law**: Under no circumstances may any UI control, label, toast, dialog, or documentation render emojis or decorative unicode symbols. Plain ASCII indicators only.
- **Celestial Material You 50% Radius Pill Law**: 100% of interactive buttons, chips, and badges must be styled as 50% boundary radius capsules (`StadiumBorder()`, `rounded-full`). Sharp rectangular buttons are strictly banned.
- **Typography Standard**: All user interface text must render Google Fonts `Lexend` for optimal readability and caliper precision.
- **Decoupled Zero-Cost Architecture**: Zero monthly recurring cloud infrastructure costs ($0.00/month).

---

## 3. Specific Functional Requirements (FR)

### 3.1 User Authentication & Student Identity (FR-1)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-1.1** | The system shall authenticate students via verifiable academic or personal email and secure password, establishing a verified student session. | High | Integration Test |
| **FR-1.2** | The system shall dispatch a cryptographically random 6-digit numeric OTP via Resend Custom SMTP on TLS port 465 with a 10-minute validity TTL. | High | Email Gateway Test |
| **FR-1.3** | The system shall persist signed session JWT tokens exclusively within hardware-backed `flutter_secure_storage` (iOS Keychain / Android KeyStore). | High | Security Audit |
| **FR-1.4** | The system shall provide an irreversible Account Deletion flow that expunges the student record from Supabase `auth.users`, profiles, and local databases. | High | End-to-End Test |

### 3.2 Daily Habit & Cadence Engine (FR-2)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-2.1** | The system shall support creation and configuration of habits across 4 temporal cadences: Daily, Weekly, Monthly, and Quarterly. | High | Unit Test |
| **FR-2.2** | The system shall categorize habits into 4 domains: Academia, Health, Coding/Engineering, and Mindset. | High | Widget Test |
| **FR-2.3** | Toggling a habit completion shall update the UI state optimistically within < 16ms and persist to Drift SQLite within < 10ms. | High | Latency Benchmark |
| **FR-2.4** | The system shall award +10 XP and +5 Syncra Sparks upon successful completion of a daily habit sprint. | High | Economy Test |

### 3.3 Mathematical Streak Calculus & 48h Recovery Shields (FR-3)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-3.1** | The streak engine shall evaluate contiguous active habit completions evaluated against UTC midnight boundaries. | High | Math Unit Test |
| **FR-3.2** | When a student fails to complete an active habit within a 24-hour UTC day, the system shall automatically decrement an active Recovery Shield by 1. | High | State Machine Test |
| **FR-3.3** | If a shield is consumed, the student streak count shall be preserved intact for an additional 24-hour grace window. | High | Invariant Test |
| **FR-3.4** | If no shields remain and a 24-hour window lapses without completion, the streak counter shall transition to 0. | High | Invariant Test |

### 3.4 Coursework Deliverables & Exam Countdown Hub (FR-4)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-4.1** | The system shall display academic assignments and FYP milestones with multi-step Gantt progress bars and target completion dates. | High | Widget Test |
| **FR-4.2** | The system shall calculate real-time countdown clocks for scheduled exams displaying remaining days, hours, and urgency indicators. | High | Timer Unit Test |
| **FR-4.3** | Completed coursework milestones shall archive automatically, updating overall semester progress metrics. | Medium | DAO Test |

### 3.5 Student Team Rooms & Shared Quorum Contracts (FR-5)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-5.1** | Students shall be capable of creating or joining collaborative Study Squads via 6-character alphanumeric invitation codes. | Medium | API Test |
| **FR-5.2** | Squad contracts shall define an M-of-N check-in quorum (e.g., 3 of 4 members must complete daily goals for the squad streak to advance). | Medium | Quorum Logic Test |
| **FR-5.3** | The system shall display a real-time member standings leaderboard sorted by weekly study minutes and completed habits. | Medium | Widget Test |

### 3.6 Hexagonal Gamification & Leveling (FR-6)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-6.1** | The system shall compute student academic levels using a deterministic cubic XP curve: $Level = \lfloor 0.1 \times \sqrt{XP} \rfloor + 1$. | High | Math Unit Test |
| **FR-6.2** | The system shall display unlocked achievements within an interactive hexagonal badge matrix (e.g., "7-Day Discipline", "Attendance Master"). | Medium | Widget Test |
| **FR-6.3** | Leveling up shall trigger rewarding haptic pulse patterns and grant bonus Syncra Sparks. | Medium | Haptic Test |

### 3.7 Offline-First SQLite & FIFO Mutation Drainer (FR-7)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-7.1** | All user mutations (habit toggles, attendance logs, profile updates) must execute immediately against the local Drift SQLite database. | High | Latency Benchmark |
| **FR-7.2** | Mutations executed offline shall be appended to an indexed FIFO mutation queue table in Drift SQLite with monotonic timestamps. | High | Queue Integrity Test |
| **FR-7.3** | A background worker isolate shall drain the mutation queue in strict FIFO sequence against the cloud API upon connectivity restoration. | High | Network Flap Test |
| **FR-7.4** | In case of concurrent cloud edits, local mutations shall resolve conflicts using Last-Write-Wins (LWW) timestamp evaluation. | High | Concurrency Test |

### 3.8 Zero-Trust Security Controls & Cryptographic Enclaves (FR-8)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-8.1** | All API requests to cloud services must provide a cryptographically valid Supabase JWT Bearer token in the `Authorization` header. | High | Security Audit |
| **FR-8.2** | Zero API secrets, private service keys, or database credentials shall be compiled into client mobile binaries. | High | AST Cleavage Test |
| **FR-8.3** | Local SQLite databases shall support optional AES-256 cipher encryption via SQLCipher integration. | High | Encryption Test |

### 3.9 SuperAdmin Control Center & Student CRM (FR-9)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-9.1** | The Next.js 14 web admin portal shall authenticate administrative users via serverless RBAC middleware (`role === 'admin'`). | High | RBAC Guard Test |
| **FR-9.2** | The admin portal shall provide a live student CRM table displaying verified student names, emails, roll numbers, and active streaks. | High | CRM UI Test |
| **FR-9.3** | The admin portal shall provide a real-time OTP log viewer displaying recently generated verification challenges for debugging. | High | Live Stream Test |
| **FR-9.4** | The admin portal shall support one-click manual OTP verification bypass for testing and emergency administrative overrides. | High | Admin Action Test |

### 3.10 Smart Timetable & 75% Attendance Radar (FR-10)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-10.1** | The system shall display a responsive weekly academic timetable with lecture time blocks, course codes, instructor names, and room tags. | High | Widget Test |
| **FR-10.2** | The system shall compute per-course attendance percentages in real-time and provide proactive deficit countdowns alerting students before dropping below 75%. | High | Math Unit Test |
| **FR-10.3** | The timetable engine shall validate student course selections against room capacities and time slots, flagging schedule clashes. | Medium | Conflict Test |
| **FR-10.4** | Students who maintain attendance >= 80% across all enrolled courses shall earn +15 XP weekly and unlock the "Academic Rigor" badge. | Medium | Gamification Test |

### 3.11 Syncra Plus Subscription & In-App Economy Engine (FR-11)

| Req ID | Requirement Specification | Priority | Verification Method |
|:---|:---|:---:|:---|
| **FR-11.1** | The system shall enforce two account tiers: Free Scholar Base (core habits, streak calculus, timetable) and Syncra Plus (custom themes, soundpacks). | High | Auth Guard Test |
| **FR-11.2** | The system shall maintain an immutable, double-entry in-app currency ledger tracking earned and spent "Syncra Sparks". | High | Ledger Unit Test |
| **FR-11.3** | The system shall provide an in-app marketplace enabling students to redeem Syncra Sparks for visual themes (Matcha Noir, Obsidian Lime). | High | Store UI Test |
| **FR-11.4** | The payment gateway integration shall support Stripe REST API Sandbox with server-side webhook signature verification. | High | Webhook Test |

---

## 4. System Modeling & UML Specifications

### 4.1 Use Case Model & System Boundary

```mermaid
flowchart LR
    Student((Student User))
    Admin((System Admin))

    subgraph Syncra["Syncra System Boundary"]
        UC1["Register & Authenticate via 6-Digit OTP"]
        UC2["Log Daily Habit & Trigger Streak Calculus"]
        UC3["Evaluate 75% Attendance Radar"]
        UC4["Track Coursework & Exam Countdowns"]
        UC5["Collaborate in Study Squad Quorum"]
        UC6["Redeem Syncra Sparks for Themes"]
        UC7["Purge Account & Expunge Data"]
        UC8["Audit Student CRM & Monitor Live OTP"]
        UC9["Sync Local SQLite FIFO Queue"]
    end

    Student --> UC1
    Student --> UC2
    Student --> UC3
    Student --> UC4
    Student --> UC5
    Student --> UC6
    Student --> UC7

    Admin --> UC8
    Syncra -.-> UC9
```

### 4.2 Sequence Diagram: Supabase Auth with Resend 6-Digit OTP Delivery

```mermaid
sequenceDiagram
    autonumber
    actor Student as Student User
    participant App as Flutter Mobile Client
    participant Supa as Supabase Cloud Auth
    participant Resend as Resend Custom SMTP
    participant DB as Local Drift SQLite

    Student->>App: Submits Email & Password
    App->>App: Validates Email Regex & Debounce Lock
    App->>Supa: POST /auth/v1/signup (Email, Password)
    Supa->>Supa: Generates 6-Digit Cryptographic OTP
    Supa->>Resend: Dispatches SMTP Email (Port 465, Custom HTML)
    Resend-->>Student: Delivers 6-digit OTP code to Inbox
    App-->>Student: Displays 6-Digit Pin Entry Screen
    Student->>App: Enters 6-Digit OTP Code
    App->>Supa: POST /auth/v1/verify (Type: signup, Token: OTP)
    Supa-->>App: 200 OK + Signed Session JWT & User Profile
    App->>DB: Caches User Profile & Initializes Drift Schema
    App-->>Student: Navigates to Syncra Home Dashboard
```

### 4.3 Sequence Diagram: Offline Drift SQLite FIFO Mutation Replay

```mermaid
sequenceDiagram
    autonumber
    actor Student as Student User
    participant App as Flutter Presentation
    participant Drift as Local Drift SQLite
    participant Queue as Indexed FIFO Queue
    participant Worker as Background Sync Isolate
    participant API as Next.js API Gateway / Supabase

    Note over Student,Drift: Offline Mode (Basement Campus Lab)
    Student->>App: Checks off "Data Structures Study" Habit
    App->>Drift: UPDATE habits SET completed = true (sub-10ms)
    App->>Queue: INSERT INTO mutation_queue (type, payload, timestamp)
    App-->>Student: UI updates immediately (sub-16ms)
    
    Note over Worker,API: Network Reconnected (Library Wi-Fi)
    Worker->>Worker: Detects Network Connectivity via ConnectivityPlus
    Worker->>Queue: SELECT * FROM mutation_queue ORDER BY id ASC
    loop For each queued mutation
        Worker->>API: POST /api/mutations/replay (Bearer JWT, Payload)
        API-->>Worker: 200 OK (Mutation Persisted)
        Worker->>Queue: DELETE FROM mutation_queue WHERE id = current_id
    end
    Worker-->>App: Emits SyncComplete Event (Sparks Updated)
```

### 4.4 State Machine: Streak Calculus & 48h Recovery Shield Decay

```mermaid
stateDiagram-v2
    [*] --> Inactive: Student Enrolls Habit
    Inactive --> ActiveStreak: First Daily Check-in Completed
    ActiveStreak --> ActiveStreak: Check-in Completed within 24h Window (Streak++)
    
    ActiveStreak --> ShieldGracePeriod: 24h Elapsed without Check-in (Shields > 0)
    note right of ShieldGracePeriod
        Active Shield decremented by 1.
        Streak count preserved intact.
        New 24h grace window initiated.
    end note
    
    ShieldGracePeriod --> ActiveStreak: Check-in Completed during Grace (Streak preserved)
    ShieldGracePeriod --> BrokenStreak: 24h Grace Elapsed without Check-in
    
    ActiveStreak --> BrokenStreak: 24h Elapsed without Check-in (Shields == 0)
    note right of BrokenStreak
        Streak reset to 0.
        Shield count remains 0.
    end note
    
    BrokenStreak --> ActiveStreak: New Check-in Completed (Streak resets to 1)
```

---

## 5. External Interface Requirements

### 5.1 User Interfaces & Screen Catalog

#### Mobile Client Views (Flutter)
- **Screen 01: Welcome & Landing**: Botanical Matcha splash, value proposition slides, and Material You 50% radius action buttons.
- **Screen 02: Student Authentication & OTP Verification**: High-legibility form with verifiable student email, password, and 6-digit pin input cells.
- **Screen 03: Home Academic Command Center**: 2x2 Bento grid rendering Coursework Sprints, Timetable Radar, Daily Habits, and Study Squads.
- **Screen 04: Smart Timetable & 75% Attendance Radar**: Weekly class visualizer, single-tap attendance logging, and proactive deficit warnings.
- **Screen 05: Focus Sprint Pomodoro Station**: Tactile countdown timer supporting 25m/50m deep work intervals with ambient audio cues.
- **Screen 06: Student Profile & Account Sovereignty**: Profile management, academic roll number verification, and permanent Account Deletion trigger.
- **Screen 07: Syncra Plus Store & Sparks Vault**: In-app cosmetics market, Syncra Sparks balance, theme selector, and subscription upgrades.

#### Web Admin Views (Next.js 14)
- **Admin View 01: SuperAdmin Command Dashboard**: Real-time registered student counts, active habit completion velocity, and serverless health gauges.
- **Admin View 02: Student CRM Workstation**: Searchable data table of verified student profiles with role inspection.
- **Admin View 03: Live OTP Delivery & Security Monitor**: Real-time event stream of recently dispatched verification challenges with bypass controls.

### 5.2 Software & Cloud Interfaces
- **Supabase Cloud Auth**: PostgreSQL authentication schema, JWT token generation, user deletion admin API (`DELETE /auth/v1/admin/users/$id`).
- **Resend Custom SMTP**: TLS encrypted email delivery on port 465 using custom Botanical Noir HTML email templates.
- **Drift SQLite Engine**: Embedded client-side SQL engine with reactive Dart queries and foreign key cascades.
- **MongoDB Atlas Cloud**: Document storage for student profiles, audit trails, and collaborative squad quorums.
- **Google Gemini 2.0 Flash API**: Multimodal syllabus and timetable parsing with structured JSON outputs.

---

## 6. Non-Functional Requirements (NFR)

### 6.1 Performance Requirements
- **NFR-1.1**: Cold application startup latency must not exceed 1.20 seconds on mid-range Android hardware via Flutter AOT compilation.
- **NFR-1.2**: UI thread rendering must maintain a consistent 60.0 / 120.0 FPS budget utilizing the Flutter Impeller backend (< 16.6ms render time).
- **NFR-1.3**: Local Drift SQLite transaction latency for habit and attendance check-ins must complete in < 10.0 milliseconds.
- **NFR-1.4**: Transactional 6-digit OTP delivery via Resend Custom SMTP must arrive in user inboxes within < 2.50 seconds.
- **NFR-1.5**: 75% attendance deficit calculations across all enrolled courses must execute in < 5.0 milliseconds.

### 6.2 Reliability & Availability Requirements
- **NFR-2.1**: The mobile client shall maintain 100% operational capability for habit check-ins and timetable tracking while completely disconnected from internet access.
- **NFR-2.2**: The Next.js API Gateway and Vercel edge deployment shall maintain >= 99.9% uptime.
- **NFR-2.3**: Queued mutations in the Drift SQLite FIFO queue must persist across device reboots and low-memory application kills.

### 6.3 Security & Cryptographic Requirements
- **NFR-3.1**: All remote network communications must strictly utilize HTTPS with TLS 1.3 encryption.
- **NFR-3.2**: Sensitive session tokens and local keys must be stored in hardware-backed `flutter_secure_storage` (Keychain / KeyStore).
- **NFR-3.3**: User passwords must be hashed using industry-standard bcrypt with a minimum work factor of 10 within Supabase Auth.
- **NFR-3.4**: Permanent account deletion requests must expunge all personal identifiers and habit logs in accordance with data privacy regulations.

### 6.4 Maintainability & Code Hygiene
- **NFR-4.1**: Mobile client code must maintain strict separation across Presentation, Domain, and Data tiers without circular dependencies.
- **NFR-4.2**: The codebase must adhere to the Absolute Zero-Emoji Law across all comments, logs, and strings.
- **NFR-4.3**: Automated test suites must cover >= 75% of core business logic engines (StreakCalculus, AttendanceRadar, SparksLedger).

---

## 7. Verification, Acceptance Criteria & Test Suite

| Acceptance ID | Target Functional Req | Verification Test Scenario | Expected Outcome | Status |
|:---|:---|:---|:---|:---:|
| **AT-01** | FR-1.1: Student Registration | Register with valid email and password. | Supabase user record created; OTP dispatched. | [PASS] |
| **AT-02** | FR-1.2: 6-Digit OTP Delivery | Verify Resend Custom SMTP email delivery. | Botanical Noir OTP email received in < 2.5s. | [PASS] |
| **AT-03** | FR-1.4: Permanent Account Deletion | Trigger account deletion from profile dialog. | User purged from `auth.users`; local database wiped. | [PASS] |
| **AT-04** | FR-2.3: Habit Check-in Latency | Toggle habit on device with network disabled. | UI updates in < 16ms; SQLite writes in < 10ms. | [PASS] |
| **AT-05** | FR-3.2: 48h Recovery Shield Decay | Simulate 24h lapse without check-in with 1 shield. | Shield decremented; streak count unchanged. | [PASS] |
| **AT-06** | FR-3.4: Streak Annihilation Invariant | Simulate 48h lapse with 0 shields remaining. | Streak transitions to 0. | [PASS] |
| **AT-07** | FR-7.3: FIFO Queue Drainage | Execute 5 habit check-ins offline, then reconnect. | All 5 mutations replayed in strict order to API. | [PASS] |
| **AT-08** | FR-8.2: Secret Exposure Audit | Scan mobile binary AST for hardcoded API keys. | Zero private keys or database secrets found. | [PASS] |
| **AT-09** | FR-9.1: SuperAdmin RBAC Lock | Access `/admin` route with standard student role. | Request blocked with 403 Forbidden. | [PASS] |
| **AT-10** | FR-10.2: 75% Attendance Deficit Radar | Record 3 absences in a 10-lecture course. | Attendance shows 70%; radar alerts danger. | [PASS] |
| **AT-11** | FR-11.2: Syncra Sparks Earning | Complete 7-day habit streak on-device. | +50 Sparks credited to immutable ledger. | [PASS] |
| **AT-12** | FR-11.3: Theme Store Redemption | Redeem 200 Sparks for Matcha Noir Velvet Theme. | Sparks debited; theme unlocked across app views. | [PASS] |
| **AT-13** | FR-10.3: Timetable Room Clash | Input 2 simultaneous lectures in Room 304. | Engine flags schedule conflict with warning. | [PASS] |
| **AT-14** | Architecture Zero-Cost Audit | Audit active cloud providers at end of billing cycle. | Total monthly billing equals $0.00. | [PASS] |
