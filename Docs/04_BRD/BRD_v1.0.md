# BUSINESS REQUIREMENTS DOCUMENT (BRD)
## Project Syncra: Student Habit Synchronization & Academic Sprint Engine
**Document Identifier:** SYNCRA-DOC-BRD-001  
**Release Version:** 1.0.0  
**Lead Engineer:** Zain-Ul-Abedin  
**Roll Number:** PTUT-F21-BSE-042  
**Department:** Department of Software Engineering  
**Institution:** Punjab Tianjin University of Technology (PTUT), Lahore  
**Target Architecture:** Decoupled N-Tier (Flutter Client + Next.js 14 API + Drift SQLite + MongoDB Atlas)  
**Standard Compliance:** IEEE / ISO 29148 Standard Business Requirements Specification  

---

## 1. Executive Summary & Product Vision

Modern higher-education undergraduate students face severe academic friction balancing multi-course sprint deadlines, rigorous daily study disciplines, statutory 75% lecture attendance thresholds, and collaborative group study commitments. Generic consumer productivity tools (e.g., Todoist, Notion, Habitica) fail university students because they are completely disconnected from academic workflows: they provide no awareness of course attendance debarment limits, inflict punitive streak resets during heavy exam periods, and rely on continuous high-bandwidth cloud connectivity that fails in campus classroom environments.

**Project Syncra** is an intelligent, offline-first cross-platform academic productivity ecosystem engineered specifically for university students. By unifying habit cadence tracking, 48-hour streak recovery shields, a 75% attendance radar, coursework Gantt progression, and peer study accountability into a soothing, high-performance Botanical Matcha interface, Syncra transforms chaotic undergraduate routines into a structured, gamified daily momentum engine.

Syncra operates on a **Decoupled Zero-Cost Architecture ($0.00/month)** across Flutter 3.24+ (Dart 3.5+), Riverpod state management, Drift SQLite local storage, Supabase Cloud Authentication with custom Resend SMTP 6-digit OTP delivery, and an administrative control center powered by Next.js 14 and MongoDB Atlas.

---

## 2. Strategic Business Objectives & KPIs

| Objective ID | Strategic Objective Statement | Key Performance Indicator (KPI) Target | Verification Metric |
|:---|:---|:---|:---|
| **BO-1: Habit Retention** | Enable students to establish and maintain consistent daily academic study routines. | >= 75% 14-day habit streak retention across student cohort. | Analytics & Database Telemetry |
| **BO-2: Attendance Protection** | Proactively alert students before lecture absences breach statutory 75% exam eligibility limits. | < 2% accidental course debarment rate due to attendance deficits. | Attendance Log Records |
| **BO-3: Focus Velocity** | Facilitate frictionless deep study sessions through integrated on-device focus timers. | Average 120+ minutes of tracked deep focus per active user weekly. | Focus Session Counter |
| **BO-4: Peer Accountability** | Enforce collaborative study team milestones through M-of-N check-in contracts. | >= 80% milestone completion rate within registered study squads. | Squad Contract Logs |
| **BO-5: Zero-Cost Cloud** | Operate the entire application, database, and auth infrastructure at zero recurring cost. | $0.00/month operational billing across all cloud providers. | Provider Invoices ($0.00) |
| **BO-6: Sub-Second Offline Speed**| Guarantee instant UI response times regardless of campus Wi-Fi network conditions. | Local habit and attendance mutations complete in < 10ms. | Client Perf Profiler |

---

## 3. Problem Horizon & Market Opportunity

### 3.1 The Undergraduate Productivity Void
Undergraduate engineering students are required to balance an average of 18 credit hours per semester, translating to 24-30 contact hours weekly between theoretical lectures and practical laboratory assignments. Existing task management applications are designed either for corporate enterprise professionals (Asana, Jira) or casual personal checklists (Any.do, Apple Reminders). 

### 3.2 Market Gaps Identified
1. **The Attendance Trap**: Over 20% of university students face exam debarment or penalty fines each semester due to accidental attendance shortages. No mainstream productivity application provides an integrated attendance deficit calculator.
2. **The "Broken Habit" Syndrome**: Psychology research demonstrates that habit tracking apps that inflict punitive total streak resets upon a single missed day cause immediate user disengagement. Syncra's mathematical 48-Hour Recovery Shield solves this fundamental behavioral flaw.
3. **Connectivity Vulnerability**: Campus facilities are notorious for cellular dead zones. An application that cannot function completely offline creates friction at the exact moment students need to log check-ins.

---

## 4. Target User Classes & Market Segments

Syncra addresses three distinct user classes across the academic ecosystem:

1. **Undergraduate Students (Primary Consumer)**:
   - Needs: Daily study discipline, attendance debarment protection, coursework countdowns, and distraction-free visual ergonomics.
   - Access Channel: Cross-platform mobile application (Android / iOS).
2. **Academic Study Squads (Collaborative Sub-Segment)**:
   - Needs: Shared accountability contracts, collective sprint goals, and peer leaderboards.
   - Access Channel: In-app Team Rooms and Quorum Contracts.
