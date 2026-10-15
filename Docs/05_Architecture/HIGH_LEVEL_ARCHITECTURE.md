# HIGH-LEVEL ARCHITECTURE & CLOUD TOPOLOGY
## Project Syncra: Minimalist Gamified Student Academic Sprint & Habit Synchronization Tracker Ecosystem
**Document Identifier:** SYNCRA-DOC-HLA-001  
**Release Version:** 2.0.0  
**Lead Engineer:** Zain-Ul-Abedin  
**Roll Number:** PTUT-F21-BSE-042  
**Department:** Department of Software Engineering  
**Institution:** Punjab Tianjin University of Technology (PTUT), Lahore  
**Standard Compliance:** IEEE 1471 / ISO/IEC 42010 Architecture Description Standard  

---

## 1. Architectural Philosophy & Layered Topology

Project Syncra is structured around a strict **4-Tier Decoupled Clean Architecture** spanning the Flutter mobile client and the serverless cloud backend. The core architectural invariant is **Unidirectional Dependency and Strict Layer Isolation**:

1. **Presentation Layer (PL)**: Renders UI widgets and listens to Riverpod `StateNotifier` state streams. The PL has zero direct access to the database or remote API clients.
2. **Business Logic Layer (BLL)**: Encapsulates pure domain entities, interactors/use cases, and mathematical invariant calculation engines (Streak Calculus, Attendance Deficit Radar, Sparks Economy).
3. **Data Access Layer (DAL)**: Implements repository contracts, manages local Drift SQLite persistence, orchestrates `flutter_secure_storage` hardware enclaves, and manages network requests via Dio with an indexed FIFO mutation queue.
4. **Cloud Backend & Database Tier**: Provides serverless API routing via Next.js 14 on Vercel Edge, authentication via Supabase Cloud Auth, transactional email delivery via Resend Custom SMTP, and cloud persistence on MongoDB Atlas.

```mermaid
flowchart TD
    subgraph Client["Flutter Mobile Client (On-Device Architecture)"]
        subgraph PL["Tier 1: Presentation Layer (PL)"]
            PL_UI["UI Screens & Stateless Widgets\n(Welcome, Onboarding, Login, Register, Home, Timetable)"]
            PL_VM["Riverpod StateNotifiers & Controllers\n(ThemeController, AuthController, HabitController)"]
        end

        subgraph BLL["Tier 2: Business Logic Layer (BLL)"]
            BLL_UC["Domain Use Cases & Interactors\n(AuthenticateStudent, VerifyOtp, LogHabit, CalculateRadar)"]
            BLL_DS["Domain Services & Invariant Engines\n(StreakCalculusEngine, AttendanceRadarEngine, SparksLedger)"]
            BLL_ENT["Immutable Domain Entities\n(StudentProfile, HabitEntity, TimetableSlot, StreakRecord)"]
        end

        subgraph DAL["Tier 3: Data Access Layer (DAL)"]
            DAL_REPO["Repository Implementations\n(AuthRepositoryImpl, HabitRepositoryImpl, TimetableRepoImpl)"]
            DAL_LOCAL["Local Cache & Hardware Persistence\n(flutter_secure_storage, Drift SQLite 3.45+ DAO)"]
            DAL_REMOTE["Remote API Client & Offline Sync\n(Dio HTTP Client with Interceptors & FIFO Queue)"]
        end

        PL_UI --> PL_VM
        PL_VM --> BLL_UC
        BLL_UC --> BLL_DS
        BLL_UC --> BLL_ENT
        BLL_UC --> DAL_REPO
        DAL_REPO --> DAL_LOCAL
        DAL_REPO --> DAL_REMOTE
    end

    subgraph Cloud["Tier 4: Cloud Backend & Services ($0.00/Month Architecture)"]
        SUPA["Supabase Cloud Auth\n(PostgreSQL Auth Schema & JWT Signer)"]
        RESEND["Resend Custom SMTP Gateway\n(smtp.resend.com:465 - 6-Digit OTP Delivery)"]
        VERCEL["Next.js 14 API Gateway & Admin CRM\n(Vercel Serverless Edge Functions)"]
        MONGO["MongoDB Atlas Shared Cluster\n(M0 Free Tier - Profiles, Quorums, Sparks)"]
        GEMINI["Google Gemini 2.0 Flash API\n(Multimodal Syllabus & Timetable Ingestion)"]

        SUPA -->|Dispatches OTP Event| RESEND
        VERCEL --> MONGO
    end

    DAL_REMOTE <==>|Encrypted HTTPS / TLS 1.3| SUPA
    DAL_REMOTE <==>|REST JSON Replay| VERCEL
    DAL_REMOTE -.->|Multimodal Ingestion| GEMINI
```

