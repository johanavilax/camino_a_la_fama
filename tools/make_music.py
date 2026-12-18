"""Compone la música y los sonidos del juego (originales, hechos con síntesis).

Uso: python3 tools/make_music.py [pistas...]   (necesita numpy y ffmpeg; sin nombres, todas)
Escribe audio/music/<pista>.ogg y audio/sfx/<sonido>.ogg.
Cada pista es un loop: se repite sin cortes.
"""
import os, subprocess, sys, tempfile, wave
import numpy as np

SR = 44100
ROOT = os.path.join(os.path.dirname(__file__), "..", "audio")
NOTE = {n: i for i, n in enumerate(["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"])}


def hz(name):
    """'A4' -> 440 Hz."""
    n, octave = name[:-1], int(name[-1])
    return 440.0 * 2 ** ((NOTE[n] + 12 * (octave + 1) - 69) / 12)


def env(n, a=0.01, d=0.2, s=0.6, r=0.2):
    t = np.arange(n) / SR
    e = np.ones(n) * s
    na, nd, nr = int(a * SR), int(d * SR), int(r * SR)
    na = min(na, n)
    e[:na] = np.linspace(0, 1, na)
    nd = min(nd, n - na)
    e[na:na + nd] = np.linspace(1, s, nd)
    if nr > 0 and nr < n:
        e[-nr:] *= np.linspace(1, 0, nr)
    return e


def lp_fast(x, cutoff):
    """Promedio móvil como filtro paso bajo barato."""
    k = max(1, int(SR / cutoff))
    return np.convolve(x, np.ones(k) / k, mode="same")


def osc(f, n, kind="sine", detune=0.0):
    t = np.arange(n) / SR
    ph = 2 * np.pi * f * (1 + detune) * t
    if kind == "sine":
        return np.sin(ph)
    if kind == "tri":
        return 2 / np.pi * np.arcsin(np.sin(ph))
    if kind == "saw":
        return 2 * ((f * (1 + detune) * t) % 1) - 1
    if kind == "square":
        return np.sign(np.sin(ph))


class Song:
    def __init__(self, bpm, bars, beats=4):
        self.bpm, self.beat = bpm, 60.0 / bpm
        self.n = int(round(bars * beats * self.beat * SR))
        self.buf = np.zeros(self.n + SR * 4)   # cola extra que se vuelve a sumar al inicio (loop)

    def add(self, start_beat, sig, gain=1.0):
        i = int(round(start_beat * self.beat * SR))
        self.buf[i:i + len(sig)] += sig * gain

    def render(self):
        out = self.buf[:self.n].copy()
        tail = self.buf[self.n:]
        out[:len(tail)] += tail[:len(out)]
        out = np.tanh(out * 1.1)
        return out / (np.max(np.abs(out)) + 1e-9) * 0.85


# ---------- Instrumentos ----------

def pad(f, dur, bright=1800):
    n = int(dur * SR)
    s = osc(f, n, "saw", -0.004) + osc(f, n, "saw", 0.005) + 0.5 * osc(f / 2, n, "sine")
    return lp_fast(s, bright) * env(n, 0.4, 0.5, 0.8, 0.6) * 0.18


def pluck(f, dur=0.5, kind="tri"):
    n = int(dur * SR)
    s = osc(f, n, kind) + 0.3 * osc(2 * f, n, "sine")
    return s * np.exp(-np.arange(n) / SR * 7) * env(n, 0.003, 0.05, 1, 0.05) * 0.35


def bell(f, dur=1.2):
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = np.sin(2 * np.pi * f * t + 1.5 * np.sin(2 * np.pi * f * 2 * t) * np.exp(-t * 3))
    return s * np.exp(-t * 3.5) * 0.3


def keys(f, dur):
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = np.sin(2 * np.pi * f * t) + 0.4 * np.sin(2 * np.pi * 2 * f * t) * np.exp(-t * 4)
    return s * np.exp(-t * 1.6) * env(n, 0.005, 0.1, 1, 0.15) * 0.22


def bass(f, dur):
    n = int(dur * SR)
    s = osc(f, n, "sine") + 0.35 * osc(f, n, "tri") + 0.15 * osc(2 * f, n, "sine")
    return s * env(n, 0.005, 0.1, 0.8, 0.06) * 0.5


