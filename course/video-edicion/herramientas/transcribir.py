"""Transcribe un video a JSON (palabras con tiempos) y TXT.

Uso:
  <carpeta del curso>/.venv/bin/python -I transcribir.py <video> <salida-sin-extension>
"""
import os as _os, json as _json   # configuración del curso (04-davinci/curso.json), revisión 2026-11-14
_CURSO = _os.environ.get("CURSO_BASE") or _os.path.dirname(_os.path.dirname(_os.path.dirname(_os.path.abspath(__file__))))
_CFG = _json.load(open(_CURSO + "/04-davinci/curso.json")); PARTES = [int(k) for k in _CFG["partes"]]; NOMBRES = {int(k): v for k, v in _CFG["partes"].items()}
import os
# Modelo de Whisper: si existe la copia local (.modelos/whisper-large-v3-turbo), se usa sin red. Si no, se descarga
# de Hugging Face en CADA ejecución (~2 min): no queda en ~/.cache. Ver COMO-EDITAR-CURSOS.md E58.
_ML = (_CURSO + "/.modelos/whisper-large-v3-turbo")
MODELO_WHISPER = _ML if os.path.isfile(f"{_ML}/config.json") and os.path.isfile(f"{_ML}/weights.safetensors") else "mlx-community/whisper-large-v3-turbo"   # weights solo existe tras verificar su SHA-256
import json
import sys

import mlx_whisper

video, out = sys.argv[1], sys.argv[2]
result = mlx_whisper.transcribe(
    video,
    path_or_hf_repo=MODELO_WHISPER,
    language="es",
    word_timestamps=True,
)
with open(out + ".json", "w", encoding="utf-8") as f:
    json.dump(result, f, ensure_ascii=False, indent=1)
with open(out + ".txt", "w", encoding="utf-8") as f:
    f.write(result["text"].strip() + "\n")
words = sum(len(s.get("words", [])) for s in result["segments"])
print(f"{out}: {len(result['segments'])} segmentos, {words} palabras")
