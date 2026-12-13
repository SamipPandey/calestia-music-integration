
import json
import re
import time
import subprocess
import urllib.request
import urllib.parse
from pathlib import Path

MUSIC_DIR = Path.home() / "Music"
PREFERRED_PLAYERS = ("spotify", "com.github.neithern.g4music", "gapless", "g4music")


def sh(cmd):
    try:
        return subprocess.check_output(
            cmd, stderr=subprocess.DEVNULL, text=True
        ).strip()
    except Exception:
        return ""


def parse_lrc(lrc):
    out = []
    for line in lrc.splitlines():
        matches = re.findall(r"\[(\d+):(\d+(?:\.\d+)?)\]", line)
        text = re.sub(r"\[[^\]]+\]", "", line).strip()

        if text:
            for minutes, seconds in matches:
                out.append((int(minutes) * 60 + float(seconds), text))

    return sorted(out, key=lambda x: x[0])


def normalize(text):
    return re.sub(r"[^a-z0-9]", "", text.lower())


def find_local_lyrics(title):
    if not title:
        return []

    target = normalize(title)
    if not target:
        return []

    try:
        for path in MUSIC_DIR.rglob("*.lrc"):
            filename = normalize(path.stem)

            if target in filename or filename.startswith(target):
                return parse_lrc(path.read_text(encoding="utf-8-sig"))

    except OSError:
        pass

    return []


def fetch_online_lyrics(title, artist):
    if not title:
        return []

    query = urllib.parse.urlencode({
        "track_name": title,
        "artist_name": artist
    })

    try:
        req = urllib.request.Request(
            f"https://lrclib.net/api/get?{query}",
            headers={"User-Agent": "DesktopLyrics/1.0"}
        )
        with urllib.request.urlopen(req, timeout=4) as response:
            data = json.loads(response.read().decode())
            return parse_lrc(data.get("syncedLyrics") or "")
    except Exception:
        return []


def get_player():
    players = sh(["playerctl", "-l"]).splitlines()

    for preferred in PREFERRED_PLAYERS:
        for player in players:
            if preferred.lower() in player.lower():
                if sh(["playerctl", "-p", player, "status"]) == "Playing":
                    return player

    for player in players:
        if sh(["playerctl", "-p", player, "status"]) == "Playing":
            return player

    return None


last_track = ""
lyrics = []
last_out = ""

while True:
    player = get_player()

    if not player:
        if last_out != "||||||":
            print("||||||", flush=True)
            last_out = "||||||"

        time.sleep(0.3)
        continue

    title = sh(["playerctl", "-p", player, "metadata", "title"])
    artist = sh(["playerctl", "-p", player, "metadata", "artist"])
    track_id = f"{player}|{artist}|{title}"

    if track_id != last_track:
        last_track = track_id

        # Prefer downloaded local synced lyrics.
        lyrics = find_local_lyrics(title)

        # Keep Spotify's existing online lyrics behavior.
        if not lyrics and "spotify" in player.lower():
            lyrics = fetch_online_lyrics(title, artist)

        last_out = ""
        print("||||||", flush=True)

    pos_str = sh(["playerctl", "-p", player, "position"])

    if lyrics and pos_str:
        try:
            pos = float(pos_str) + 0.25

            if pos > lyrics[-1][0] + 4.5:
                out = "||||||"
            else:
                idx = -1

                for i, (timestamp, _) in enumerate(lyrics):
                    if pos >= timestamp:
                        idx = i
                    else:
                        break

                past = lyrics[idx - 1][1] if idx > 0 else ""
                curr = lyrics[idx][1] if idx >= 0 else ""
                nxt = lyrics[idx + 1][1] if idx + 1 < len(lyrics) else ""

                out = f"{past}|||{curr}|||{nxt}"

            if out != last_out:
                print(out, flush=True)
                last_out = out

        except ValueError:
            pass

    time.sleep(0.1)