---

## 2. Data Flow Diagrams (DFD)

### 2.1 DFD Level 0: Ecosystem Context Diagram
The Level 0 context diagram defines the boundary of the Syncra ecosystem, external entities, and primary data exchanges.

```mermaid
flowchart TD
    Student(["Undergraduate Student"])
    Admin(["System Administrator"])
    
    subgraph Boundary["Syncra Academic Ecosystem"]
        SyncraCore[["Syncra Core System\n(Flutter Client + Drift SQLite + Next.js API)"]]
    end
    
    EmailService[["Resend SMTP Email Service"]]
    AuthCloud[["Supabase Auth Service"]]
    DBCloud[["MongoDB Atlas Database"]]
    AIService[["Gemini 2.0 Flash AI Service"]]

    Student -->|Registration Credentials & Habit Check-ins| SyncraCore
    SyncraCore -->|Real-Time Streak & 75% Attendance Radar Alerts| Student
    
    SyncraCore -->|Auth Challenge Request| AuthCloud
    AuthCloud -->|Trigger Verification Email| EmailService
    EmailService -->|6-Digit Numeric OTP Code| Student
    
    SyncraCore -->|Queued FIFO Sync & Audit Telemetry| DBCloud
    DBCloud -->|Synced Profiles & Squad Quorum Data| SyncraCore
    
    SyncraCore -->|Course Syllabus & Timetable Images| AIService
    AIService -->|Structured JSON Timetable Slots| SyncraCore
    
    Admin -->|Administrative Overrides & Student Verification| SyncraCore
    SyncraCore -->|Live System Health, OTP Logs & CRM Data| Admin
```

---

### 2.2 DFD Level 1: Functional Subsystem Decomposition

```mermaid
flowchart TD
    subgraph DFD1["Syncra Level 1 Functional Decomposition"]
        P1["1.0 Authentication & Identity Engine"]
        P2["2.0 Habit Execution & Streak Invariant Engine"]
        P3["3.0 Smart Timetable & 75% Attendance Radar"]
        P4["4.0 Coursework & Exam Countdown Manager"]
        P5["5.0 Offline Drift SQLite & FIFO Queue Drainer"]
        P6["6.0 SuperAdmin Governance & Telemetry Monitor"]
    end

    D1[("Local Drift SQLite Store")]
    D2[("Hardware Keychain / KeyStore")]
    D3[("MongoDB Atlas Cloud Database")]
    D4[("Supabase Auth Registry")]

    %% P1 Flows
    P1 -->|Store JWT & Session Keys| D2
    P1 -->|Verify User Record| D4
    P1 -->|Cache Profile Data| D1

    %% P2 Flows
    P2 -->|Query & Update Habit Records| D1
    P2 -->|Enqueue Offline Mutation| P5
    P2 -->|Increment Sparks Ledger| D1

    %% P3 Flows
    P3 -->|Query Lecture Slots & Compute Deficit| D1
    P3 -->|Log Attendance Status| D1
    P3 -->|Enqueue Attendance Mutation| P5

    %% P4 Flows
    P4 -->|Read Milestone Deadlines| D1
    P4 -->|Update Gantt Completion| D1

    %% P5 Flows
    P5 -->|Read Indexed Pending Mutations| D1
    P5 -->|HTTP Replay over Network| D3
    P5 -->|Purge Executed Mutations| D1

    %% P6 Flows
    P6 -->|Query Live Student Profiles & OTPs| D3
    P6 -->|Trigger Admin Override| D4
```

---

## 3. Zero-Cost Cloud Deployment Topology ($0.00/Month)

The entire backend and support infrastructure operates on perpetual zero-cost free tiers:

```
+-----------------------------------------------------------------------------------------+
|                                    INTERNET (HTTPS / TLS 1.3)                           |
+-----------------------------------------------------------------------------------------+
       |                                      |                                  |
       v                                      v                                  v
+-------------------------------+ +--------------------------------+ +--------------------+
| Vercel Global Edge            | | Supabase Cloud                 | | Resend SMTP        |
| - Platform: Next.js 14        | | - Auth Service (PostgreSQL)    | | - Host: port 465   |
| - API Routes: /api/*          | | - JWT Token Signer             | | - TLS Encrypted    |
| - Admin Workstation UI        | | - User Admin REST API          | | - 6-Digit OTP      |
| - Quota: 100 GB Bandwidth     | | - Quota: 50,000 MAU            | | - Quota: 3k / mo   |
| - Cost: $0.00 / month         | | - Cost: $0.00 / month          | | - Cost: $0.00 / mo |
+-------------------------------+ +--------------------------------+ +--------------------+
       |                                      |
       v                                      v
+-------------------------------+ +--------------------------------+
| MongoDB Atlas (Cloud DB)      | | Google Gemini 2.0 Flash        |
| - Tier: M0 Shared Free Tier   | | - Free Tier AI Endpoint        |
| - Storage: 512 MB             | | - 15 RPM / 1M TPM              |
| - Collections: users, squads  | | - Structured JSON Output       |
| - Cost: $0.00 / month         | | - Cost: $0.00 / month          |
+-------------------------------+ +--------------------------------+
```

---

## 4. Architectural Decision Records (ADR)

### ADR-001: Mobile Framework Selection (Flutter vs React Native)
- **Context**: The client application requires high-performance offline graphics, fluid animations, strict 60/120 FPS rendering for Pomodoro timers, and zero jitter across low-to-mid range Android devices.
- **Decision**: Selected **Flutter 3.24+ with Dart 3.5+** using the Impeller rendering backend over React Native / Expo.
- **Rationale**: Flutter compiles directly to Ahead-of-Time (AOT) ARM machine code, eliminating JavaScript bridge bottlenecks and thread synchronization delays. Impeller eliminates runtime shader compilation jank, delivering deterministic frame budgets (< 16.6ms).
- **Status**: [APPROVED / IMPLEMENTED]

### ADR-002: Client Persistence Engine (Drift SQLite vs Hive / Realm)
- **Context**: The client requires relational data modeling (foreign keys between Courses, TimetableSlots, AttendanceLogs, and Habits) with ACID transactions and reactive UI queries.
- **Decision**: Selected **Drift (formerly Moor) with SQLite 3.45+**.
- **Rationale**: Drift provides compile-time type-safe Dart DAOs, automated schema migrations, foreign key cascades, and direct SQLite C-bindings. Unlike NoSQL key-value stores (Hive/SharedPreferences), Drift allows complex relational JOINs essential for the 75% Attendance Deficit Radar.
- **Status**: [APPROVED / IMPLEMENTED]

### ADR-003: Authentication Engine (Supabase Auth + Resend SMTP vs Custom JWT Server)
- **Context**: Student registration requires authenticated email verification, 6-digit numeric OTP delivery, hardware-backed session persistence, and zero-cost serverless maintenance.
- **Decision**: Integrated **Supabase Cloud Auth** with custom **Resend SMTP** (`smtp.resend.com:465`).
- **Rationale**: Supabase provides a battle-tested PostgreSQL auth engine supporting 50,000 monthly active users for free. Routing OTP emails through Resend on port 465 ensures sub-2-second inbox delivery with custom Botanical Noir branding.
- **Status**: [APPROVED / IMPLEMENTED]

### ADR-004: Cloud Persistence Model (MongoDB Atlas M0 vs Self-Hosted Database)
- **Context**: Storing student profiles, study squad contracts, Sparks ledgers, and system telemetry without incurring recurring infrastructure bills.
- **Decision**: Selected **MongoDB Atlas M0 Free Cluster**.
- **Rationale**: MongoDB Atlas M0 provides 512MB storage with automated rolling backups and enterprise TLS encryption at $0.00/month. The document model provides flexible schema evolution for collaborative squad contracts.
- **Status**: [APPROVED / IMPLEMENTED]

---

## 5. Security & Data Flow Protocols

1. **Zero-Trust Communication**: All client-server communications operate over HTTPS with TLS 1.3. Unencrypted HTTP traffic is rejected at the edge gateway.
2. **Hardware-Backed Credential Storage**: All session refresh tokens, JWT bearers, and local cache encryption keys are stored within the iOS Keychain or Android KeyStore via `flutter_secure_storage`.
3. **Monotonic FIFO Ordering**: Offline mutation records include a monotonic transaction timestamp ($T_{mono}$) and unique UUID v4 identifier. When replaying against the API gateway, the server enforces idempotency by dropping duplicate mutation IDs.
4. **Data Sovereignty & Account Erasure**: The client provides an on-device Account Deletion action that triggers an atomic purge of the student record from Supabase `auth.users`, remote MongoDB collections, and the local Drift SQLite database.