def lead(f, dur, kind="square"):
    n = int(dur * SR)
    t = np.arange(n) / SR
    vib = 1 + 0.004 * np.sin(2 * np.pi * 5.5 * t) * np.clip(t * 3, 0, 1)
    s = np.sin(2 * np.pi * f * np.cumsum(vib) / SR) if kind == "sine" else lp_fast(osc(f, n, kind) * 0.6 + osc(f, n, "saw", 0.003) * 0.4, 3500)
    return s * env(n, 0.01, 0.1, 0.7, 0.08) * 0.2


rng = np.random.default_rng(7)


def kick(dur=0.35):
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = 50 + 110 * np.exp(-t * 30)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 9) * 0.9


def snare(dur=0.25, clap=False):
    n = int(dur * SR)
    t = np.arange(n) / SR
    noise = rng.uniform(-1, 1, n)
    noise = noise - lp_fast(noise, 1500)
    tone = 0 if clap else 0.4 * np.sin(2 * np.pi * 190 * t) * np.exp(-t * 25)
    e = np.exp(-t * (18 if clap else 14))
    if clap:
        e *= 1 + 0.6 * (np.sin(2 * np.pi * 90 * t) > 0) * (t < 0.03)
    return (noise * 0.5 + tone) * e * 0.5


def hat(dur=0.06, open_=False):
    n = int((0.25 if open_ else dur) * SR)
    t = np.arange(n) / SR
    noise = rng.uniform(-1, 1, n)
    noise = noise - lp_fast(noise, 7000)
    return noise * np.exp(-t * (12 if open_ else 60)) * 0.22


def chord(root, kind):
    iv = {"maj": [0, 4, 7], "min": [0, 3, 7], "maj7": [0, 4, 7, 11], "min7": [0, 3, 7, 10], "7": [0, 4, 7, 10], "sus2": [0, 2, 7]}[kind]
    base = hz(root)
    return [base * 2 ** (i / 12) for i in iv]


# ---------- Pistas ----------

def track_title():
    """Pantalla de inicio: soñadora y brillante."""
    s = Song(88, 16)
    prog = [("F3", "maj7"), ("E3", "min7"), ("D3", "min7"), ("C3", "maj7") ] * 4
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for f in notes:
            s.add(bar * 4, pad(f, s.beat * 4.2, 1400))
        s.add(bar * 4, bass(hz(r) / 2, s.beat * 3.5), 0.7)
        arp = notes + [notes[1] * 2]
        for i in range(8):
            s.add(bar * 4 + i * 0.5, bell(arp[(i * 3) % len(arp)] * 2, 1.0), 0.45)
        s.add(bar * 4, kick(), 0.35)
        s.add(bar * 4 + 2.5, kick(), 0.25)
        for i in range(4):
            s.add(bar * 4 + i + 0.5, hat(), 0.5)
    mel = ["A5", "G5", "E5", "C5", "D5", "E5", "G5", "E5"]
    for rep in (16, 48):
        for i, m in enumerate(mel if rep == 16 else mel[::-1]):
            s.add(rep + i * 2, keys(hz(m), s.beat * 2), 0.55)
    return s.render()


def track_city():
    """Paseando por la ciudad: pop alegre."""
    s = Song(116, 16)
    prog = [("C3", "maj"), ("G2", "maj"), ("A2", "min"), ("F2", "maj") ] * 4
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for beat in range(4):
            for f in notes:
                s.add(bar * 4 + beat + 0.5, keys(f * 2, s.beat * 0.45), 0.5)
            s.add(bar * 4 + beat, kick(), 0.8)
            s.add(bar * 4 + beat + 0.5, hat(), 0.7)
            s.add(bar * 4 + beat + 0.75, hat(), 0.35)
        s.add(bar * 4 + 1, snare(clap=True), 0.7)
        s.add(bar * 4 + 3, snare(clap=True), 0.7)
        for i, off in enumerate([0, 1.5, 2, 3, 3.5]):
            s.add(bar * 4 + off, bass(hz(r) * (2 if i == 3 else 1), s.beat * 0.45), 0.8)
        for f in notes:
            s.add(bar * 4, pad(f * 2, s.beat * 4, 2500), 0.5)
    mel = [("E5", 0, 1), ("G5", 1, .5), ("A5", 1.5, 1.5), ("G5", 3, 1),
           ("D5", 4, 1), ("E5", 5, .5), ("G5", 5.5, 1.5), ("D5", 7, 1),
           ("C5", 8, 1), ("E5", 9, .5), ("A5", 9.5, 1), ("C6", 10.5, 1.5),
           ("A5", 12, 1), ("G5", 13, 1), ("F5", 14, 1), ("E5", 15, 1)]
    for rep in (0, 16, 32, 48):
        for m, b, d in mel:
            s.add(rep + b, pluck(hz(m) * (2 if rep == 48 else 1), s.beat * d + 0.2, "square" if rep in (16, 48) else "tri"), 0.55)
    return s.render()


