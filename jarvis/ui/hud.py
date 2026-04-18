"""JARVIS HUD — Iron Man-style tkinter interface."""
import tkinter as tk
import math
import time
import random
import threading
import queue
from config import COLORS

_STATUS_IDLE = "STANDBY"
_STATUS_LISTEN = "LISTENING"
_STATUS_THINK = "PROCESSING"
_STATUS_SPEAK = "SPEAKING"


class JarvisHUD(tk.Tk):
    def __init__(self):
        super().__init__()

        self.title("J.A.R.V.I.S")
        self.configure(bg=COLORS["bg"])
        self.geometry("860x620")
        self.resizable(False, False)
        self.overrideredirect(False)  # Set True for borderless

        self._status = _STATUS_IDLE
        self._last_text = ""
        self._wave_vals = [0.0] * 60
        self._angle = 0.0
        self._pulse = 0.0
        self._pulse_dir = 1
        self._ring_angle = 0.0
        self._text_queue: queue.Queue[str] = queue.Queue()

        self._build()
        self._animate()

    # ── Layout ────────────────────────────────────────────────────────────────

    def _build(self):
        # Title bar
        bar = tk.Frame(self, bg=COLORS["bg"])
        bar.pack(fill="x", padx=10, pady=(8, 0))

        tk.Label(
            bar, text="◈  J.A.R.V.I.S  ◈",
            font=("Courier", 14, "bold"), fg=COLORS["glow"], bg=COLORS["bg"]
        ).pack(side="left")

        self._status_label = tk.Label(
            bar, text="● ONLINE",
            font=("Courier", 10), fg=COLORS["green"], bg=COLORS["bg"]
        )
        self._status_label.pack(side="right")

        # Canvas for HUD rings and waveform
        self._canvas = tk.Canvas(
            self, width=860, height=480,
            bg=COLORS["bg"], highlightthickness=0
        )
        self._canvas.pack(padx=0, pady=0)

        # Command display
        self._cmd_var = tk.StringVar(value="")
        self._cmd_label = tk.Label(
            self, textvariable=self._cmd_var,
            font=("Courier", 11), fg=COLORS["text"], bg=COLORS["bg"],
            wraplength=820, justify="center"
        )
        self._cmd_label.pack(pady=(4, 0), padx=20)

        # Mode label
        self._mode_var = tk.StringVar(value=_STATUS_IDLE)
        tk.Label(
            self, textvariable=self._mode_var,
            font=("Courier", 9), fg=COLORS["text_dim"], bg=COLORS["bg"]
        ).pack(pady=(2, 6))

    # ── Animation ─────────────────────────────────────────────────────────────

    def _animate(self):
        self._canvas.delete("all")
        cx, cy = 430, 235

        self._angle = (self._angle + 1.2) % 360
        self._ring_angle = (self._ring_angle - 0.6) % 360

        # Pulse breathing
        self._pulse += 0.04 * self._pulse_dir
        if self._pulse >= 1.0 or self._pulse <= 0.0:
            self._pulse_dir *= -1

        # ── Outer decorative corner brackets ──
        self._draw_corners()

        # ── Outer rings ──
        self._draw_ring(cx, cy, 220, COLORS["ring_outer"], dashes=None, width=1)
        self._draw_ring(cx, cy, 210, COLORS["ring_outer"], dashes=(4, 8), width=1, angle_offset=self._angle)
        self._draw_ring(cx, cy, 190, COLORS["ring_mid"], dashes=None, width=1)

        # ── Mid ring (rotating segments) ──
        self._draw_segments(cx, cy, 165, 8, COLORS["ring_mid"])

        # ── Inner glow ring ──
        r_inner = 120 + int(self._pulse * 8)
        glow_color = COLORS["ring_inner"] if self._status != _STATUS_IDLE else COLORS["ring_mid"]
        for i in range(4):
            dr = i * 5
            alpha_color = self._dim_color(glow_color, 1.0 - i * 0.22)
            self._canvas.create_oval(
                cx - r_inner - dr, cy - r_inner - dr,
                cx + r_inner + dr, cy + r_inner + dr,
                outline=alpha_color, width=2 if i == 0 else 1
            )

        # ── Centre circle ──
        cr = 80
        self._canvas.create_oval(
            cx - cr, cy - cr, cx + cr, cy + cr,
            outline=COLORS["glow"], fill=COLORS["bg"], width=2
        )

        # ── Centre icon text ──
        icon = {"LISTENING": "◉", "PROCESSING": "◌", "SPEAKING": "◈"}.get(self._status, "⬡")
        self._canvas.create_text(
            cx, cy - 14, text=icon,
            font=("Courier", 28), fill=COLORS["glow"]
        )
        self._canvas.create_text(
            cx, cy + 20, text=self._status,
            font=("Courier", 9, "bold"), fill=COLORS["text_dim"]
        )

        # ── Waveform ──
        self._draw_waveform(cx, 420)

        # ── HUD data lines ──
        self._draw_hud_data()

        # ── Drain text queue ──
        while not self._text_queue.empty():
            self._last_text = self._text_queue.get_nowait()
        self._cmd_var.set(f'"{self._last_text}"' if self._last_text else "")

        self.after(40, self._animate)  # ~25 FPS

    def _draw_ring(self, cx, cy, r, color, dashes, width, angle_offset=0):
        self._canvas.create_oval(
            cx - r, cy - r, cx + r, cy + r,
            outline=color, width=width, dash=dashes
        )

    def _draw_segments(self, cx, cy, r, n, color):
        step = 360 / n
        for i in range(n):
            a = math.radians(self._ring_angle + i * step)
            a2 = math.radians(self._ring_angle + i * step + step * 0.6)
            x1 = cx + r * math.cos(a)
            y1 = cy + r * math.sin(a)
            x2 = cx + r * math.cos(a2)
            y2 = cy + r * math.sin(a2)
            self._canvas.create_arc(
                cx - r, cy - r, cx + r, cy + r,
                start=math.degrees(a), extent=step * 0.6,
                outline=color, style=tk.ARC, width=3
            )

    def _draw_waveform(self, cx, y):
        # Animate wave values
        if self._status in (_STATUS_LISTEN, _STATUS_SPEAK):
            target = random.uniform(0.3, 1.0)
        else:
            target = random.uniform(0.0, 0.1)

        for i in range(len(self._wave_vals)):
            self._wave_vals[i] += (random.uniform(0, target) - self._wave_vals[i]) * 0.3

        n = len(self._wave_vals)
        bar_w = 6
        total_w = n * (bar_w + 2)
        x0 = cx - total_w // 2

        for i, val in enumerate(self._wave_vals):
            h = int(val * 35)
            x = x0 + i * (bar_w + 2)
            color = COLORS["glow"] if val > 0.6 else COLORS["ring_inner"] if val > 0.3 else COLORS["text_dim"]
            self._canvas.create_rectangle(x, y - h, x + bar_w, y + h, fill=color, outline="")

    def _draw_corners(self):
        c = self._canvas
        W, H = 860, 480
        size = 20
        col = COLORS["ring_mid"]
        thick = 2
        for (x, y, dx, dy) in [(0, 0, 1, 1), (W, 0, -1, 1), (0, H, 1, -1), (W, H, -1, -1)]:
            c.create_line(x, y, x + dx * size, y, fill=col, width=thick)
            c.create_line(x, y, x, y + dy * size, fill=col, width=thick)

    def _draw_hud_data(self):
        now = time.strftime("%H:%M:%S")
        date = time.strftime("%d/%m/%Y")
        lines = [
            f"SYS: {now}",
            f"DAT: {date}",
            "VER: 2.0.1",
            "STS: ACTIVE",
        ]
        for i, line in enumerate(lines):
            self._canvas.create_text(
                12, 10 + i * 16, text=line,
                anchor="nw", font=("Courier", 8), fill=COLORS["text_dim"]
            )

        right_lines = ["AI: CLAUDE", "MIC: ON", "CLK: 2X"]
        for i, line in enumerate(right_lines):
            self._canvas.create_text(
                848, 10 + i * 16, text=line,
                anchor="ne", font=("Courier", 8), fill=COLORS["text_dim"]
            )

    @staticmethod
    def _dim_color(hex_color: str, factor: float) -> str:
        hex_color = hex_color.lstrip("#")
        r, g, b = int(hex_color[0:2], 16), int(hex_color[2:4], 16), int(hex_color[4:6], 16)
        r = int(r * factor)
        g = int(g * factor)
        b = int(b * factor)
        return f"#{r:02x}{g:02x}{b:02x}"

    # ── Public API ────────────────────────────────────────────────────────────

    def set_status(self, status: str):
        self._status = status
        self._mode_var.set(status)

    def show_text(self, text: str):
        self._text_queue.put(text)

    def set_online(self, online: bool):
        color = COLORS["green"] if online else COLORS["accent"]
        label = "● ONLINE" if online else "● OFFLINE"
        self._status_label.configure(text=label, fg=color)
