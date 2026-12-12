"""Generate small original synthesized ambience and feedback sounds."""
from pathlib import Path
import math, random, struct, wave

OUT = Path(__file__).resolve().parents[1] / "assets" / "audio"
OUT.mkdir(parents=True, exist_ok=True)
RATE = 22050

def write_wav(name, samples, loop=False):
    path = OUT / name
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1); wav.setsampwidth(2); wav.setframerate(RATE)
        wav.writeframes(b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples))
    print(path, len(samples), "samples", "loop" if loop else "one-shot")

rng = random.Random(42)
ambience = []
brown = 0.0
for i in range(RATE * 18):
    t = i / RATE
    brown = brown * 0.996 + rng.uniform(-1.0, 1.0) * 0.004
    night_air = brown * 0.12 + 0.035 * math.sin(2 * math.pi * 55 * t) + 0.018 * math.sin(2 * math.pi * 82.4 * t)
    ambience.append(night_air * (0.85 + 0.15 * math.sin(2 * math.pi * t / 18)))
write_wav("night_ambience.wav", ambience, True)

sizzle=[]; hiss=0.0
for i in range(int(RATE * 1.35)):
    t=i/RATE; hiss=hiss*0.72+rng.uniform(-1,1)*0.28
    pop=sum(math.exp(-((t-p)/0.012)**2) * a for p,a in [(0.25,.28),(.58,.18),(.91,.25),(1.12,.16)])
    fade=min(1,t*12,(1.35-t)*9)
    sizzle.append((hiss*0.15+pop*math.sin(2*math.pi*(190+35*math.sin(t*19))*t))*max(0,fade))
write_wav("pan_sizzle.wav",sizzle)

bell=[]
for i in range(int(RATE*.9)):
    t=i/RATE; decay=math.exp(-4.2*t)
    bell.append((math.sin(2*math.pi*880*t)+.45*math.sin(2*math.pi*1320*t)+.22*math.sin(2*math.pi*1760*t))*.22*decay)
write_wav("service_bell.wav",bell)
