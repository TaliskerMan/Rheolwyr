# Rheolwyr Security & Quality Audit Report — v0.5.22 (`0.5.22-1`)

**Date:** November 27, 2026  
**Application:** Rheolwyr (`v0.5.22` / `rheolwyr_0.5.22-1_all.deb`)  
**Tools:** Snyk CLI (`v1.1309.0`), SonarQube Cloud (`TaliskerMan_Rheolwyr`), Python `unittest`, Syft (`1.54.0`), Grype, Trivy, OSV-Scanner, ShellCheck  
**Repository:** `TaliskerMan/Rheolwyr`

---

## 1. Executive Summary

A multi-scanner security and quality audit was conducted on **Rheolwyr v0.5.22** (`0.5.22-1`) per the Nordheim Online development standards (`~/sarules`).

| Gate / Audit Layer | Tool | Result | Details |
|---|---|---|---|
| **Snyk Code (SAST)** | `snyk code test` (`taliskerman`) | ✅ PASS | `0` Snyk Code issues across Python, JavaScript ESM, and Shell |
| **SonarQube Cloud Quality Gate** | `TaliskerMan_Rheolwyr` (`main`) | ✅ PASS | Quality Gate `OK` (`0` Bugs, `0` Vulnerabilities, `0` Security Hotspots, `0` Code Smells) |
| **Unit & Trigger Matching Suite** | `python3 -m unittest discover tests` | ✅ PASS | `21 / 21` unit tests passed (`100%`) |
| **Shell & Guide Static Analysis** | `shellcheck` + `bash -n` + `node --check` | ✅ PASS | `0` warnings across `build_release.sh`, `run.sh`, `install_dev.sh`, `scripts/setup_permissions.sh`, and `docs/guide/build_guide.js` |
| **Supply Chain & Secrets (`CP-SBOM`)** | `syft`, `grype`, `osv-scanner`, `trivy` | ✅ PASS | Path-sanitized CycloneDX SBOM (`Audit/SBOM-Linux.json`); `0` vulnerabilities, `0` secrets |

---

## 2. Security Safeguards & Architecture

- **Explicit Opt-In `input` / `uinput` Privilege Model:** The Debian package installs `99-rheolwyr.rules` and `modules-load.d/uinput.conf` without ever adding users to the `input` group automatically; `README.md`, `SECURITY.md`, and the User Guide prominently disclose the system-wide keystroke capability of `input` group membership alongside least-privilege alternatives.
- **Zero Telemetry & Zero Keystroke/Snippet Logging (`CP-Logging`):** Rheolwyr contains zero network code. `~/.cache/rheolwyr/rheolwyr.log` enforces `0o700` directory and `0o600` file permissions, 5 MiB rotation, and CR/LF sanitization, and never logs keystrokes or snippet bodies.
- **Self-Injection Loop Suppression & Hybrid Matching:** `EvdevListener` ignores Rheolwyr's own virtual `uinput` device and enforces a post-injection suppression window; symbol triggers (`;sig`) expand immediately while word triggers (`addr`) expand only at a whole-word `Space` boundary and `Tab` resets the match buffer.
- **Cryptographic Packaging (`L-DEB-Packaging`, `L-Release`):** `rheolwyr_0.5.22-1_all.deb` is signed with maintainer key `Chuck Talk <chuck@nordheim.online>` (`D60BA098CDA22A20BD8BB6834E99214B22CFEE40`) in ASCII (`.asc`) and binary (`.sig`) formats, hashed with bare-filename SHA-512/SHA-256 digests, and archived in `~/NOBuilds/Rheolwyr-11-27-2026-0.5.22/`.
