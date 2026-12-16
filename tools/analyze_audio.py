import sys, wave, array, math
w = wave.open(sys.argv[1])
sr = w.getframerate()
a = array.array("h")
a.frombytes(w.readframes(w.getnframes()))
win = int(sr * 0.25)
print("Dauer %.2f s, Samplerate %d, Kanaele %d" % (len(a) / sr / w.getnchannels(), sr, w.getnchannels()))
peak = max(abs(x) for x in a) if len(a) else 0
print("Spitzenwert %.1f dBFS" % (20 * math.log10(max(peak, 1) / 32768)))
for i in range(0, len(a) - win, win):
    seg = a[i:i + win]
    rms = math.sqrt(sum(x * x for x in seg) / len(seg))
    db = 20 * math.log10(max(rms, 1) / 32768)
    if db > -70:
        print("t=%6.2f s  rms %6.1f dB" % (i / sr, db))
