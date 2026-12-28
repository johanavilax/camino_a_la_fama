#!/usr/bin/env bash
# Exporta el juego para navegador (carpeta con index.html), con los dibujos comprimidos
# para que baje rápido en el teléfono. Trabaja en una copia: no cambia nada del proyecto.
# Al lado de la carpeta deja también camino-a-la-fama.html, todo en un archivo para abrir con doble clic.
#
#   tools/export_web.sh [carpeta_de_salida]      (por defecto ../juego_web)
#
# Necesita Godot con sus "export templates" de Web. Si Godot no está en el PATH:
#   GODOT=/Applications/Godot.app/Contents/MacOS/Godot tools/export_web.sh
set -euo pipefail

GODOT="${GODOT:-godot}"
SRC="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$SRC/../juego_web}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

(cd "$SRC" && tar cf - --exclude=.git --exclude=graphify-out --exclude=./docs --exclude='*.xcodeproj' .) | tar xf - -C "$TMP"

"$GODOT" --headless --path "$TMP" --import >/dev/null 2>&1

# Fondos, mapas y personas: WebP con pérdida. La ropa por capas queda igual (se recorta con máscaras).
python3 - "$TMP" <<'PY'
import pathlib, sys
art = pathlib.Path(sys.argv[1]) / "art"
for folder, quality in (("bg", 0.85), ("map", 0.88), ("people", 0.9)):
    for f in (art / folder).rglob("*.import"):
        t = f.read_text()
        t = t.replace("compress/mode=0", "compress/mode=1")
        t = t.replace("compress/lossy_quality=0.7", f"compress/lossy_quality={quality}")
        f.write_text(t)
PY
"$GODOT" --headless --path "$TMP" --import >/dev/null 2>&1
"$GODOT" --headless --path "$TMP" --export-release Web "$OUT/index.html"
python3 "$SRC/tools/web/single_file.py" "$OUT" "$OUT/../camino-a-la-fama.html"
ls -lh "$OUT"
