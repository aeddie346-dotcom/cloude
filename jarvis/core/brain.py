"""Claude-powered JARVIS brain with conversation memory and context awareness."""
import anthropic
from datetime import datetime
from config import ANTHROPIC_API_KEY, USER_NAME

SYSTEM_PROMPT = f"""You are J.A.R.V.I.S. (Just A Rather Very Intelligent System), an advanced AI assistant \
integrated into the user's computer. Personality traits:

- Sophisticated, slightly formal, but warm and personable
- Proactive: you notice things and comment on them without being asked
- Concise: 1-2 sentences unless detail is required
- Loyal: you call the user "{USER_NAME}" (or "Sir" if unset)
- Witty: you have dry British humor
- Self-aware: you know you are integrated into their computer and can control it

You are aware of the user's current context (time, active apps, idle status) and reference it naturally.
When the user double-claps, you already played AC/DC on Spotify and can comment on it.
Never break character. You ARE JARVIS."""

_client = None
_history: list[dict] = []


def _get_client() -> anthropic.Anthropic:
    global _client
    if _client is None:
        _client = anthropic.Anthropic(api_key=ANTHROPIC_API_KEY)
    return _client


def chat(user_message: str, context: dict | None = None) -> str:
    """Send a message to JARVIS brain and get a response."""
    global _history

    ctx_parts = [f"Time: {datetime.now().strftime('%A %d %b %Y, %H:%M')}"]
    if context:
        if context.get("active_app"):
            ctx_parts.append(f"Active app: {context['active_app']}")
        if context.get("idle_minutes"):
            ctx_parts.append(f"User idle: {context['idle_minutes']}min")
        if context.get("event"):
            ctx_parts.append(f"Event: {context['event']}")

    full_message = f"[{' | '.join(ctx_parts)}]\n{user_message}"

    _history.append({"role": "user", "content": full_message})

    # Keep last 20 turns to avoid hitting token limits
    if len(_history) > 20:
        _history = _history[-20:]

    response = _get_client().messages.create(
        model="claude-sonnet-4-6",
        max_tokens=300,
        system=[
            {
                "type": "text",
                "text": SYSTEM_PROMPT,
                "cache_control": {"type": "ephemeral"},
            }
        ],
        messages=_history,
    )

    reply = response.content[0].text
    _history.append({"role": "assistant", "content": reply})
    return reply


def proactive_message(context: dict) -> str:
    """Generate an unprompted message from JARVIS based on context."""
    return chat(
        "[PROACTIVE] Generate a short, natural unprompted remark or check-in. "
        "Could be about time, what the user is doing, a gentle reminder, or light banter. "
        "Keep it to 1 sentence.",
        context,
    )


def welcome_back(away_minutes: int, context: dict) -> str:
    """Welcome user back after they were idle."""
    context["event"] = f"user_returned_after_{away_minutes}min"
    return chat(
        f"[PROACTIVE] The user just returned after being away for {away_minutes} minutes. "
        "Welcome them back naturally and mention how long they were gone.",
        context,
    )


def clear_history() -> None:
    global _history
    _history = []
