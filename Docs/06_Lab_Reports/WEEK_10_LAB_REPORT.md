# Weekly Project Lab Report: Week 10

## 1. Project & Student Metadata
- **Project ID & Title**: PTUT-PRJ-115 - Project Syncra: Minimalist Gamified Student Academic Sprint & Habit Synchronization Mobile Application
- **Student Name & Roll Number**: Zain Ul Abedin - 24-ST-038 (Batch Fall 2024-28, Section A, 5th Semester)
- **Supervisor & HOD**: Dr. Zaigham Mushtaq (`zaigham@ptut.edu.pk`)
- **Repository URL & Active Branch**: https://github.com/Xain-Ul-Abedin/FYP_01 (`main`)
- **Reporting Period**: Week 10 - Quality Assurance, Security Hardening & Edge-State Verification

## 2. Weekly Implementation Summary
- **Planned Objectives**:
  1. Execute and verify the complete Flutter automated unit and widget test suite.
  2. Harden authentication, Guest Mode gating, and permanent 3-tier account deletion.
  3. Validate offline airplane-mode persistence and resilient edge-state screens.
- **Actual Achievements**:
  - Verified **76 / 76 Flutter automated tests passing** across 16 test files (`apps/mobile/test/`).
  - Hardened `DeleteAccountDialog` with typed confirmation and atomic purge across remote tables, Supabase `auth.users`, and local Drift SQLite + Android KeyStore.
  - Verified `NoInternetScreen`, `AppErrorScreen`, `GuestAuthPromptSheet`, and `EdgeErrorMapper` across transient socket, rate-limit, and offline scenarios.
- **Status Against Roadmap**: ON TRACK.

## 3. Detailed Engineering Tasks Completed
| Task ID | Description | Verification Target | Status |
| :--- | :--- | :--- | :---: |
| TASK-10-01 | Full automated unit & widget test run (`flutter test`) | 76 / 76 passing (16 test files) | [PASS] |
| TASK-10-02 | 3-tier permanent account deletion & KeyStore wipe | `features/profile/presentation/widgets/delete_account_dialog.dart` | [PASS] |
| TASK-10-03 | Guest Mode gating & friendly error mapping | `core/network/edge_error_mapper.dart` | [PASS] |
| TASK-10-04 | Offline Drift SQLite smoke test (airplane mode) | Habits, Focus Timer & Streak Calendar | [PASS] |

## 4. Technical Challenges & Resolutions
- **Issue**: Rapid double-taps on registration could trigger duplicate signup requests.
- **Resolution**: Added a synchronous `_isSubmitting` debounce lock paired with a continuous progress indicator.

## 5. Deliverables Verified
- `[x]` 76 / 76 automated Flutter tests passing.
- `[x]` Security audit: zero hardcoded secrets inside client binary; tokens stored in Android KeyStore.
- `[x]` All edge and error screens verified.