def track_date():
    """Citas: romántica y tranquila."""
    s = Song(76, 16)
    prog = [("A2", "min7"), ("F2", "maj7"), ("C3", "maj7"), ("G2", "sus2") ] * 4
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for i in range(8):
            f = notes[[0, 1, 2, 3 % len(notes), 2, 1, 0, 2][i] % len(notes) ] * 4
            s.add(bar * 4 + i * 0.5, keys(f, s.beat * 0.9), 0.55)
        s.add(bar * 4, bass(hz(r), s.beat * 3.8), 0.6)
        for f in notes:
            s.add(bar * 4, pad(f * 2, s.beat * 4.2, 1200), 0.6)
        s.add(bar * 4 + 1, hat(), 0.25)
        s.add(bar * 4 + 3, hat(), 0.25)
    mel = [("E5", 0, 2), ("C5", 2, 2), ("A4", 4, 3), ("C5", 7, 1), ("G5", 8, 2), ("E5", 10, 2), ("D5", 12, 4),
           ("E5", 16, 1), ("G5", 17, 1), ("A5", 18, 2), ("G5", 20, 2), ("E5", 22, 2), ("C5", 24, 2), ("D5", 26, 2), ("E5", 28, 4)]
    for rep in (0, 32):
        for m, b, d in mel:
            s.add(rep + b, lead(hz(m) * (0.5 if rep else 1), s.beat * d, "sine"), 0.9)
    return s.render()


def track_contest():
    """Duelo de Estilo: pasarela con energía."""
    s = Song(126, 16)
    prog = [("A2", "min"), ("F2", "maj"), ("G2", "maj"), ("E2", "min") ] * 4
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for beat in range(4):
            s.add(bar * 4 + beat, kick(), 0.9)
            for h in (0.25, 0.5, 0.75):
                s.add(bar * 4 + beat + h, hat(), 0.6 if h == 0.5 else 0.3)
            for e in (0, 0.5):
                s.add(bar * 4 + beat + e, bass(hz(r), s.beat * 0.4), 0.7)
        s.add(bar * 4 + 1, snare(), 0.8)
        s.add(bar * 4 + 3, snare(), 0.8)
        s.add(bar * 4 + 3.5, hat(open_=True), 0.4)
        for i in range(16):
            f = notes[i % 3] * (4 if i % 4 == 3 else 2)
            s.add(bar * 4 + i * 0.25, pluck(f, 0.18, "saw"), 0.35)
    mel = [("A5", 0, 1.5), ("C6", 1.5, .5), ("B5", 2, 1), ("A5", 3, 1), ("F5", 4, 2), ("A5", 6, 2),
           ("G5", 8, 1.5), ("B5", 9.5, .5), ("D6", 10, 2), ("E5", 12, 1), ("G5", 13, 1), ("B5", 14, 2)]
    for rep in (16, 48):
        for m, b, d in mel:
            s.add(rep + b, lead(hz(m), s.beat * d), 0.8)
    return s.render()


# ---------- Música de los minijuegos (cada una con su ritmo; ver MiniGame.BPM) ----------

def track_mini_timing():
    """Pose perfecta: disco funky a 104."""
    s = Song(104, 8)
    prog = [("D3", "min7"), ("G2", "7"), ("D3", "min7"), ("A2", "min7")] * 2
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for beat in range(4):
            s.add(bar * 4 + beat, kick(), 0.85)
            s.add(bar * 4 + beat + 0.5, hat(open_=True), 0.45)
            s.add(bar * 4 + beat, bass(hz(r) * (2 if beat % 2 else 1), s.beat * 0.4), 0.8)
        s.add(bar * 4 + 1, snare(), 0.6)
        s.add(bar * 4 + 3, snare(), 0.6)
        for off in (0.5, 1.75, 2.5, 3.5):
            for f in notes:
                s.add(bar * 4 + off, pluck(f * 2, 0.16, "saw"), 0.35)
    return s.render()


def track_mini_stars():
    """Atrapa los destellos: brillante y rápida a 128."""
    s = Song(128, 8)
    prog = [("A2", "min"), ("F2", "maj"), ("C3", "maj"), ("G2", "maj")] * 2
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for beat in range(4):
            s.add(bar * 4 + beat, kick(), 0.8)
            s.add(bar * 4 + beat + 0.5, hat(), 0.6)
        for i in range(16):
            s.add(bar * 4 + i * 0.25, bell(notes[i % 3] * 4, 0.3), 0.35)
        for f in notes:
            s.add(bar * 4, pad(f * 2, s.beat * 4, 3000), 0.45)
        s.add(bar * 4, bass(hz(r), s.beat * 3.8), 0.6)
    return s.render()


