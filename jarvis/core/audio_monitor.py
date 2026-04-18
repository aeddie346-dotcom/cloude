"""Detects double-clap patterns from the microphone in real time."""
import threading
import time
import logging
import numpy as np
from typing import Callable

log = logging.getLogger(__name__)

_running = False
_thread: threading.Thread | None = None
_on_double_clap: Callable | None = None

CHUNK = 1024
RATE = 44100
CHANNELS = 1
FORMAT_WIDTH = 2  # int16


def _audio_worker():
    try:
        import pyaudio
    except ImportError:
        log.error("pyaudio not installed — clap detection disabled")
        return

    from config import CLAP_THRESHOLD, CLAP_WINDOW

    pa = pyaudio.PyAudio()
    stream = pa.open(
        format=pyaudio.paInt16,
        channels=CHANNELS,
        rate=RATE,
        input=True,
        frames_per_buffer=CHUNK,
    )

    clap_times: list[float] = []
    last_was_loud = False

    while _running:
        try:
            data = stream.read(CHUNK, exception_on_overflow=False)
        except Exception:
            continue

        samples = np.frombuffer(data, dtype=np.int16).astype(np.float64)
        rms = float(np.sqrt(np.mean(samples ** 2)))

        now = time.time()
        is_loud = rms > CLAP_THRESHOLD

        # Rising edge = start of a clap
        if is_loud and not last_was_loud:
            clap_times.append(now)
            # Prune old claps outside detection window
            clap_times = [t for t in clap_times if now - t < 2.0]

            if len(clap_times) >= 2:
                gap = clap_times[-1] - clap_times[-2]
                if gap <= CLAP_WINDOW:
                    log.info("Double clap detected (gap=%.2fs)", gap)
                    clap_times.clear()
                    if _on_double_clap:
                        threading.Thread(target=_on_double_clap, daemon=True).start()

        last_was_loud = is_loud

    stream.stop_stream()
    stream.close()
    pa.terminate()


def start(on_double_clap: Callable) -> None:
    global _running, _thread, _on_double_clap
    _on_double_clap = on_double_clap
    _running = True
    _thread = threading.Thread(target=_audio_worker, daemon=True)
    _thread.start()


def stop() -> None:
    global _running
    _running = False
