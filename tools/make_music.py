"""Erzeugt die Hintergrundmusik (Tag und Nacht) selbst - eigene Komposition, synthetisiert mit numpy.
Aufruf: python3 tools/make_music.py"""
import numpy as np
from scipy.signal import lfilter, fftconvolve
import wave

SR = 22050
rng = np.random.default_rng(7)


def hz(note):  # MIDI -> Hz
    return 440.0 * 2 ** ((note - 69) / 12.0)


def pluck(freq, dur, amp=1.0, decay=0.996):
    n = int(SR / freq)
    total = int(SR * dur)
    x = np.zeros(total)
    x[:n] = rng.uniform(-1, 1, n)
    a = np.zeros(n + 2)
    a[0] = 1.0
    a[n] = -0.5 * decay
    a[n + 1] = -0.5 * decay
    y = lfilter([1.0], a, x)
    y *= np.exp(-np.arange(total) / (SR * dur * 0.9))
    return amp * y / (np.max(np.abs(y)) + 1e-9)


def tone(freq, dur, amp=1.0, attack=0.02, release=0.2, harm=(1.0, 0.3, 0.1)):
    t = np.arange(int(SR * dur)) / SR
    y = sum(h * np.sin(2 * np.pi * freq * (i + 1) * t) for i, h in enumerate(harm))
    env = np.minimum(1.0, t / attack) * np.minimum(1.0, (dur - t) / release)
    return amp * y * env / sum(harm)


def bell(freq, dur, amp=1.0):
    t = np.arange(int(SR * dur)) / SR
    y = np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(2 * np.pi * freq * 2.76 * t) * np.exp(-t * 6) \
        + 0.2 * np.sin(2 * np.pi * freq * 4.1 * t) * np.exp(-t * 9)
    return amp * y * np.exp(-t * 2.2) * np.minimum(1.0, t / 0.004)


def place(buf, sig, start):
    i = int(start * SR)
    end = min(len(buf), i + len(sig))
    if i < len(buf):
        buf[i:end] += sig[: end - i]


def reverb(x, mix=0.28, length=1.4):
    n = int(SR * length)
    ir = rng.normal(0, 1, n) * np.exp(-np.arange(n) / (SR * length * 0.28))
    ir[: int(SR * 0.012)] = 0
    wet = fftconvolve(x, ir)[: len(x)]
    wet /= np.max(np.abs(wet)) + 1e-9
    return (1 - mix) * x + mix * wet * np.max(np.abs(x))


def loopify(x, loop_len):
    tail = x[loop_len:]
    out = x[:loop_len].copy()
    out[: len(tail)] += tail[: loop_len]
    return out


def save(name, x):
    x = x / (np.max(np.abs(x)) + 1e-9) * 0.85
    pcm = (x * 32767).astype(np.int16)
    with wave.open(name, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())


CH = {"C": (48, [0, 4, 7]), "Am": (45, [0, 3 + 0, 7]), "F": (41, [0, 4, 7]), "G": (43, [0, 4, 7]),
      "Em": (40, [0, 3, 7]), "Dm": (38, [0, 3, 7])}
CH["Am"] = (45, [0, 3, 7])
CH["Am"] = (45, [0, 3, 7])
# Moll-Terz bei Am, Em, Dm: 3 Halbtöne; Dur: 4
CH["C"] = (48, [0, 4, 7]); CH["F"] = (41, [0, 4, 7]); CH["G"] = (43, [0, 4, 7])


def make_day():
    bpm = 84
    beat = 60.0 / bpm
    bars = "C Am F G C Am F G C G Am F C F G C".split()
    loop_len = int(len(bars) * 4 * beat * SR)
    buf = np.zeros(loop_len + SR * 4)
    pent = [72, 74, 76, 79, 81, 84]  # C-Dur-Pentatonik
    motifs = [[0, 2, 3, 2], [3, 4, 3, 1], [2, 3, 5, 3], [4, 3, 2, 0], [1, 2, 3, 4], [5, 4, 3, 2]]
    for b, name in enumerate(bars):
        root, ints = CH[name]
        t0 = b * 4 * beat
        # Bass
        place(buf, tone(hz(root), beat * 3.6, 0.22, 0.03, 0.4, (1.0, 0.2)), t0)
        place(buf, tone(hz(root + 7), beat * 1.8, 0.12, 0.03, 0.3, (1.0, 0.2)), t0 + 2 * beat)
        # Pad
        for iv in ints:
            place(buf, tone(hz(root + 12 + iv), beat * 4.2, 0.05, 0.8, 1.2, (1.0, 0.15)), t0)
        # Gezupfte Begleitung (Achtel)
        pattern = [0, 1, 2, 1, 2, 1, 2, 1] if b % 2 == 0 else [0, 2, 1, 2, 0, 2, 1, 2]
        notes = [root + 12, root + 12 + ints[1], root + 12 + ints[2]]
        for k in range(8):
            n = notes[pattern[k]] + (12 if k == 4 and b % 4 == 3 else 0)
            place(buf, pluck(hz(n), beat * 1.8, 0.26 if k % 2 == 0 else 0.19), t0 + k * beat * 0.5)
        # Melodie jede zweite Takt
        if b % 2 == 1 or b % 4 == 0:
            m = motifs[(b * 3) % len(motifs)]
            for k, idx in enumerate(m):
                dur = beat * (1.0 if k < 3 else 1.6)
                place(buf, tone(hz(pent[idx]), dur, 0.16, 0.05, 0.35, (1.0, 0.25, 0.08)),
                      t0 + (0.0 if b % 4 == 0 else 0.5) * beat + k * beat * (1.0 if b % 2 else 0.9))
    buf = reverb(buf, 0.3)
    return loopify(buf, loop_len)


def make_night():
    bpm = 62
    beat = 60.0 / bpm
    bars = "Am F C G Am F Dm G".split()
    prog = {"Am": (57, [0, 3, 7]), "F": (53, [0, 4, 7]), "C": (60, [0, 4, 7]), "G": (55, [0, 4, 7]), "Dm": (50, [0, 3, 7])}
    loop_len = int(len(bars) * 4 * beat * SR)
    buf = np.zeros(loop_len + SR * 5)
    scale = [69, 72, 74, 76, 79, 81, 84]
    seq = [0, 2, 4, 3, 2, 1, 2, 0, 4, 3, 2, 3, 1, 0, 1, 2]
    for b, name in enumerate(bars):
        root, ints = prog[name]
        t0 = b * 4 * beat
        for iv in ints:
            place(buf, tone(hz(root + iv), beat * 4.4, 0.07, 1.2, 1.5, (1.0, 0.1)), t0)
        place(buf, tone(hz(root - 12), beat * 3.5, 0.12, 0.2, 0.6, (1.0, 0.15)), t0)
        for k in range(4):
            n = root + 12 + ints[k % 3] + (12 if k == 3 else 0)
            place(buf, bell(hz(n), 2.5, 0.12), t0 + k * beat)
        for k in range(2):
            idx = seq[(b * 2 + k) % len(seq)]
            place(buf, bell(hz(scale[idx]), 3.2, 0.22), t0 + (k * 2 + 0.5) * beat)
    buf = reverb(buf, 0.4, 2.2)
    return loopify(buf, loop_len)


if __name__ == "__main__":
    save("assets/music/day.wav", make_day())
    save("assets/music/night.wav", make_night())
    print("fertig")
