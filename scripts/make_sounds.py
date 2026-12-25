#!/usr/bin/env python3
"""Synthesizes the bundled alarm notification sounds (16-bit mono WAV, < 30s)."""
import math
import os
import struct
import wave

SR = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "AlarmApp", "Resources")


def write_wav(name, samples):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name)
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples)
        w.writeframes(frames)
    print("wrote %s (%.2fs)" % (path, len(samples) / SR))


def sine(freq, dur, amp=0.6, fade=0.008):
    n = int(SR * dur)
    fade_n = max(1, int(SR * fade))
    out = []
    for i in range(n):
        env = 1.0
        if i < fade_n:
            env = i / fade_n
        elif i > n - fade_n:
            env = (n - i) / fade_n
        out.append(amp * env * math.sin(2 * math.pi * freq * i / SR))
    return out


def silence(dur):
    return [0.0] * int(SR * dur)


# 经典: triplets of high beeps with short gaps, repeated
classic = []
for _ in range(6):
    for _ in range(3):
        classic += sine(1046.5, 0.11, 0.62, 0.01)
        classic += silence(0.07)
    classic += silence(0.42)
write_wav("classic.wav", classic)

# 雷达: rapid even beeps
radar = []
for _ in range(34):
    radar += sine(1318.5, 0.06, 0.6, 0.006)
    radar += silence(0.045)
write_wav("radar.wav", radar)


# 晨曦: soft bell arpeggio with decaying partials
def chime(freq, dur, amp):
    n = int(SR * dur)
    out = []
    attack = SR * 0.01
    for i in range(n):
        t = i / SR
        env = math.exp(-3.2 * t)
        s = (
            math.sin(2 * math.pi * freq * t)
            + 0.35 * math.sin(2 * math.pi * freq * 2.0 * t) * math.exp(-6 * t)
            + 0.18 * math.sin(2 * math.pi * freq * 3.0 * t) * math.exp(-9 * t)
        )
        a = min(1.0, i / attack)
        out.append(amp * a * env * s / 1.5)
    return out


chime_s = []
for freq in [523.25, 659.25, 783.99, 1046.5, 783.99, 1046.5, 659.25, 783.99]:
    chime_s += chime(freq, 0.9, 0.55)
write_wav("chime.wav", chime_s)
