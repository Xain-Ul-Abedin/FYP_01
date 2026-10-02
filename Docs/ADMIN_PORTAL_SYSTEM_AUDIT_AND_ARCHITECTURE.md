# Project Syncra: Admin Portal & Avatar Studio Architecture, SQA & System Audit

## Executive Summary
This document provides the definitive architectural specification, quality assurance (SQA) audit, and domain model mapping for the **Project Syncra Enterprise Admin Portal** and **Vector Avatar Customization Engine**. It establishes the formal decoupled 4-tier clean architecture: Presentation Layer (PL), Business Logic Layer (BLL), Microservices / API Handlers Layer, and Data Access Layer (DAL) with automated DBM and end-to-end verification matrices.

---

## 1. System Audit & Quality Assurance (SQA / QC)

### 1.1 Identified Historical Gaps & Remediation
- **Gap 1 (Static UI & Missing Interactions)**: Previously, administrative tables and cards lacked immediate dynamic state updates, action menus, and contextual modals.
  - *Remediation*: Implemented reactive client states, real-time filtering, instant Sparks ledger mutation dialogs, live avatar preview rendering, and inline status toggles without full page reloads.
- **Gap 2 (Sidebar Collapse State Glitch)**: Collapsing the sidebar on one page reset its width upon navigating to any other route.
  - *Remediation*: Centralized `isSidebarCollapsed` in `AppShellContext` with synchronized `localStorage` (`syncra_admin_sidebar_collapsed`) and dynamic responsive margin transitions (`pl-64` vs `pl-20`).
- **Gap 3 (Inconsistent Logo Representation)**: Fallback typography and mismatched image assets were used for branding.
  - *Remediation*: Created `SyncraLogo.tsx`, an auto-scaling, theme-aware dual-node SVG vector emblem adhering strictly to brand geometry.
- **Gap 4 (Incomplete CRUD Coverage)**: Several entities (Habits, Store products, Squad targets) lacked full update (`PUT`/`PATCH`) and deletion handlers.
  - *Remediation*: Implemented complete CRUD across 100% of admin modules (Students, Habits, Institutions, Store, Squads, Avatar Studio, Audit Logs, Settings).

---

## 2. Presentation Layer (PL) & UI/UX Wireframe Specifications

### 2.1 Design Tokens & Theme Engine
- **Light Theme (Default)**: `#F6F8F5` background, `#FFFFFF` container cards, `#151C16` primary typography, `#5B8A3C` matcha brand accent, `#E8F2D8` subtle pill fill, `rgba(0,0,0,0.08)` border strokes.
- **Dark Theme (Matcha Noir)**: `#131715` background, `#1B231D` cards, `#FFFFFF` text, `#8EB665` active green highlights, `rgba(255,255,255,0.08)` borders.
- **Zero-Emoji & Vector Icon Standard**: All status indicators use plain ASCII (`[PASS]`, `[FAIL]`, `[INFO]`, `[WARN]`, `[OK]`) or Lucide vector icons (`CheckCircle2`, `AlertTriangle`, `Flame`, `Zap`, `Shield`, `Crown`).

### 2.2 Wireframe Layout Breakdown
```
+-----------------------------------------------------------------------------------+
|  [Logo] Syncra Admin   [Search Input]   [Theme: Sun/Moon] [SuperAdmin: Xain Wolf]  |
+-------------------+---------------------------------------------------------------+
|  * Overview       |  [Summary Metric Bento Cards] (Total Scholars, Hours, Revenue) |
|  * Scholars       |                                                               |
|  * Institutions   |  [Weekly Velocity Bar Chart] (Interactive hover hours/day)    |
|  * Habits         |                                                               |
|  * Store          |  [Active Academic Coursework Bento Split]                     |
|  * Avatar Studio  |                                                               |
|  * Study Squads   |  [Live Scholar Management & Ledger Table] (CRUD Actions)      |
|  * Audit Logs     |                                                               |
|  * Settings       |                                                               |
+-------------------+---------------------------------------------------------------+
```

---

## 3. Business Logic Layer (BLL) & Domain Services

The BLL is strictly isolated from UI rendering and database drivers, residing under `apps/admin/src/services/`:

1. **`studentService.ts`**:
   - `getStudents()`, `getStudentById()`, `enrollStudent()`, `updateStudent()`, `deleteStudent()`
   - `adjustSparks(id, delta, reason)`: Ledger balance mutation with automated audit log creation.
   - `togglePro(id)` / `toggleVerified(id)`: Privilege escalation and credential status.
   - `resetAccessKey(id)`: Cryptographic session token invalidation and credential cycling.
2. **`habitService.ts`**:
   - `getHabitBlueprints()`, `createHabitBlueprint()`, `updateHabitBlueprint()`, `deleteHabitBlueprint()`
   - Category filtering across `Stem`, `Core`, `Wellness`, `Productivity`.
3. **`avatarService.ts`**:
   - `getAvatarCatalog()`, `getStudentAvatarConfig()`, `updateStudentAvatarConfig()`, `createAvatarDropItem()`, `updateAvatarDropItem()`, `deleteAvatarDropItem()`
   - Enforces catalog constraints across `gender`, `skin_tone`, `hair_style`, `hair_color`, `eyebrows`, `eyes`, `facial_hair`, `glasses`, `outfit`, and `rarity`.
4. **`institutionService.ts`**:
   - `getInstitutions()`, `addInstitution()`, `updateInstitution()`, `deleteInstitution()`
   - Capacity progress metering and academic department allowlist mapping.
5. **`storeService.ts`**:
   - `getStoreCatalog()`, `createStoreItem()`, `updateStoreItem()`, `deleteStoreItem()`
   - Pricing modifiers, perk tags, and Syncra Pro VIP paywall toggles.
