# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [122c4ea] - 2026-12-31 13:28:24 IST

- **Progression**: `2e0a6e2` --> `95e662c` --> `122c4ea`
- **Old Commit Hash**: `2e0a6e2` (changelog commit: `95e662c`)
- **New Commit Hash**: `122c4ea`
- **Timestamp (IST)**: `2026-12-31 13:28:24 IST`
- **Commit Message**: `Smart home dashboard`

### Progression Summary
Upgraded `sc_smart_home_screen.dart` with selectable **Lights** (brightness cycler), **Fan** (speed 1–3), **Temperature** (`−1°C`/`+1°C` steppers), **Door** (Locked/Unlocked), and **TV** controls.
Added a prominent `SIMULATED DEMO CONTROLS (NO REAL HARDWARE LINKED)` banner, `SIMULATED` vs `CONNECTED` status pills, and `[SIMULATED]` action logging so demo controls are clearly distinguished from real hardware.
Updated `test/switch_control_test.dart` to verify `Quick Scenes (Demo)`, `SIMULATED` badges, and all 5 smart home device categories render.
Committed the staged keylogger log update (`2026-12-31__13-00-06.log`, 3 files, 250 insertions, 45 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__13-00-06.log` (1,576 bytes on disk), tracks VS Code activity through 13:27.
It captures running `git add .` and invoking `/commit` with message `Smart home dashboard` after the media controls commit.
The recorded editor and Git actions match the smart home dashboard updates committed in `122c4ea`.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [2e0a6e2] - 2026-12-31 13:24:37 IST

- **Progression**: `3c73380` --> `6c15736` --> `2e0a6e2`
- **Old Commit Hash**: `3c73380` (changelog commit: `6c15736`)
- **New Commit Hash**: `2e0a6e2`
- **Timestamp (IST)**: `2026-12-31 13:24:37 IST`
- **Commit Message**: `media controls`

### Progression Summary
Enhanced `sc_media_screen.dart` with 6 dedicated switch-selectable `_MediaControlTile` cards for **Play**, **Pause**, **Previous**, **Next**, **Volume Up**, and **Volume Down**.
Added clear feedback through `Semantics` labels, active state highlighting, activity logging (`triggerQuickAction`), and live status announcements alongside the hero transport bar and volume slider.
Updated `test/switch_control_test.dart` to verify all 6 media control labels render on the Media screen.
Committed the staged keylogger log update (`2026-12-31__13-00-06.log`, 3 files, 207 insertions, 2 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__13-00-06.log` (1,505 bytes on disk), tracks VS Code and browser activity through 13:23.
It captures typing `continue`, running `git add .`, and invoking `/commit` with message `media controls`.
The recorded editor and Git actions match the media controls updates committed in `2e0a6e2`.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [3c73380] - 2026-12-31 13:05:03 IST

- **Progression**: `7658844` --> `b99afd5` --> `3c73380`
- **Old Commit Hash**: `7658844` (changelog commit: `b99afd5`)
- **New Commit Hash**: `3c73380`
- **Timestamp (IST)**: `2026-12-31 13:05:03 IST`
- **Commit Message**: `emergency assistance`

### Progression Summary
Added `sc_emergency_screen.dart` with oversized **SOS Alert (Demo)** and **Call for Help (Demo)** buttons (`104dp` height) and 5 predefined emergency message cards.
Added mandatory confirmation dialogs and a persistent `DEMO MODE — SIMULATED ACTIONS ONLY` banner so no simulated action ever pretends a real emergency call or SMS was completed.
Added `ScRoutes.emergency` in `sc_routes.dart` and wired the **Emergency (Demo)** sidebar item and push route in `sc_shell.dart`.
Committed the staged keylogger log update (`2026-12-31__13-00-06.log`, 4 files, 393 insertions, 1 deletion).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__13-00-06.log` (186 bytes on disk), records running `git add .` and invoking `/commit` with message `emergency assistance`.
The recorded editor and Git actions match the emergency assistance files committed in `3c73380`.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [7658844] - 2026-12-31 13:02:42 IST

- **Progression**: `26cc627` --> `8a12ab7` --> `7658844`
- **Old Commit Hash**: `26cc627` (changelog commit: `8a12ab7`)
- **New Commit Hash**: `7658844`
- **Timestamp (IST)**: `2026-12-31 13:02:42 IST`
- **Commit Message**: `message composer`

### Progression Summary
Upgraded the message composer in `sc_communication_screen.dart` with enlarged `24px` high-contrast message display text and context-aware **Word Suggestions** chips.
Tapping any word suggestion appends it to the active message and triggers text-to-speech playback alongside **Preset Phrases**, **Speak**, **Repeat**, **Stop**, **Undo**, and **Clear**.
Updated `test/switch_control_test.dart` to verify `Word Suggestions` renders.
Committed the staged keylogger log update (`2026-12-31__13-00-06.log`, 3 files, 108 insertions, 1 deletion).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__13-00-06.log` (113 bytes on disk), records running `git add .` and invoking `/commit` with message `message composer`.
The recorded editor and Git actions match the message composer updates committed in `7658844`.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [26cc627] - 2026-12-31 13:01:04 IST

- **Progression**: `6145445` --> `0a4715c` --> `26cc627`
- **Old Commit Hash**: `6145445` (changelog commit: `0a4715c`)
- **New Commit Hash**: `26cc627`
- **Timestamp (IST)**: `2026-12-31 13:01:04 IST`
- **Commit Message**: `test to speech`

### Progression Summary
Added browser-supported speech synthesis via `speech_service.dart`, `speech_service_web.dart` (`window.speechSynthesis`), and `speech_service_stub.dart` for non-web/VM targets.
Extended `SwitchControlSettings` with `ttsVoice`, `ttsPitch`, `ttsRate`, and `ttsVolume`, and wired `speakText()`, `stopSpeech()`, and `availableVoices` in `switch_control_controller.dart`.
Updated `sc_communication_screen.dart` to read selected phrases aloud, added **Repeat** and **Stop** buttons, and added a **Speech Controls** card with Voice, Pitch, Rate, and Volume controls.
Updated `test/switch_control_test.dart` and committed the staged keylogger logs (`2026-12-31__12-13-19.log` and `2026-12-31__13-00-06.log`, 9 files, 391 insertions, 3 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__13-00-06.log` (60 bytes on disk; empty at staging time), records running `git add .` and invoking `/commit` with message `test to speech`.
The preceding log, `2026-12-31__12-13-19.log` (4,895 bytes), covers the earlier session through 12:59.
The recorded editor and Git actions match the text-to-speech files committed in `26cc627`.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [6145445] - 2026-12-31 12:59:07 IST

- **Progression**: `f1c2ba8` --> `b2bdbfd` --> `6145445`
- **Old Commit Hash**: `f1c2ba8` (changelog commit: `b2bdbfd`)
- **New Commit Hash**: `6145445`
- **Timestamp (IST)**: `2026-12-31 12:59:07 IST`
- **Commit Message**: `communication center`

### Progression Summary
Upgraded `sc_communication_screen.dart` with large selectable phrase buttons for `Hello`, `Yes`, `No`, `Help`, `Thank you`, and `I need assistance` alongside `I need water` and `Please wait a moment`.
Added a live **Message Area** (`MESSAGE (N)`) that appends selected phrases with **Undo** and **Clear** controls.
Updated `test/switch_control_test.dart` to verify all 6 required phrases render and tapping `Hello` updates `MESSAGE (1)`.
Committed the staged keylogger log update alongside the communication center changes (3 files, 61 insertions, 11 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__12-13-19.log` (4,856 bytes on disk; 4,794 bytes staged), tracks VS Code activity through 12:58.
It captures running `git add .` and invoking `/commit` with message `communication center` after the scanning customization commit.
The recorded editor and Git actions match the communication center files committed in `6145445`; trailing bytes after staging remain unstaged.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [f1c2ba8] - 2026-12-31 12:57:31 IST

- **Progression**: `2d5405d` --> `b6e8cfb` --> `f1c2ba8`
- **Old Commit Hash**: `2d5405d` (changelog commit: `b6e8cfb`)
- **New Commit Hash**: `f1c2ba8`
- **Timestamp (IST)**: `2026-12-31 12:57:31 IST`
- **Commit Message**: `scanning customization`

### Progression Summary
Extended `SwitchControlSettings` in `accessibility_models.dart` with `scanSpeedMultiplier`, `autoRestartScan`, `selectionDelaySec`, and `showVisualCountdown` with backwards-compatible JSON defaults.
Updated `sc_scan_screen.dart` to apply scanning speed (`0.5×–2.0×`), scanning interval (`0.5s–4.0s`), selection delay (`0.0s–1.5s`), automatic restart, and live visual countdown immediately to active scanning.
Updated `test/switch_control_test.dart` to verify `Scanning Customization` UI rendering and settings round-trip defaults.
Committed the staged keylogger log update alongside the customization changes (4 files, 172 insertions, 60 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__12-13-19.log` (4,678 bytes on disk; 2,358 bytes staged), tracks VS Code activity through 12:55.
It captures invoking `/commit` with message `scanning customization` after staging the scanning customization files.
The recorded editor and Git actions match the files committed in `f1c2ba8`; newer bytes written after staging remain unstaged.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [2d5405d] - 2026-12-31 12:54:11 IST

- **Progression**: `adf585f` --> `5448ca0` --> `2d5405d`
- **Old Commit Hash**: `adf585f` (changelog commit: `5448ca0`)
- **New Commit Hash**: `2d5405d`
- **Timestamp (IST)**: `2026-12-31 12:54:11 IST`
- **Commit Message**: `single switch selection`

### Progression Summary
Added universal single-switch selection in `sc_shell.dart` via `HardwareKeyboard` (listening for `Space`, `Enter`, and configurable keys while skipping `EditableText` inputs) and a large `56dp` accessible `Select` button.
Extended `SwitchControlSettings` with `singleSwitchKeyIds` and implemented `trySingleSwitchSelect()` in `switch_control_controller.dart` to enforce `repeatDelaySec` cooldowns and prevent accidental double selections.
Added a **Single-Switch Trigger Keys** chip selector (`Space`, `Enter`, `J Key`, `K Key`, `F8`, `Down Arrow`) in `sc_settings_screen.dart`.
Added repeat-delay debounce and `singleSwitchKeyIds` persistence tests in `test/switch_control_test.dart` alongside the staged keylogger log update (6 files, 185 insertions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__12-13-19.log` (2,358 bytes on disk; 2,294 bytes staged), tracks VS Code activity through 12:53.
It captures the earlier `automatic scanning` commit command, followed by `git add .` and invoking `/commit` with message `single switch selection`.
The recorded editor and Git actions match the single-switch selection files committed in `2d5405d`; trailing characters after staging remain unstaged.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [adf585f] - 2026-12-31 12:52:13 IST

- **Progression**: `8aa1279` --> `93434c6` --> `adf585f`
- **Old Commit Hash**: `8aa1279` (changelog commit: `93434c6`)
- **New Commit Hash**: `adf585f`
- **Timestamp (IST)**: `2026-12-31 12:52:13 IST`
- **Commit Message**: `automatic scanning`

### Progression Summary
Added `_ScanState` (`stopped`, `scanning`, `paused`) to `sc_scan_screen.dart` with dedicated `Start Auto-Scan`, `Pause`, `Resume`, `Stop`, `Select`, and `Step Next` controls.
Upgraded the scanning indicator to display the active state pill (`SCANNING`, `PAUSED`, `STOPPED`), current highlighted tile (`Item X of 8`), and configurable interval progress bar.
Updated `test/switch_control_test.dart` to verify `Start Auto-Scan` -> `Pause` -> `Resume` -> `Stop` state transitions.
Committed the staged keylogger log update alongside the scan screen and test changes (3 files, 90 insertions, 34 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__12-13-19.log` (2,157 bytes on disk; 2,099 bytes staged), records VS Code and Chrome activity through 12:51.
It captures typing `continue`, copying Prompt 6 from Chrome, running `git add .`, and invoking `/commit` with message `automatic scanning`.
The recorded editor and Git actions match the automatic scanning updates committed in `adf585f`; trailing characters after staging remain unstaged.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [8aa1279] - 2026-12-31 12:38:49 IST

- **Progression**: `ccb79be` --> `01c1d71` --> `8aa1279`
- **Old Commit Hash**: `ccb79be` (changelog commit: `01c1d71`)
- **New Commit Hash**: `8aa1279`
- **Timestamp (IST)**: `2026-12-31 12:38:49 IST`
- **Commit Message**: `accessibility settings`

### Progression Summary
Upgraded `sc_settings_screen.dart` with complete accessibility controls for scan speed (stepper + presets), high contrast, large text toggle + scale chips, sound feedback (with test click), visual feedback (with pulse preview), reduced motion, and keyboard navigation (with shortcut legend).
Extended `SwitchControlSettings` with backwards-compatible `visualFeedbackEnabled`, `keyboardNavEnabled`, and `largeTextEnabled`, and wired `SystemSound.play` plus `lastSavedAt` local-save tracking inside `switch_control_controller.dart`.
Wired global `Alt+1–6` `CallbackShortcuts` and `FocusTraversalGroup` in `sc_shell.dart`, and gated `Space`/`Enter`/`Right Arrow` shortcuts in `sc_scan_screen.dart` on `keyboardNavEnabled`.
Added `SharedPreferences` persistence round-trip tests and settings assertions in `test/switch_control_test.dart` alongside the staged keylogger log update (7 files, 489 insertions, 101 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__12-13-19.log` (1,053 bytes on disk; 1,025 bytes staged), tracks activity in VS Code through 12:37.
It records the earlier `navigation system` commit command, followed by `git add .` and invoking `/commit` with message `accessibility settings`.
The recorded workflow matches the accessibility settings files committed in `8aa1279`; trailing characters after staging remain unstaged in the working tree.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [ccb79be] - 2026-12-31 12:36:05 IST

- **Progression**: `a5c2034` --> `6f01498` --> `ccb79be`
- **Old Commit Hash**: `a5c2034` (changelog commit: `6f01498`)
- **New Commit Hash**: `ccb79be`
- **Timestamp (IST)**: `2026-12-31 12:36:05 IST`
- **Commit Message**: `navigation system`

### Progression Summary
Added `sc_routes.dart` and upgraded `sc_shell.dart` into a responsive 6-destination navigation system (`Dashboard`, `Scan`, `Communication`, `Media`, `Smart Home`, `Settings`) with active purple highlights and preserved `Switches`/`Profiles` routes.
Implemented three interactive accessibility screens: `sc_communication_screen.dart` (AAC phrase board + contacts), `sc_media_screen.dart` (transport controls + volume steppers), and `sc_smart_home_screen.dart` (scenes + room filters + device toggles).
Updated `sc_home_screen.dart` and `sc_feature_cards_grid.dart` to use `ScRoutes.*` constants, keeping every navigation link and preserved workspace working.
Expanded `test/switch_control_test.dart` to verify all 6 mobile destinations and the extended desktop sidebar alongside the staged keylogger log update (9 files, 1,482 insertions, 99 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__12-13-19.log` (1,025 bytes on disk), continues recording VS Code and Chrome sessions up to 12:34.
It captures the previous `dashboard creation` commit command, followed by running `git add .` and invoking `/commit` with message `navigation system`.
The recorded workflow matches the navigation files committed in `ccb79be`; the trailing lines written after staging remain unstaged in the working tree.
No unexpected manual source edits appear in the log outside the staging and commit commands.

---

## [a5c2034] - 2026-12-31 12:31:16 IST

- **Progression**: `7f6e024` --> `46328e9` --> `a5c2034`
- **Old Commit Hash**: `7f6e024` (changelog commit: `46328e9`)
- **New Commit Hash**: `a5c2034`
- **Timestamp (IST)**: `2026-12-31 12:31:16 IST`
- **Commit Message**: `dashboard creation`

### Progression Summary
Upgraded the SwitchControl home screen (`sc_home_screen.dart`) into a full dashboard with a time-of-day welcome header, hero master toggle, live quick actions, and functional navigation.
Added four modular widgets: `sc_scanning_status_card.dart` (animated focus preview), `sc_connected_devices_card.dart` (device status, battery, inline test triggers), `sc_recent_activity_card.dart` (timeline + history sheet), and `sc_feature_cards_grid.dart`.
Extended `AccessibilitySwitch` with `batteryPercent` and `connectionLabel`, enriched default sample data in `switch_control_controller.dart`, and updated `test/switch_control_test.dart` for all dashboard sections.
Committed the staged keylogger log update alongside the dashboard changes (9 files changed, 1,024 insertions, 225 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__12-13-19.log` (884 bytes on disk), records VS Code and Chrome sessions from 12:13 through 12:30.
It captures earlier Prompt 3 dashboard text, the `premium ui design` commit command, and then running `git add .` followed by `/commit` with message `dashboard creation`.
The recorded editor and Git actions match the dashboard files committed in `a5c2034`; trailing characters typed after staging remain unstaged in the working tree.
No unexpected manual edits appear outside the prompt text, staging, and commit workflow.

---

## [7f6e024] - 2026-12-31 12:28:08 IST

- **Progression**: `57a8e6c` --> `b773ed5` --> `7f6e024`
- **Old Commit Hash**: `57a8e6c` (changelog commit: `b773ed5`)
- **New Commit Hash**: `7f6e024`
- **Timestamp (IST)**: `2026-12-31 12:28:08 IST`
- **Commit Message**: `premium ui design`

### Progression Summary
Added the complete SwitchControl accessibility UI with a navy, white, and purple Material 3 theme, light/dark/high-contrast modes, and `lucide_icons_flutter: ^4.0.5`.
Implemented core models, `shared_preferences` storage, `SwitchControlController`, 8 reusable accessible widgets, and a responsive shell with 5 interactive screens (Home, Switches, Scan, Profiles, Settings).
Wired `SwitchControlApp` in `main.dart` and `app.dart` while preserving the existing `RainWaterApp` starter code, and added mobile and desktop widget tests in `test/switch_control_test.dart`.
Updated `web/index.html` and `web/manifest.json` branding and committed the staged `2026-12-31__12-13-19.log` (26 files changed, 5,003 insertions, 9 deletions).

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__12-13-19.log` (338 bytes on disk), tracks activity in VS Code and Chrome from 12:13 to 12:24.
It records running `git add .`, invoking `/commit`, typing the Prompt 3 dashboard request, and then requesting `/commit` with message `premium ui design`.
The staged log snapshot matches this commit workflow; newer Prompt 3 text written after staging remains unstaged locally alongside the in-progress dashboard widgets.
No unexpected manual source edits appear in the log outside the SwitchControl UI progression and commit commands.

---

## [57a8e6c] - 2026-12-31 12:15:06 IST

- **Progression**: `982599b` --> `57a8e6c`
- **Old Commit Hash**: `982599b`
- **New Commit Hash**: `57a8e6c`
- **Timestamp (IST)**: `2026-12-31 12:15:06 IST`
- **Commit Message**: `Project analysis`

### Progression Summary
Added two Windows keylogger session log files under `setup/keylogger/Windows/logs/` from the project analysis session.
Staged changes included `2026-12-31__11-57-24.log` (3 lines) and `2026-12-31__12-13-19.log` (empty at staging time; updated locally afterward).
No application source files in `Source-Code/` were modified or added in this commit, matching the analysis-only step.

### Keylogger Report
The newest log, `setup/keylogger/Windows/logs/2026-12-31__12-13-19.log` (232 bytes on disk), records switching from Chrome to VS Code at 12:13:50.
It captures typing `git add .` followed by `/commit` and the commit message prompt text (`commit mesage is `).
The preceding log, `2026-12-31__11-57-24.log` (777 bytes), records typing the request to analyze the project and suggest a SwitchControl architecture.
Both logs match this commit's workflow; content written to `2026-12-31__12-13-19.log` after staging remains unstaged in the working tree.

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
