import os
from dotenv import load_dotenv

load_dotenv()

ANTHROPIC_API_KEY = os.getenv("ANTHROPIC_API_KEY", "")
SPOTIFY_CLIENT_ID = os.getenv("SPOTIFY_CLIENT_ID", "")
SPOTIFY_CLIENT_SECRET = os.getenv("SPOTIFY_CLIENT_SECRET", "")
SPOTIFY_REDIRECT_URI = os.getenv("SPOTIFY_REDIRECT_URI", "http://localhost:8888/callback")

USER_NAME = os.getenv("USER_NAME", "Sir")
WAKE_WORD = "jarvis"

IDLE_TIMEOUT_SECONDS = 300       # 5 min sem atividade = "saiu"
PROACTIVE_INTERVAL_SECONDS = 1800  # fala espontâneo a cada 30 min

CLAP_THRESHOLD = 4000   # energia RMS mínima para detectar palma
CLAP_WINDOW = 0.8       # janela em segundos para detectar 2 palmas

ACDC_SEARCH_QUERY = "artist:AC/DC"

TTS_RATE = 165
TTS_VOLUME = 1.0

COLORS = {
    "bg": "#07090f",
    "ring_outer": "#004466",
    "ring_mid": "#0077aa",
    "ring_inner": "#00ccff",
    "glow": "#00eeff",
    "text": "#00d4ff",
    "text_dim": "#336677",
    "accent": "#ff6600",
    "green": "#00ff88",
}
