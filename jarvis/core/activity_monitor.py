"""Monitors user activity to detect when they leave and return."""
import threading
import time
import logging
import psutil
from typing import Callable

log = logging.getLogger(__name__)

_running = False
_thread: threading.Thread | None = None
_on_leave: Callable | None = None
_on_return: Callable[[int], None] | None = None

_last_activity: float = time.time()
_user_is_present: bool = True


def _record_activity(*_):
    global _last_activity
    _last_activity = time.time()


def _setup_pynput():
    try:
        from pynput import keyboard, mouse
        keyboard.Listener(on_press=_record_activity).start()
        mouse.Listener(on_move=_record_activity, on_click=_record_activity).start()
    except Exception as e:
        log.warning("pynput unavailable, activity detection limited: %s", e)


def _monitor_worker():
    from config import IDLE_TIMEOUT_SECONDS
    global _user_is_present

    leave_time: float | None = None

    while _running:
        time.sleep(5)
        idle_seconds = time.time() - _last_activity

        if _user_is_present and idle_seconds > IDLE_TIMEOUT_SECONDS:
            _user_is_present = False
            leave_time = time.time()
            log.info("User left (idle %.0fs)", idle_seconds)
            if _on_leave:
                threading.Thread(target=_on_leave, daemon=True).start()

        elif not _user_is_present and idle_seconds < IDLE_TIMEOUT_SECONDS:
            _user_is_present = True
            away_minutes = int((time.time() - (leave_time or time.time())) / 60)
            log.info("User returned after %d min", away_minutes)
            if _on_return:
                threading.Thread(target=_on_return, args=(away_minutes,), daemon=True).start()
            leave_time = None


def get_active_app() -> str:
    """Return the name of the most CPU-consuming user process (proxy for active app)."""
    try:
        procs = sorted(
            psutil.process_iter(["name", "cpu_percent"]),
            key=lambda p: p.info.get("cpu_percent") or 0,
            reverse=True,
        )
        for p in procs[:5]:
            name = p.info.get("name", "")
            if name and name not in ("python3", "python", "bash", "sh", "zsh"):
                return name
    except Exception:
        pass
    return "unknown"


def get_context() -> dict:
    return {
        "active_app": get_active_app(),
        "idle_minutes": int((time.time() - _last_activity) / 60),
    }


def start(on_leave: Callable, on_return: Callable[[int], None]) -> None:
    global _running, _thread, _on_leave, _on_return
    _on_leave = on_leave
    _on_return = on_return
    _running = True
    _setup_pynput()
    _thread = threading.Thread(target=_monitor_worker, daemon=True)
    _thread.start()


def stop() -> None:
    global _running
    _running = False
