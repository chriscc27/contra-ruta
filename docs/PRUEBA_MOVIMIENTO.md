# Prueba de movimiento en San Pedro

Para esta prueba aislada, abrir `scenes/levels/TestMovimiento.tscn` y pulsar **F6**. **F5** ejecuta ahora el inicio del juego; ver [INICIO_JUGABLE.md](INICIO_JUGABLE.md).

- **WASD / flechas:** mover a Samuel.
- **E / Z:** interactuar / hablar con los personajes (ej. Cholita).
- **6 y después 7:** gesto 67.
- **F3:** mostrar u ocultar las colisiones del escenario y de los objetos.
- **Esc:** reiniciar la prueba y volver al punto de aparición.

## Escala y montaje

La pantalla base sigue siendo 640×360 y Samuel usa cuadros de 32×48. El fondo de Alan (2752×1536) se muestra a escala 0,375, formando un escenario de **1032×576**. La cámara sigue al jugador y se limita a esa superficie. Los archivos de imagen originales se conservan; la escena ajusta su tamaño al dibujarlos con filtro nearest.

El fondo es una ilustración con perspectiva. Las colisiones de `Limites` delimitan las fachadas, los jardines y los extremos del mapa. Se puede recorrer la calle, la acera inferior y el tramo accesible del callejón. Esta prueba no tiene interiores ni entradas a otros niveles.

Los objetos usan `scenes/entities/StreetProp.tscn`. Cada instancia permite editar `texture`, `display_width`, `source_region` y `footprint` desde el inspector. Su origen se coloca en el suelo, la colisión ocupa la base y la imagen conserva su relación de aspecto. El minibús usa una región que elimina sus márgenes transparentes.

| Objeto | Ancho visible aproximado |
|---|---:|
| Minibús | 144 px |
| Quiosco | 76 px |
| Puesto de api | 72 px |
| Banco | 56 px |
| Poste, incluidos los cables | 80 px |

Samuel y los objetos comparten el nodo `Calle`, con orden por coordenada Y: al rodearlos, el personaje pasa por delante o queda oculto detrás. `varios_calle.png` es la lámina que reúne los mismos objetos; se usan sus archivos individuales.

Para ajustar la prueba, mover las instancias dentro de `Calle` y revisar sus huellas con F3. Las colisiones se editan en coordenadas del mundo, independientemente del tamaño original de las imágenes. Antes de convertir esta escena en el Acto 1, revisar visualmente los límites del callejón y las proporciones de los objetos con el equipo.

## Personajes no jugadores (NPC)

Se ha integrado la escena `scenes/entities/NPCCholita.tscn` (script `scripts/entities/NPCCholita.gd`). Sigue la misma estructura y convención técnica que Samuel:
- **Vista y escala:** 32×48 px (hoja 4×8 de caminar y quieto).
- **Origen en los pies y colisión (18×10 px):** compatible con el ordenamiento `y_sort_enabled` de cualquier nivel.
- **Movimiento autónomo (`mode`):**
  - `WANDER`: deambula libremente dentro de un radio configurable (`wander_radius`), frenando y rebotando naturalmente al colisionar con paredes, fachadas o props.
  - `PATROL`: recorre una lista de puntos de paso (`patrol_points`).
  - `IDLE`: permanece en el lugar con animación de respiración.
- **Interacción y diálogo:** al acercarse con Samuel y pulsar **E** (o **Z**), la cholita se detiene, se voltea hacia él y muestra un globo con frases paceñas típicas. Puede instanciarse en cualquier nivel o escena arrastrándola al contenedor Y-Sort (`Calle`).

### Perrito mestizo callejero (`NPCDog.tscn`)

Se ha integrado el NPC canino `scenes/entities/NPCDog.tscn` (script `scripts/entities/NPCDog.gd`):
- **Arte:** Hoja de sprites generada con modelo de IA y adaptada a 32×32 px en cuadrícula de 4×4 (`assets/sprites/characters/perro_32x32.png`). Fiel a la referencia del perro mestizo boliviano (pelaje negro y canela, hocico y orejas caídas café, lomo oscuro).
- **Mecánicas caninas realistas:**
  - `SLEEPING` / `LAYING_DOWN`: se echa a dormir plácidamente en la acera o esquinas con respiración sutil.
  - `GETTING_UP`: se despierta, bosteza y se estira con la cola alzada si pasa el tiempo o si Samuel camina cerca (`wake_on_player_near`).
  - `IDLE` / `SITTING` / `SNIFFING`: se sienta a observar la calle, jadea o baja la cabeza para olfatear el suelo.
  - `WALKING`: trote relajado (45 px/s) explorando el escenario.
  - `RUNNING`: carreras rápidas y dinámicas (95 px/s) a galope tendido.
- **Interacción:** al pulsar **E** (o **Z**), reacciona al jugador moviendo la cola, ladrando alegremente ("¡Guau!"), olfateando los zapatos o desperezándose.

## Rejas y árboles por delante del personaje

Los nodos `RejaInferior…`, `RejaDerecha…`, `Arbol…` y `Basureros…`, dentro de `Calle`, son capas de profundidad que recuperan los píxeles del fondo original. `ForegroundCutout.gd` alinea sus coordenadas de textura y `foreground_cutout.gdshader` deja transparentes los huecos de la reja y los bordes del follaje. La imagen de Alan y los límites de colisión se conservan.

Para ajustar una silueta en Godot, seleccionar el hijo **Recorte** (`Polygon2D`) y editar sus puntos en la vista 2D. La posición Y del nodo padre fija a partir de qué profundidad Samuel aparece por delante. El frente, la curva y el lateral de cada reja están divididos para poder ajustar sus profundidades por separado.

Estas capas están alineadas con la ilustración completa: corrigen qué se dibuja delante de Samuel. No son objetos independientes para trasladar a otro mapa. Para retirar o mover una reja original habría que reconstruir también el suelo que está dibujado debajo de ella.
