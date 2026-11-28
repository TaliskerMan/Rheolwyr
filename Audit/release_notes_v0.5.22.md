# Rheolwyr v0.5.22 Official Linux Release

**Rheolwyr** ("Manager" in Welsh, pronounced *"Hre-aw-lur"*) is a privacy-first, zero-telemetry Linux text snippet and trigger expansion utility designed for **GNOME** and **Pop!_OS COSMIC** desktops on **Wayland** and **X11**.

## What's Changed Since v0.5.20 (`v0.5.21` – `v0.5.22`)
- **Wayland `EvdevListener` Key-Mapping Fix (`src/rheolwyr/evdev_listener.py`):** Fixed a missing `apply_shift_caps` import from `rheolwyr.matching` that could raise `NameError` during Wayland character key mapping, backed by expanded unit tests (`21 / 21` passing).
- **SonarQube Cloud & Snyk Full Remediation (`TaliskerMan_Rheolwyr`):** Resolved all 17 SonarQube Cloud findings across Python, ES module JavaScript (`docs/guide/build_guide.js` `REPO_ROOT` path containment & linear-time $O(n)$ parsers), shell scripts (`build_release.sh`, `run.sh`), and pinned `requirements.txt` — achieving **Quality Gate `OK` (`0` Bugs, `0` Vulnerabilities, `0` Code Smells)** and **`0` Snyk Code & Open Source issues**.
- **Owner-Only Rotated Diagnostic Logging (`CP-Logging`):** Configured `~/.cache/rheolwyr/rheolwyr.log` with `0600` owner-only permissions, 5 MiB rotation, and CR/LF log-injection sanitization (never logging keystrokes or snippet text).
- **Bare-Filename Checksum & Packaging Hardening:** Updated `build_release.sh` so `rheolwyr_0.5.22-1_all.deb.sha512` and `.sha256` record bare filenames (allowing `sha512sum -c` to succeed directly in user download directories), added `.deb.sha512.asc` detached GPG signing, and regenerated `Rheolwyr_User_Guide.pdf` (`v0.5.22`).

## Package Integrity & Verification

| Asset | Description |
|---|---|
| `rheolwyr_0.5.22-1_all.deb` | Debian/Ubuntu architecture-independent (`all`) desktop package |
| `rheolwyr_0.5.22-1_all.deb.asc` | GPG ASCII-armored detached signature |
| `rheolwyr_0.5.22-1_all.deb.sig` | GPG binary detached signature |
| `rheolwyr_0.5.22-1_all.deb.sha512` | SHA-512 package checksum |
| `rheolwyr_0.5.22-1_all.deb.sha512.asc` | GPG detached signature on SHA-512 checksum |
| `rheolwyr_0.5.22-1_all.deb.sha256` | SHA-256 package checksum |
| `pubkey.asc` / `chuck_pubkey.asc` | Maintainer GPG public key (`Chuck Talk <chuck@nordheim.online>`) |
| `rheolwyr_source.tar.gz` | Corresponding GPL-3.0 source archive |
| `SBOM-Linux.json` / `sbom.json` | CycloneDX Software Bill of Materials (SBOM) |
| `security_report.md` | Multi-scanner security and quality audit report |
| `Rheolwyr_User_Guide.pdf` | Official User Guide & manual (`v0.5.22`) |
| `SHA512SUMS` / `SHA256SUMS` | Combined release asset checksum manifests |

### Verification & Installation

```bash
# Verify SHA-512 checksum
sha512sum -c rheolwyr_0.5.22-1_all.deb.sha512

# Import Chuck Talk's release signing key and verify GPG detached signature
gpg --import chuck_pubkey.asc
gpg --verify rheolwyr_0.5.22-1_all.deb.asc rheolwyr_0.5.22-1_all.deb

# Install
sudo apt install ./rheolwyr_0.5.22-1_all.deb
```
