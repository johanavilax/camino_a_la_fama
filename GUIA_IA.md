# Guía para otra IA (o persona) que tome este proyecto

Esta guía es para seguir el trabajo sin tener que preguntar todo de nuevo. Léela entera antes de tocar
algo. La lista de lo que falta está en `PENDIENTES.md`, y la estructura del código en `README.md`.

## 1. La idea

- **Camino a la Fama** es un juego de celebridad para celular hecho en **Godot 4**. Johan lo hace como
  **regalo privado para su novia, Laura**. No se va a publicar. Johan además quiere aprender con él.
- Es del mismo género que los juegos de "vida de famosa": trabajos, citas, ropa, fama, ciudades,
  casa, mascotas y boda.
- **Regla firme:** es un juego **original**. No copies el nombre, los personajes, la historia, el arte
  ni el aspecto de ningún juego existente, aunque te lo pidan. Johan ya lo aceptó.
- La protagonista se llama **Laura** por defecto (se puede cambiar el nombre). La ciudad principal es
  **Brillo Bay**. Hay 4 ciudades: brillo, esmeralda, aurora y lumiere.
- **Personas reales en el juego:**
  - **Johan** es el novio final: el único con quien hay noviazgo, compromiso y boda
    (`data/life.json` → `romance.the_one`).
  - Las amigas reales de Laura: **Mafe** (la mejor amiga), Isabela, Andrea, Alejandra, Alejandra S. y
    Valentina (id `valen`).
  - **Sam** es un chico de estilo alternativo.
  - Las mascotas reales: el schnauzer **Zeus** y las gatas **Panelita**, **Madrigal** y **Sara**.
  - Sus caras son inventadas. Si Johan describe cómo son, hay que redibujarlos.
- **Gustos de Johan:**
  - Juego horizontal (1920x1080).
  - Energía generosa: máximo 50, +1 cada 20 s.
  - Estilo glam, con estrellas y dorado. Nada genérico ni con "cajitas".
  - Código limpio y bien separado: modelos, i18n y una responsabilidad por archivo.
  - Escribe en español informal. Responde en español.

## 2. Dónde está todo

- **Copia de trabajo de Johan:** `~/Desktop/CaminoALaFama` en su Mac. Él abre el proyecto con
  **Godot 4.8**.
- El editor 4.8 reescribe `project.godot`. No lo pises: si cambias autoloads, junta los cambios a mano.
- No copies los archivos `.import`, `.translation` ni `.godot/`. Godot los regenera.
- Las pruebas de esta sesión se corrieron con Godot 4.3 en Linux: `/tmp/godot/godot`, sin pantalla,
  con xvfb para las capturas.

## 3. Cómo está hecho el código (resumen; el detalle está en README.md)

- **UI hecha en código.** Cada pantalla es una clase en `scripts/screens/` que hereda de `Screen`,
  con `build()` y `background()`.
- **Datos en `data/*.json`** y **todos los textos en `i18n/*.csv`** (columnas `keys,es`). En el JSON
  solo van claves. `python3 tools/check_i18n.py` revisa que no falte ninguna.
- **Autoloads:** `Settings`, `Db` (carga los datos en modelos `Resource` de `scripts/models/`),
  `GameState`, `Sound` y `Fx`.
- **GameState** es una composición de partes en `scripts/state/` que heredan de `StatePart`
  (energy, fame, wardrobe, relationships, work, agenda, home, pets, beauty, feed, events…).
  Cada parte guarda y carga su trozo de la partida. `SaveGame` escribe un solo diccionario.
  Hay 3 espacios de partida (`SaveSlots`).
- **Personajes:**
  - `data/characters.json` tiene, para cada uno, su `look` (muñeca dibujada con código),
    su `schedule` (dónde está en la mañana, tarde y noche) y si se puede tener citas con él (`dateable`).
  - En las escenas se muestra el dibujo IA con `PersonArt.full()` y `PersonArt.portrait()`.
  - Si una persona no tiene dibujo, se usa la muñeca (`DollView`).
- **Laura** en las escenas usa `GameState.art_id()`: el dibujo `laura_<estilo>` del estilo que más
  lleva puesto, o `laura_novia` con el vestido de novia. El Armario, la Tienda, el Creador y el Salón
  todavía usan la muñeca de código. Esto es lo pendiente más grande: ver `PENDIENTES.md`, punto 1.
