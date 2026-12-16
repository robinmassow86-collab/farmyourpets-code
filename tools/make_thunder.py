# Donner: Knall + tiefes Grollen aus gefiltertem Rauschen (selbst erzeugt). Ausgabe assets/sounds/thunder.wav
import os, wave
import numpy as np

SR = 22050
rng = np.random.default_rng(3)
n = int(SR * 3.2)
t = np.arange(n) / SR
noise = rng.standard_normal(n)
# Grollen: stark tiefpassgefiltertes Rauschen
b = np.zeros(n)
a = 0.0
for i in range(n):
    a += (noise[i] - a) * 0.02
    b[i] = a
b /= np.max(np.abs(b)) + 1e-9
env = np.exp(-t * 1.1) * (1 - np.exp(-t * 30))
wob = 0.75 + 0.25 * np.sin(t * 7.0) * np.sin(t * 2.3)
rumble = b * env * wob
# Knall am Anfang
crack = noise * np.exp(-t * 18.0)
c2 = np.zeros(n)
a = 0.0
for i in range(n):
    a += (crack[i] - a) * 0.3
    c2[i] = a
sig = rumble * 0.9 + c2 * 0.5
sig /= np.max(np.abs(sig)) + 1e-9
sig *= 0.85
pcm = (sig * 32767).astype(np.int16)
out = os.path.join(os.path.dirname(__file__), "..", "assets", "sounds", "thunder.wav")
with wave.open(out, "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(pcm.tobytes())
print("ok")
