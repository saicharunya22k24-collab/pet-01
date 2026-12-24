# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [4e701b8] - 2026-12-24 20:23:16 IST

- **Progression**: `667fc95` --> `4e701b8`
- **Old Commit Hash**: `667fc95`
- **New Commit Hash**: `4e701b8`
- **Timestamp (IST)**: `2026-12-24 20:23:16 IST`
- **Commit Message**: `feat(web): polish web metadata, seed demo pets on first run, and expand tests`

### Progression Summary
Committed `Source-Code/web/` (Flutter 3.24.5 web template with Pet Health Passport title, teal theme color, description, and PWA icons) so `flutter build web` is deterministic and `$FLUTTER_BASE_HREF` is applied via `--base-href /pet-01/`.
Removed the `flutter create .` step from `.github/workflows/deploy-web.yml` to prevent CI from regenerating web files or adding a default `test/widget_test.dart`.
Seeded realistic demo pets on first launch via `PetRepository.hasSeededDemo` and awaited `provider.loadAll()` in `main.dart` so the live preview shows Bella, Max, and Milo immediately while remaining offline-first.
Added unit tests for seed data and first-run persistence, and documented the live URL and deployment flow in `README.md`. GitHub Actions `flutter analyze`, `flutter test`, and `flutter build web --release` all passed; Pages deployment succeeded.

### Keylogger Report
No new keylogger log was captured in this environment; no keylogger activity is claimed or fabricated.

---

## [667fc95] - 2026-12-24 20:10:32 IST

- **Progression**: `582e3b3` --> `667fc95`
- **Old Commit Hash**: `582e3b3`
- **New Commit Hash**: `667fc95`
- **Timestamp (IST)**: `2026-12-24 20:10:32 IST`
- **Commit Message**: `fix(web): make attachment storage platform-aware and add Pages deploy workflow`

### Progression Summary
Replaced the unconditional `dart:io` attachment handling in `Source-Code/lib/services/attachment_service.dart` with a conditional import (`attachment_storage_io.dart` on native, `attachment_storage_stub.dart` on web) so Flutter Web builds compile.
Added `.github/workflows/deploy-web.yml` to run `flutter analyze`, `flutter test`, and `flutter build web --release --base-href "/pet-01/"` on pushes to `main`, then publish `Source-Code/build/web` to GitHub Pages.
Verified the GitHub Actions build and deploy succeeded and that `https://saicharunya22k24-collab.github.io/pet-01/` now serves the Flutter app instead of the README.

### Keylogger Report
No new keylogger log was captured in this environment; no keylogger activity is claimed or fabricated.

---

## [6f6a168] - 2026-12-24 18:58:00 IST

- **Progression**: `0bc95d4` --> `6f6a168`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `6f6a168`
- **Timestamp (IST)**: `2026-12-24 18:58:00 IST`
- **Commit Message**: `feat(app): add Pet Health Passport source code and 30 prompts`

### Progression Summary
Added the complete Pet Health Passport Flutter/Dart source code under `Source-Code/` (models, Dart extensions, offline-first persistence, reminder engine, local notifications, `.ics` export, Passport PDF with QR code, and Material 3 screens/widgets).
Included `Source-Code/pubspec.yaml` and unit tests in `Source-Code/test/pet_health_test.dart`.
Copied `pet_health_30_prompts.md` into the repository root alongside the existing template files.
Note: `flutter` is not installed in this environment, so `flutter analyze` and `flutter test` were not run.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-24__15-51-25.log` (185 bytes) is the newest log file in the folder.
It only records a brief typing fragment inside VS Code (`Google Antigravity - demo`) around 15:51 IST.
It does not capture the later code generation, staging, or push activity for commit `6f6a168`.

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