3. **University / System Administrators (Governance Tier)**:
   - Needs: Student profile verification, security auditing, live OTP delivery monitoring, and telemetry review.
   - Access Channel: Next.js 14 Web SuperAdmin Workstation.

---

## 5. Detailed Business Requirements (BR-01 to BR-11)

### BR-01: Multi-Cadence Habit Scheduling & Tracking
The system shall enable students to define, organize, and check off academic, physical, coding, and mindfulness habits across four distinct temporal cadences: Daily, Weekly, Monthly, and Quarterly.
- **Priority**: High (MVP Gate)
- **Business Rule**: Toggling a habit must execute immediately on local storage without awaiting cloud network roundtrips.

### BR-02: Empirical Mathematical Streak Calculus & 48h Recovery Shields
The system shall compute consecutive streak intervals using UTC date boundaries and maintain a student recovery reserve of up to 2 "Recovery Shields".
- **Priority**: High (MVP Gate)
- **Business Rule**: When an active habit is not logged within a 24-hour UTC window, the system shall automatically consume 1 active shield rather than resetting the streak counter to 0.

### BR-03: Smart Timetable & 75% Attendance Deficit Radar
The system shall provide a visual weekly lecture timetable and compute real-time attendance percentages against the mandatory 75% exam qualification benchmark.
- **Priority**: High (MVP Gate)
- **Business Rule**: If attendance drops below 75%, the system shall compute and display the exact number of future consecutive lectures ($N_{req}$) required to restore compliance using the formula:
  $$\frac{Attended + N_{req}}{Total + N_{req}} \ge 0.75$$

### BR-04: Authentic Student Identity & Multi-Tenant Authentication
The system shall enforce verified student accounts capturing email, full name, department, academic year, and student ID. Authentication shall utilize Supabase Cloud Auth with 6-digit OTP codes delivered via Resend Custom SMTP.
- **Priority**: High (MVP Gate)
- **Business Rule**: OTP codes must expire after 10 minutes. Accounts must be cleanly removable from authentication databases upon student request.

### BR-05: Offline-First Local Persistence & FIFO Background Sync
The system shall maintain all student records, habits, check-ins, and timetable data in a local Drift SQLite database on the client device.
- **Priority**: High (MVP Gate)
- **Business Rule**: All mutations performed offline shall be appended to an indexed FIFO queue and replayed against the cloud backend upon network reconnection with zero data loss.

### BR-06: Coursework Deliverables & Multi-Milestone Gantt Progression
The system shall track academic assignments, semester project milestones, and exam dates with countdown urgency timers and completion percentage bars.
- **Priority**: High
- **Business Rule**: Overdue milestones must be flagged with visual urgency styling without locking user access.

### BR-07: Study Squads & M-of-N Quorum Accountability Contracts
The system shall allow students to form private study rooms with peer accountability contracts requiring a configurable quorum of members ($M \le N$) to check in before group streaks advance.
- **Priority**: Medium
- **Business Rule**: Quorum progress resets at the close of each UTC day.

### BR-08: In-App Economy & "Syncra Sparks" Virtual Ledger
The system shall issue an in-app virtual currency ("Syncra Sparks") rewarded through verified habit streaks, focus sessions, and attendance milestones.
- **Priority**: High
- **Business Rule**: Sparks must be tracked in an append-only, double-entry transactional ledger preventing client-side tampering.

### BR-09: Cosmetic Personalization & Theme Customizer
The system shall allow students to redeem Syncra Sparks for premium visual themes (Matcha Noir, Obsidian Lime, Soft Mint) and profile frames.
- **Priority**: Medium
- **Business Rule**: Premium themes must strictly preserve the Material You 50% radius pill button standard and Google Fonts `Lexend` typography.

### BR-10: SuperAdmin Governance & Real-Time OTP Console
The system shall provide an administrative web dashboard for system administrators to audit registered student profiles, monitor live OTP delivery logs, and trigger administrative overrides.
- **Priority**: High
- **Business Rule**: Web admin portal access must be strictly restricted via serverless role-based access control (RBAC).

### BR-11: Zero-Cost Cloud Operation & Infrastructure Decoupling
The entire system architecture must be deployable and maintainable on zero-cost cloud tiers ($0.00/month), utilizing Vercel, Supabase, Render, and MongoDB Atlas.
- **Priority**: High (Mandatory Architectural Invariant)

---

## 6. Virtual Economy & Monetization Model

Syncra features a dual-tier academic sustainability model:

```
+-----------------------------------+-----------------------------------+
| FREE SCHOLAR BASE TIER            | SYNCRA PLUS SUBSCRIPTION TIER     |
| - Unlimited local habit tracking  | - All Free Scholar capabilities   |
| - 48h Streak Recovery Shields     | - Advanced attendance analytics   |
| - Smart Timetable & 75% Radar     | - Matcha Noir & Obsidian Themes   |
| - Coursework Countdown Hub        | - Custom haptic & audio soundpacks|
| - Standard Syncra Sparks earning  | - 2x Syncra Sparks multiplier     |
| - Cost: $0.00 (Free Forever)      | - Sandbox Stripe / In-App Purchase|
+-----------------------------------+-----------------------------------+
```

