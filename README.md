# Camino a la Fama

Juego de vida de famosa hecho en Godot 4 (horizontal, 1920x1080).

## Carpetas

```
data/            Datos del juego en JSON, un archivo por tipo (los textos son CLAVES)
  cities.json        ciudades
  locations.json     lugares (con su punto en el mapa y sus trabajos)
  jobs.json          trabajos
  dates.json         citas (un trabajo con "character")
  items.json         ropa y peinados (con su "garment": forma + color)
  characters.json    chicos para citas y elenco (con su "look" y su horario)
  story.json         intro, capítulos, misiones y eventos de rango
  side_stories.json  historias cortas que pasan de un personaje a otro
  ranks.json  celebrities.json  contest.json  gigs.json  config.json
  life.json          "Mi vida": casas y sus lugares para muebles, muebles, mascotas,
					 regalo diario (7 días), salón de belleza, eventos semanales,
					 noviazgo/compromiso/boda y redes sociales
i18n/            Textos (traducciones de Godot, formato CSV: keys,es)
  ui.csv             botones, avisos y frases de la interfaz (UI_...)
  content.csv        nombres de lugares, ropa, personajes, trabajos...
  story.csv          diálogos y misiones
scripts/
  autoload/
	settings.gd      "Settings": ajustes del teléfono (música, sonidos, última partida)
	game_db.gd       "Db": lee data/ y crea los modelos (solo lectura)
	game_state.gd    "GameState": la partida. Está compuesta por las partes de state/
					 y solo tiene las acciones que tocan varias partes (trabajar, comprar,
					 viajar, concursar, misiones) y el guardado en el espacio de partida abierto
	sound.gd         "Sound": música de fondo (con fundido) y sonidos
  state/           Partes de la partida (heredan de StatePart, cada una guarda lo suyo):
				   Energy, Fame (dinero, estrellas, fans, rango), Wardrobe (ropa),
				   Relationships, Work (trabajo activo), Agenda (encargos de Dex),
				   StoryProgress (misiones), ContestRecord (duelos), Clock (la hora, el día
				   y la semana), y las de "Mi vida": Daily (regalo diario), Beauty (salón),
				   Home (casas y muebles), Pets, Events (evento de la semana), Feed (redes)
  models/          Clases de datos (Resource): CityData, LocationData, JobData, JobTask,
				   ClothingItem, Garment, Look, CharacterData, MissionData,
				   DialogueLine, RankData, CelebrityData, ContestTier, ContestTheme, SlotData;
				   y resultados de una jugada: ContestResult, JobRewards
  systems/         Lógica aparte: SaveGame (leer/escribir el archivo), SaveSlots (3 partidas), GigFactory (Agenda),
				   ContestJudge (duelos)
  ui/              Piezas visuales: UI (kit de estilos), CityMapView (mapa),
				   OverlayLayer (ventanas), TopBar, JobCard, TaskCard, SpeechBubble,
				   StoryDirector (intro, misiones, avisos de premios y rangos)
	doll/          La muñeca: DollView (el nodo) elige quién dibuja; FigurePainter (base con
				   las ayudas de dibujo), FemaleFigure (cuerpo, cara, cabello),
				   Clothes (ropa), MaleFigure (chicos), LayeredFigure (Laura por piezas)
  screens/         Una clase por pantalla (heredan de Screen): TitleScreen (inicio), SlotsScreen
				   (partidas), CreatorScreen (crear a la protagonista), MapScreen, LocationScreen,
				   JobScreen, WardrobeScreen, DatesScreen, TravelScreen, StoryScreen,
				   ContestScreen, RankingScreen, ProfileScreen; "Mi vida": LifeScreen (centro),
				   HomeScreen, SalonScreen, PetScreen, EventScreen, FeedScreen (redes)
  main.gd          App: el marco (barra, menú, fondo) y la navegación entre pantallas
audio/music/     Música (title, city, date, contest) y audio/sfx/ sonidos; los crea tools/make_music.py
art/  fonts/  scenes/  tests/  tools/
```

## Cómo agregar cosas

- **Un texto nuevo:** agrega una fila en el CSV que toque (`CLAVE,texto`) y úsalo con `UI.t("CLAVE")`
  (o `tr()` dentro de un modelo). `{name}` se cambia por el nombre de la protagonista.
