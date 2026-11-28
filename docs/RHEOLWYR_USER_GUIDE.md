# Rheolwyr — Text Expander & Hardening Manual

Welcome to **Rheolwyr** (Welsh for "Manager," pronounced *Hre-aw-lur*). Rheolwyr is a native, high-performance text expansion and snippet utility designed specifically for GNOME and Cosmic desktop environments on Linux.

Built on the core principles of privacy and control, Rheolwyr keeps your snippets localized, secure, and entirely within your domain.

---

## 🔒 1. Privacy & Telemetry Disclosures

*   **Zero Telemetry:** Snippets never leave your computer. We do not log keystrokes to the cloud or track your writing habits.
*   **Log Privacy:** Snippet bodies are never leaked into the systemd journal or logs. Logging is silent by default.
*   **Local Caching:** All snippets are stored securely in a local SQLite database at `~/.local/share/rheolwyr/snippets.db` (respecting `XDG_DATA_HOME`).
*   **Independent Clipboard:** Clipboard handling is executed locally using native system binaries (`wl-clipboard` / `xclip`), completely bypassing external library dependencies.

---

## 🚀 2. Core Capabilities & Expansion Modes

Rheolwyr intercepts abbreviation triggers and seamlessly replaces them with configured text snippets.

### Hybrid Trigger Matching
- **Symbol Triggers:** Triggers starting with a symbol (e.g. `;sig`) expand immediately as soon as you finish typing them. If one symbol trigger is the prefix of another (e.g. `;s` and `;sig`), Rheolwyr waits and expands at the first key that rules the longer one out (keeping that key).
- **Word Triggers:** Triggers starting with a letter or number (e.g. `addr`) expand only when typed as a whole word followed by **Space**. Typing a longer word like `address` will never trigger `addr`. The trailing space is preserved.
- **Tab Protection:** Tab does not complete triggers and resets the match buffer, preventing misdirected backspaces when navigating between form fields.
- **Window Requirement:** Rheolwyr expands snippets only while its window is open (minimized is fine). Closing the window exits the application.

### Expansion Modes

Rheolwyr dynamically adjusts its insertion mechanism based on the size of the replacement string to ensure optimal performance and sandboxing compatibility:

| Expansion Mode | Trigger Threshold | Operation | Compatibility |
| :--- | :--- | :--- | :--- |
| **Keystroke Simulation** | Snippets < 50 characters | Simulates typing each individual letter. | Highly compatible; works inside secure Wayland sandboxes and strict terminal grids. |
| **Clipboard Injection** | Snippets 50+ characters | Copies text to clipboard, fires `Ctrl+V` paste commands, and safely restores previous clipboard history (including binary content like images). | Designed for long paragraphs and code block boilerplates. |

---

## ⚙️ 3. Wayland & Cosmic Configuration (CRITICAL)

To capture keystrokes and inject text on modern Wayland desktop sessions, your user account must have permissions to access Linux `uinput` nodes.

### Setup Instructions
1.  **Add User to Input Groups:**
    ```bash
    sudo usermod -aG input,uinput $USER
    ```
    > [!WARNING]
    > **Security Disclosure:** Adding your user to the `input` group grants read access to every keystroke from every application system-wide. This is an explicit opt-in. For higher security, consider least-privilege alternatives (e.g., a dedicated service user, scoping udev device rules, or running X11-only).
2.  **Apply Group Permissions:**
    > [!IMPORTANT]
    > **Log Out Required:** You must completely log out of your desktop session and log back in (or reboot the system) for the group membership changes to take effect.

### Dropped Character Wayland Safeguard (v0.4.11+)
Legacy Linux expanders often suffer from character dropout when typing quickly on Wayland. Rheolwyr v0.4.11+ resolves this by explicitly waiting for physical key release events before executing the expansion sequence, guaranteeing zero character dropouts.

---

## 💾 4. Installation & Verification

Rheolwyr is packaged and distributed natively as a Debian package (`.deb`).

```bash
# Verify SHA-512 checksum and GPG signature, then install via apt
sha512sum -c rheolwyr_0.5.22-1_all.deb.sha512
gpg --import chuck_pubkey.asc
gpg --verify rheolwyr_0.5.22-1_all.deb.asc rheolwyr_0.5.22-1_all.deb
sudo apt install ./rheolwyr_0.5.22-1_all.deb
```

---

## 🛠️ 5. Technical Stack & Dependencies

| Component | Library / Package | Role |
| :--- | :--- | :--- |
| **UI Framework** | PyGObject (GTK4 + Libadwaita) | Delivers GNOME/Cosmic native desktop layout aesthetics. |
| **Keystroke Tracker** | `pynput` | Listens for keyboard triggers. |
| **Key Injector** | `evdev` | Synthesizes expansion outputs via `uinput`. |
| **Clipboard (Wayland)** | `wl-clipboard` | Manages clipboard data copy/paste operations on Wayland. |
| **Clipboard (X11)** | `xclip` | Manages clipboard data copy/paste operations on X11. |

---

## 🏗️ 6. Automated Packaging & Release Pipeline

Rheolwyr compiles and signs production bundles automatically via `build_release.sh`:

```mermaid
graph TD
    StartPipeline([Start: build_release.sh]) --> Deps[1. Verify packaging deps: debhelper, dh-python, python3-all]
    Deps --> Version[2. Run scripts/increment_version.py: Update version files]
    Version --> Build[3. Compile package via dpkg-buildpackage]
    Build --> Sign[4. Sign package with GPG key: chuck@nordheim.online]
    Sign --> Stage[5. Move compiled .deb and changes files to artifacts/]
    Stage --> Checksum[6. Compute SHA512 hash values: SHA512SUMS]
    Checksum --> EndPipeline([End: Signed release ready in ./artifacts])
```

To verify the integrity and authenticity of the release package:
```bash
# Check the SHA512 checksum list
cd artifacts
sha512sum -c SHA512SUMS
```

---

## 🔄 7. Workstation Telemetry Architecture

```mermaid
graph TD
    User[1. User types snippet abbreviation e.g. ;sig] --> KeyCheck{2. Did the trigger match a database row?}
    KeyCheck -- No --> OutputNormal[Normal character output]
    KeyCheck -- Yes --> WaitRelease[3. Wait for physical key release event]
    WaitRelease --> ModeCheck{4. Replacement length < 50 chars?}
    ModeCheck -- Yes --> Typing[5. Simulate backspace keys & type snippet characters]
    ModeCheck -- No --> Clipboard[6. Copy to clipboard, paste via Ctrl+V, restore clipboard]
    Typing --> ActiveApp([Text expanded in active window])
    Clipboard --> ActiveApp
```

---
*Rheolwyr is distributed under the GNU General Public License v3.*
