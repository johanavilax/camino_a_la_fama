"""Agrega el código GDScript (.gd) al grafo de graphify.

graphify (https://github.com/Graphify-Labs/graphify) arma un grafo del proyecto para que una IA
pregunte por la estructura en vez de leer archivos enteros, y así gaste menos tokens.
graphify no entiende GDScript, así que este script lee los .gd (class_name, extends, señales,
funciones y quién llama a quién) y los agrega al graph.json que graphify ya hizo
con los .py y los .md. Luego graphify vuelve a agrupar y escribe el reporte.

Uso (desde la raíz del proyecto, con graphify instalado: uv tool install graphifyy):
  python3 tools/gd_graph.py            # graphify update . + agrega los .gd + reagrupa
  python3 tools/gd_graph.py --solo-gd  # solo agrega los .gd al graph.json que ya existe

Después: graphify query "cómo se guarda la partida", graphify outline scripts/state/home.gd,
graphify callers place, graphify explain "GameState"...
"""
import glob
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "graphify-out", "graph.json")
DIRS = ["scripts", "tests"]

CLASS = re.compile(r"^class_name\s+(\w+)", re.M)
EXTENDS = re.compile(r"^extends\s+(\w+)", re.M)
SIGNAL = re.compile(r"^signal\s+(\w+)", re.M)
FUNC = re.compile(r"^(static\s+)?func\s+(\w+)\s*\(")
INNER = re.compile(r"^class\s+(\w+)")
DOT_CALL = re.compile(r"\b([A-Z]\w*)\.(\w+)\s*\(")
DOT_PART_CALL = re.compile(r"\b(GameState)\.(\w+)\.(\w+)\s*\(")
NAME = re.compile(r"\b([A-Z][A-Za-z0-9]+)\b")
LOCAL_CALL = re.compile(r"(?<![\w.])(\w+)\s*\(")


def node_id(*parts: str) -> str:
    return "gd_" + "_".join(re.sub(r"\W+", "_", p).strip("_").lower() for p in parts if p)


def autoloads() -> dict:
    """Nombre del autoload -> archivo .gd (de project.godot)."""
    found = {}
    text = open(os.path.join(ROOT, "project.godot"), encoding="utf-8").read()
    for name, path in re.findall(r'^(\w+)="\*res://([^"]+)"', text, re.M):
        found[name] = path
    return found


def parse(path: str) -> dict:
    rel = os.path.relpath(path, ROOT).replace(os.sep, "/")
    text = open(path, encoding="utf-8").read()
    lines = text.split("\n")
    info = {"file": rel, "class": None, "extends": None, "signals": [], "funcs": []}
    m = CLASS.search(text)
    info["class"] = m.group(1) if m else None
    m = EXTENDS.search(text)
    info["extends"] = m.group(1) if m else None
    for i, line in enumerate(lines, 1):
        s = SIGNAL.match(line)
        if s:
            info["signals"].append((s.group(1), i))
        f = FUNC.match(line)
        if f:
            info["funcs"].append({"name": f.group(2), "line": i, "body": []})
        elif info["funcs"] and (line.startswith("\t") or not line.strip()):
            info["funcs"][-1]["body"].append((i, line))
    return info


