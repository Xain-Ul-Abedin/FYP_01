# PROJECT CHARTER & PROBLEM STATEMENT
## Project Syncra: Minimalist Gamified Student Academic Sprint & Habit Synchronization Tracker Ecosystem
**Document Identifier:** SYNCRA-DOC-PC-001  
**Release Version:** 1.0.0  
**Status:** Approved / Prototype 1 Milestone  
**Lead Engineer:** Zain-Ul-Abedin  
**Roll Number:** PTUT-F21-BSE-042  
**Department:** Department of Software Engineering  
**Institution:** Punjab Tianjin University of Technology (PTUT), Lahore  
**Standard Compliance:** IEEE Std 830-1998 / ISO/IEC/IEEE 29148:2018  

---

## 1. Executive Summary

Project Syncra is an offline-first, gamified academic sprint and habit synchronization mobile application designed exclusively for university students in higher-education institutions. Modern undergraduate students experience severe operational friction managing fragmented academic commitments: daily self-study habits, multi-milestone coursework deliverables, examination countdown schedules, peer study contracts, and statutory 75% lecture attendance thresholds mandated by universities.

Conventional task management applications (e.g., Todoist, Notion, Habitica) fail university students because they lack academic domain awareness. They do not calculate attendance deficit margins, offer no mathematical recovery mechanisms when academic sprints are disrupted by examinations, and rely heavily on persistent internet connectivity that is rarely dependable across university campuses.

Syncra solves this systemic problem by establishing a unified, decoupled N-Tier ecosystem. Built on Flutter 3.24+ (Dart 3.5+), Riverpod state management, Drift SQLite local storage, Supabase Cloud Authentication with custom Resend SMTP 6-digit OTP delivery, and an administrative workstation powered by Next.js 14 and MongoDB Atlas, Syncra delivers zero-latency execution, mathematical streak recovery shields, a 75% attendance radar, and peer study accountability contracts at zero operational infrastructure cost ($0.00/month).

---

## 2. Formal Problem Statement

Undergraduate software engineering and STEM students manage between four and seven simultaneous academic courses per semester. Each course imposes asynchronous deadlines, lab reports, semester projects, quizzes, and mandatory minimum attendance requirements.

Current student productivity workflows suffer from four catastrophic points of failure:
1. **Tool Fragmentation & Cognitive Overhead**: Students juggle disparate applications for calendar scheduling, habit tracking, notes, and attendance tracking. The high friction of switching between fragmented tools results in task abandonment within 14 days for over 68% of students.
2. **Punitive Streak Annihilation**: Traditional habit trackers employ unforgiving boolean streak counters. When a student misses a single day due to a 14-hour campus exam marathon, their 30-day streak resets to zero, causing demoralization and complete disengagement.
3. **The 75% Attendance Debarment Trap**: Statutory university regulations mandate a minimum of 75% attendance to qualify for final examinations. Students track attendance casually on paper or memory, failing to recognize when a single missed lecture will trigger statutory course debarment until the university notices are published.
4. **Campus Connectivity Deficit**: Heavy modern web and cloud applications require reliable mobile data or high-bandwidth campus Wi-Fi. In classroom environments with severe signal attenuation, cloud-dependent apps hang, freeze, and fail to log daily completions.

### Core Value Formula
> Syncra provides higher-education students with an offline-first, academically aware daily operating system that guarantees zero-latency task logging, safeguards streaks via mathematical recovery shields, warns against attendance debarment with real-time radar calculations, and enforces peer study accountability at zero infrastructure cost.

---

## 3. Project Vision & Core Value Proposition

The central vision of Syncra is to transform chaotic undergraduate routines into an engaging, disciplined daily momentum engine.

Syncra is built on four architectural pillars:
- **Calm, High-Legibility Visual Ergonomics**: Styled using a distinctive Botanical Matcha Palette (`#386B24` Forest Green, `#B8EB46` Lime, `#1B1D1E` Noir), Google Fonts `Lexend` typography, and Celestial Material You 50% radius capsule surfaces (`StadiumBorder()`), Syncra eliminates sensory overload.
- **Offline-First Zero-Latency Execution**: Powered by an embedded Drift SQLite engine on the client device, all habit completions, timetable updates, and sprint timers execute locally in less than 10 milliseconds, queuing network mutations in an indexed FIFO queue.
- **Empirical Mathematical Recovery**: Through 48-Hour Streak Recovery Shields, students earn grace periods through consistent study velocity, preventing arbitrary streak annihilation.
- **Academic Governance & Attendance Radar**: A real-time mathematical deficit engine continuously evaluates attended versus total lecture slots, computing exact deficit thresholds to prevent students from dipping below 75% exam eligibility.

---

## 4. Minimum Viable Product (MVP) Scope