def track_mini_memory():
    """Memoria de estrella: caja de música tranquila a 92."""
    s = Song(92, 8)
    prog = [("C3", "maj7"), ("A2", "min7"), ("F2", "maj7"), ("G2", "sus2")] * 2
    mel = ["E5", "G5", "C6", "B5", "A5", "C6", "E5", "D5"]
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for f in notes:
            s.add(bar * 4, pad(f * 2, s.beat * 4.2, 1000), 0.5)
        for i in range(4):
            s.add(bar * 4 + i, bell(hz(mel[(bar * 4 + i) % len(mel)]), 1.2), 0.6)
        s.add(bar * 4 + 2, hat(), 0.2)
        s.add(bar * 4, bass(hz(r), s.beat * 3.5), 0.45)
    return s.render()


def track_mini_rhythm():
    """Ritmo de pasarela: house a 120, el que marca las estrellas que caen."""
    s = Song(120, 8)
    prog = [("F2", "min7"), ("F2", "min7"), ("C#2", "maj7"), ("D#2", "7")] * 2
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for beat in range(4):
            s.add(bar * 4 + beat, kick(), 0.95)
            s.add(bar * 4 + beat + 0.5, hat(), 0.7)
            s.add(bar * 4 + beat + 0.75, hat(), 0.3)
        s.add(bar * 4 + 1, snare(clap=True), 0.75)
        s.add(bar * 4 + 3, snare(clap=True), 0.75)
        for off in (0, 0.75, 1.5, 2.5, 3.25):
            s.add(bar * 4 + off, bass(hz(r), s.beat * 0.35), 0.85)
        for f in notes:
            s.add(bar * 4 + 0.5, keys(f * 2, s.beat * 0.4), 0.5)
            s.add(bar * 4 + 2.5, keys(f * 2, s.beat * 0.4), 0.5)
    return s.render()


def track_mini_hearts():
    """Lluvia de corazones: romántica y suave a 84."""
    s = Song(84, 8)
    prog = [("D3", "maj7"), ("B2", "min7"), ("G2", "maj7"), ("A2", "7")] * 2
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for i in range(8):
            s.add(bar * 4 + i * 0.5, keys(notes[[0, 2, 1, 3, 2, 1, 0, 2][i] % len(notes)] * 2, s.beat * 0.9), 0.5)
        s.add(bar * 4, kick(), 0.45)
        s.add(bar * 4 + 2.5, kick(), 0.3)
        s.add(bar * 4 + 2, snare(clap=True), 0.35)
        s.add(bar * 4, bass(hz(r), s.beat * 3.8), 0.55)
        s.add(bar * 4, lead(notes[2] * 4, s.beat * 1.5, "sine"), 0.5)
    return s.render()


def track_mini_quiz():
    """Ojo de estilista: jazz con swing a 110."""
    s = Song(110, 8)
    prog = [("D3", "min7"), ("G2", "7"), ("C3", "maj7"), ("A2", "7")] * 2
    walk = [0, 3, 5, 7]
    for bar, (r, k) in enumerate(prog):
        notes = chord(r, k)
        for beat in range(4):
            s.add(bar * 4 + beat, bass(hz(r) * 2 ** (walk[beat] / 12), s.beat * 0.9), 0.75)
            s.add(bar * 4 + beat, hat(), 0.4)
            s.add(bar * 4 + beat + 0.66, hat(), 0.3)
        for off in (0.66, 2.66):
            for f in notes:
                s.add(bar * 4 + off, keys(f * 2, s.beat * 0.6), 0.45)
        s.add(bar * 4 + 1, snare(), 0.25)
        s.add(bar * 4 + 3, snare(), 0.25)
    return s.render()


def track_mini_photo():
    """Foto con encuadre: pop ligero y brillante a 116."""
    s = Song(116, 8)
    prog = [("C3", "maj7"), ("A2", "min7"), ("F2", "maj7"), ("G2", "sus2")] * 2
    for bar, (root, kind) in enumerate(prog):
        notes = chord(root, kind)
        for beat in range(4):
            s.add(bar * 4 + beat, kick(), 0.55)
            s.add(bar * 4 + beat + 0.5, hat(), 0.35)
            s.add(bar * 4 + beat + 1, keys(notes[beat % len(notes)] * 2, s.beat * 0.5), 0.5)
        for off in (0.5, 1.5, 2.5, 3.5):
            note = notes[int(off * 2) % len(notes)]
            s.add(bar * 4 + off, bell(note * 4, 0.5), 0.25)
        for f in notes:
            s.add(bar * 4, pad(f * 2, s.beat * 4, 1800), 0.35)
    return s.render()


