#!/usr/bin/bash
echo "HYPRLAND_EXEC_ONCE_TRIGGERED $(date)" >> "$HOME/.cache/hypr-startup-test.log"
exec >> "$HOME/.cache/start-music-watcher.log" 2>&1
echo "=== STARTUP SCRIPT: $(date) ==="
set -x
dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE XDG_SESSION_TYPE XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS
echo "DBUS update exit code: $?"
systemctl --user set-environment "QT_QPA_PLATFORM=wayland;xcb" QT_WAYLAND_DISABLE_WINDOWDECORATION=1 QT_AUTO_SCREEN_SCALE_FACTOR=1
echo "Environment setup exit code: $?"
systemctl --user show-environment | grep "^QT_"
systemctl --user restart music-watcher.service
echo "Watcher restart exit code: $?"
echo "=== SCRIPT FINISHED ==="
