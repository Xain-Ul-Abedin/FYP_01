# FYP_01: Syncra Ecosystem

**Project Title:** Syncra - Minimalist Gamified Student Academic Sprint & Habit Synchronization Tracker Ecosystem  
**Author:** Zain-Ul-Abedin (Roll No: `PTUT-F21-BSE-042`)  
**Institution:** Punjab Tianjin University of Technology (PTUT), Department of Software Engineering, Lahore  
**Standard Compliance:** IEEE Std 830-1998 / ISO/IEC/IEEE 29148:2018  
**Release State:** Version 2.0.0 (Prototype 1 Showcase Ready)  

---

## 1. Monorepo Architecture Overview

```
FYP_01/
├── .github/
│   └── workflows/
│       ├── mobile-ci.yml        # Flutter Android APK release build & Deliverables sync
│       └── admin-ci.yml         # Next.js Admin & Vercel deployment pipeline
├── apps/
│   ├── mobile/                  # Flutter 3.24+ Student Client (iOS & Android)
│   │   ├── lib/                 # Clean Architecture with Riverpod & Drift SQLite
│   │   └── test/                # Flutter unit & widget test suite (64/64 Passing)
│   └── admin/                   # Next.js 14+ SuperAdmin CRM & Central REST API Gateway
│       └── src/app/             # App Router pages (Live OTP, Student CRM, Sparks Ledger)
├── Docs/
│   ├── PROJECT_CHARTER.md       # Project Charter & Problem Statement
│   ├── USER_PERSONAS.md         # Detailed Student Persona Profiles & Empathy Maps
│   ├── SRS.md                   # Full IEEE Std 830 Master Engineering Specification (Markdown)
│   ├── SRS.docx                 # Master IEEE Std 830 FYP Engineering Specification (Word)
│   ├── BRD.md                   # Business Requirements Document (Markdown)
│   ├── BRD.docx                 # Business Requirements Document (Word)
│   ├── HIGH_LEVEL_ARCHITECTURE.md # 4-Tier Topology, DFD Level 0/1 & Zero-Cost Cloud Specification
│   └── LAB_REPORTS_WEEKS_01_TO_08.md # Consolidated Weekly Lab Reports (Weeks 01-08)
├── Deliverables/
│   └── app-release.apk          # Automated release APK drop target
└── README.md
```

---

## 2. Core Functional Pillars

1. **Daily Habit & Cadence Engine**: Multi-cadence schedules (Daily, Weekly, Monthly, Quarterly) across 4 student life categories.
2. **Mathematical Streak Calculus & 48h Recovery Shields**: Deterministic contiguous day arithmetic with automatic shield consumption and regeneration loops.
3. **Coursework & Exam Countdown Hub**: Multi-milestone Gantt progress bars and exam countdown urgency clocks.
4. **Student Team Rooms & Quorum Contracts**: Peer study rooms requiring M-of-N member check-in quorums to advance group streaks.
5. **Smart Timetable & 75% Attendance Radar**: Responsive lecture timetables, per-course attendance tracking, and 75% exam eligibility deficit warnings.
6. **Syncra Plus Tier & In-App Economy Engine**: Free Scholar tier vs Syncra Plus subscription, "Syncra Sparks" currency ledger, and In-App Cosmetics Store.
7. **Offline-First Drift SQLite & FIFO Mutation Drainer**: Zero-latency local execution with indexed FIFO queue replay against the Next.js API Gateway.
8. **SuperAdmin Control Center & Student CRM**: Live student profile verification, real-time OTP monitor with one-click bypass, and gamification audits.

---

## 3. Technology Stack ($0/mo Architecture)

- **Mobile Client**: Flutter 3.24+, Dart 3.5+, Flutter Riverpod, Drift SQLite, `flutter_secure_storage`.
- **Backend & Admin Portal**: Unified Next.js 14+ (App Router), Tailwind CSS, Node.js 22 LTS hosted on Vercel Free Tier.
- **Database Architecture**: MongoDB Atlas Shared Cluster (Mongoose ORM).
- **Payment & Third-Party**: Stripe REST API Sandbox / StoreKit, Resend Email Gateway.
- **CI/CD Automation**: GitHub Actions for automated Android APK builds, test verification, and Deliverables release artifact synchronization.

---

## 4. Local Development Quickstart

### Mobile Client (Flutter)
```bash
cd apps/mobile
flutter pub get
flutter test
flutter run
```

### Admin Portal & REST Gateway (Next.js)
```bash
cd apps/admin
npm install
npm run dev
```