The Syncra MVP (Prototype 1) delivers five mission-critical functional engines:

### 4.1 Feature 1: Multi-Cadence Habit & Routine Engine
- Supports four academic routine cadences: Daily, Weekly, Monthly, and Quarterly.
- Organizes habits into four core life categories: Academia, Health, Coding/Engineering, and Mindset.
- Interactive capsule check-in cards with dynamic tactile feedback and XP reward issuance.

### 4.2 Feature 2: Mathematical Streak Calculus & 48h Recovery Shields
- Deterministic contiguous day arithmetic running on UTC date boundaries.
- Automated shield consumption: Missing 24 hours automatically consumes an active Recovery Shield, preserving streak continuity for an additional 24 hours.
- Maximum shield capacity of 2 shields, regenerable via 7-day perfect completion streaks.

### 4.3 Feature 3: Smart Timetable & 75% Attendance Radar
- Weekly class timetable grid displaying course code, instructor, time slot, and lecture room/lab.
- Single-tap attendance logging: Present, Absent, Cancelled.
- Deficit Calculus Engine: Proactively computes how many future consecutive lectures must be attended to restore >= 75% eligibility if attendance drops.

### 4.4 Feature 4: Student Identity & Multi-Tenant Authentication
- Authentic student profiles capturing verifiable email, full name, department, academic year, and student ID.
- Supabase Cloud Auth integrated with Resend Custom SMTP delivering clean 6-digit verification OTPs.
- Local hardware-backed credential storage utilizing `flutter_secure_storage` (iOS Keychain / Android KeyStore).

### 4.5 Feature 5: Offline-First Drift SQLite & FIFO Mutation Drainer
- Local SQLite database containing type-safe DAOs for habits, check-ins, timetable, and attendance records.
- Indexed FIFO mutation queue storing outgoing mutations with monotonic timestamps.
- Background isolate drainer that syncs queued mutations against the Next.js API Gateway whenever internet connectivity is restored.

---

## 5. System Boundary & Out-of-Scope Specifications

To maintain disciplined execution and guarantee delivery for the Prototype 1 showcase, the following boundaries are formally established:

| In-Scope (MVP Prototype 1) | Out-of-Scope (Future Iterations) |
|:---|:---|
| Single-student local habit tracking and streak calculus | Automated university LMS grade syncing via OAuth |
| Offline Drift SQLite persistence with FIFO queue | Peer-to-peer real-time video/audio conferencing |
| 75% Attendance Deficit Radar with local math alerts | Automated biometrics / GPS beacon attendance check-in |
| Supabase Auth with custom 6-digit OTP delivery | Paid real-money Stripe transactions (Sandbox only) |
| Administrative workstation for student profile audits | Automated OCR scanning of paper exam timetables |

---

## 6. Stakeholder Matrix & User Classes

| Stakeholder Role | Key Responsibility | System Interaction |
|:---|:---|:---|
| **Undergraduate Student (Primary)** | End-user maintaining daily habits, monitoring attendance, and tracking coursework. | Mobile App (Flutter client on Android/iOS). |
| **Study Squad Leader** | Facilitates peer study groups and monitors group contract milestones. | Mobile App Squad Rooms & Standings. |
| **System Administrator (Zain-Ul-Abedin)** | Oversees system health, audits student records, verifies OTP issues, and manages data. | Next.js 14 Web Admin Workstation. |
| **Academic Evaluators** | Assesses software engineering rigor, architecture, documentation, and live demo. | Technical Review & Live Showcase. |

---

## 7. Technical Feasibility Matrix ($0.00/Month Architecture)

Project Syncra is engineered strictly within zero-cost tier boundaries, ensuring perpetual operations without infrastructure billing liabilities:

| Service / Layer | Technology Selected | Free-Tier Quota & Limits | Project Feasibility Assessment | Status |
|:---|:---|:---|:---|:---|
| **Mobile Client** | Flutter 3.24.3 / Dart 3.5.3 | Open-source, compiled on-device | Runs natively on Android 10+ and iOS 15+. Zero cloud cost. | [PASS] |
| **Client Database** | Drift SQLite 3.45+ | Local hardware storage | Unlimited local records, sub-10ms query latency. | [PASS] |
| **Cloud Authentication** | Supabase Cloud Auth | 50,000 monthly active users (MAU) | Free PostgreSQL auth schema, user management API. | [PASS] |
| **Transactional Email** | Resend Custom SMTP | 3,000 emails/month (100 emails/day) | Delivers 6-digit OTP codes in < 1.2s via TLS port 465. | [PASS] |
| **Admin & API Gateway** | Next.js 14 on Vercel | 100 GB bandwidth, 1,000 serverless invocations | Global edge distribution, zero cold-start delay for static assets. | [PASS] |
| **Cloud Database** | MongoDB Atlas M0 Cluster | 512 MB storage, shared RAM, auto-backups | Scalable document storage for student profiles, audit trails, and squads. | [PASS] |
| **AI Academic Ingestion**| Google Gemini 2.0 Flash API | Free Tier (15 RPM, 1M TPM) | Multimodal syllabus and timetable parsing with structured JSON outputs. | [PASS] |

