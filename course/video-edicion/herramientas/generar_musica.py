"""Genera la música del curso Capdesis Vim, sintetizada con ffmpeg (sin derechos de terceros).

Crea tres tipos de archivo WAV:
  - musica-fondo-90s.wav: 90 s de acordes con fundidos cruzados, normalizados a -26 LUFS.
  - musica-lista.wav: la lista "En esta parte" (lista de estructura.json, en frames a 60 fps),
    recortada desde el inicio del fondo con fundidos.
  - musica-resumen-R.wav: un archivo por cada R distinto (resumen_frames de cada parte en
    estructura.json), recortado desde el segundo 10 del fondo con fundidos.

Por defecto escribe en una carpeta temporal nueva (tempfile.mkdtemp),
nunca en 04-davinci/titulos/. Solo escribe allí si se pasa --salida con esa carpeta.

Uso: .venv/bin/python -I generar_musica.py [--salida DIR]

Lo consume resolve_externo.py, que pone musica-lista.wav y musica-resumen-R.wav en la pista de
audio A2 de la lista y del resumen de cada parte, y usa musica-fondo-90s.wav como fuente.
"""
import argparse
import json
import os
import subprocess
import tempfile

BASE = os.environ.get("CURSO_BASE") or os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SALIDA_POR_DEFECTO = None   # None = carpeta temporal nueva (tempfile.mkdtemp)

# Cuatro acordes (frecuencias en Hz) de 3.2 s cada uno, con su envolvente.
ACORDES = [(130.81, 196, 261.63, 329.63), (110, 164.81, 220, 261.63),
           (87.31, 130.81, 174.61, 220), (98, 146.83, 196, 246.94)]
SECUENCIA = [0, 1, 2, 3] * 9   # 36 segmentos: 9 vueltas de los cuatro acordes
FUNDIDO_FONDO = 0.7            # segundos de fundido cruzado entre segmentos


def ffmpeg(*args):
    subprocess.run(["ffmpeg", "-v", "error", "-y", *args], check=True)


def generar_fondo(salida, tmp):
    args = []
    for i, (a, b, c, d) in enumerate(ACORDES):
        ch = os.path.join(tmp, f"ch{i}.wav")
        expr = (f"aevalsrc='0.05*(sin(2*PI*{a}*t)+sin(2*PI*{b}*t)+0.7*sin(2*PI*{c}*t)"
                f"+0.5*sin(2*PI*{d}*t))*(1+0.1*sin(2*PI*0.4*t))':s=48000:d=3.2")
        ffmpeg("-f", "lavfi", "-i", expr, "-af", "afade=t=in:d=0.6,afade=t=out:st=2.4:d=0.8", ch)
    for k in SECUENCIA:
        args += ["-i", os.path.join(tmp, f"ch{k}.wav")]
    n = len(SECUENCIA)
    f = f"[0][1]acrossfade=d={FUNDIDO_FONDO}[x1]"
    f += "".join(f";[x{k - 1}][{k}]acrossfade=d={FUNDIDO_FONDO}[x{k}]" for k in range(2, n))
    f += (f";[x{n - 1}]pan=stereo|c0=c0|c1=c0,aecho=0.5:0.4:180:0.25,lowpass=f=2500,"
          f"aformat=sample_fmts=s32,loudnorm=I=-26:TP=-8:LRA=7")
    ffmpeg(*args, "-filter_complex", f, "-ar", "48000", "-c:a", "pcm_s24le", salida)


def cortar(fondo, salida, inicio_s, frames):
    dur = frames / 60
    ffmpeg("-ss", str(inicio_s), "-i", fondo, "-t", f"{dur:.4f}",
           "-af", f"afade=t=in:d=0.6,afade=t=out:st={dur - 1.0:.3f}:d=1.0",
           "-ar", "48000", "-c:a", "pcm_s24le", salida)


def main():
    ap = argparse.ArgumentParser(description="Genera la música sintetizada del curso Capdesis Vim.")
    ap.add_argument("--salida", default=SALIDA_POR_DEFECTO,
                    help="carpeta donde escribir los WAV (por defecto, una carpeta temporal nueva)")
    opts = ap.parse_args()

    with open(os.path.join(BASE, "04-davinci", "estructura.json"), encoding="utf-8") as fh:
        est = json.load(fh)
    lista = est["lista"]
    resumenes = sorted({int(p["resumen_frames"]) for p in est["partes"].values()})

    salida = os.path.abspath(opts.salida) if opts.salida else tempfile.mkdtemp(prefix="musica-")
    print("salida:", salida)
    os.makedirs(salida, exist_ok=True)
    fondo = os.path.join(salida, "musica-fondo-90s.wav")
    with tempfile.TemporaryDirectory() as tmp:
        generar_fondo(fondo, tmp)
    cortar(fondo, os.path.join(salida, "musica-lista.wav"), 0, lista)
    for r in resumenes:
        cortar(fondo, os.path.join(salida, f"musica-resumen-{r}.wav"), 10, r)
    print("generado en", salida)
    for nombre in sorted(os.listdir(salida)):
        if nombre.startswith("musica-"):
            print(" ", nombre)


if __name__ == "__main__":
    main()
