#!/usr/bin/env fish
sleep 2
set -l active 0
while true
  if playerctl -l 2>/dev/null | grep -qiE "spotify|gapless|g4music"
    if test $active -eq 0
      ~/.config/caelestia/scripts/desktop-music.fish --start
      set active 1
    end
  else
    if test $active -eq 1
      ~/.config/caelestia/scripts/desktop-music.fish --stop
      set active 0
    end
  end
  sleep 2
end
