# SYNCRA ECOSYSTEM (FYP_01)
## Decoupled N-Tier Enterprise Architecture & Business Logic Layer (BLL) Blueprint

---

### 1. Architectural Philosophy & Layered Topology

Project Syncra adopts a strict **4-Tier Decoupled Clean Architecture** across both the Flutter client and the Next.js serverless backend. The core architectural rule is **Unidirectional Dependency and Strict Layer Isolation**:
- The **Presentation Tier (PL)** never accesses the **Data Access Tier (DAL)**, local databases, or remote endpoints directly.
- All operations, validations, transformations, and domain rules are governed strictly by the **Business Logic Layer (BLL)** (Use Cases, Domain Services, and Invariant Engines).
- The Flutter frontend and Next.js backend communicate over decoupled, contract-governed REST/JSON APIs with offline resilience.

```mermaid
flowchart TD
    subgraph Client["Flutter Mobile Client (N-Tier Architecture)"]
        subgraph PL["Tier 1: Presentation Layer (PL)"]
            PL_UI["UI Screens & Stateless Widgets\n(Welcome, Onboarding, Login, Register, OTP)"]
            PL_VM["Riverpod StateNotifiers & Controllers\n(ThemeController, OnboardingController, AuthController)"]
        end

        subgraph BLL["Tier 2: Business Logic Layer (BLL)"]
            BLL_UC["Domain Use Cases & Interactors\n(CompleteOnboarding, AuthenticateStudent, VerifyOtpChallenge)"]
            BLL_DS["Domain Services & Invariant Engines\n(StreakCalculus, AttendanceRadarEngine, GamificationRules)"]
            BLL_ENT["Immutable Domain Entities & Value Objects\n(StudentUser, AcademicMilestone, StreakRecord)"]
        end

        subgraph DAL["Tier 3: Data Access Layer (DAL)"]
            DAL_REPO["Repository Implementations\n(AuthRepositoryImpl, OnboardingRepositoryImpl)"]
            DAL_LOCAL["Local Cache & Hardware Persistence\n(FlutterSecureStorage, SharedPreferences, Drift SQLite)"]
            DAL_REMOTE["Remote API Client & Offline Sync\n(Dio HTTP Client with Network Interceptors)"]
        end

        PL_UI --> PL_VM
        PL_VM --> BLL_UC
        BLL_UC --> BLL_DS
        BLL_UC --> BLL_ENT
        BLL_UC --> DAL_REPO
        DAL_REPO --> DAL_LOCAL
        DAL_REPO --> DAL_REMOTE
    end

    subgraph Backend["Tier 4: Next.js Backend & Database Tier (apps/admin)"]
        API_ROUTER["Next.js App Router API Handlers\n(/api/auth/register, /api/auth/login, /api/auth/otp-verify)"]
        BACKEND_BLL["Backend Domain Services & JWT/OTP Engines\n(AuthService, TokenSigner, PasswordHasher)"]
        BACKEND_DAL["Mongoose ODM Models & Data Repositories\n(User, StudentProfile, OtpChallenge)"]
        DB_ATLAS["MongoDB Atlas Database\n(Multi-Tenant Persistent Storage)"]

        API_ROUTER --> BACKEND_BLL
        BACKEND_BLL --> BACKEND_DAL
        BACKEND_DAL --> DB_ATLAS
    end

    DAL_REMOTE <==>|Encrypted REST / JSON Handshake| API_ROUTER
```

---

### 2. Detailed Tier Specifications

#### Tier 1: Presentation Layer (PL)
- **Role**: Render user interface components, handle user touch events, and react to state changes.
- **Components**:
  - `lib/features/*/presentation/screens/`: High-fidelity Flutter screens.
  - `lib/features/*/presentation/widgets/`: Reusable, atomic design components.
  - `lib/features/*/presentation/providers/`: Riverpod `StateNotifier` and `AsyncNotifier` controllers.
- **Constraints**:
  - Must not contain business math, streak algorithms, or database queries.
  - Exclusively uses Google Fonts `Lexend`.
  - Zero emojis in visual text; uses clean vector SVG icons.

