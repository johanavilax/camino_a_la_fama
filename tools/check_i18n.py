"""Revisa que cada clave de traducción usada en el código y en data/*.json exista en i18n/*.csv.

Uso: python3 tools/check_i18n.py   (sale con error si falta alguna clave o si una fila tiene comas sin comillas)
"""
import csv
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KEY = re.compile(r"^[A-Z][A-Z0-9]*(_[A-Z0-9]+)+$")

known = set()
broken = []   # filas con más columnas que "keys,es": Godot no las carga (falta poner el texto entre comillas)
for path in glob.glob(os.path.join(ROOT, "i18n", "*.csv")):
    with open(path, encoding="utf-8") as f:
        rows = list(csv.reader(f))
    for n, row in enumerate(rows[1:], 2):
        if row and len(row) != len(rows[0]):
            broken.append("%s:%d %s" % (os.path.basename(path), n, row[0]))
        if row:
            known.add(row[0])

used = set()
for path in glob.glob(os.path.join(ROOT, "scripts", "**", "*.gd"), recursive=True):
    used |= set(re.findall(r'"((?:UI|GIG)_[A-Z0-9_]+)"', open(path, encoding="utf-8").read()))


def walk(v):
    if isinstance(v, str) and KEY.match(v):
        used.add(v)
    elif isinstance(v, list):
        for x in v:
            walk(x)
    elif isinstance(v, dict):
        for x in v.values():
            walk(x)


for path in glob.glob(os.path.join(ROOT, "data", "*.json")):
    walk(json.load(open(path, encoding="utf-8")))

missing = sorted(used - known)
for k in missing:
    print("FALTA:", k)
for b in broken:
    print("COMAS SIN COMILLAS:", b)
print("claves usadas: %d, en i18n: %d, faltan: %d, filas rotas: %d" % (len(used), len(known), len(missing), len(broken)))
sys.exit(1 if missing or broken else 0)