- **Otro idioma:** agrega una columna al CSV (por ejemplo `en`) y Godot la usa según el idioma.
- **Una prenda:** una entrada en `data/items.json` (con su `slot`) + su nombre en `i18n/content.csv`.
  Las formas que se saben dibujar están en `scripts/ui/doll/clothes.gd`, una función por hueco.
- **Laura por piezas (capas PNG):** cada pose tiene su carpeta `art/doll/<pose>/` (ver
  `data/poses.json`) con capas de 460 x 960 que se ponen una encima de otra: `base`, el peinado
  en dos capas (`<art>_atras` y `<art>_adelante`) y una por prenda. Para que una prenda use su
  dibujo, pon `"art": "<nombre del png>"` en su `garment`. Si algo de lo que lleva puesto no tiene
  dibujo, la muñeca vuelve a la versión dibujada a mano (`LayeredFigure.can_draw`). Los
  accesorios son la excepción: uno sin dibujo simplemente no se ve. Los de cintura y cuello van
  bajo el pelo de adelante; pulsera, bolso, aretes, lentes y sombrero van encima
  (`ACC_UNDER_HAIR` / `ACC_OVER_HAIR`).
  Herramientas: `tools/fit_clothes_sheet.py` acomoda una hoja de ropa de IA (fondo verde) al
  cuerpo, con los puntos de cada hoja en `tools/clothes_sheets/`; `tools/recolor_layers.py` saca
  colores nuevos sin IA; los tacones rojos, dorados y plateados salen de `tacones_negros` (modo "dark" de `recolor_layers.py`); `tools/clean_shoe_bottom.py` quita fondo pegado bajo una suela. Los peinados
  (`clothes_sheets/hoja8.py`) se separan solos en atrás/adelante y tapan el pelo pegado de la base
  (a la base se le quitó el moño con `tools/remove_base_bun.py`); `tools/fill_shoulder_gaps.py`
  tapa la piel que asomaba en los hombros de la camiseta.
  Prueba con capturas: `tests/armario_test.tscn`.
- **Salón en la Laura por capas:** `Look.salon` dice qué se cambió; `LayeredFigure` pinta labios,
  sombra y rubor con las máscaras de `tools/make_face_masks.py` y tiñe el pelo (`_dye`). Prueba: `tests/salon_test.tscn`.
- **Pelucas:** `tools/clear_wig_faces.py` borra el pelo de las pelucas que tapaba la cara.
- **Tono de piel y cara:** cada cara de `config.json` → `faces` puede tener `art` = un cuerpo entero
  (`base_piel_1..6`, hoja 12 de IA, acomodados a la base con `tools/fit_skin_sheet.py`). `FaceData`
  lo pasa a `Look.body_art` y `LayeredFigure` lo dibuja en lugar de `base`; la ropa, los brazos y el
  maquillaje usan las mismas máscaras porque el cuerpo cae en el mismo lugar. Prueba: `tests/faces_test.tscn`.
- **Traje de Johan en la boda:** `life.json` → `romance.groom_suits` (dibujos `art/people/johan_boda_N`,
  cortados con `tools/cut_people_sheet.py`); Citas pide elegirlo antes de la boda y se guarda en
  `Relationships.groom_suit`. Prueba: `tests/boda_test.tscn`.
- **Animaciones (solo código):** `DollView` respira, se balancea y, en la muñeca grande
  (`hair_moves`), mece el pelo por capas (`LayeredFigure.hair_sway`). `cheer()` = saltito al tocarla
  (`make_tappable()`) o al conseguir algo (`GameState.got_something`), con los brazos arriba: `LayeredFigure`
  corta los brazos con las máscaras de `tools/make_arm_masks.py` y los gira desde el hombro.
  `twirl()` = vuelta con estrellas al cambiar de ropa. Cuadros: `tests/anim_test.tscn`.
- **Escenarios:** `art/bg/<lugar>.png` (1920 x 1080). Los 22 actuales salen de una hoja de IA,
  agrandados 4x con Real-ESRGAN anime (`tools/upscale_scenes.py`). Cada lugar tiene además
  `<lugar>_1..3`, una escena por zona, que se muestra entera; las de una hoja por ciudad
  (`tools/scene_sheets/`, filas = lugares, columnas = zonas) se cortan con `tools/cut_zone_scenes.py`.
- **Huecos de ropa** (`data/config.json` → `slots`, agrupados en `slot_groups` para las pestañas):
  Peinado · Ropa (parte de arriba, parte de abajo, vestidos, chaquetas) · Zapatos ·
  Accesorios (aretes, collares, lentes, sombreros, bolsos, pulseras, cinturones).
  Un vestido tapa arriba y abajo; los huecos `optional` se pueden quitar. Un hueco nuevo necesita
  su entrada en `slots`, su nombre `SLOT_...` y su función en `Clothes` (y su lugar en `FemaleFigure.paint`).
