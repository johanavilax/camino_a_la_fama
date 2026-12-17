# Camino a la Fama: pendientes (16 dic 2026)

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
   - Estado: **listo para revisar** (implementado en la rama `feature/tutorial-corto`).
5. **Fondos más ligados a cada lugar.** Hoy cada zona de un lugar es un recorte del mismo fondo.
   Plan: con SDXL-Turbo, dibujar 2 o 3 escenas por lugar (por ejemplo, Café Luna: la barra, las
   mesas y la terraza) en `art/bg/<lugar>_<n>.png`, y que cada zona y cada trabajo use su escena.
   Son 22 lugares, unos 45 a 60 minutos de CPU.
   - Estado parcial: **el sistema acepta escenas numeradas; Café Luna, Estudio, Playa y Club están listos para revisar**.
6. **Más mascotas con arte IA.** Ya están Zeus, Panelita, Madrigal y Sara. Falta volver a dibujar
   con IA las 5 viejas (Nube, Algodón, Canela, Mango y Rosi) para que todas tengan el mismo estilo.
   Sus descripciones están en `/tmp/sd/pets.json` del contenedor; hay que copiarlas a una herramienta
   `tools/make_pets.py`.
   - Estado: **listo para revisar** (Nube, Algodón, Canela, Mango y Rosi ya tienen arte IA local).
7. **Cómo son de verdad Johan y las amigas.** Los dibujos son una suposición. Si Johan describe
   pelo, piel y estilo de cada una, se redibujan con `tools/make_people.py <id>`.
8. **Minijuegos:** a Johan le gustaron. Se pueden agregar más (pasarela con poses, maquillaje
   rápido, foto con encuadre) y hacer que las citas usen siempre los minijuegos románticos.
   - Estado parcial: **las citas ya usan tipos románticos; listo para revisar**.

## Sugerencias anteriores que siguen pendientes

- Instalarlo en el iPhone de ella (los pasos ya están en el hilo; con cuenta gratis la app dura 7 días).
- Un tutorial corto al empezar.
  - Estado: **listo para revisar**.
- Avisos en el teléfono cuando la energía está llena.
- Animaciones: que los personajes respiren o parpadeen.
  - Estado parcial: **respiración suave implementada para ilustraciones y muñecas; listo para revisar**.
- Ajustar el balance: dinero, fans y tiempos.
- Una dedicatoria de Johan para ella.

## Ya hecho en esta sesión

- Tres escenas ilustradas nuevas para Estudio, Playa y Club, además del Café Luna.
- Las tres vistas IA del Café Luna y el soporte para fondos numerados por zona.
- Tutorial corto después de crear la partida, recordado en ajustes.
- Muebles arrastrables en la casa, con posición guardada y restaurada.
- Citas configuradas para usar exclusivamente minijuegos románticos.
- Arte IA (SDXL-Turbo) para 29 personajes, 19 clientes y Laura en 6 estilos.
- Johan es el novio final: solo con él hay noviazgo, compromiso y boda.
- Las amigas Mafe (mejor amiga), Isabela, Andrea, Alejandra, Alejandra S. y Valentina, y Sam,
  que es un chico alternativo. Dos historias nuevas: "Mafe, la cupido" y "Noche de chicas".
- 6 minijuegos para las tareas, cada uno con su música y su ritmo: Pose perfecta, Atrapa los
  destellos, Memoria de estrella, Ritmo de pasarela, Lluvia de corazones y Ojo de estilista.
- Los trabajos no se repiten enseguida (4 h de descanso) y las citas tampoco (8 h). Se ajusta en
  `data/config.json` → `repeat_hours`.
- Mascotas nuevas: el schnauzer Zeus y las gatas Panelita, Madrigal y Sara.

<!-- CHECKPOINT id="ckpt_mxr6zjgy_k9w13z" time="2026-12-17T06:42:29.842Z" note="auto" fixes=0 questions=0 highlights=0 sections="" -->

<!-- CHECKPOINT id="ckpt_mxr824dx_ubvdms" time="2026-12-17T07:12:29.877Z" note="auto" fixes=0 questions=0 highlights=0 sections="" -->

<!-- CHECKPOINT id="ckpt_mxrcwzx3_nqksle" time="2026-12-17T09:28:28.887Z" note="auto" fixes=0 questions=0 highlights=0 sections="" -->

<!-- CHECKPOINT id="ckpt_mxrd9uuu_nk8krp" time="2026-12-17T09:38:28.854Z" note="auto" fixes=0 questions=0 highlights=0 sections="" -->

<!-- CHECKPOINT id="ckpt_mxrdzkt6_cc196l" time="2026-12-17T09:58:28.890Z" note="auto" fixes=0 questions=0 highlights=0 sections="" -->

<!-- CHECKPOINT id="ckpt_mxrepari_k7z6pv" time="2026-12-17T10:18:28.926Z" note="auto" fixes=0 questions=0 highlights=0 sections="" -->

<!-- CHECKPOINT id="ckpt_mxrg4qm0_ro4uu7" time="2026-12-17T10:58:28.920Z" note="auto" fixes=0 questions=0 highlights=0 sections="" -->

<!-- CHECKPOINT id="ckpt_mxrghlm5_dzqcpw" time="2026-12-17T11:08:28.974Z" note="auto" fixes=0 questions=0 highlights=0 sections="" -->