---

## 8. Competitor Feature Comparison Matrix

| Feature Dimension | Project Syncra | Habitica | Notion | Forest | Everyday.app |
|:---|:---:|:---:|:---:|:---:|:---:|
| **Target Audience** | STEM / College Students | RPG Gamers | General Knowledge | General Focus | General Habits |
| **Offline-First SQLite Engine** | [PASS] (Drift 3.45+) | [FAIL] | [FAIL] | [PASS] | [PASS] |
| **48h Recovery Shield Calculus** | [PASS] (Mathematical) | [FAIL] (Mana loss) | [FAIL] | [FAIL] | [FAIL] |
| **75% Attendance Deficit Radar** | [PASS] (Native) | [FAIL] | [FAIL] | [FAIL] | [FAIL] |
| **Custom 6-Digit OTP Delivery** | [PASS] (Resend SMTP) | [FAIL] | [FAIL] | [FAIL] | [FAIL] |
| **Celestial Material You UI** | [PASS] (50% Radius) | [FAIL] (Pixel Art) | [FAIL] (Minimal) | [FAIL] (Organic) | [FAIL] (Grid) |
| **Zero Operational Cost** | [PASS] ($0.00/month) | [FAIL] (Freemium) | [FAIL] (Subscription)| [FAIL] (Paid App) | [FAIL] (Paid App) |

---

## 9. High-Level Milestone Roadmap (12 Weeks)

- **Week 01**: Problem Discovery, Persona Interviews & Project Charter (`[PASS]`)
- **Week 02**: Formal IEEE 830 SRS & Requirements Engineering (`[PASS]`)
- **Week 03**: High-Level Architecture, DFD Level 0/1 & Cloud Topology (`[PASS]`)
- **Week 04**: Database Modeling (Drift SQLite DAO & MongoDB Schemas) & API Contracts (`[PASS]`)
- **Week 05**: Project Scaffolding, Clean Architecture & Core Auth Layer (Supabase + Resend) (`[PASS]`)
- **Week 06**: Core Business Logic, Streak Calculus & Vertical Slice (`[PASS]`)
- **Week 07**: Live Working Prototype 1 Milestone Gate & Smoke Testing (`[PASS]`)
- **Week 08**: Secondary Modules, Smart Timetable 75% Attendance Radar & Gemini AI (`[PASS]`)
- **Week 09**: Admin Workstation, RBAC Governance & Consumer UX Polish (`PLANNED`)
- **Week 10**: Automated Testing (> 75% Coverage) & Security Cleavage Audit (`PLANNED`)
- **Week 11**: Production Zero-Cost Cloud Deployment & CI/CD Pipelines (`PLANNED`)
- **Week 12**: Final Comprehensive FYP Report & Public Defense (`PLANNED`)

---

## 10. Risk Management & Mitigation Matrix

| Risk ID | Identified Risk | Impact | Probability | Mitigation Strategy |
|:---|:---|:---:|:---:|:---|
| **RSK-01** | Unreliable campus Wi-Fi breaks habit logging. | High | High | Implement offline-first architecture using Drift SQLite and indexed FIFO mutation queue. |
| **RSK-02** | Transactional email rate limits or spam filtering. | High | Low | Route OTPs through verified Resend SMTP on custom domain with fallback admin bypass console. |
| **RSK-03** | Scope creep across multi-module academic features. | High | Medium | Enforce strict MVP boundary definitions and phased 3-iteration development lifecycle. |
| **RSK-04** | Cloud service surprise billing. | High | Low | Strictly employ verified zero-cost free tiers (Vercel, Supabase, Render, MongoDB Atlas M0). |

---

## 11. Success Criteria & Verification Gates

The success of Project Syncra at the Prototype 1 showcase is measured against four objective benchmarks:
1. **Functional Completeness**: A newly registered student can complete onboarding, receive an authentic 6-digit OTP email, log daily habits, observe real-time streak updates, and evaluate 75% attendance radar metrics without application crashes.
2. **Performance Rigor**: Local database query latency under 10ms; cold startup under 1.2s; frame rendering at stable 60/120 FPS via Flutter Impeller backend.
3. **Architectural Purity**: Strict 4-Tier Clean Architecture with complete decoupling between Presentation, Business Logic, and Data Access layers.
4. **Documentation Compliance**: Flawless IEEE 830 documentation, zero academic instructor metadata, plain ASCII status indicators, and complete requirements traceability.
