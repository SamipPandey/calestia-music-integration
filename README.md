# Caelestia Music Integration

A music experience for **Arch Linux + Hyprland + Caelestia Shell**,
combining CAVA visualizers, animated lyrics, and application-aware
automation.

The project brings together a Fish-based music watcher, a Python lyrics
feeder, Quickshell/QML components, and a systemd user service. It is
intended as a guide and collection of configuration files for users who
want to recreate or adapt this setup.

> **Project status:** Personal setup being prepared for community use.
> The files have been collected, but installation has not yet been
> validated on a clean system. Treat the instructions below as a manual
> guide and review the compatibility notes before applying them.

## Features

-   **CAVA audio visualization** with a customized color gradient and
    smoothing settings.
-   **Animated lyrics overlay** implemented with Quickshell/QML.
-   **Music-player detection** through a background Fish watcher.
-   **Lyrics feeder** written in Python, using local `.lrc` files where
    available and LRCLIB as a fallback for supported playback.
-   **Caelestia dashboard integration** through additional Quickshell
    media components.
-   **Automatic startup** through a systemd user service launched from
    the Hyprland/Caelestia session.

## Preview

### Desktop

![Caelestia desktop](assets/screenshots/desktop.png)

### Animated lyrics

![Animated lyrics overlay](assets/screenshots/lyrics.png)

### Audio visualizer

![Audio visualizer](assets/screenshots/visualizer.png)

### Live demonstration

![Caelestia Music Integration demo](assets/demo.gif)

[Watch the full-quality MP4 demo](assets/demo.mp4)
## Tested environment

The original setup was assembled on:

  Component          Original environment
  ------------------ -----------------------------------------------
  Distribution       Arch Linux
  Window manager     Hyprland
  Desktop shell      Caelestia Shell
  QML shell          Quickshell (`quickshell-git`)
  Audio visualizer   CAVA
  Media control      playerctl
  Music players      Spotify, Gapless; watcher also checks G4Music
  Watcher            Fish shell
  Lyrics feeder      Python 3

Other distributions, desktop environments, and versions have not been
tested. Caelestia and Quickshell updates may change the internal QML
modules used by the dashboard integration.

## How it works

At a high level, the integration works like this:

``` text
Hyprland / Caelestia session starts
              |
              v
  start-music-watcher.sh
              |
              v
 systemd --user music-watcher.service
              |
              v
       music-watcher.fish
              |
      detects supported players
              |
              v
       desktop-music.fish
          /          \
         v            v
   CAVA panels    Quickshell lyrics
                       |
                       v
                  lrc-feeder.py
                       |
             local .lrc / LRCLIB
```

The watcher checks for supported music applications and invokes the
desktop integration when a player is present. The desktop script manages
the visualizer and lyrics presentation. The lyrics QML component
receives line updates from the Python feeder.

The exact behavior depends on the scripts and the installed
Caelestia/Quickshell version.

## Repository layout

``` text
.
├── README.md
├── LICENSE
├── .gitignore
├── assets/
│   └── screenshots/
├── config/
│   ├── cava/
│   │   └── config
│   ├── caelestia/
│   │   └── scripts/
│   │       └── lyrics-kinetic.qml
│   └── quickshell/
│       └── caelestia/
│           └── modules/
│               ├── background/
│               │   └── Visualiser.qml
│               └── dashboard/
│                   └── media/
│                       ├── CoverVisualiser.qml
│                       ├── LyricList.qml
│                       ├── LyricsAndSelector.qml
│                       └── LyricsInfo.qml
├── scripts/
│   ├── desktop-music.fish
│   ├── lrc-feeder.py
│   ├── music-watcher.fish
│   └── start-music-watcher.sh
└── systemd/
    └── music-watcher.service
```

## Requirements

Install the core Arch packages:

``` bash
sudo pacman -S cava fish python playerctl
```

You will also need:

-   **Caelestia Shell** and **Quickshell**, installed and working in
    your Hyprland session.
-   **Kitty**, if you want to use the terminal-based CAVA panels
    launched by the desktop script.
-   At least one supported music player. Spotify, Gapless, and G4Music
    are checked by the watcher.
