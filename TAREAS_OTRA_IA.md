# Tareas para otra IA (cortas, una por worktree)

Lista de trabajos chicos y bien delimitados que puede hacer una IA menos potente.
Lo grande o lo que necesita decisiones de Johan está en `PENDIENTES.md` y **no** va aquí.

Antes de empezar lee `AGENTS.md` (graphify y pruebas). No cambies nada fuera de lo que pide la tarea.

## Cómo trabajar: un worktree por tarea

Desde la carpeta del proyecto (`~/Desktop/CaminoALaFama`), con `main` al día:

    git checkout main && git pull
    git worktree add ../caf-T1 -b tarea/T1-colores origin/main   # cambia T1 y el nombre
    cd ../caf-T1
    # ... trabajar solo en esa carpeta ...
    godot --headless --path . --import
    godot --headless --path . res://tests/state_test.tscn   # debe decir "state_test: OK"
    python3 tools/check_i18n.py                             # faltan: 0, filas rotas: 0
    python3 tools/gd_graph.py                               # si cambiaste código .gd
    git add -A && git commit -m "T1: ..." && git push -u origin tarea/T1-colores
    # abrir un PR a main; Johan lo revisa y lo mergea

Al terminar y mergear: `cd ~/Desktop/CaminoALaFama && git worktree remove ../caf-T1`.
Dos tareas pueden ir en paralelo en dos worktrees, salvo las que tocan el mismo archivo
(T1 y T2 tocan `data/items.json` e `i18n/content.csv`: hazlas una después de la otra).

Reglas: textos visibles siempre en `i18n/*.csv` (un texto con comas va entre comillas);
nada de texto fijo en el código; archivos chicos, una responsabilidad cada uno.

---

## T1. Dibujar ropa que ya existe en la tienda, recoloreando capas (fácil) — HECHA (PR #5)

Estas prendas están en `data/items.json` sin `"art"`, así que al ponérselas vuelve la muñeca vieja.
Se pueden sacar recoloreando una capa que ya existe, con `tools/recolor_layers.py` (no gasta IA).

| item | capa de origen | color | modo |
|---|---|---|---|
| top_tshirt_neon | camiseta_estrella | #c6ff3d | light |
| top_blouse_black | top_blusa_seda | #1f1a24 | light |
| dress_silver | vestido_ajustado_fucsia | #c9c6d6 | hue |
| dress_tropical | vestido_playa_flores | #ff8a3d | hue |
| gown_emerald, gown_rose, gown_white, gown_gold | vestido_rojo o vestido_satin_champan (prueba cuál queda mejor) | color del item | hue |
| shoes_running | tenis_blancos | #ff5c8a | light |
| shoes_sneakers_platform | tenis_blancos | #c7b2ff | light |

Pasos: agrega cada salida a `VARIANTS` (nombre de capa en español, como las demás), corre
`python3 tools/recolor_layers.py art/doll/front`, pon `"art": "<capa>"` dentro de `"garment"` del item.
Revisa cada resultado con `tests/armario_test.tscn` (deja fotos en `/tmp/shots/`).
**No** uses capas negras ni de lentejuelas como origen: quedan mal (ya se probó).
Si una queda fea, no la agregues y anótala en el PR.

## T2. Más colores de pelo largo (fácil) — HECHA (PR #5)

Ya hay castaño, negro, caramelo y rosa (`pelo_largo_*` en `recolor_layers.py`, las dos capas
atrás/adelante). Agrega rubio (#e9c67a), rojo (#a8322a) y azul (#3a6fd8) igual que los demás,
sus items `hair_long_<color>` en `data/items.json` (copia el de `hair_long_brown`, con precio y
estilo), y sus nombres en `i18n/content.csv`.

## T3. Prueba: toda capa nombrada existe (fácil) — HECHA (PR #5)

En `tests/state_test.gd` agrega una prueba: para cada item con `garment.art`, existe
`art/doll/front/<art>.png`; para el pelo, existen `<art>_atras.png` y `<art>_adelante.png`.
Si falta alguna, la prueba falla diciendo cuál. Mira cómo están hechas las otras `_test_*`.

## T4. Maquillaje rápido: Rosa y Coral se ven casi iguales (fácil) — HECHA (PR #5)

`scripts/ui/minigames/makeup_game.gd`, constante `SHADES` (línea ~9). Cambia los colores para que
Rosa sea claramente rosa, Coral claramente anaranjado y Baya claramente morado, sin cambiar nada más.
Saca una foto del minijuego para el PR.

## T5. El aviso de energía llena pasa a la partida siguiente (fácil/medio) — HECHA (PR #5)

`scripts/main.gd`: `_energy_notice_pending` (línea ~16) se marca en `_on_energy_full` y se muestra
en `_show_pending_energy_notice`. Si la energía se llena en una pantalla completa y se cierra la
partida, el aviso sale al abrir otra partida. Borra el aviso pendiente al cerrar o cambiar de
partida (busca `close_slot` con `graphify callers close_slot`).

## T6. Mascotas: limpiar el conejo y el loro (medio, solo imágenes)

`art/pets/bunny.png` tiene un borde oscuro alrededor; `art/pets/parrot.png` tiene una rama suelta.
Con Python + PIL: en el conejo, quita 1 a 2 px del borde del alfa (erosión) donde el color es casi
negro; en el loro, borra las manchas sueltas que no tocan el cuerpo (componentes conectados del
alfa, quedarse con el más grande). Guarda un antes/después para el PR. No toques las otras mascotas.

---

## No dar a la otra IA (necesitan decisión de Johan o arte nuevo)

Peinados nuevos y chaquetas/accesorios por capas (esperan hojas de IA de Johan), vestido de novia
por capas, tono de piel y caras, salón de belleza con capas, personajes nuevos, traje de Johan para
la boda, escenas por zona de 18 lugares, poses 2 a 5, parpadeo, instalar en iPhone.
