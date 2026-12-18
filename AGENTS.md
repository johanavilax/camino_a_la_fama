# Instrucciones para IAs que trabajen en este proyecto

Lee primero `GUIA_IA.md` (la idea, los límites y cómo está hecho) y `PENDIENTES.md` (qué falta).
Si eres una IA para tareas cortas, toma una de `TAREAS_OTRA_IA.md` (una por worktree).

## graphify: mirar el grafo antes de leer archivos (ahorra tokens)

Este proyecto tiene un grafo del código en `graphify-out/` (clases, funciones, quién llama a quién
y las secciones de los .md). Se arma con:

    python3 tools/gd_graph.py

graphify por sí solo no entiende GDScript: `graphify update .` solo ve los .py y los .md.
Por eso, después de cambiar código, corre `python3 tools/gd_graph.py` (no `graphify update .`).
No usa ninguna IA ni gasta tokens.

Reglas:
- Si existe `graphify-out/graph.json`, úsalo antes del primer grep, búsqueda o lectura de un archivo
  de código. Para algo puntual usa los comandos cortos que responden con `archivo:línea`:
  `graphify def NOMBRE`, `graphify callers NOMBRE` / `graphify callees NOMBRE`,
  `graphify chain DESDE HASTA`, `graphify outline ARCHIVO`.
  Cuando un nombre se repite en varios archivos, usa `ruta::Nombre`
  (por ejemplo `graphify explain "scripts/state/home.gd::Home"`).
- Para una pregunta amplia sobre cómo una función del juego cruza varios archivos:
  `graphify query "<pregunta>"`. Para relaciones: `graphify path "A" "B"`.
  Para leer una sección de un .md sin abrirlo entero: `graphify section "<título>"`.
- Lee los archivos solo en las líneas que esos comandos señalan.
- Lee `graphify-out/GRAPH_REPORT.md` solo para una revisión general de la arquitectura.
- Las carpetas `data/`, `i18n/` y `art/` no están en el grafo (ver `.graphifyignore`):
  búscalas con grep.

## Antes de entregar

    godot --headless --path . --import
    godot --headless --path . res://tests/state_test.tscn   # tiene que decir "state_test: OK"
    python3 tools/check_i18n.py                             # faltan: 0, filas rotas: 0

En los CSV de `i18n/`, un texto con comas va entre comillas, o Godot no carga esa fila.
