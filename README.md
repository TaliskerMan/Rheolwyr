# <img src="data/rheolwyr.png" width="48" height="48" align="center" alt="Rheolwyr Icon"> Rheolwyr

Linux text expander.
Version 0.5.22
Rheolwyr ("Manager" in Welsh), pronounced "Hre-aw-lur", is a Linux-native text snippet manager designed for Pop!_OS Cosmic and GNOME on Wayland.

<p align="center">
  <a href="https://sonarcloud.io/summary/new_code?id=TaliskerMan_Rheolwyr"><img src="https://sonarcloud.io/api/project_badges/measure?project=TaliskerMan_Rheolwyr&metric=alert_status" alt="Quality Gate Status"></a>
  <a href="https://sonarcloud.io/summary/new_code?id=TaliskerMan_Rheolwyr"><img src="https://sonarcloud.io/api/project_badges/measure?project=TaliskerMan_Rheolwyr&metric=security_rating" alt="Security Rating"></a>
  <a href="https://sonarcloud.io/summary/new_code?id=TaliskerMan_Rheolwyr"><img src="https://sonarcloud.io/api/project_badges/measure?project=TaliskerMan_Rheolwyr&metric=reliability_rating" alt="Reliability Rating"></a>
  <a href="https://sonarcloud.io/summary/new_code?id=TaliskerMan_Rheolwyr"><img src="https://sonarcloud.io/api/project_badges/measure?project=TaliskerMan_Rheolwyr&metric=sqale_rating" alt="Maintainability Rating"></a>
</p>

> **Security notice:** Rheolwyr reads your keystrokes globally to detect
> triggers. On Wayland this requires adding your user to the `input` group,
> which grants that account the ability to read **every keystroke from every
> application**, system-wide and permanently. Rheolwyr does not record or log
> keystrokes, but the group membership is a lasting privilege grant. Please read
> [SECURITY.md](SECURITY.md) — including the least-privilege alternatives —
> before enabling expansion.

**When triggers expand:**

- Triggers that start with a **symbol**, such as `;sig`, expand as soon as you
  finish typing them.
- Triggers that start with a **letter or number**, such as `addr`, expand only
  when typed as a whole word followed by **Space**. Typing `address` never fires
  `addr`. (Tab doesn't complete a trigger, because in forms it moves to another
  field.)
- If one symbol trigger is the start of another (`;s` and `;sig`), typing
  `;sig` expands `;sig`; `;s` expands at the first key that isn't part of
  `;sig`, and that key is kept.

## Features

- **Text Expansion**: Expands your triggers into snippets in almost any application.
- **Split-View Editor**: Manage and edit snippets easily.
- **Import/Export**: Back up and restore snippets as JSON.
- **Theme persistence**: Remembers your preferred theme.
- **Wayland & X11 Support**: Works on GNOME and Pop!_OS COSMIC, on Wayland or X11.

Rheolwyr expands snippets **only while its window is open** (minimized is
fine). Closing the window quits it. There is no system-tray or background mode:
for an app that reads your keystrokes, an open window is a clear sign that it is
running.

## Screenshots

### Main Interface
![Main Interface](docs/images/main_interface.png) 
![Main Interface Dark](docs/images/main_interface_dark.png)
![About](docs/images/about.png)
![License](docs/images/license.png)

## Installation

The recommended way to install Rheolwyr is via the native `.deb` package provided in the GitHub Releases. It installs Rheolwyr system-wide with the udev rule and kernel module it needs for typing on Wayland. It does **not** add you to the `input` group; that stays your choice (see *Enabling Text Expansion* below).

1. Download `rheolwyr_0.5.22-1_all.deb`, `rheolwyr_0.5.22-1_all.deb.sha512`, `rheolwyr_0.5.22-1_all.deb.asc`, and `chuck_pubkey.asc` from the [Releases page](https://github.com/TaliskerMan/Rheolwyr/releases/latest).
2. Verify the SHA-512 checksum and GPG detached signature, then install via `apt` (automatically resolving required dependencies):
   ```bash
   sha512sum -c rheolwyr_0.5.22-1_all.deb.sha512
   gpg --import chuck_pubkey.asc
   gpg --verify rheolwyr_0.5.22-1_all.deb.asc rheolwyr_0.5.22-1_all.deb
   sudo apt install ./rheolwyr_0.5.22-1_all.deb
   ```

### Building from Source (Development)

1. Install system dependencies:

   ```bash
   sudo apt install libcairo2-dev libgirepository1.0-dev pkg-config python3-dev xclip wl-clipboard
   ```

2. Install python dependencies:

   ```bash
   pip install -r requirements.txt
   ```

3. Run the application:

   ```bash
   python -m rheolwyr.main
   ```

## Tech Stack

- Python 3
- GTK4 + Libadwaita
- SQLite

## Packaging

### Debian / Ubuntu

Build using `dpkg-buildpackage` (signing enabled by default):

```bash
dpkg-buildpackage
```

## Setup & Troubleshooting

### Enabling Text Expansion (Wayland/Input)

For text expansion to work, especially on Wayland, your user needs permission to monitor input devices and inject keys. The package installs a udev rule for `uinput`, but you must manually add your user to the required groups.

1.  **Add your user to the `input` and `uinput` groups**:

    ```bash
    sudo usermod -aG input,uinput $USER
    ```

2.  **Log out and log back in**:
    Group changes **will not take effect** until you log out of your desktop session and log back in (or reboot).

### Common Issues

-   **"Snippet not expanding"**:
    -   Verify you are in the groups: run `groups` and look for `input` and `uinput`.
    -   Ensure Rheolwyr's window is open (minimized is fine); closing it quits Rheolwyr.
    -   Letter triggers such as `brb` need a **Space** after them.

### Local Files & Privacy

- **Snippets database:** `~/.local/share/rheolwyr/snippets.db` (unencrypted SQLite — never store passwords or secrets in a text expander)
- **Settings:** `~/.config/rheolwyr/config.json`
- **Diagnostic log:** `~/.cache/rheolwyr/rheolwyr.log` (`0600` owner-only permissions, 5 MiB automatic rotation, CR/LF-sanitized; never logs keystrokes or snippet bodies)

## Author & License

Copyright © 2026 Chuck Talk (`chuck@nordheim.online`), [Nordheim Online, LLC](https://nordheim.online).  
Distributed under the **GNU General Public License v3.0 (GPL-3.0)** — see [LICENSE](LICENSE).
