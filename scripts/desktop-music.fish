#!/usr/bin/env fish
set -l running 0
if pgrep -x cava >/dev/null; or pgrep -f "lyrics-kinetic.qml" >/dev/null
  set running 1
end
if contains -- --stop $argv; or begin; test $running -eq 1; and not contains -- --start $argv; end
  pkill -x cava 2>/dev/null
  pkill -f "lrc-feeder.py" 2>/dev/null
  pkill -f "lyrics-kinetic.qml" 2>/dev/null
  exit 0
end
if test $running -eq 1
  exit 0
end
kitten panel --config NONE --layer=background --edge=bottom --lines=5 --margin-left=64 --margin-right=1440 --margin-top=216 --margin-bottom=12 -o background_opacity=0 -o font_size=10 cava >/dev/null 2>&1 &
disown
kitten panel --config NONE --layer=background --edge=bottom --lines=5 --margin-left=1460 --margin-right=20 --margin-top=216 --margin-bottom=12 -o background_opacity=0 -o font_size=10 cava >/dev/null 2>&1 &
disown
quickshell -p ~/.config/caelestia/scripts/lyrics-kinetic.qml >/dev/null 2>&1 &
disown
