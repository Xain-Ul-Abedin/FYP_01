# Weekly Project Lab Report: Week 11

## 1. Project & Student Metadata
- **Project ID & Title**: PTUT-PRJ-115 - Project Syncra: Minimalist Gamified Student Academic Sprint & Habit Synchronization Mobile Application
- **Student Name & Roll Number**: Zain Ul Abedin - 24-ST-038 (Batch Fall 2024-28, Section A, 5th Semester)
- **Supervisor & HOD**: Dr. Zaigham Mushtaq (`zaigham@ptut.edu.pk`)
- **Repository URL & Active Branch**: https://github.com/Xain-Ul-Abedin/FYP_01 (`main`)
- **Reporting Period**: Week 11 - Zero-Cost CI/CD Pipeline & Release APK Packaging

## 2. Weekly Implementation Summary
- **Planned Objectives**:
  1. Finalize GitHub Actions CI/CD workflow for automated Flutter testing and release APK compilation.
  2. Archive versioned release APKs inside `Deliverables/` and verify clean installation on Android 10+.
  3. Confirm zero-cost (`$0.00/month`) quotas across Supabase, Resend SMTP, Gemini 2.5 Flash, and GitHub Releases.
- **Actual Achievements**:
  - Verified automated GitHub Actions mobile workflow (`.github/workflows/mobile-ci.yml`) building ARM64 AOT release APKs.
  - Published rolling latest release artifact `Deliverables/syncra-release.apk` alongside versioned milestones through `Syncra-v0.8.0-release.apk`.
  - Audited free-tier operating costs confirming exact `$0.00/month` recurring cloud expenditure.
- **Status Against Roadmap**: ON TRACK.

## 3. Detailed Engineering Tasks Completed
| Task ID | Description | Artifact / Workflow | Status |
| :--- | :--- | :--- | :---: |
| TASK-11-01 | Automated Flutter test & APK build pipeline | `.github/workflows/mobile-ci.yml` | [PASS] |
| TASK-11-02 | Signed release APK archive verification | `Deliverables/Syncra-v0.8.0-release.apk` | [PASS] |
| TASK-11-03 | Zero-cost free-tier quota audit | Supabase / Resend / Gemini / GitHub | [PASS] |
| TASK-11-04 | Commit & release changelog synchronization | `main` branch (`8d98ac3`) | [PASS] |

## 4. Deliverables Verified
- `[x]` Automated CI/CD build workflow verified.
- `[x]` Signed Android release APK (`v0.8.0`) archived in `Deliverables/`.
- `[x]` Zero-cost `$0.00/month` infrastructure verified.
