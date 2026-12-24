# ReadyAll — Implementation Plan

## 1. Goal

**ReadyAll** is an offline-first personal emergency planner built with Flutter for people with disabilities.

- **Problem & Solution:** Builds a clear, accessible emergency information card covering **mobility**, **medical**, and **communication** needs, creates structured **home** and **workplace** evacuation plans, and prepares tailored summaries to share with chosen neighbours, caregivers, and responders.
- **Outcome:** People with disabilities have a ready-to-use emergency information card and evacuation plan on their device. Sharing it with chosen neighbours and responders improves safety and clarity when every minute counts.
- **Target Platforms:** Android and Web (Chrome preview on port `8080`). No login required — all data stays on-device unless explicitly shared by the user.
- **Working Folder:** `Source-Code/` (all `flutter` commands run from here).

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Bar (Material 3 `NavigationBar`)

| Index | Label | Icon (Outlined / Filled) | Destination |
| :---: | :--- | :--- | :--- |
| 0 | `Home` | `Icons.home_outlined` / `Icons.home` | `DashboardScreen` |
| 1 | `Info Card` | `Icons.badge_outlined` / `Icons.badge` | `InfoCardScreen` |
| 2 | `Evac Plan` | `Icons.exit_to_app_outlined` / `Icons.exit_to_app` | `EvacuationPlanScreen` |
| 3 | `Share` | `Icons.share_outlined` / `Icons.share` | `ContactsShareScreen` |

### Screens (one line each)

- **`DashboardScreen`** — Shows overall readiness score, quick-access Emergency Card banner, urgent missing-field prompts, and shortcuts to Home/Workplace plans and sharing.
- **`InfoCardScreen`** — Lets users view and edit identity basics plus Mobility, Medical, and Communication needs cards with clear completion indicators.
- **`InfoCardPreviewScreen`** — High-contrast, large-text full-screen responder card designed to be shown immediately during an emergency.
- **`EvacuationPlanScreen`** — Switchable **Home** and **Workplace** evacuation planner with exits, assembly point, accessibility barriers, utility shutoffs, ordered steps, and go-bag checklist.
- **`ContactsShareScreen`** — Manages trusted neighbours, caregivers, family, and responders with per-contact privacy toggles and one-tap summary sharing/copying.
- **`SettingsScreen`** — Reached from the top app bar; controls Light/Dark/System theme, high-contrast mode, large-text scaling, JSON backup/restore, and sample data reset.

*(Supporting dialogs/bottom sheets handle focused editing for mobility, medical, communication, evacuation steps, contact forms, and share previews.)*

---

## 3. Data Model & Offline-First Persistence

### Models (Immutable Dart classes with `toJson` / `fromJson` & schema versioning)

- **`ReadyAllState`** (`schemaVersion`, `profile`, `mobilityNeeds`, `medicalNeeds`, `communicationNeeds`, `evacuationPlans`, `contacts`, `settings`, `lastUpdated`)
- **`EmergencyProfile`** (`fullName`, `dateOfBirth`, `preferredLanguage`, `homeAddress`, `workplaceAddress`, `bloodType`, `criticalAlert`, `notes`)
- **`MobilityNeeds`** (`mobilityAids`, `stairOrLiftConstraints`, `transferAssistanceNotes`, `powerOrBatteryNeeds`, `serviceAnimalInfo`, `additionalNotes`)
- **`MedicalNeeds`** (`conditions`, `medications`, `allergies`, `implantsOrDevices`, `physicianContact`, `hospitalPreference`, `criticalInstructions`)
- **`CommunicationNeeds`** (`preferredMethods`, `hearingOrVisionNotes`, `cognitiveOrSensoryCues`, `deEscalationTips`, `keyPhrases`, `interpreterInfo`)
- **`EvacuationPlan`** (`id`, `locationType` [`home` | `workplace`], `locationName`, `address`, `primaryExit`, `secondaryExit`, `assemblyPoint`, `accessibilityBarriers`, `utilityShutoffNotes`, `assistanceRoles`, `steps` [`List<EvacuationStep>`], `goBagItems` [`List<ChecklistItem>`])
- **`EvacuationStep`** (`id`, `order`, `title`, `details`, `isCompleted`)
- **`ChecklistItem`** (`id`, `label`, `category`, `isPacked`)
- **`TrustedContact`** (`id`, `name`, `role` [`neighbour` | `caregiver` | `family` | `responder` | `warden`], `phone`, `email`, `notes`, `priority`, `shareMobility`, `shareMedical`, `shareCommunication`, `shareEvacuation`)
- **`AppSettings`** (`themeMode` [`system` | `light` | `dark`], `highContrast`, `largeTextBoost`, `activePlanType`, `lastSharedAt`)
- **`ReadinessSummary`** (derived, not persisted: overall % plus per-section completion status)

