# Changelog — Rheolwyr

All notable changes to the Rheolwyr project are documented in this file. This project adheres to Semantic Versioning.

---

## [0.5.22] - 2026-11-27

### Added, Fixed & Released
- **Official Linux Release (`v0.5.22` / `rheolwyr_0.5.22-1_all.deb`):** Published official GPG-signed Debian release rolling up all `0.5.21` SonarQube Cloud and Snyk remediations (`EvdevListener` `apply_shift_caps` runtime fix, `0600` 5 MiB CR/LF-sanitized log rotation, ES module `build_guide.js` path containment, and pinned `requirements.txt`).
- **Bare-Filename DEB Checksum Fix:** Updated `build_release.sh` so `rheolwyr_0.5.22-1_all.deb.sha512` and `.sha256` record the bare `.deb` filename instead of `artifacts/...`, allowing `sha512sum -c` to verify cleanly in any user download directory, and added detached `.deb.sha512.asc` signing.
- **Documentation & Website Alignment:** Updated `README.md`, `Rheolwyr_User_Guide.md`, `Rheolwyr_User_Guide.pdf` (`v0.5.22`), and `https://nordheim.online/rheolwyr/` (`Page 602`).

---

## [0.5.21] - 2026-11-16

### Security, Bug Fixes & SonarQube Cloud Remediation
- **Fixed Missing `apply_shift_caps` Import in `EvdevListener` (`src/rheolwyr/evdev_listener.py`):** Imported `apply_shift_caps` from `.matching` so Wayland character key mapping no longer raises `NameError` at runtime, backed by unit tests in `tests/test_matching.py`.
- **Remediated All 17 SonarQube Cloud Findings:** Fixed all `shell:S7688`, `shell:S6573`, and `shell:S7677` issues across `build_release.sh` and `run.sh`, migrated `docs/guide/build_guide.js` to Node ESM with `resolveContainedPath()` (`jssecurity:S8707`), and pinned `requirements.txt` (`text:S8565`).
- **Rotated & Sanitized Logging (`src/rheolwyr/main.py`):** Configured `~/.cache/rheolwyr/rheolwyr.log` (`0600` permissions, 5 MiB rotation cap, CR/LF control-character sanitization).

---

## [0.5.20] - 2026-10-23

### Maintenance & Release Packaging
- **Documentation & Guide Version Alignment:** Synchronized the official user guide documentation versioning and installation guidance with latest release tags.
- **Dependency Cleanup:** Removed deprecated `pyclip` reference from `requirements.txt` as system clipboard operations are natively handled via GObject / Wayland clipboard integration.
- **Test Discovery Modernization:** Refactored unit test classes to inherit from standard `unittest.TestCase` enabling zero-dependency test discovery (`python3 -m unittest discover tests`).
- **Official Debian Release Pipeline:** Upgraded packaging automation with GPG detached ASCII-armored (`.asc`) and binary (`.sig`) signatures via Chuck Talk's maintainer key (`chuck@nordheim.online`), Syft CycloneDX SBOM generation, and multi-file SHA-512/SHA-256 integrity digests.

---

## [0.5.19] - 2026-10-16

### Fixed — claims now match the code (2026-10-16 review)
- **Triggers no longer fire inside words.** Instant matching made a letter
  trigger fire as soon as it was typed, so with an `addr` snippet, typing
  "address" became "123 Main St" + "ess" (likewise `teh` in "tehran"). Triggers
  are now hybrid: symbol triggers (`;sig`) expand instantly; letter/number
  triggers (`addr`) expand only as a whole word followed by Space, and the space
  is kept.
- **Overlapping symbol triggers work.** With `;s` and `;sig`, `;s` fired before
  `;sig` could be finished, so `;sig` could never be typed. A symbol trigger that
  is the start of a longer one now waits, and expands at the first key that rules
  the longer one out (that key is kept).
- **Tab no longer completes triggers** and now resets the match buffer: in forms
  Tab moves to another field, where the erasing backspaces would land.
- Tests now type text one key at a time; the old test only checked finished
  strings, which is how the mid-word bug got through.

### Removed (false claims)
- "System Tray Support / runs in the background": there is no tray, and closing
  the window quits. README and the in-app Instructions now say expansion runs
  only while the window is open.
