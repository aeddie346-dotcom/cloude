"""J.A.R.V.I.S — Voice-activated AI assistant with JARVIS HUD."""
import sys
import os
import threading
import logging

# Allow imports from the jarvis/ directory itself
sys.path.insert(0, os.path.dirname(__file__))

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
    datefmt="%H:%M:%S",
)
log = logging.getLogger("jarvis.main")

import core.brain as brain
import core.voice_engine as voice
import core.audio_monitor as audio_monitor
import core.activity_monitor as activity
import core.app_controller as apps
import core.proactive as proactive
from ui.hud import JarvisHUD, _STATUS_IDLE, _STATUS_LISTEN, _STATUS_THINK, _STATUS_SPEAK


class Jarvis:
    def __init__(self, hud: JarvisHUD):
        self.hud = hud
        self._listening = False

    # ── Speak ─────────────────────────────────────────────────────────────────

    def speak(self, text: str):
        log.info("JARVIS: %s", text)
        self.hud.set_status(_STATUS_SPEAK)
        self.hud.show_text(text)
        voice.speak(text)
        self.hud.set_status(_STATUS_IDLE)

    # ── Listen loop ───────────────────────────────────────────────────────────

    def listen_loop(self):
        log.info("Voice listener started")
        while True:
            self.hud.set_status(_STATUS_LISTEN)
            text = voice.listen_once(timeout=6)

            if not text:
                continue

            text_lower = text.lower()
            log.info("Heard: %s", text)
            self.hud.show_text(text)

            if not voice.contains_wake_word(text_lower):
                continue

            # Strip wake word and process command
            command = text_lower.replace("jarvis", "").strip(" ,.")
            self._handle_command(command, text)

    def _handle_command(self, command: str, raw: str):
        self.hud.set_status(_STATUS_THINK)

        # App open commands
        app_name = apps.parse_open_command(command)
        if app_name:
            launched = apps.open_app(app_name)
            reply = (
                f"Opening {app_name} now, {_user()}."
                if launched
                else f"I couldn't find {app_name} on this system, {_user()}."
            )
            self.speak(reply)
            return

        # Direct Spotify / music commands
        if any(k in command for k in ("spotify", "música", "music", "play")):
            apps.open_app("spotify")
            self.speak(f"Opening Spotify for you, {_user()}.")
            return

        # General AI conversation
        ctx = activity.get_context()
        reply = brain.chat(raw, ctx)
        self.speak(reply)

    # ── Event handlers ────────────────────────────────────────────────────────

    def on_double_clap(self):
        log.info("Double clap → playing AC/DC")
        self.hud.show_text("Double clap detected — playing AC/DC!")
        self.speak(f"Double clap detected. Rock on, {_user()}.")
        success = apps.play_acdc()
        if not success:
            self.speak("Spotify doesn't seem to be available. Try opening it manually.")

    def on_user_leave(self):
        log.info("User left")
        self.hud.set_status("MONITORING")

    def on_user_return(self, away_minutes: int):
        log.info("User returned after %d min", away_minutes)
        ctx = activity.get_context()
        reply = brain.welcome_back(away_minutes, ctx)
        self.speak(reply)


def _user():
    from config import USER_NAME
    return USER_NAME


def main():
    from config import ANTHROPIC_API_KEY

    if not ANTHROPIC_API_KEY:
        print("ERROR: Set ANTHROPIC_API_KEY in your .env file")
        sys.exit(1)

    # Build HUD
    hud = JarvisHUD()
    jarvis = Jarvis(hud)

    # Start subsystems
    voice.start()
    audio_monitor.start(on_double_clap=jarvis.on_double_clap)
    activity.start(on_leave=jarvis.on_user_leave, on_return=jarvis.on_user_return)
    proactive.start(speak=jarvis.speak, get_context=activity.get_context)

    # Boot greeting (non-blocking)
    def greet():
        import time; time.sleep(1.5)
        ctx = activity.get_context()
        reply = brain.chat("System startup complete. Greet the user with a JARVIS boot message.", ctx)
        jarvis.speak(reply)

    threading.Thread(target=greet, daemon=True).start()

    # Voice listener in background thread
    threading.Thread(target=jarvis.listen_loop, daemon=True).start()

    log.info("JARVIS online — starting HUD mainloop")
    hud.mainloop()


if __name__ == "__main__":
    main()