-   A working audio session and audio server supported by CAVA.

The original machine uses `quickshell-git`, `caelestia-shell`, Spotify,
and Gapless. Install Caelestia, Quickshell, and music players using
their respective project instructions. Package names and installation
sources can change; check the upstream documentation for current
instructions.

## Installation

### 1. Back up your existing configuration

Do not overwrite an existing Caelestia or Quickshell setup without a
backup.

``` bash
backup="$HOME/.config/music-integration-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup"
cp -a "$HOME/.config/cava" "$backup/" 2>/dev/null || true
cp -a "$HOME/.config/caelestia/scripts" "$backup/caelestia-scripts" 2>/dev/null || true
cp -a "$HOME/.config/systemd/user/music-watcher.service" "$backup/" 2>/dev/null || true
cp -a "$HOME/.config/quickshell/caelestia" "$backup/quickshell-caelestia" 2>/dev/null || true
printf 'Backup saved to: %s\n' "$backup"
```

### 2. Copy the scripts and service

Run these commands from the cloned repository root:

``` bash
mkdir -p "$HOME/.config/caelestia/scripts"
mkdir -p "$HOME/.config/cava"
mkdir -p "$HOME/.config/systemd/user"

install -m 755 scripts/desktop-music.fish "$HOME/.config/caelestia/scripts/"
install -m 755 scripts/lrc-feeder.py "$HOME/.config/caelestia/scripts/"
install -m 755 scripts/music-watcher.fish "$HOME/.config/caelestia/scripts/"
install -m 755 scripts/start-music-watcher.sh "$HOME/.config/caelestia/scripts/"
install -m 644 config/caelestia/scripts/lyrics-kinetic.qml "$HOME/.config/caelestia/scripts/"
install -m 644 config/cava/config "$HOME/.config/cava/config"
install -m 644 systemd/music-watcher.service "$HOME/.config/systemd/user/music-watcher.service"
```

The service uses `%h` so systemd resolves the home directory of the
current user. The QML lyrics process also uses `$HOME`, rather than a
machine-specific absolute home path.

### 3. Install the Quickshell components

The files under `config/quickshell/` extend Caelestia's existing
Quickshell configuration. They are **not a complete replacement for the
Caelestia shell**.

Review the files and their imports before installing. Back up the
corresponding existing files first. Then copy the supplied modules while
preserving the directory structure:

``` bash
mkdir -p "$HOME/.config/quickshell/caelestia/modules/background"
mkdir -p "$HOME/.config/quickshell/caelestia/modules/dashboard/media"

install -m 644 config/quickshell/caelestia/modules/background/Visualiser.qml \
  "$HOME/.config/quickshell/caelestia/modules/background/"

for file in config/quickshell/caelestia/modules/dashboard/media/*.qml; do
  install -m 644 "$file" "$HOME/.config/quickshell/caelestia/modules/dashboard/media/"
done
```

These dashboard modules may depend on the Caelestia version and on other
modules already present in your configuration. If your Caelestia
installation has changed its module layout, do not blindly overwrite
files; compare and merge the changes.

### 4. Enable the user service

``` bash
systemctl --user daemon-reload
systemctl --user enable music-watcher.service
```

The service is started by the session launcher in the next step. You can
test it manually with:

``` bash
systemctl --user start music-watcher.service
systemctl --user status music-watcher.service
```

### 5. Configure automatic startup

The original setup launches `start-music-watcher.sh` when the graphical
session starts. There are two possible places to add this. **Choose only
one**; configuring both can restart the same service twice.

#### Option A: Caelestia `hypr-user.lua` hook

If your Caelestia setup uses `~/.config/caelestia/hypr-user.lua`, add
the equivalent startup hook using the API supported by your installed
Caelestia version:

``` lua
hl.on("hyprland.start", function()
    hl.exec_cmd("bash " .. os.getenv("HOME") .. "/.config/caelestia/scripts/start-music-watcher.sh")
end)
```

Check the existing file and its API before adding this. Do not add a
second copy if the hook is already present.

#### Option B: Hyprland `hyprland.conf`

Alternatively, add this to your Hyprland configuration:

``` ini
exec-once = bash $HOME/.config/caelestia/scripts/start-music-watcher.sh
```

Use this option instead of the Caelestia hook, not alongside it.

### 6. Restart and test

Log out and back into Hyprland, or run the launcher manually:

``` bash
bash "$HOME/.config/caelestia/scripts/start-music-watcher.sh"
```

Check the service and its logs:

``` bash
systemctl --user status music-watcher.service
journalctl --user -u music-watcher.service -f
```

## Configuration and customization

### CAVA

The CAVA configuration is installed at:

``` text
~/.config/cava/config
```

It includes the audio input method, framerate, stereo output style,
color gradient, smoothing, gravity, and equalizer values. Edit this file
to customize the terminal visualizer.

### Lyrics

The animated lyrics QML component is installed at:

``` text
~/.config/caelestia/scripts/lyrics-kinetic.qml
```

The Python feeder is installed at:

``` text
~/.config/caelestia/scripts/lrc-feeder.py
```

The feeder can use local `.lrc` files and, for supported playback,
LRCLIB as a fallback. Network availability and LRCLIB matching affect
whether online lyrics can be found.

### Watcher and desktop behavior

-   `music-watcher.fish` checks for supported music applications.
-   `start-music-watcher.sh` prepares the graphical-session environment
    and restarts the user service.
-   `desktop-music.fish` manages the visualizer and lyrics presentation.

Review these scripts before changing player detection, process handling,
or window placement.

## Troubleshooting

### The watcher service does not start

``` bash
systemctl --user status music-watcher.service
journalctl --user -u music-watcher.service -b
```

Confirm Fish is installed and that the service file is present at
`~/.config/systemd/user/music-watcher.service`. After editing the
service file, run `systemctl --user daemon-reload`.

### The visualizer does not show audio

-   Confirm CAVA works on its own.
-   Check the audio input method in `~/.config/cava/config`.
-   Confirm your audio server/session is running.
-   Check whether Kitty is installed if the desktop script launches
    terminal panels.

### Lyrics do not appear

-   Confirm the music player is detected by the watcher.
-   Check that `lrc-feeder.py` exists at the path referenced by the QML
    component.
-   Check that the QML process command is valid.
-   Check for local `.lrc` files and network access if using LRCLIB
    fallback.
-   Inspect Quickshell logs for QML or import errors.

### Dashboard components fail to load

Caelestia's internal QML modules can change between versions. Compare
the supplied modules with your installed Caelestia configuration and
check missing imports or renamed components. Restore your backup if the
shell stops loading correctly.

## Uninstallation

Stop and disable the service:

``` bash
systemctl --user disable --now music-watcher.service
```

Remove the installed files:

``` bash
rm -f "$HOME/.config/systemd/user/music-watcher.service"
rm -f "$HOME/.config/caelestia/scripts/desktop-music.fish"
rm -f "$HOME/.config/caelestia/scripts/lrc-feeder.py"
rm -f "$HOME/.config/caelestia/scripts/music-watcher.fish"
rm -f "$HOME/.config/caelestia/scripts/start-music-watcher.sh"
rm -f "$HOME/.config/caelestia/scripts/lyrics-kinetic.qml"
```

If you installed the CAVA configuration and Quickshell modules
specifically for this project, remove or restore those files too. **Do
not remove the entire Caelestia or Quickshell configuration
directories.**

Remove the autostart hook you added (either the Caelestia hook or the
Hyprland `exec-once` line), then reload systemd:

``` bash
systemctl --user daemon-reload
```

Restore any files you backed up if you want your previous configuration
back.

## Credits

This setup builds on the work of:

-   [Caelestia Shell](https://github.com/caelestia-dots/caelestia)
-   [Quickshell](https://quickshell.org/)
-   [CAVA](https://github.com/karlstav/cava)
-   [Hyprland](https://hypr.land/)
-   [LRCLIB](https://lrclib.net/)

All upstream projects retain their own licenses and trademarks. This
repository's license applies only to original material in this
repository, not to third-party projects or code copied from them.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

The MIT License applies to original material in this repository. Third-party projects, libraries, and any redistributed upstream code retain their respective licenses and attribution requirements.