def track_mini_makeup():
    """Maquillaje rápido: pop delicado con brillo a 100."""
    s = Song(100, 8)
    prog = [("F3", "maj7"), ("D3", "min7"), ("A2", "min7"), ("C3", "maj7")] * 2
    for bar, (root, kind) in enumerate(prog):
        notes = chord(root, kind)
        for beat in range(4):
            s.add(bar * 4 + beat, kick(), 0.3)
            s.add(bar * 4 + beat + 0.5, hat(), 0.25)
            s.add(bar * 4 + beat, keys(notes[beat % len(notes)] * 2, s.beat * 0.6), 0.4)
        for i in range(8):
            s.add(bar * 4 + i * 0.5, bell(notes[i % len(notes)] * 4, 0.45), 0.18)
        for f in notes:
            s.add(bar * 4, pad(f * 2, s.beat * 4, 1500), 0.3)
    return s.render()


def sfx_note(name):
    def make():
        a = bell(hz(name), 0.35) * 1.4
        b = pluck(hz(name), 0.2, "tri") * 0.8
        out = np.zeros(max(len(a), len(b)))
        out[:len(a)] += a
        out[:len(b)] += b
        return out
    return make


def sfx_miss():
    n = int(0.25 * SR)
    t = np.arange(n) / SR
    return np.sin(2 * np.pi * (330 - 160 * t / 0.25) * t) * np.exp(-t * 10) * 0.45


# ---------- Sonidos ----------

def sfx_click():
    n = int(0.06 * SR)
    t = np.arange(n) / SR
    return np.sin(2 * np.pi * (900 + 600 * np.exp(-t * 60)) * t) * np.exp(-t * 60) * 0.5


def sfx_tap():
    return np.concatenate([pluck(hz("E6"), 0.12, "sine")]) * 1.5


def sfx_coin():
    a = bell(hz("B5"), 0.12)
    b = bell(hz("E6"), 0.5)
    return np.concatenate([a, b]) * 1.6


def sfx_fanfare():
    out = np.zeros(int(1.4 * SR))
    for i, m in enumerate(["C5", "E5", "G5", "C6"]):
        a = lead(hz(m), 0.35 if i < 3 else 0.9, "square")
        b = bell(hz(m), 0.6) * 0.5
        sig = np.zeros(max(len(a), len(b)))
        sig[:len(a)] += a
        sig[:len(b)] += b
        st = int(i * 0.12 * SR)
        out[st:st + len(sig)] += sig
    for f in chord("C4", "maj"):
        sig = pad(f * 2, 1.0, 3000)
        st = int(0.36 * SR)
        out[st:st + len(sig)] += sig
    return out / np.max(np.abs(out)) * 0.8


def write_ogg(path, x):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    pcm = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
        with wave.open(tmp.name, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp.name, "-c:a", "libvorbis", "-q:a", "4", path], check=True)
    os.unlink(tmp.name)
    print("ok", os.path.relpath(path, ROOT), round(len(x) / SR, 1), "s")


if __name__ == "__main__":
    tracks = [("title", track_title), ("city", track_city), ("date", track_date), ("contest", track_contest),
              ("mini_timing", track_mini_timing), ("mini_stars", track_mini_stars), ("mini_memory", track_mini_memory),
              ("mini_rhythm", track_mini_rhythm), ("mini_hearts", track_mini_hearts), ("mini_quiz", track_mini_quiz),
              ("mini_photo", track_mini_photo), ("mini_makeup", track_mini_makeup)]
    only = sys.argv[1:]
    for name, fn in tracks:
        if only and name not in only:
            continue
        write_ogg(os.path.join(ROOT, "music", name + ".ogg"), fn())
    sounds = [("click", sfx_click), ("tap", sfx_tap), ("coin", sfx_coin), ("fanfare", sfx_fanfare), ("miss", sfx_miss)]
    sounds += [("note_%d" % i, sfx_note(n)) for i, n in enumerate(["C5", "E5", "G5", "C6"])]
    for name, fn in sounds:
        if only and name not in only:
            continue
        write_ogg(os.path.join(ROOT, "sfx", name + ".ogg"), fn())