def build() -> tuple[list, list]:
    files = []
    for d in DIRS:
        files += sorted(glob.glob(os.path.join(ROOT, d, "**", "*.gd"), recursive=True))
    infos = [parse(p) for p in files]
    loads = autoloads()
    by_class = {}      # nombre de clase o autoload -> info
    for info in infos:
        if info["class"]:
            by_class[info["class"]] = info
    for name, path in loads.items():
        for info in infos:
            if info["file"] == path:
                by_class[name] = info

    nodes, edges = [], []

    def add_node(nid, label, rel, line, kind="code", **extra):
        n = {"id": nid, "label": label, "norm_label": label.lower(), "file_type": kind,
             "source_file": rel, "source_location": "L%d" % line, "_origin": "gdscript"}
        n.update(extra)
        nodes.append(n)

    def add_edge(a, b, relation, rel, line, score=1.0):
        edges.append({"source": a, "target": b, "relation": relation, "_origin": "gdscript",
                      "confidence": "EXTRACTED" if score >= 1.0 else "INFERRED",
                      "confidence_score": score, "source_file": rel,
                      "source_location": "L%d" % line, "weight": 1.0})

    def file_node(info):
        return node_id(info["file"])

    def func_node(info, fname):
        return node_id(info["file"], fname)

    for info in infos:
        rel = info["file"]
        fid = file_node(info)
        add_node(fid, os.path.basename(rel), rel, 1)
        owner = fid
        if info["class"]:
            owner = node_id(rel, "class", info["class"])
            add_node(owner, info["class"], rel, 1, _callable=True, _callable_class=True,
                     metadata={"type_path": info["class"], "extends": info["extends"]})
            add_edge(fid, owner, "contains", rel, 1)
        for sig, line in info["signals"]:
            sid = node_id(rel, "signal", sig)
            add_node(sid, "signal " + sig, rel, line)
            add_edge(owner, sid, "contains", rel, line)
        for f in info["funcs"]:
            add_node(func_node(info, f["name"]), f["name"] + "()", rel, f["line"], _callable=True)
            add_edge(owner, func_node(info, f["name"]), "method" if info["class"] else "contains", rel, f["line"])

    known_ids = {n["id"] for n in nodes}
    owners = {}
    for info in infos:
        owners[info["file"]] = node_id(info["file"], "class", info["class"]) if info["class"] else file_node(info)

    for info in infos:
        rel = info["file"]
        ext = info["extends"]
        if ext in by_class:
            add_edge(owners[rel], owners[by_class[ext]["file"]], "inherits", rel, 1)
        own_funcs = {f["name"] for f in info["funcs"]}
        for f in info["funcs"]:
            src = func_node(info, f["name"])
            seen = set()
            for line_no, line in f["body"]:
                code = line.split("#")[0]
                for part, sub, meth in DOT_PART_CALL.findall(code):
                    for cand in by_class.values():
                        tid = func_node(cand, meth)
                        if tid in known_ids and cand["file"].startswith("scripts/state/") and (tid, "calls") not in seen:
                            seen.add((tid, "calls"))
                            add_edge(src, tid, "calls", rel, line_no, 0.8)
                for cls, meth in DOT_CALL.findall(code):
                    target = by_class.get(cls)
                    if target:
                        tid = func_node(target, meth)
                        if tid in known_ids and (tid, "calls") not in seen:
                            seen.add((tid, "calls"))
                            add_edge(src, tid, "calls", rel, line_no)
                for name in NAME.findall(code):
                    target = by_class.get(name)
                    if target and target is not info and (name, "ref") not in seen:
                        seen.add((name, "ref"))
                        add_edge(src, owners[target["file"]], "references", rel, line_no)
                for name in LOCAL_CALL.findall(code):
                    if name in own_funcs and name != f["name"] and (name, "local") not in seen:
                        seen.add((name, "local"))
                        add_edge(src, func_node(info, name), "calls", rel, line_no)
    return nodes, edges


def graphify(*args: str) -> None:
    subprocess.run(["graphify", *args], cwd=ROOT, check=True)


def main() -> None:
    if "--solo-gd" not in sys.argv:
        graphify("update", ".", "--force")
    with open(OUT, encoding="utf-8") as f:
        graph = json.load(f)
    graph["nodes"] = [n for n in graph["nodes"] if n.get("_origin") != "gdscript"]
    graph["links"] = [e for e in graph["links"] if e.get("_origin") != "gdscript"]
    nodes, edges = build()
    graph["nodes"] += nodes
    graph["links"] += edges
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(graph, f, ensure_ascii=False, indent=1)
    print("GDScript: %d nodos, %d relaciones agregadas" % (len(nodes), len(edges)))
    if "--solo-gd" not in sys.argv:
        graphify("cluster-only", ".", "--no-label")


if __name__ == "__main__":
    main()