### Persistence Approach (Offline-First)

- **Library:** `shared_preferences` (works consistently on both **Android** and **Web/Chrome** with zero native database setup issues).
- **Storage Key:** Single versioned JSON document under `readyall_state_v1`, behind an abstract `StorageService` interface so unit tests run cleanly with an in-memory fake.
- **State Management:** `ChangeNotifier` (`ReadyAllController`) provided via `InheritedNotifier` / `ListenableBuilder` (lightweight, zero unnecessary dependencies).
- **Sharing & Export:** `share_formatter.dart` creates a clear plain-text emergency brief filtered by each contact's privacy toggles, copied via Flutter `Clipboard.setData` or shared via `share_plus`. JSON backup/restore uses copy/paste dialog so it remains 100% offline-first on both Android and Web.
- **Package Dependencies (minimal & cross-platform):** `shared_preferences`, `share_plus` (optional/graceful clipboard fallback), plus `flutter_lints` and `flutter_test` for dev.

---

## 4. Theme & Folder-by-Folder `lib/` Structure

### Theme (Material 3, Light + Dark + Accessibility)

- **Primary Seed:** Reassuring deep teal (`#0F766E`) — calm, high-legibility palette.
- **Emergency Accent:** Accessible crimson (`#B91C1C` light / `#F87171` dark) reserved strictly for critical medical alerts and urgent responder banners.
- **Status Colors:** Amber for incomplete sections, teal/green for ready/complete sections.
- **Modes:** Material 3 **Light**, **Dark**, and optional **High-Contrast** overrides + **Large Text** multiplier toggle.
- **Accessibility Standards:** Minimum `48x48dp` touch targets, `Semantics` labels on interactive widgets and progress indicators, strong contrast ratios, and clear focus/label cues (never relying on color alone).

### Folder-by-Folder Structure (`Source-Code/lib/`)

```text
Source-Code/lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   └── default_seed_data.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_theme.dart
│   │   └── app_typography.dart
│   └── utils/
│       ├── readiness_calculator.dart
│       ├── share_formatter.dart
│       └── validators.dart
├── models/
│   ├── app_settings.dart
│   ├── emergency_profile.dart
│   ├── evacuation_plan.dart
│   ├── readyall_state.dart
│   └── trusted_contact.dart
├── services/
│   ├── local_storage_service.dart
│   ├── share_service.dart
│   └── storage_service.dart
├── state/
│   └── readyall_controller.dart
├── widgets/
│   ├── accessibility_chip.dart
│   ├── confirm_dialog.dart
│   ├── empty_state_view.dart
│   ├── readiness_ring.dart
│   ├── section_card.dart
│   └── status_badge.dart
└── screens/
    ├── dashboard/
    │   └── dashboard_screen.dart
    ├── info_card/
    │   ├── communication_section_sheet.dart
    │   ├── info_card_preview_screen.dart
    │   ├── info_card_screen.dart
    │   ├── medical_section_sheet.dart
    │   └── mobility_section_sheet.dart
    ├── evacuation/
    │   ├── evacuation_plan_screen.dart
    │   ├── evacuation_step_dialog.dart
    │   └── go_bag_checklist_widget.dart
    ├── contacts/
    │   ├── contact_form_dialog.dart
    │   ├── contacts_share_screen.dart
    │   └── share_preview_sheet.dart
    └── settings/
        └── settings_screen.dart
```

