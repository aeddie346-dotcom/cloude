"""Voice recognition and TTS for JARVIS."""
import threading
import queue
import logging
import speech_recognition as sr
import pyttsx3
from config import WAKE_WORD, TTS_RATE, TTS_VOLUME

log = logging.getLogger(__name__)

_tts_engine: pyttsx3.Engine | None = None
_tts_lock = threading.Lock()
_speech_queue: queue.Queue[str] = queue.Queue()
_tts_thread: threading.Thread | None = None
_running = False


def _init_tts() -> pyttsx3.Engine:
    engine = pyttsx3.init()
    engine.setProperty("rate", TTS_RATE)
    engine.setProperty("volume", TTS_VOLUME)

    voices = engine.getProperty("voices")
    # Prefer a deep male voice if available
    male_voice = next(
        (v for v in voices if "male" in v.name.lower() and "english" in v.name.lower()),
        next((v for v in voices if "male" in v.name.lower()), None),
    )
    if male_voice:
        engine.setProperty("voice", male_voice.id)

    return engine


def _tts_worker():
    global _tts_engine
    _tts_engine = _init_tts()
    while _running:
        try:
            text = _speech_queue.get(timeout=0.5)
            with _tts_lock:
                _tts_engine.say(text)
                _tts_engine.runAndWait()
        except queue.Empty:
            continue
        except Exception as e:
            log.warning("TTS error: %s", e)


def start():
    global _running, _tts_thread
    _running = True
    _tts_thread = threading.Thread(target=_tts_worker, daemon=True)
    _tts_thread.start()


def stop():
    global _running
    _running = False


def speak(text: str) -> None:
    """Queue text to be spoken by JARVIS."""
    log.info("JARVIS says: %s", text)
    _speech_queue.put(text)


def listen_once(timeout: int = 5) -> str | None:
    """Listen for a single voice command and return transcription."""
    recognizer = sr.Recognizer()
    recognizer.energy_threshold = 300
    recognizer.dynamic_energy_threshold = True

    with sr.Microphone() as source:
        recognizer.adjust_for_ambient_noise(source, duration=0.5)
        try:
            audio = recognizer.listen(source, timeout=timeout, phrase_time_limit=10)
        except sr.WaitTimeoutError:
            return None

    try:
        return recognizer.recognize_google(audio, language="pt-BR")
    except sr.UnknownValueError:
        return None
    except sr.RequestError as e:
        log.warning("Speech recognition API error: %s", e)
        return None


def contains_wake_word(text: str) -> bool:
    return WAKE_WORD.lower() in text.lower()
