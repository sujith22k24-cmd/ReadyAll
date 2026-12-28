# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [94c326b] - 2026-12-28 12:09:43 IST

- **Progression**: `f53b3b6` --> `af8fd30` --> `94c326b`
- **Old Commit Hash**: `f53b3b6`
- **New Commit Hash**: `94c326b`
- **Timestamp (IST)**: `2026-12-28 12:09:43 IST`
- **Commit Message**: `feat: restore login defaults, harden DB health checks, and update README`

### Progression Summary
Restored normal login startup by defaulting AppConstants.devSkipLogin to false, added Server URL override reset controls, and routed authenticated admins directly to AdminDashboardScreen (fixing an initState build-phase notification bug).
Hardened the Express backend with MongoDB retry logic, detailed /api/health readiness reporting, and a requireDatabase 503 guard preventing auth routes from hanging when disconnected.
Updated README.md with full ReadyAll project details and flowchart, and added *.apk/*.aab ignores to .gitignore so large binaries and secrets stay out of Git.
Verified 7/7 backend unit tests, 12/12 Flutter tests, live MongoDB Atlas user registration/login/JWT/RBAC tests, and fresh debug APK build; screenshot not captured.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ is 2026-12-25__16-34-40.log (388 bytes, modified 2026-12-25 16:51:05).
No Dec 28 keylogger session log exists in setup/keylogger/Windows/logs/, so no keystrokes matched this commit.
No private keystrokes, passwords, JWTs, or secrets were copied into this changelog entry.

---

## [f53b3b6] - 2026-12-27 15:01:55 IST

- **Progression**: `daa5f36` --> `688ad87` --> `f53b3b6`
- **Old Commit Hash**: `daa5f36`
- **New Commit Hash**: `f53b3b6`
- **Timestamp (IST)**: `2026-12-27 15:01:55 IST`
- **Commit Message**: `feat: complete ReadyAll full-stack app, security hardening, and Render config`

### Progression Summary
Added the modular Node.js/Express/Mongoose REST API (auth, emergency card, evacuation plans, trusted contacts/sharing, SOS, admin, redacted audit logs), rate limiting, SOS retry deduplication, and Render Blueprint (render.yaml).
Built the accessible Flutter UI screens, API client with safe GET-only retry, secure JWT storage, production HTTPS enforcement (AndroidManifest), and updated .gitignore to protect .env, node_modules, and local.properties.
Verified syntax check, 6/6 backend unit tests, 16/16 live MongoDB Atlas E2E tests (with automatic cleanup), and 11/11 Flutter tests; flutter analyze showed 0 errors and 0 warnings (29 SDK material.dart info notices).
Screenshot not captured (no physical Android device connected via adb); secrets and APK binaries were excluded from Git.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ is 2026-12-25__16-34-40.log (388 bytes, modified 2026-12-25 16:51:05).
Its window headers show only earlier browser and lock-screen activity from Dec 25, unrelated to this Dec 27 commit.
No Dec 27 keylogger session log exists in setup/keylogger/Windows/logs/, so no keystrokes matched this commit.
No private keystrokes or sensitive data were copied into this changelog entry.

---

## [daa5f36] - 2026-12-24 12:33:00 IST

- **Progression**: `0bc95d4` --> `daa5f36`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `daa5f36`
- **Timestamp (IST)**: `2026-12-24 12:33:00 IST`
- **Commit Message**: `first commit`

### Progression Summary
Added IMPLEMENTATION_PLAN.md at the repository root defining the Step 2 implementation plan for ReadyAll.
Documented the 4-tab Material 3 navigation shell, offline-first shared_preferences data model, and lib/ folder layout.
Mapped milestones M1 through M6 with verification steps, screenshot outputs, and open questions (missing tools and origin URL).
No app source code was added in this checkpoint; screenshot not captured (plan-only step).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-24__12-17-57.log, is currently empty (0 bytes).
The most recent populated log, 2026-12-24__10-13-29.log (2,067 bytes, updated 10:57:44 IST), captures earlier setup work.
It shows browsing repositories and the Mobile Application Ideas Hub in Chrome, copying the domain brief via Notepad, and switching to VS Code (PROMPT.md).
It also records typing git remote add/check commands, git add ., and searching node in Chrome prior to creating IMPLEMENTATION_PLAN.md.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