- **Un lugar:** entrada en `data/locations.json`, su fondo en `art/bg/`, sus textos en `content.csv`,
  y vuelve a generar los mapas con `python3 tools/make_maps.py` para darle su dibujo y su punto.
- **Una persona:** `data/characters.json` con su `look` y su `schedule` (dónde está de
  mañana, tarde y noche; puede ser en otra ciudad). `"dateable": true` + su cita en `data/dates.json`
  para los chicos; el elenco (`"dateable": false`) tiene una frase por momento del día.
- **Una historia entre personajes:** `data/side_stories.json`. Cada paso es hablar con alguien
  (`who`), a veces con una condición (`need`: look de un estilo, pagar, o afecto), y el siguiente
  paso es con otra persona. Los textos van en `i18n/story.csv` (`SIDE_...`).
- **Una misión:** `data/story.json` (`goal` dice qué hay que lograr) + sus textos en `story.csv`.
- **Un mueble, una casa o una mascota:** su entrada en `data/life.json`, su nombre en
  `content.csv` (`DECOR_...`, `HOME_...`, `PET_...`) y su dibujo en `tools/make_home.py`
  (`python3 tools/make_home.py` crea art/home, art/decor y art/pets). Cada casa dice en `spots`
  dónde va cada tipo de mueble: `[x, y del piso, alto]` en fracciones del cuarto.
- **El dibujo de una persona:** su descripción en `tools/make_people.py` (`PEOPLE`), y
  `python3 tools/make_people.py <id>` la dibuja con IA en `art/people/<id>.png`. Las pantallas
  la muestran con `PersonArt.full()` / `PersonArt.portrait()`; si no hay dibujo, sale la muñeca.
  Los clientes de los trabajos son `client_<estilo>_<a-d>` (`PersonArt.client_for`).
- **Un minijuego:** una clase en `scripts/ui/minigames/` que herede de `MiniGame`, llame
  `finish(score)` (0 a 2) y se agregue en `MiniGame.KINDS` y `MiniGame.create()`, con sus textos
  `MINI_<TIPO>_TITLE` / `MINI_<TIPO>_HINT` en `ui.csv`. Cada tarea tiene siempre el mismo
  (`MiniGame.kind_for`); cada partida gasta 1 de energía y avanza 1 + score pasos.
  Cada uno tiene su música `audio/music/mini_<tipo>.ogg` (en `tools/make_music.py`) y su ritmo en `MiniGame.BPM`.
- **Descanso de trabajos y citas:** `data/config.json` → `repeat_hours` (horas antes de repetir uno).
- **El novio final:** `data/life.json` → `romance.the_one` (hoy `johan`). Solo él puede pasar a
  novio, prometido y esposo; con los demás hay citas y afecto, pero no noviazgo.
- **Un evento semanal:** `data/life.json` → `events` (meta, 3 etapas y premios; una prenda
  `"exclusive": true` de `items.json` no se vende en la tienda). Rotan cada lunes.
- **Una pantalla:** una clase nueva en `scripts/screens/` que herede de `Screen`
  e implemente `build()` y `background()`; se abre con `app.go(MiPantalla.new())`.

## Herramientas

- `python3 tools/make_ui.py` dibuja los botones brillantes con estrellas, los marcos dorados y los íconos del menú (art/ui/).
- `python3 tools/make_home.py` dibuja las casas, los muebles y las mascotas (art/home, art/decor, art/pets).
- `python3 tools/make_people.py` dibuja a las personas con SDXL-Turbo, un modelo de IA gratis y
  de pesos abiertos que corre en la CPU (~35 s por persona; necesita torch, diffusers, transformers,
  scipy). Dibuja sobre fondo verde y lo recorta solo. `SEEDS` guarda la versión elegida de cada una;
  `SEED=3 python3 tools/make_people.py leo` prueba otra.
- `python3 tools/make_music.py` compone la música y los sonidos (necesita numpy y ffmpeg).
  Cada pantalla elige su música con `music()` ("title", "city", "date", "contest").
- **Caras:** `data/config.json` → `faces` (piel, ojos, labios, sombra, pecas, lunar...).
  Las opciones al crear la protagonista están en `creator` (ids de prendas por hueco).