---

## 5. Milestones (M1 – M6)

| Milestone | Scope / Deliverable | Screenshot Output | Verification |
| :--- | :--- | :--- | :--- |
| **M1** | Material 3 Light/Dark theme, `app.dart`, 4-tab `NavigationBar`, and Dashboard shell layout | `assets/screenshots/01-app-shell.png` | `flutter analyze` (0 errors), `flutter test` (shell/navigation widget test) |
| **M2** | All immutable data models, JSON serialization, `LocalStorageService` (`shared_preferences`), `ReadyAllController`, seed data, readiness calculator, and live Dashboard metrics | `assets/screenshots/02-dashboard-data.png` | `flutter analyze`, unit tests for serialization & readiness calculation |
| **M3** | Complete `InfoCardScreen` editors (identity, mobility, medical, communication) + high-contrast Responder Card (`InfoCardPreviewScreen`) | `assets/screenshots/03-info-card.png` | `flutter analyze`, widget tests for editing & responder preview |
| **M4** | `EvacuationPlanScreen` (Home & Workplace switcher), exits/assembly/barrier fields, ordered step CRUD, and interactive go-bag checklist | `assets/screenshots/04-evacuation-plan.png` | `flutter analyze`, unit/widget tests for plan switching, steps, and checklist |
| **M5** | `ContactsShareScreen` CRUD for neighbours/caregivers/responders, per-contact privacy toggles, `SharePreviewSheet`, clipboard copy & `share_plus` integration | `assets/screenshots/05-contacts-share.png` | `flutter analyze`, unit tests for `share_formatter` privacy filtering & contact CRUD |
| **M6** | `SettingsScreen` (theme mode, high-contrast, large text), JSON backup/restore dialog, semantics & responsive layout polish, and final test coverage | `assets/screenshots/06-dark-mode-settings.png` | `flutter analyze` (0 errors), full `flutter test` suite passing |

---

## 6. Verification Procedure (Every Milestone)

1. Run `flutter analyze` from `Source-Code/` → must show **0 errors** (paste real output).
2. Run `flutter test` from `Source-Code/` → all tests must pass (paste real output).
3. Run `flutter run -d chrome --web-port=8080`, focus and maximize Chrome, capture real screenshot to the milestone's `assets/screenshots/NN-short-name.png` path (or explicitly record `"screenshot not captured"` if capture fails or Flutter is unavailable).
4. List changed files and pause at the commit checkpoint: `Commit these files? Suggested: ...`
5. After user confirmation, commit via `commit-progression-changelog-builder` (primary commit + `docs(changelog): record progression for <hash>` referencing the screenshot) and push to `origin`.

---

## 7. Risks & Open Questions

1. **Missing host tools (from Step 1 audit):** `flutter`, `python`, `adb`, and the `opencode` CLI are currently not installed on this machine.
   - *Impact:* Steps 3–5 cannot run `flutter create`, `flutter analyze`, `flutter test`, Chrome screenshots, or APK/AAB builds until Flutter is installed. Python is also needed to run `update_changelog.py` directly (manual formatting following `SKILL.md` is possible as a fallback).
2. **Git remote URL (`origin`):** `test-application/` currently points to `https://github.com/SOCS-Elite-WR-2027/Common-Template.git`. Confirm before Step 3's first push whether to keep this remote or switch `origin` to a dedicated ReadyAll repository.
3. **Branch name mismatch note:** `PROMPT.md` mentions "first push of `master`", while `test-application/` is currently on `main` tracking `origin/main`. Confirm whether to continue on `main`.
4. **Nested `.git` folder:** The parent folder (`c:\Users\sujithnithu\Desktop\mobile application`) contains an empty `.git` repo; all git commands must run inside `test-application/` so the nested repo is not accidentally committed.
5. **Sensitive data handling:** Disability and medical info stay strictly local on-device with per-contact share toggles; encrypted export / app PIN lock can be considered for a future v2 release.
6. **Screenshot capture constraint:** The PowerShell full-screen capture grabs the entire primary monitor — keep only Chrome maximized and visible when capturing.
