# Camino a la Fama: pendientes (actualizado 19 dic 2026)

Lo que Johan pidió y todavía falta. Lo que ya está hecho y confirmado salió de esta lista
(queda en la historia de git y en el resumen del final).

## Falta

1. **Laura por piezas: terminar el armario.** Ya funciona en Armario, Tienda, Creador, lugares y
   escenas con 10 peinados (21 en total con sus colores), toda la ropa, chaquetas y zapatos de la tienda, y 40 de los
   46 accesorios, mezclables en tiempo real (ver README, "Laura por piezas"). Falta:
   - accesorios sin dibujo (no se ven al ponérselos): collar de diamantes, aretes rosa, pulsera de cuentas y reloj deportivo; y el clutch dorado del evento;
   - una blusa negra dibujada de verdad (la actual es recoloreada y tiene manchitas blancas);
   - poses 2 a 5 (`data/poses.json`) para el concurso de modelaje, con su ropa por pose.
2. **Tono de piel y caras de Laura por piezas.** El tono de piel se puede sacar por código (ya
   probado: falta pulir manchitas en el cuello en los tonos oscuros) y conectarlo con la cara que se
   elige al crear. Las formas de cara necesitan una hoja de IA de 4 a 6 cabezas.
3. **Historia: los otros chicos después de Johan.** Johan llega en la misión 37 (capítulo 8). Después
   siguen citas de misión con Ethan (m43), Dante (m52, m54), Julien (m58) y Luca (m67), que chocan con
   que él es el elegido. Idea: que sean amigos, trabajo o celos de Johan, no citas románticas.
4. **Personajes con el arte nuevo.** Prompts entregados: amigas + Johan + Sam en una imagen, y las
   rivales del Duelo de Estilo (Sienna Vale, Mía Castell, Ivy Dalloway, Camila Ferré) con 5 looks,
   uno por estilo, para usar en las batallas de outfits. Faltan sus imágenes y meterlas al juego.
   También falta saber cómo son de verdad Johan y las amigas (hoy son una suposición).
5. **Vestir a Johan para la boda** (elegir traje entre 3 o 4 dibujos, guardado en `relationships`).
6. **Escenas por zona** (`art/bg/<lugar>_1..3`): las tienen Café Luna, Estudio, Playa y Club.
   Los 22 fondos principales ya son nuevos; faltan escenas por zona de los otros 18 lugares.
7. **Más minijuegos**: más variedad de poses de pasarela.
8. **Parpadeo** de los personajes (ya respiran, se balancean, mecen el pelo, saltan al tocarlas y dan
   una vuelta al cambiar de ropa; para parpadear falta una capa de ojos cerrados por cara). Ajustar reglas
   de los elementos visuales (pendiente de Johan).
9. **Aviso de energía llena con la app cerrada** (notificación del sistema: necesita plugins nativos).
10. **Detalles de mascotas**: desbloqueo por rangos ya implementado; el conejo tiene un borde oscuro
    y el loro una rama suelta.
11. **Instalarlo en el iPhone de ella** (con cuenta gratis la app dura 7 días).

## Por confirmar con Johan

- Balance: el último rango bajó de 10 a 8 millones de fans; dinero y tiempos sin cambios.
- Dedicatoria de Johan para ella (se lee desde el Perfil).
- Revisar los minijuegos «Foto con encuadre» y «Maquillaje rápido»; los tonos de maquillaje ahora
  se distinguen claramente como rosa, coral y baya.

## Ya hecho (resumen)

Laura por piezas en el Armario y la ciudad; salón (maquillaje y tinte) en la Laura por capas;
Johan a mitad de la historia y chicos sin conocer en negro en Citas; animaciones (saltito con brazos
arriba al conseguir algo); fans de selfies que llegan de a poco; perfil "testing" para probar todo; 10 prendas con nuevas capas y tres colores de pelo largo;
prueba de referencias de capas; aviso de energía ya no se hereda entre partidas; 22 fondos nuevos;
tutorial corto; muebles arrastrables;
citas con minijuegos románticos; respiración; arte IA de personajes, clientes y mascotas; Johan como
novio final; historia con Marco, Johan y el final en Australis; amigas y sus historias; 8 minijuegos;
esperas entre trabajos y citas; graphify para IAs (`AGENTS.md`, `tools/gd_graph.py`).