- "Global Shortcuts": there are no shortcuts beyond text expansion itself.
- README said the `.deb` grants the needed permissions; it doesn't add you to
  the `input` group (by design). README version corrected to 0.5.18.

## [0.5.0] - 2026-06-23

### Security
- **Disclosed the input-group capability.** README and `SECURITY.md` now state
  plainly that enabling expansion adds your user to the `input` group, granting
  read access to every keystroke from every application, system-wide and
  permanently. Joining the group is an explicit, informed opt-in (the package
  never does it automatically), and least-privilege alternatives (dedicated
  service user, udev device scoping, X11-only) are documented.
- **Stopped leaking snippet content to logs.** Removed the `DEBUG` prints of
  trigger/content (which landed in the systemd journal); logging now goes
  through the standard `logging` module, is silent by default, and never
  includes snippet bodies.

### Fixed
- **Trigger matching no longer fires mid-word.** Expansion now requires a word
  boundary (space/tab): `addr ` expands, typing `address` does not. The buffer
  resets on Enter/navigation/editing keys so it can no longer desync from the
  real cursor and delete unintended text.
- **Injection no longer feeds back into the listener.** The evdev listener
  ignores our own virtual injector device by name, plus a short suppression
  window during/after injection, so injected characters and the simulated
  Ctrl+V are not read back or re-triggered.
- **`/dev/uinput` exists on first run.** `postinst` now `modprobe`s `uinput` and
  installs `modules-load.d/uinput.conf`, so injection works out of the box on
  distributions that don't auto-load the module.

### Changed
- **Triggers are cached in memory** and refreshed on snippet add/edit/delete/
  import, instead of querying SQLite on every keystroke.
- **Clipboard restore is content-type aware**: a binary clipboard (e.g. an
  image) is no longer decoded or clobbered during long-snippet paste.
- **Licensing normalized to GPLv3** across source headers (the `LICENSE` file
  and `pyproject` were already GPLv3; several headers incorrectly said AGPL),
  and contact normalized to chuck@nordheim.online.
- **Version reconciled to 0.5.0** (README previously said 0.4.11; tree was
  0.4.15) and the README documents the new word-boundary behaviour.
- **Repository cleanup**: removed build/signing artifacts and GPG key-generation
  batch files from version control and ignored them going forward; removed stray
  `patch_*`/`verify_*`/`test_*` dev scripts.
- **Added a pytest suite** for trigger matching and the shift/caps key map.

---

## [0.4.11] - [0.4.15] - 2026-03-23

### Fixed
- **Wayland Dropped Characters:** Fixed dropped character issues on Wayland by explicitly waiting for the physical key release state before executing expansion keystrokes.

---

## [0.4.3] - [0.4.10] - 2026-02-21

### Added
- **Packaging Dependencies:** Added `hicolor-icon-theme` as a package dependency to resolve missing icons.
- **Aesthetic adjustments:** Updated application launcher icons.

---

## [0.4.0] - [0.4.2] - 2026-02-08

### Added
- **Wayland Expansion Support:** Added support for Wayland text expansion via `uinput` nodes integration.
- **Debian compilation structure:** Built native Debian packaging setups and updated application icons to material style.

---

## [0.3.5] - [0.3.6] - 2026-02-02

### Added
- **Theme Persistence:** Added manual theme switcher (System / Light / Dark) in the header bar and persisted settings.
- **Dynamic Version lookup:** About panel retrieves installed version dynamically.

---

## [0.3.3] - [0.3.4] - 2026-02-01

### Added
- **About dialog panel:** Added local "About Rheolwyr" dialog showing credits and license info.
- **Icon updates:** Corrected package PNG icon files and desktop integration configurations.

---

## [0.3.1] - [0.3.2] - 2026-02-01

### Changed
- **Native Clipboard integrations:** Migrated clipboard handlers from the external `pyclip` library (absent in Debian pools) to native `wl-clipboard` / `xclip` binaries.

---

## [0.3.0] - 2026-02-01

### Changed
- **File System restructurings:** Restructured source files into the unified `rheolwyr` module.
- **XDG Compliance:** Relocated local database cache `snippets.db` into the user's `XDG_DATA_HOME/rheolwyr/` folder.

---

## [0.1.0] - [0.2.0] - 2026-02-01

### Added
- **Initial Release:** Native background text expander utility using `pynput` and `evdev` to intercept triggers and execute keystroke simulation.