- **Minijuegos:**
  - Están en `scripts/ui/minigames/`. La base `MiniGame` tiene `KINDS`, `BPM` (el ritmo de cada uno)
    y `track()`.
  - Cada tarea tiene siempre el mismo minijuego, elegido con `kind_for` (por hash).
  - Cada partida gasta 1 de energía y avanza la tarea 1 + score pasos (score de 0 a 2).
- **Descanso:** un trabajo no se repite hasta 4 h después y una cita hasta 8 h después
  (`config.json` → `repeat_hours`). Los trabajos de la agenda de Dex no tienen descanso.

## 4. Cómo se generan las imágenes

Todo es gratis y corre en la CPU. Hay dos tipos de arte.

### 4a. Arte vectorial (botones, fondos, mapas, casas)

Cada herramienta escribe un SVG en Python y lo convierte a PNG con **cairosvg**.

| Herramienta | Qué dibuja |
|---|---|
| `tools/make_ui.py` | botones 9-patch, marcos, íconos del menú, estrella y destello (`art/ui`) |
| `tools/make_maps.py` | los mapas de las ciudades (`art/map`) |
| `tools/make_home.py` | las casas, los muebles y las 5 mascotas viejas (`art/home`, `art/decor`, `art/pets`) |

Los fondos de los lugares (`art/bg/<lugar>.png`, 1920x1080) salen de los SVG de `art/src`.
Algunos lugares ya tienen escenas de IA por zona: `art/bg/<lugar>_1.png` a `_3.png`, hechas con
`tools/make_locations.py <lugar>` (SDXL-Turbo, 1024x576). `App.zoom_location_bg` usa la escena
de la zona si existe, y si no, el recorte con zoom del fondo de siempre. Ya están Café Luna, Estudio,
Playa y Club; faltan los demás (`PENDIENTES.md`, punto 5). Revisa cada escena: a veces la IA
dibuja gente aunque el prompt diga "no people", y esa gente queda detrás de los personajes.

### 4b. Personas y mascotas con IA: `tools/make_people.py`

- **Modelo:** **SDXL-Turbo** (`stabilityai/sdxl-turbo`, pesos abiertos, gratis, en Hugging Face).
  - 2 pasos, `guidance_scale=0`. Personas a 512x896, mascotas a 512x512.
  - Tarda unos 35 a 60 s por imagen en la CPU.
  - La primera carga del modelo tarda 1 a 3 minutos.
- **Instalación:** `pip install torch diffusers transformers accelerate scipy pillow`.
  - Instala torch desde PyPI. En el contenedor, `download.pytorch.org` estaba bloqueado.
  - Si Hugging Face falla al bajar el modelo, usa `HF_HUB_DISABLE_XET=1`.
- **Uso:**
  - `python3 tools/make_people.py johan mafe` dibuja algunas personas.
  - `SEED=3 python3 tools/make_people.py leo` dibuja otra versión de una persona.
  - `python3 tools/make_people.py --pets cat bunny` dibuja mascotas.
- **El prompt:**
  - `PROMPT` es la plantilla y `PEOPLE` tiene la descripción de cada persona.
  - El fondo va **al principio** ("on plain bright green background").
  - El prompt tiene que medir **menos de 77 tokens de CLIP**. Si es más largo, se corta el final.
  - `NO_PROPS` agrega "no props" para que no salgan objetos alrededor.
  - Laura tiene un prompt base (`LAURA`) y una versión por estilo (`laura_casual`, etc.).
- **Recorte del fondo** (`cut_background`):
  - Se quita el color del borde y su sombra, empezando desde el borde.
  - Se quitan también los huecos cerrados del color del fondo, por ejemplo entre las piernas.
  - Se queda solo la figura más grande y se le baja el verde que rebota en los bordes.
  - Los personajes con ropa verde van en `SOLID`, para que no les abra agujeros en la ropa.
- **Elegir la mejor versión:** genera 2 o 3 semillas por persona. Junta los resultados con
  `python3 tools/contact_sheet.py hoja.jpg art/people/*.png`. El fondo de la hoja es magenta, así se
  notan los restos de verde y los huecos. Guarda la semilla elegida en `SEEDS` (o `PET_SEEDS`).