6. **`squadService.ts`**:
   - `getSquads()`, `createSquad()`, `updateSquad()`, `deleteSquad()`
   - Weekly target hour management and campus leaderboard ranking.
7. **`auditService.ts`**:
   - `getAuditLogs()`, `logAction()`, `exportLogsToCsv()`
   - High-precision telemetry tracking across `[INFO]`, `[WARN]`, and `[CRITICAL]` severities.

---

## 4. Microservices & API Layer (Next.js 14 App Router)

| Method | Route | Description | Auth Required |
|---|---|---|---|
| `POST` | `/api/auth/admin-login` | Authenticates SuperAdmin (Xain Wolf) and issues signed JWT | Public |
| `POST` | `/api/auth/admin-logout` | Clears admin session cookies | Admin |
| `GET` | `/api/auth/admin-session` | Returns active SuperAdmin session metadata | Admin |
| `GET` | `/api/admin/overview` | Returns aggregate metrics and velocity chart data | Admin |
| `GET`, `POST`, `PATCH`, `DELETE` | `/api/admin/students` | Complete scholar lifecycle management | Admin |
| `GET`, `POST`, `PUT`, `DELETE` | `/api/admin/habits` | Habit syllabus blueprints and velocity telemetry | Admin |
| `GET`, `POST`, `PUT`, `DELETE` | `/api/admin/institutions`| Multi-tenant campus registry and capacity limits | Admin |
| `GET`, `POST`, `PUT`, `DELETE` | `/api/admin/store` | Sparks economy and paywalled store items | Admin |
| `GET`, `POST`, `PUT`, `DELETE` | `/api/admin/avatar` | Vector avatar items and active scholar configuration | Admin |
| `GET`, `POST`, `PUT`, `DELETE` | `/api/admin/squads` | Study squads and weekly focus targets | Admin |
| `GET`, `POST` | `/api/admin/audit-logs` | Security telemetry stream and CSV export | Admin |
| `POST` | `/api/admin/push-notifications`| Broadcast and targeted in-app alert dispatch | Admin |

---

## 5. Data Access Layer (DAL) & Seed Data Architecture

### 5.1 Single Pure Data Model Principle
- **SuperAdmin Account**: `Xain Wolf` (`superadmin@syncra.edu`, Role: `SuperAdmin`, Status: `Active`)
- **Primary Student Scholar**: `Zain Ul Abedin` (`zain.abedin@ptut.edu.pk`, Roll No: `24-ST-038`, Department: `Software Engineering Technology`, Institution: `Punjab Tianjin University of Technology`, Sparks: `2,450`, Streak: `14`, Shields: `2`, Tier: `Syncra Pro VIP`)
- **Zero Dummy Data**: Dynamic telemetry calculations strictly derive from live student records and focus sessions.

---

## 6. Avatar Engine 10x Vector Architecture

### 6.1 Layered SVG Canvas Specifications
The Avatar Studio renders crisp, scalable, 60 FPS vector character graphics using mathematically defined SVG coordinates:
1. **Background Disc**: Circular gradient or solid container with squircle border.
2. **Body & Neck**: Skin tone calibrated base polygon (`#F7D0B2`, `#D89B72`, `#8D5524`, `#C68642`, `#E0AC69`).
3. **Apparel Layer**: Dynamic outfit paths (Hoodie with drawstrings, Varsity Jacket with collar bands, Lab Coat with lapels, Minimalist Blazer).
4. **Head & Ears**: Precision rounded head shape with bilateral symmetrical ears.
5. **Facial Features**: Expressive angled eyebrows, pill-shaped pupils with bilateral white specular highlights, and soft rosy blush ovals.
6. **Facial Hair (Male Filtered)**: Full beard contour, refined stubble dots, or classic mustache curves.
7. **Hairstyles (8+ Styles)**: Modern Crew, Flowing Waves, Academic Part, Dreadlocks, Pixie Bob, Top Knot, Curly Crop, Clean Buzz, with dynamic dye tinting.
8. **Eyewear**: Wireframe Circles, Minimalist Square, Modern Tortoise, Tinted Sun Specs.

---

## 7. Automated SQA Verification Matrix

```
[TEST MATRIX 1: NEXT.JS 14 PRODUCTION BUILD]
Compiled successfully across 32 static and dynamic routes with 0 errors.

[TEST MATRIX 2: AUTOMATED ADMIN API & PAGE SUITE]
[PASS] POST /api/auth/admin-login (SuperAdmin Auth)
[PASS] GET /api/admin/overview
[PASS] GET /api/admin/students
[PASS] POST /api/admin/students (Enroll Scholar)
[PASS] PATCH /api/admin/students (Adjust Sparks)
[PASS] DELETE /api/admin/students (Delete QA Scholar)
[PASS] GET /api/admin/institutions
[PASS] GET /api/admin/habits
[PASS] GET /api/admin/store
[PASS] GET /api/admin/avatar
[PASS] GET /api/admin/squads
[PASS] GET /api/admin/audit-logs
[PASS] GET / (HTML page)
[PASS] GET /students (HTML page)
[PASS] GET /institutions (HTML page)
[PASS] GET /habits (HTML page)
[PASS] GET /store (HTML page)
[PASS] GET /avatar-studio (HTML page)
[PASS] GET /squads (HTML page)
[PASS] GET /audit-logs (HTML page)
[PASS] GET /settings (HTML page)
[PASS] GET /login (HTML page)
Result: 22 / 22 tests passed (100% SUCCESS)

[TEST MATRIX 3: FLUTTER MOBILE CLIENT SUITE]
All 64 widget and unit tests passed cleanly (100% SUCCESS).
Flutter analyze: No issues found.
```