#### Tier 2: Business Logic Layer (BLL)
- **Role**: Encapsulate the core intellectual property and business rules of the academic habit and attendance ecosystem.
- **Components**:
  1. **Domain Entities (`lib/features/*/domain/entities/`)**: Pure, immutable Dart data structures representing business models.
  2. **Use Cases / Interactors (`lib/features/*/domain/usecases/`)**: Single-responsibility callable classes orchestrating specific business operations (e.g., `VerifyOtpUseCase`, `SaveOnboardingCompletionUseCase`).
  3. **Domain Services & Invariants (`lib/features/*/domain/services/`)**:
     - *Streak Invariant Engine*: Mathematical rules governing daily check-in validation, 48-hour streak protection shield decay, and XP multipliers.
     - *Attendance Deficit Calculus*: Algorithms evaluating the 75% statutory attendance threshold and computing deficit alerts.
     - *Sparks Economy System*: Pure calculation of student rewards, tier badges, and theme unlocks.
  4. **Domain Repository Contracts (`lib/features/*/domain/repositories/`)**: Abstract interfaces defining data requirements without coupling to concrete implementations.

#### Tier 3: Data Access Layer (DAL)
- **Role**: Manage local hardware-backed caching, network synchronization, and data serialization.
- **Components**:
  - `lib/features/*/data/models/`: JSON DTOs with bidirectional conversion to Domain Entities.
  - `lib/features/*/data/datasources/`: Concrete interfaces for `FlutterSecureStorage`, `SharedPreferences`, `Drift`, and `Dio`.
  - `lib/features/*/data/repositories/`: Implementation of Domain Repository contracts mediating between local cache and cloud endpoints.

#### Tier 4: Backend Serverless API Tier (`apps/admin`)
- **Role**: Secure authentication, superadmin governance, multi-tenant university administration, and cloud persistence.
- **Components**:
  - `src/app/api/`: Next.js App Router API route handlers.
  - `src/lib/`: Reusable backend business logic (JWT verification, bcrypt hashing, cryptographic OTP generators).
  - `src/models/`: Mongoose schemas for MongoDB Atlas persistence.

---

### 3. Feature-by-Feature Simultaneous Development Protocol

To maintain complete synchronization between frontend and backend:
1. **Feature Specification**: Define acceptance criteria, domain models, and API contract (JSON DTOs).
2. **BLL Blueprinting**: Implement pure Domain Entities, Use Cases, and Domain Services on both sides.
3. **Backend API & DAL Implementation**: Construct Mongoose schemas and Next.js route handlers.
4. **Frontend DAL & PL Implementation**: Implement Flutter Repositories, Riverpod Notifiers, and responsive UI screens.
5. **Continuous Verification**: Execute automated unit tests, widget tests, and deploy builds to physical test devices (`Sparx Note 20`).
6. **Sprint Sign-Off & Review**: Verification and sign-off before proceeding to subsequent modules.

---

### 4. Sprint Execution Matrix

| Sprint | Module | Focus Areas | Status |
| :--- | :--- | :--- | :--- |
| **Sprint 1** | Monorepo Inception | Project Scaffolding, IEEE SRS, 5-Tab WBS.xlsx, GitHub Actions CI/CD | [x] Completed |
| **Sprint 2** | Architecture & Onboarding Recreation | Decoupled BLL Blueprint, Refined Dark Theme Palette, Flat Editorial Botanical Artwork, Recreated Onboarding Carousel | [x] In Progress |
| **Sprint 3** | Auth Module Recreation & Verification | Decoupled Auth BLL, Live Input Form Validation, 6-Digit OTP, App Icon / Logo Integration | [ ] Pending Review |
| **Sprint 4** | Daily Habit Engine & Streak Protection | Streak Invariant Engine, Shield Decay State Machine, Local Drift SQLite Cache | [ ] Planned |
| **Sprint 5** | Timetable Radar & Attendance Deficit | 75% Attendance Deficit Predictor, Weekly Schedule Gantt Grid, Alert Dispatcher | [ ] Planned |
