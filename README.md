# claude-linux-profiles

Run **several Claude Desktop accounts at the same time** on Linux, each in its
own window with its own login. You pick them from a small profile picker or
straight from the app menu.

> **Inspired by [claude-windows-profiles](https://github.com/ansshkki/claude-windows-profiles)
> by Anas ([@ansshkki](https://github.com/ansshkki)).** This project brings
> the same idea to Linux. See [Inspiration](#inspiration).

![The Claude Profiles window](docs/manager-window.png)

---

## Contents

- [Why use it](#why-use-it)
- [How it works](#how-it-works)
- [Install](#install)
  - [Ubuntu / Debian (tested)](#ubuntu--debian-tested)
  - [Fedora](#fedora)
  - [Arch Linux / Manjaro](#arch-linux--manjaro)
  - [openSUSE](#opensuse)
  - [Other Linux (AppImage, custom install)](#other-linux-appimage-custom-install)
  - [Windows](#windows)
  - [macOS](#macos)
- [First use: add a second account](#first-use-add-a-second-account)
- [The profile picker](#the-profile-picker)
- [Command line](#command-line)
- [Claude Code settings per profile](#claude-code-settings-per-profile)
- [Configuration](#configuration)
- [Notes and limits](#notes-and-limits)
- [Uninstall](#uninstall)
- [Inspiration](#inspiration)

---

## Why use it

Claude Desktop signs in to **one account at a time**. Switching between a work
and a personal account normally means signing out and back in, and you can't
have both open together.

With claude-linux-profiles you get:

| Benefit | What it means |
|---|---|
| **Accounts side by side** | Work, personal, a client: each runs in its own window, all at once |
| **Separate logins** | Every profile keeps its own sign-in, chats, settings and connectors. Nothing mixes |
| **One click to open** | Each profile gets its own **Claude (Name)** entry in the app menu, which you can pin to the dock |
| **See what's running** | The picker shows running profiles in green |
| **Safe by default** | Removing a profile keeps its data folder. Deleting the data only moves it to the Trash |
| **Claude Code too** | Optionally gives each profile its own Claude Code settings and history, in the app and in the terminal |
| **No root, no daemons** | Installs into your home folder. One Python file, with no background service |

---

## How it works

Claude Desktop is built on Electron. Electron keeps **everything** for one
account (login, cookies, settings, cache) in a single *user data folder*:

```
~/.config/Claude          ← the default folder, used when you open Claude normally
```

Electron lets an app be started with a different folder:

```bash
claude-desktop --user-data-dir=$HOME/.config/Claude-Work
```

That starts a **second, independent copy** of Claude with an empty folder, so
it asks you to sign in. The login is saved in that folder and stays separate
from the default one. Each folder also gets its own single-instance lock, so
both copies can run at the same time.

claude-linux-profiles automates this:

```
 App menu: "Claude (Work)"  ─┐
 Profile picker: Launch     ─┼─▶  claude-profiles launch Work
 Terminal                   ─┘          │
                                        ▼
                     reads ~/.config/claude-profiles/profiles.json
                                "Work" → ~/.config/Claude-Work
                                        │
                                        ▼
                  claude-desktop --user-data-dir=~/.config/Claude-Work
```

- **profiles.json** maps each profile name to its data folder.
- **The picker** (GTK) and the **CLI** both read and edit that file.
- **Menu entries** (`.desktop` files in `~/.local/share/applications`) call
  `claude-profiles launch <name>`, so a renamed profile never breaks a shortcut.
- **Running detection** reads the `--user-data-dir` of each running
  `claude-desktop` process from `/proc`.

---

## Install

You need three things:

| Requirement | Why |
|---|---|
| **Claude Desktop** for Linux | The app this tool launches |
| **Python 3.8+** | The tool is one Python script |
| **GTK 3 Python bindings** | Only for the picker window; the command line works without them |

Then, on every Linux distro:

```bash
git clone https://github.com/AbdulrahmanAlkhawwam/claude-linux-profiles.git
cd claude-linux-profiles
./install.sh
```

The installer doesn't need `sudo`. It:

1. Copies `claude-profiles` to `~/.local/share/claude-profiles/` and links it
   as `~/.local/bin/claude-profiles`
2. Finds any `.desktop` launchers you made yourself that run
   `claude-desktop --user-data-dir=…`, imports them as profiles, backs them up
   and points them at the new launcher
3. Adds a **Claude (Name)** menu entry for every profile, plus **Claude Profiles**
   for the picker

Running `./install.sh` again is safe: it merges with your existing profiles.

**Installer options:**

```bash
./install.sh --add Personal --add Work           # create profiles while installing
./install.sh --add "Client=~/claude-data/client" # choose the data folder yourself
./install.sh --no-convert                        # don't touch existing .desktop files
```

The per-distro sections below cover only the prerequisites.

### Ubuntu / Debian (tested)

Tested on **Ubuntu 26.04** (GNOME, Wayland). Ubuntu 22.04 and newer should
work the same way.

1. Install Claude Desktop from the official `.deb` (package `claude-desktop`).
2. GTK bindings are already installed on Ubuntu Desktop. If not:

   ```bash
   sudo apt install python3 python3-gi gir1.2-gtk-3.0
   ```

3. Run `./install.sh`.
4. **Log out and back in once** so that `~/.local/bin` is on your `PATH`.
   Ubuntu's `~/.profile` only adds it at login. The menu entries work right
   away without this.

### Fedora

```bash
sudo dnf install python3 python3-gobject gtk3
./install.sh
```

If Claude Desktop is not installed as `claude-desktop` on your `PATH`, see
[Other Linux](#other-linux-appimage-custom-install).

### Arch Linux / Manjaro

```bash
sudo pacman -S python python-gobject gtk3
./install.sh
```

### openSUSE

```bash
sudo zypper install python3 python3-gobject python3-gobject-Gdk typelib-1_0-Gtk-3_0
./install.sh
```

### Other Linux (AppImage, custom install)

The launcher looks for Claude Desktop in this order:

1. the `CLAUDE_DESKTOP_BIN` environment variable
2. `claude-desktop` on your `PATH`
3. `/usr/lib/claude-desktop/claude-desktop`, `/usr/bin/claude-desktop`,
   `/opt/Claude/claude-desktop`

For an AppImage or another location, link it under the expected name:

```bash
ln -s /path/to/Claude.AppImage ~/.local/bin/claude-desktop
```

Or set `CLAUDE_DESKTOP_BIN=/path/to/claude-desktop` in `~/.profile`. Check the
result with:

```bash
claude-profiles doctor
```

> Only Ubuntu has been tested. Other distros should work the same way, since
> the tool only needs Python, GTK 3 and a `claude-desktop` executable. If one
> doesn't, please open an issue with the output of `claude-profiles doctor`.

### Windows

This repo is Linux-only. On Windows, use the project this one is based on:
**[claude-windows-profiles](https://github.com/ansshkki/claude-windows-profiles)**.
It works the same way (one `--user-data-dir` per profile) and has its own
picker window.

### macOS

macOS is not supported by this tool. The same Electron mechanism exists there,
so you can start a second instance by hand. This is untested:

```bash
open -n -a Claude --args --user-data-dir="$HOME/Library/Application Support/Claude-Work"
```

`-n` opens a new instance even when Claude is already running.

---

## First use: add a second account

1. Open **Claude Profiles** from Activities (or run `claude-profiles`).
2. Click **New…**, type a name such as `Work`, and keep the suggested folder
   `~/.config/Claude-Work`.
   - Tick **Separate Claude Code settings** if you also use the Code tab with
     this account.
3. Click **Create**, select the new row and click **Launch**.
4. A second Claude window opens with a sign-in screen. Sign in with the other
   account.

From now on, open it with **Claude (Work)** in the app menu. Your original
account is the **Default (built-in)** row, which is the same Claude you open
normally.

> **If sign-in gets stuck after the browser step:** the browser returns the
> sign-in to the app through a `claude://` link, which usually goes to the
> Claude window that is already open. Quit the other Claude windows, finish
> signing in, then reopen them from the picker.

---

## The profile picker

| Action | How |
|---|---|
| Launch a profile | Double-click, Enter, or **Launch**. The picker then closes |
| Add a profile | **New…**: name it, then keep or change the suggested folder |
| Rename a profile | **Rename** or **F2**. Menu entries follow; the login is not affected |
| Remove a profile | **Delete**. The data folder is kept, unless you also choose to move it to the Trash |
| Inspect a profile | **Open folder** |
| Re-check what's running | **Refresh** or **F5** (it also re-checks every 3 seconds) |
| Close | **Esc** |

The **Default (built-in)** row (`~/.config/Claude`) can be launched, but not
renamed or deleted.

---

## Command line

```text
claude-profiles                  open the picker
claude-profiles launch Work      start a profile (claude:// links can follow)
claude-profiles list             profiles, folders, and which are running
claude-profiles add Work [DIR]   add a profile (--code: own Claude Code settings too)
claude-profiles rename Work Job  rename (the data folder is not touched)
claude-profiles remove Job       unregister (the data folder is kept)
claude-profiles code Work        run the Claude Code CLI as that profile
claude-profiles doctor           show what was detected
```

---

## Claude Code settings per profile

The Code tab in Claude Desktop and the `claude` CLI keep their settings and
session history in `~/.claude`, and **every desktop profile shares that folder
by default**.

To keep them apart, give a profile its own folder: tick **Separate Claude Code
settings** in **New…**, or run `claude-profiles add Work --code`. The launcher
then starts that profile with `CLAUDE_CONFIG_DIR=~/.claude-work`.

The same folder works in a terminal:

```bash
claude-profiles code Work
```

This runs `claude` with that profile's `CLAUDE_CONFIG_DIR`. The first time, run
`/login` in it to sign in.

---

## Configuration

`~/.config/claude-profiles/profiles.json`:

```json
{
  "Personal": "~/.config/Claude-Personal",
  "Work": {
    "data_dir": "~/.config/Claude-Work",
    "claude_config_dir": "~/.claude-work"
  },
  "Client": "/mnt/data/claude/client"
}
```

- A plain string is the data folder. An object can also set `claude_config_dir`.
- `~` and `$VARS` are expanded at launch, and missing folders are created.
- You can edit this file by hand. The picker does the same thing and also keeps
  the menu entries up to date.

To make a launcher yourself:

```ini
[Desktop Entry]
Type=Application
Name=Claude (Work)
Exec=/home/you/.local/bin/claude-profiles launch Work %U
Icon=claude-desktop
```

---

## Notes and limits

- **Dock grouping.** All instances report the same app ID
  (`com.anthropic.Claude`), so the dock groups every Claude window under one
  icon. Use the window contents or the picker's green status to tell them apart.
- **`claude://` links** go to whichever instance the system picks, which is
  usually the default profile.
- **Desktop icons.** Menu entries go in the app grid. For a desktop icon, copy
  an entry from `~/.local/share/applications` to `~/Desktop`, then right-click
  it and choose **Allow Launching**.
- **Logs:** `~/.local/state/claude-profiles/claude-profiles.log`.
- **Disk space.** Every profile is a full Claude data folder, usually a few
  hundred MB once it has been used.

---

## Uninstall

```bash
./uninstall.sh                 # keep profiles.json
./uninstall.sh --purge-config  # delete profiles.json too
```

This restores any launchers the installer converted, removes the menu entries
it created and removes the installed script. **Your profile data folders (and
their logins) are never deleted.** Remove them yourself if you no longer want
them.

---

## Files

| File | Purpose |
|---|---|
| `claude-profiles` | The launcher, the CLI and the GTK picker, all in one Python file |
| `install.sh` | Installs for the current user and runs the first-time setup |
| `uninstall.sh` | Undoes the install; keeps data folders |
| `docs/manager-window.png` | Screenshot of the picker |

## Inspiration

This project is inspired by
**[claude-windows-profiles](https://github.com/ansshkki/claude-windows-profiles)**
by **Anas** ([@ansshkki](https://github.com/ansshkki)). The idea of one data
folder per account, the profile picker window, and its Launch / New / Rename /
Delete / Open folder / Refresh workflow all come from that project.
claude-linux-profiles rebuilds them for Linux with Python, GTK and `.desktop`
menu entries.

If you're on Windows, use Anas's project, and give it a ⭐ if it helps you.

## License

MIT, see [LICENSE](LICENSE).