### In-App Economy Invariants:
- **Sparks Earning**:
  - Habit check-in completed: +5 Sparks
  - 7-Day perfect streak bonus: +50 Sparks
  - 25-minute Pomodoro focus block: +10 Sparks
  - Weekly attendance >= 80%: +25 Sparks
- **Sparks Redemption**:
  - Emergency Recovery Shield recharge: 100 Sparks
  - Matcha Noir Velvet Theme: 200 Sparks
  - Hexagonal Achievement Trophy Frame: 150 Sparks

---

## 7. Zero-Cost Infrastructure & Financial Sustainability

The system is engineered to operate at an exact **$0.00/month** run rate through intelligent architectural decoupling:

| Architectural Component | Cloud Provider & Tier | Cost | Quota Ceiling | Projected Utilization (1,000 Users) |
|:---|:---|:---:|:---|:---|
| **Mobile Client Runtime** | On-Device Flutter / SQLite | $0.00 | Local device resources | N/A (Client execution) |
| **Authentication & IAM** | Supabase Cloud (Free) | $0.00 | 50,000 Monthly Active Users | ~1,000 MAU (2.0% quota) |
| **Transactional Email Gateway** | Resend Custom SMTP (Free) | $0.00 | 3,000 emails/month | ~600 OTP emails/month (20% quota) |
| **Admin Portal & API Gateway** | Vercel Serverless (Hobby) | $0.00 | 100 GB Bandwidth, 1M Edge Invocations | ~5 GB Bandwidth (5.0% quota) |
| **Cloud Document Storage** | MongoDB Atlas (M0 Tier) | $0.00 | 512 MB Storage, Shared RAM | ~45 MB Storage (8.7% quota) |
| **Multimodal AI Parser** | Gemini 2.0 Flash (Free API) | $0.00 | 15 RPM, 1M TPM | ~2 RPM peak (13.3% quota) |
| **TOTAL RECURRING EXPENSE** | | **$0.00/mo** | | **100% Zero-Cost Budget Compliance** |

---

## 8. Governance, Security & Compliance Requirements

1. **Zero-Trust Token Integrity**: All API transactions require cryptographically signed Supabase JWT bearer tokens validated at the API boundary.
2. **Local Cryptographic Enclaves**: All sensitive credentials, session tokens, and local cache keys must reside within `flutter_secure_storage` utilizing Apple Keychain (iOS) and Android KeyStore with AES-256 encryption.
3. **Data Erasure & Account Sovereignty**: In full compliance with digital privacy standards, students must possess the unilateral ability to permanently purge their profiles, habit histories, and authentication records via an on-device "Delete Account" action.
4. **Absolute Zero-Emoji Governance**: All system messages, logs, UI buttons, and documents must adhere strictly to plain ASCII indicators (`[x]`, `[PASS]`, `[FAIL]`) to preserve professional academic and engineering rigor.

---

## 9. Requirements Traceability Matrix (BRD to SRS Mapping)

| Business Req ID | SRS Functional Req | Architecture Tier | Verification Test Suite | Status |
|:---|:---|:---|:---|:---:|
| **BR-01 (Habit Engine)** | FR-2.1 - FR-2.4 | Presentation & DAL (Drift SQLite) | HabitDaoUnitTest, WidgetTest | [PASS] |
| **BR-02 (Streak Calculus)** | FR-3.1 - FR-3.4 | Business Logic Layer (BLL) | StreakCalculusUnitTest | [PASS] |
| **BR-03 (75% Attendance)** | FR-10.1 - FR-10.4 | Business Logic Layer (BLL) | AttendanceRadarMathTest | [PASS] |
| **BR-04 (Student Auth)** | FR-1.1 - FR-1.4 | Auth Repository & Supabase | AuthIntegrationTest, OtpTest | [PASS] |
| **BR-05 (Offline SQLite)** | FR-7.1 - FR-7.4 | DAL (Drift SQLite & FIFO Queue) | DriftQueueMigrationTest | [PASS] |
| **BR-06 (Coursework Hub)** | FR-4.1 - FR-4.3 | Presentation & BLL | CourseworkGanttTest | [PASS] |
| **BR-07 (Study Squads)** | FR-5.1 - FR-5.4 | BLL & Cloud MongoDB Gateway | SquadQuorumLogicTest | [PASS] |
| **BR-08 (Sparks Ledger)** | FR-11.2 - FR-11.3 | Business Logic & Ledger Service | SparksLedgerTransactionTest | [PASS] |
| **BR-09 (Themes & Store)** | FR-11.1 - FR-11.4 | Presentation & ThemeController | ThemeSwitchingWidgetTest | [PASS] |
| **BR-10 (Admin Control)** | FR-9.1 - FR-9.4 | Next.js 14 Admin Portal | AdminRbacMiddlewareTest | [PASS] |
| **BR-11 (Zero-Cost Setup)**| FR-8.1 - FR-8.4 | Cloud Architecture Infrastructure | CloudTopologyAuditTest | [PASS] |