- **Problemas comunes:** salen objetos (tablas de surf, estantes), ropa verde con huecos o personajes
  sin camisa. La solución es cambiar el prompt ("standing, empty hands", "no props") o probar otra
  semilla.
- **No uses** el modelo de quitar fondos RMBG-1.4 (`trust_remote_code`): el sistema de permisos lo
  bloqueó.
- Para los clientes de los trabajos existen `client_<estilo>_<a-d>`, y `PersonArt.client_for(job.id, estilo)`
  elige uno.

## 5. Música y sonidos: `tools/make_music.py`

- Es síntesis propia con numpy y se exporta a ogg con ffmpeg. Todo es original.
- Hay una función por pista:
  - `title`, `city`, `date` y `contest`;
  - `mini_<tipo>` para cada minijuego, con el mismo BPM que `MiniGame.BPM`.
- Los sonidos son `click`, `tap`, `coin`, `fanfare`, `miss` y `note_0` a `note_3`.
- `python3 tools/make_music.py mini_quiz note_0` hace solo las pistas que nombres.
- `Screen.music()` elige la pista de cada pantalla. El minijuego cambia la música al abrirse y la
  devuelve al cerrarse.

## 6. Pruebas (que no fallen)

```
godot --headless --path . --import                       # registra clases e imágenes nuevas
godot --headless --path . res://tests/state_test.tscn    # tiene que decir "state_test: OK"
xvfb-run -a -s "-screen 0 2000x1200x24" godot --path . --rendering-driver opengl3 \
      --resolution 1920x1080 res://tests/shot.tscn       # capturas en /tmp/shots, sin "SCRIPT ERROR"
godot --path . res://tests/cast_test.tscn                # fila de personajes (/tmp/cast.png)
python3 tools/check_i18n.py                              # faltan: 0, filas rotas: 0
```

- `state_test` revisa las reglas:
  - energía, tienda, trabajos y descanso, misiones, historias, casa, mascotas, salón y redes;
  - noviazgo solo con Johan;
  - que cada personaje y cada estilo tengan su dibujo;
  - los puntajes y la música de los minijuegos;
  - guardar y cargar la partida.
- `shot` recorre unas 47 pantallas y al final imprime `pareja=johan etapa=3`.
- Mira las capturas antes de entregar. Un error visual no hace fallar las pruebas.
- La clase de un archivo nuevo no existe hasta que corres `--import`.

## 6b. graphify: entender el código sin leerlo entero

Para gastar menos tokens, lee `AGENTS.md`: explica cómo usar el grafo del código de
[graphify](https://github.com/Graphify-Labs/graphify). graphify no entiende GDScript, así que
`tools/gd_graph.py` agrega los `.gd` al grafo. Se arma con `python3 tools/gd_graph.py`
(necesita `uv tool install graphifyy`) y queda en `graphify-out/` (no va a git).

## 7. Cómo trabajar con Johan

- Escribe corto, en español, con el resultado primero y una imagen de antes y después.
- Él suele mandar varios pedidos seguidos. Anótalos todos y avisa cuál haces primero.
- Si algo pide copiar un juego existente, ofrece una versión original del mismo tipo.
- Después de cambiar algo, copia a su Mac solo los archivos que cambiaron, sin `.import` y sin
  `project.godot`, y dile que abra Godot para que importe lo nuevo.
- Su carpeta es un repositorio git. Trabaja en una rama (`feature/...`), nunca directo en `main`,
  y haz commits chicos con un mensaje claro.
- **Instalar en iPhone:**
  1. Instalar Xcode y agregar el Apple ID en Settings → Accounts (Personal Team gratis).
  2. En Godot, bajar las plantillas de exportación de la 4.8.
  3. Project → Export → iOS, con Bundle ID y Team ID, y elegir Export Project.
  4. Abrir el `.xcodeproj` y activar la firma automática.
  5. Activar el Modo de desarrollador en el iPhone y presionar ▶️ en Xcode.
  Con la cuenta gratis, la app deja de abrir a los 7 días y hay que instalarla de nuevo.