- `python3 tools/check_i18n.py` revisa que no falte ninguna traducción.
- `python3 tools/make_maps.py` dibuja los mapas de las ciudades (necesita `pip install cairosvg`).
- `tests/state_test.tscn` prueba las reglas (energía, compras, trabajos, rangos, guardado)
  sin pantallas: `godot --headless --path . res://tests/state_test.tscn`. Usa otro archivo
  de guardado, así que no toca tu partida.
- `tests/shot.tscn` juega solo y guarda capturas en `/tmp/shots`.
- `tests/doll_test.tscn` dibuja varias muñecas en `/tmp/dolls.png`.
- `tests/cast_test.tscn` hace el "desfile" del elenco (color y silueta) en `/tmp/cast.png` y `/tmp/cast_silhouette.png`.

## Versión para navegador

    tools/export_web.sh        # deja ../juego_web/ y ../camino-a-la-fama.html

- `camino-a-la-fama.html`: todo en un archivo, se abre con doble clic en el computador.
- `juego_web/`: para subir a un sitio web (por ejemplo itch.io, como .zip). No abre con doble clic.
- Sin hilos (threads), así que el sitio no necesita cabeceras especiales.
- La partida queda guardada en ese navegador; no se comparte con la app del iPhone.
- El navegador no presta las fuentes del sistema: si un texto usa un símbolo nuevo (★, ♥…),
  hay que agregarlo a `fonts/NotoSansSymbols2-Subset.ttf` o sale como un cuadrito.

## Estilo glam (botones, efectos y personajes)

- Botones y tarjetas usan texturas 9-patch (`StyleBoxTexture`) creadas una sola vez en `UI` (`button_style`, `card_box`).
  Las puntas con estrellas no se estiran (`BTN_MARGIN`, `FRAME_MARGIN`).
- `shaders/shine.gdshader`: brillo que cruza los botones; un solo material compartido (`UI.add_shine`).
- `Fx` (autoload): `star_burst` (partículas de estrellitas), `bounce` (rebote al tocar) y `pop_in` (entrada de ventanas), con tweens que se cancelan antes de empezar otro.
- `Sparkles` (scripts/ui/sparkles.gd): destellos que titilan sobre títulos, ventanas y la pantalla de inicio.
- Personajes (lenguaje de formas): `look` en characters.json acepta `build` (slim/regular/curvy/broad), `height`,
  `face_shape` (oval/round/heart/square/sharp) y `signature` (star_clip, rose, headphones). Redondo = dulce, cuadrado = firme,
  puntiagudo = rival/ambición. Cada personaje tiene un rasgo que se reconoce por su silueta; el de la protagonista es su broche de estrella.

## Buenas prácticas que seguimos

- **Datos separados del código.** Todo el contenido está en `data/*.json` y los textos en
  `i18n/*.csv`; el código no tiene nombres ni diálogos escritos adentro.
- **Composición en vez de una clase gigante.** La partida se arma con partes pequeñas
  (`scripts/state/`), cada una con sus datos, sus reglas y su guardado. La muñeca se arma
  con pintores (`scripts/ui/doll/`). Cada archivo hace una sola cosa.
- **Pocos autoloads.** `Db` (datos de solo lectura), `GameState` (la partida), `Settings`
  (ajustes del teléfono) y `Sound` (audio). Cada uno hace una sola cosa.
- **"Llamar hacia abajo, avisar hacia arriba".** Las pantallas llaman a GameState; las partes
  avisan con la señal `changed` y GameState guarda y avisa a la interfaz. Ninguna parte
  conoce a las pantallas.
- **Modelos como Resource** con `@export`, para poder verlos en el inspector o guardarlos
  como `.tres` si un día se edita contenido desde el editor.
- **Tipado estático** (`var x: int`, `-> JobData`) y `class_name` en cada clase.
- **Pruebas** que se pueden correr sin abrir el juego.

Fuentes: [Godot: buenas prácticas](https://docs.godotengine.org/en/stable/tutorials/best_practices/index.html),
[Autoloads vs. nodos](https://docs.godotengine.org/en/stable/tutorials/best_practices/autoloads_versus_internal_nodes.html),
[Organización de proyectos Godot (abmarnie)](https://github.com/abmarnie/godot-architecture-organization-advice),
[Guía de arquitectura Godot 4 (foro)](https://forum.godotengine.org/t/i-made-succinct-slightly-opinionated-reference-guide-on-godot-4-0-architecture/40379).
