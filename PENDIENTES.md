# Camino a la Fama: pendientes (actualizado 18 dic 2026)

Lista de todo lo que Johan pidió y todavía falta, para seguir en la próxima sesión.
Lo ya hecho está al final.

## Pedidos de Johan que faltan

1. **Armario y Tienda con el arte nuevo y todas las opciones de ropa.**
   Hoy se ve la muñeca vieja dibujada con código. Una imagen de IA no se puede vestir pieza por pieza,
   así que hay que dibujar a Laura por capas:
   - un cuerpo base de Laura con IA, siempre en la misma pose;
   - cada prenda (parte de arriba, abajo, vestidos, zapatos, accesorios) como imagen aparte con fondo
     transparente, encajada sobre esa pose. Se puede hacer con IA (inpainting sobre el cuerpo base)
     o con dibujos propios;
   - un `LayeredDoll` que reemplace a `DollView` en Armario, Tienda, Creador y Salón.
   Es el trabajo más grande que queda: son 139 prendas más 8 caras.
2. **Salón de belleza con el arte nuevo.** Va con lo anterior: el maquillaje (labios, sombras, rubor)
   y el tinte de pelo como capas de color sobre la cara de la Laura nueva.
3. **Vestir a otros personajes, por ejemplo a Johan para la boda.** Idea: antes de la boda,
   elegir el traje de Johan entre 3 o 4 dibujos de IA (smoking, traje azul, casual elegante),
   guardado en `relationships`. Después, lo mismo para citas especiales.
4. **Mover los muebles de la casa.** En HomeScreen, poder arrastrar cada mueble. La posición se
   guardaría en `Home.placed_pos` (fracciones del cuarto) en lugar del `spot` fijo de `life.json`.
   - Estado: **hecho y revisado** (rama `feature/tutorial-corto`). Se arrastra con el dedo; los cuadros
     de la pared también se pueden bajar al piso, no hay límite por tipo de mueble.
5. **Fondos más ligados a cada lugar.** Hoy cada zona de un lugar es un recorte del mismo fondo.
   Plan: con SDXL-Turbo, dibujar 2 o 3 escenas por lugar (por ejemplo, Café Luna: la barra, las
   mesas y la terraza) en `art/bg/<lugar>_<n>.png`, y que cada zona y cada trabajo use su escena.
   Son 22 lugares, unos 45 a 60 minutos de CPU.
   - Estado parcial: **revisado**. El sistema de escenas numeradas funciona; Café Luna, Estudio, Playa y Club
     tienen 3 escenas cada uno. Dos escenas del Estudio traían gente dibujada (estudio_2 y _3) y se rehicieron.
     Faltan 18 lugares.
6. **Más mascotas con arte IA.** Ya están Zeus, Panelita, Madrigal y Sara. Falta volver a dibujar
   con IA las 5 viejas (Nube, Algodón, Canela, Mango y Rosi) para que todas tengan el mismo estilo.
   Sus descripciones están en `/tmp/sd/pets.json` del contenedor; hay que copiarlas a una herramienta
   `tools/make_pets.py`.
   - Estado: **hecho y revisado**. Detalle menor: el conejo tiene un borde oscuro y el loro una rama suelta.
7. **Cómo son de verdad Johan y las amigas.** Los dibujos son una suposición. Si Johan describe
   pelo, piel y estilo de cada una, se redibujan con `tools/make_people.py <id>`.
8. **Minijuegos:** a Johan le gustaron. Se pueden agregar más (pasarela con poses, maquillaje
   rápido, foto con encuadre) y hacer que las citas usen siempre los minijuegos románticos.
   - Estado parcial: **lista para revisar**. Se añadieron «Foto con encuadre» y «Maquillaje rápido»,
     cada uno con música propia, para tareas de trabajo; las citas siguen usando solo minijuegos
     románticos. Falta más variedad de poses de pasarela (ya existe «Ritmo de pasarela»).

## Sugerencias anteriores que siguen pendientes

- Instalarlo en el iPhone de ella (los pasos ya están en el hilo; con cuenta gratis la app dura 7 días).
- Un tutorial corto al empezar.
  - Estado: **hecho y revisado**. Se arregló un texto que no aparecía (tenía comas sin comillas en el CSV).
- Avisos en el teléfono cuando la energía está llena.
  - Estado parcial: al reanudar o reabrir la partida se recalcula la energía y aparece el aviso
    dentro del juego. Una notificación del sistema cuando la app está cerrada requiere integrar
    plugins nativos, que todavía no están configurados.
- Animaciones: que los personajes respiren o parpadeen.
  - Estado parcial: **revisado**. La respiración está; falta el parpadeo.
- Ajustar el balance: dinero, fans y tiempos.
  - Estado parcial: **lista para revisar**. El último rango baja de 10 a 8 millones de fans
    para evitar que el salto final tome casi 12 trabajos medianos; la prueba de progresión
    comprueba que cada rango requiera como máximo 9. Dinero y tiempos quedan sin cambios:
    los pagos se mantienen proporcionados y se conservan las esperas de 4/8 horas.
- Una dedicatoria de Johan para ella.
  - Estado: **lista para revisar**. Se puede leer desde el Perfil.

## Ya hecho

- graphify para que las IAs gasten menos tokens: `AGENTS.md` y `tools/gd_graph.py`.
- Tres escenas ilustradas nuevas para Estudio, Playa y Club, además del Café Luna.
- Las tres vistas IA del Café Luna y el soporte para fondos numerados por zona.
- Tutorial corto después de crear la partida, recordado en ajustes.
- Muebles arrastrables en la casa, con posición guardada y restaurada.
- Citas configuradas para usar exclusivamente minijuegos románticos.
- Arte IA (SDXL-Turbo) para 29 personajes, 19 clientes y Laura en 6 estilos.
- Johan es el novio final: solo con él hay noviazgo, compromiso y boda.
- La historia empieza con Lau sin fama ni contactos y con el corazón roto; Marco y Johan compiten
  por una oportunidad, pero ella pone sus límites. La misión romántica final ahora requiere afecto
  con Johan y el ascenso culmina en Australis, un país ficticio inspirado en Australia.
- Las amigas Mafe (mejor amiga), Isabela, Andrea, Alejandra, Alejandra S. y Valentina, y Sam,
  que es un chico alternativo. Tres historias nuevas: "Mafe, la cupido", "Noche de chicas" y
  "Dos chicos, un corazón".
- 8 minijuegos para las tareas, cada uno con su música y su ritmo: Pose perfecta, Atrapa los
  destellos, Memoria de estrella, Ritmo de pasarela, Lluvia de corazones, Ojo de estilista,
  Foto con encuadre y Maquillaje rápido.
- Los trabajos no se repiten enseguida (4 h de descanso) y las citas tampoco (8 h). Se ajusta en
  `data/config.json` → `repeat_hours`.
- Mascotas nuevas: el schnauzer Zeus y las gatas Panelita, Madrigal y Sara.
