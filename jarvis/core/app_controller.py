"""Open applications and control Spotify via voice commands."""
import subprocess
import logging
import shutil
import time

log = logging.getLogger(__name__)

# Maps keywords to executable names (Linux-first, fallbacks for other OS)
APP_MAP: dict[str, list[str]] = {
    "chrome":    ["google-chrome", "chromium-browser", "chromium"],
    "firefox":   ["firefox"],
    "spotify":   ["spotify"],
    "code":      ["code"],
    "terminal":  ["gnome-terminal", "xterm", "konsole"],
    "files":     ["nautilus", "dolphin", "thunar"],
    "discord":   ["discord"],
    "slack":     ["slack"],
    "whatsapp":  ["whatsapp-for-linux", "whatsapp"],
}


def _find_exec(candidates: list[str]) -> str | None:
    return next((c for c in candidates if shutil.which(c)), None)


def open_app(name: str) -> bool:
    """Open an app by keyword. Returns True if launched successfully."""
    key = name.lower().strip()
    for app_key, candidates in APP_MAP.items():
        if app_key in key:
            exe = _find_exec(candidates)
            if exe:
                subprocess.Popen([exe], start_new_session=True)
                log.info("Launched: %s", exe)
                return True
            log.warning("App '%s' not found in PATH", app_key)
            return False
    log.warning("Unknown app: %s", name)
    return False


def parse_open_command(text: str) -> str | None:
    """Extract app name from 'open/abrir X' commands."""
    text = text.lower()
    for trigger in ("abrir ", "open ", "abre ", "launch "):
        if trigger in text:
            return text.split(trigger, 1)[1].strip()
    return None


# ── Spotify control ──────────────────────────────────────────────────────────

def _dbus_spotify(method: str, *args) -> bool:
    """Send a command to Spotify via D-Bus (Linux)."""
    cmd = [
        "dbus-send", "--print-reply",
        "--dest=org.mpris.MediaPlayer2.spotify",
        "/org/mpris/MediaPlayer2",
        f"org.mpris.MediaPlayer2.Player.{method}",
        *args,
    ]
    result = subprocess.run(cmd, capture_output=True)
    return result.returncode == 0


def play_acdc_dbus() -> bool:
    """Try to play AC/DC via Spotify D-Bus (requires Spotify to be open)."""
    # First ensure Spotify is open
    if not _dbus_spotify("Play"):
        open_app("spotify")
        time.sleep(3)

    # Use OpenUri with a known AC/DC Spotify URI (their top-tracks radio)
    acdc_uri = "spotify:artist:711MCceyCBcFnzjGY4Q7Un"  # AC/DC artist URI
    ok = _dbus_spotify("OpenUri", f"string:{acdc_uri}")
    if ok:
        log.info("AC/DC playing via D-Bus")
    return ok


def play_acdc_spotipy() -> bool:
    """Play AC/DC via Spotipy Web API (requires credentials in .env)."""
    try:
        import spotipy
        from spotipy.oauth2 import SpotifyOAuth
        from config import SPOTIFY_CLIENT_ID, SPOTIFY_CLIENT_SECRET, SPOTIFY_REDIRECT_URI

        if not SPOTIFY_CLIENT_ID:
            return False

        sp = spotipy.Spotify(
            auth_manager=SpotifyOAuth(
                client_id=SPOTIFY_CLIENT_ID,
                client_secret=SPOTIFY_CLIENT_SECRET,
                redirect_uri=SPOTIFY_REDIRECT_URI,
                scope="user-modify-playback-state user-read-playback-state",
            )
        )

        results = sp.search(q="artist:AC/DC", type="track", limit=10)
        tracks = results.get("tracks", {}).get("items", [])
        if not tracks:
            return False

        uris = [t["uri"] for t in tracks]
        devices = sp.devices().get("devices", [])
        device_id = devices[0]["id"] if devices else None

        sp.start_playback(device_id=device_id, uris=uris)
        log.info("AC/DC playing via Spotipy")
        return True

    except Exception as e:
        log.warning("Spotipy error: %s", e)
        return False


def play_acdc() -> bool:
    """Play AC/DC — tries Spotipy first, then D-Bus fallback."""
    if play_acdc_spotipy():
        return True
    return play_acdc_dbus()
