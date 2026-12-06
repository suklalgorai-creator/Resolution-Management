# Resolution Assistant — Master Project Task Register

**Source of Truth:** Updated at each batch/phase closure.  
**Total Tasks:** `64` (`COMPLETE`: 23 | `COMPLETE WITH CONDITIONS`: 10 | `PARTIALLY COMPLETE`: 4 | `NOT STARTED`: 22 | `BLOCKED`: 5 | `NEEDS REVIEW`: 0)

| Task ID | Phase | Workstream | Task | Status | Priority | MVP Critical | Dependency | Evidence | Remaining Work |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| T-001 | Planning | Product Planning & PRD | Core PRD (`01-prd-resolution-management.md` v1.1) | COMPLETE | Critical | Yes | — | `docs/01-prd-resolution-management.md` | None |
| T-002 | Planning | Product Planning & PRD | PRD Analysis & Section 24 Decisions | COMPLETE | High | Yes | T-001 | `docs/02-prd-analysis-and-opinion.md` | None |
| T-003 | Planning | Product Planning & PRD | Stitch Design Decisions Review (#1–#4) | PARTIALLY COMPLETE | High | Yes | T-001 | `docs/37-stitch-design-decisions-review.md` | Resolve Decisions #3 & #4 |
| T-004 | Architecture | Technical Architecture | Technical & Domain Spec + Consistency Audit | COMPLETE | Critical | Yes | T-001 | `docs/03`, `docs/04` | None |
| T-005 | Architecture | Technical Architecture | Phase 1–4 Architecture & Security Standards | COMPLETE | High | Yes | T-004 | `docs/05`, `06`, `07` | None |
| T-006 | Architecture | Technical Architecture | Phase 5.0–5.4 Blueprints & Formal Closures | COMPLETE | High | Yes | T-004 | `docs/08`, `19`, `22`, `32` | None |
| T-007 | Batch 1 | Design System & UI Foundation | Liquid Glass Tokens, Themes & Core Widgets | COMPLETE | Critical | Yes | T-005 | `lib/core/theme/`, `lib/core/widgets/`, `docs/38` | None |
| T-008 | Batch 1.1 | Design System & UI Foundation | Offline `Manrope` + `Inter` `.ttf` Font Bundling | COMPLETE | High | Yes | T-007 | `assets/fonts/`, `pubspec.yaml`, `docs/38` | None |
| T-009 | Batch 1–4 | Design System & UI Foundation | Stitch Pixel-Level Visual Parity Check | NOT STARTED | Medium | Yes | T-056 | `docs/41-batch4-goals-habits-implementation-report.md` | Capture & compare Android screenshots |
| T-010 | Batch 2 | Navigation & Home Dashboard | 5-Tab `GlassBottomNavBar` & `/today` Default Route | COMPLETE | Critical | Yes | T-007 | `lib/app/router/app_router.dart`, `test/widget_test.dart` | None |
| T-011 | Batch 2 | Navigation & Home Dashboard | Stitch-Aligned `HomeScreen` Dashboard | COMPLETE WITH CONDITIONS | High | Yes | T-010 | `lib/features/home/`, `docs/39` | Verify on Android device/emulator |
| T-012 | Phase 5.1/5.1.1 | Daily Accountability | Domain Entities, `ActivityLog`, `flutter_timezone` | COMPLETE | Critical | Yes | T-006 | `docs/09`, `10`, `11` | None |
| T-013 | Phase 5.2 | Daily Accountability | Task Generation, 14-Day Horizon & Coordinator | COMPLETE | Critical | Yes | T-012 | `docs/12`, `TaskGenerationCoordinator` | None |
| T-014 | Phase 5.2 | Daily Accountability | Dynamic Flexible Weekly Target Progress | COMPLETE | High | Yes | T-013 | `docs/12`, `progress_calculators_test.dart` | None |
| T-015 | Phase 5.3 | Daily Accountability | Activity Execution (`Complete`/`Partial`/`Skip`/`Undo`/`Start`) | COMPLETE | Critical | Yes | T-013 | `docs/15`–`19`, `accountability_execution_providers.dart` | None |
| T-016 | Phase 5.3/5.5 | Daily Accountability | Activity History & Historical Corrections (`<=30d`) | COMPLETE | High | Yes | T-015 | `docs/19`, `docs/35`, `today_history_correction_test.dart` | None |
| T-017 | Batch 3/3.1 | Daily Accountability | Stitch-Aligned `TodayScreen` & Bottom Sheets | COMPLETE WITH CONDITIONS | Critical | Yes | T-015, T-016 | `lib/features/daily_accountability/presentation/`, `docs/40` | Verify on Android device/emulator |
| T-018 | Phase 5.6 | Daily Accountability | Progress Data Providers & Summary Calculators | COMPLETE | Critical | Yes | T-015 | `lib/features/progress/presentation/providers/progress_providers.dart`, `progress_providers_test.dart`, `docs/44` | None |
| T-019 | Phase 1–4 | Goals / Resolutions | Resolution Domain, Lifecycle, Calculators & Ranker | COMPLETE | Critical | Yes | T-004 | `lib/features/resolutions/domain/` | None |
| T-020 | Batch 4 | Goals / Resolutions | 7-Step Creation Wizard & `EditResolutionSheet` | COMPLETE WITH CONDITIONS | Critical | Yes | T-019 | `create_resolution_wizard_screen.dart`, `edit_resolution_sheet.dart` | Verify on Android device/emulator |
| T-021 | Batch 4 | Goals / Resolutions | Goals Listing (`Resolutions \| Habits`) & Detail Screen | COMPLETE WITH CONDITIONS | Critical | Yes | T-019 | `resolution_list_screen.dart`, `resolution_detail_screen.dart`, `docs/41` | Verify on Android device/emulator |
| T-022 | Post-MVP | Goals / Resolutions | Resolution `HistoricalCorrectionPolicy` (`P2-1`) | NOT STARTED | Low | No | T-019 | `docs/32`, `docs/41` | Implement post-MVP if approved |
| T-023 | Phase 5.4 | Habits Management | Habit Domain, Lifecycle (`Pause`/`Resume`/`Archive`/`Unarchive`) & Rollover | COMPLETE | Critical | Yes | T-013 | `lib/features/habits/domain/`, `docs/32` | None |
| T-024 | Batch 4 | Habits Management | Habits Subsection UI (`HabitCard`, `HabitFormSheet`) | COMPLETE WITH CONDITIONS | High | Yes | T-023 | `lib/features/habits/presentation/`, `habits_management_test.dart` | Verify on Android device/emulator |
| T-025 | Post-MVP | Habits Management | Habit-to-Resolution Linking & `Flexible Weekly` Habits | BLOCKED | Low | No | T-003 | `docs/37`, `docs/41` | Awaiting Decision #3 / schema approval |
| T-026 | Post-MVP | Habits Management | In-Session Focus / Pomodoro Timer | BLOCKED | Low | No | T-003 | `docs/37`, `docs/41` | Deferred per Decision #3 |
| T-027 | Phase 5.6 | Progress Analytics | Weekly/Monthly Summary Aggregation Calculators | COMPLETE | Critical | Yes | T-018 | `progress_analytics_calculator.dart`, `progress_analytics_calculator_test.dart`, `docs/44` | None |
| T-028 | Batch 5 | Progress Analytics | Stitch-Aligned `ProgressScreen` | COMPLETE WITH CONDITIONS | Critical | Yes | T-027 | `lib/features/progress/presentation/`, `progress_screen_test.dart`, `docs/44` | Verify on Android device/emulator |
| T-029 | Phase 1–4 | Notification & Reminder Engine | `ResolutionReminderPort` Interface (`Noop` Stub) | PARTIALLY COMPLETE | High | Yes | T-019 | `resolution_providers.dart` (`_NoopResolutionReminderPort`) | Wire real notification adapter |
| T-030 | Phase 6 | Notification & Reminder Engine | Local Notification Scheduling & Permissions | PARTIALLY COMPLETE | Critical | Yes | T-029 | `flutter_local_notifications: 22.3.3`, `timezone: 0.11.2`, `lib/features/notifications/`, `app_preferences.dart`, `docs/50`–`57` | Phase 6.2 Batch A (`docs/55`) & Batch B (`docs/57`) audited (`ACCEPTED WITH CONDITIONS`, `235/235` passing); awaiting owner approval for Batch C single-flight reconciliation (must fail closed on `!planResult.isSuccess` & `!readResult.isSuccess`); lifecycle hooks, Profile UI & Android QA remain deferred |
| T-031 | Phase 6+ | Notification & Reminder Engine | In-App Full-Screen Alarm Engine | NOT STARTED | Medium | No | T-030 | `docs/42-full-app-roadmap.md` | Build Android exact alarm & ring UI |
| T-032 | Phase 6+ | Adaptive Assistant | Rules-Based MVP Guidance Suggestions | NOT STARTED | Medium | No | T-027 | None | Implement deterministic rule engine |
| T-033 | Phase 8 | Adaptive Assistant | Weekly AI / Smart Review | NOT STARTED | Low | No | T-032 | `docs/42-full-app-roadmap.md` | Post-MVP AI insights |
| T-034 | Batch 6 | User Profile & Settings | Stitch-Aligned `ProfileScreen` | COMPLETE WITH CONDITIONS | High | Yes | T-010 | `lib/features/profile/`, `app_preferences.dart`, `docs/45` | Verify on Android device/emulator |
| T-035 | Post-MVP | User Profile & Settings | Personal History Export (`JSON`/`CSV`) | BLOCKED | Low | No | T-003 | `docs/37` | Deferred per Decision #4 |
| T-036 | Batch 7 | Onboarding Experience | 7-Step Stitch Onboarding Flow | COMPLETE WITH CONDITIONS | High | Yes | T-010, T-020 | `lib/features/onboarding/`, `onboarding_restoration_test.dart`, `onboarding_hardening_test.dart`, `docs/46`, `docs/48`, `docs/49` | Verify on Android device/emulator |
| T-037 | Batch 7 | Onboarding Experience | First-Launch Persistence Flag & Gate | COMPLETE WITH CONDITIONS | High | Yes | T-036 | `app_preferences.dart`, `app_router.dart`, `first_launch_gate_test.dart`, `docs/46` | Verify cold-start & force-close on Android |
| T-038 | Phase 1–5.4 | Local Database & Data Integrity | Drift/SQLite `v1->v4` Migrations, `CHECK`s & Indexes | COMPLETE | Critical | Yes | — | `app_database.dart`, `v4_migration_test.dart` | None |
| T-039 | Phase 7 | Local Database & Data Integrity | Local Backup & Restore Strategy | NOT STARTED | Medium | No | T-038 | None | Design & implement local backup |
| T-040 | Phase 7 | Local Database & Data Integrity | Vacation / Sick-Day Global Pause Mode | NOT STARTED | Low | No | T-023 | `docs/42-full-app-roadmap.md` | Post-MVP global pause |
| T-041 | Phase 8 | Backend & Cloud Sync | Supabase Project, Remote Schema & Sync Engine | NOT STARTED | Low | No | T-043 | None | Post-MVP backend setup |
| T-042 | Phase 8 | Backend & Cloud Sync | Multi-Device Sync & Cloud Backup | NOT STARTED | Low | No | T-041 | `docs/42-full-app-roadmap.md` | Post-MVP sync |
| T-043 | Phase 8 | Authentication & Account | User Sign-In / Session Management | NOT STARTED | Low | No | — | `habit.dart` (`ownerId` nullable) | Post-MVP auth |
| T-044 | Phase 8 | Authentication & Account | Account Deletion & Data Portability | NOT STARTED | Low | No | T-043 | None | Post-MVP account controls |
| T-045 | Phase 1–5 | Privacy & Security | Local-First Zero-Telemetry & Deep-Link Validation | COMPLETE | High | Yes | T-010 | `app_router.dart` (`isValidResolutionId`) | None |
| T-046 | Post-MVP | Privacy & Security | SQLite Encryption (`SQLCipher`) | BLOCKED | Low | No | T-003 | `docs/37` | Deferred per Decision #4 |
| T-047 | Release | Privacy & Security | R8/ProGuard & Anti-Tampering Hardening | NOT STARTED | High | Yes | T-061 | `android/app/build.gradle.kts` | Configure & verify release shrinking |
| T-048 | Batch 1.1 | Offline Functionality | 100% Offline Core Flows & Bundled Fonts | COMPLETE | Critical | Yes | T-008, T-038 | `assets/fonts/`, `app_database.dart` | None |
| T-049 | Phase 8 | Offline Functionality | Offline-to-Cloud Sync Queue | NOT STARTED | Low | No | T-041 | None | Post-MVP |
| T-050 | Phase 5.1–Batch 4 | Error Handling & Recovery | `AppErrorMapper`, `AppSyncController` & UI `Retry` | COMPLETE | High | Yes | T-012 | `app_sync_controller.dart`, `goals_states_and_edit_test.dart` | None |
| T-051 | Release | Error Handling & Recovery | Global Uncaught Error Boundary | NOT STARTED | High | Yes | — | `lib/main.dart` | Add `FlutterError.onError` / `PlatformDispatcher` |
| T-052 | Phase 1–Batch 4 | Automated Testing & QA | Unit, Migration & Widget Tests (`159/159` passing) | COMPLETE | Critical | Yes | — | `flutter test --timeout 30s --no-pub` | None |
| T-053 | Release | Automated Testing & QA | Real-Device `integration_test` Suite | NOT STARTED | High | Yes | T-056 | None | Add & run E2E tests on Android |
| T-054 | QA | Automated Testing & QA | Golden / Visual Regression Tests | NOT STARTED | Low | No | T-007 | None | Optional golden tests |
| T-055 | Release | Android Device Compatibility | Manifest Permissions & Notification Channels | PARTIALLY COMPLETE | Critical | Yes | T-030 | `AndroidManifest.xml`, `build.gradle.kts`, `notification_channel_spec.dart`, `docs/51` | Verify Gradle build, permissions & channels on Android device/emulator |
| T-056 | QA | Android Device Compatibility | Physical Android / Emulator Multi-Viewport QA | BLOCKED | Critical | Yes | — | `flutter devices` (no Android target) | Provision Android device/AVD & test |
| T-057 | Phase 3–5.4 | Performance & Scalability | Selective `BackdropFilter` & Bounded Horizon (`<=14d`) | COMPLETE | High | Yes | T-007, T-013 | `ambient_glass_scaffold.dart`, `task_generation_coordinator.dart` | None |
| T-058 | Release | Performance & Scalability | Android Profile-Mode Frame & Memory Benchmark | NOT STARTED | Medium | Yes | T-056 | None | Run `flutter run --profile` on Android |
| T-059 | Batch 1–4 | Accessibility & UX Polish | `48dp` Touch Targets, `Semantics` & `1.2x–1.3x` Scaling | COMPLETE WITH CONDITIONS | High | Yes | T-007 | `widget_test.dart`, `habits_management_test.dart` | Verify TalkBack on Android |
| T-060 | QA | Accessibility & UX Polish | Physical Device TalkBack & Reduced-Motion Audit | NOT STARTED | Medium | Yes | T-056 | None | Test TalkBack on Android |
| T-061 | Release | Release Preparation | Android Release Keystore & `signingConfig` | NOT STARTED | Critical | Yes | — | `android/app/build.gradle.kts` (`debug` signing) | Create keystore & configure release signing |
| T-062 | Release | Release Preparation | App Icon, Splash Screen, Privacy Policy & Notes | NOT STARTED | Critical | Yes | — | `android/app/` | Prepare store & brand assets |
| T-063 | Release | Play Store Deployment | Play Console Setup, Closed Testing & Rollout | NOT STARTED | Critical | Yes | T-056, T-061, T-062 | None | Submit & release on Google Play |
| T-064 | Post-Launch | Post-Launch Monitoring | Crash Reporting & Post-Launch Monitoring | NOT STARTED | Medium | No | T-063 | None | Wire Crashlytics/Sentry & monitor |
