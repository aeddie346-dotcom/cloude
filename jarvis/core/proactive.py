"""Timer-based system for JARVIS to speak without being asked."""
import threading
import time
import logging
from typing import Callable

log = logging.getLogger(__name__)

_running = False
_thread: threading.Thread | None = None
_speak_cb: Callable[[str], None] | None = None
_get_context_cb: Callable[[], dict] | None = None


def _worker():
    from config import PROACTIVE_INTERVAL_SECONDS
    import core.brain as brain

    while _running:
        time.sleep(PROACTIVE_INTERVAL_SECONDS)
        if not _running:
            break
        try:
            ctx = _get_context_cb() if _get_context_cb else {}
            message = brain.proactive_message(ctx)
            if _speak_cb:
                _speak_cb(message)
        except Exception as e:
            log.warning("Proactive message error: %s", e)


def start(speak: Callable[[str], None], get_context: Callable[[], dict]) -> None:
    global _running, _thread, _speak_cb, _get_context_cb
    _speak_cb = speak
    _get_context_cb = get_context
    _running = True
    _thread = threading.Thread(target=_worker, daemon=True)
    _thread.start()


def stop() -> None:
    global _running
    _running = False
