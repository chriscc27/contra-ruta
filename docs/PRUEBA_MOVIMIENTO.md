# Prueba de movimiento en San Pedro

Para esta prueba aislada, abrir `scenes/levels/TestMovimiento.tscn` y pulsar **F6**. **F5** ejecuta ahora el inicio del juego; ver [INICIO_JUGABLE.md](INICIO_JUGABLE.md).

- **WASD / flechas:** mover a Samuel.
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

## Rejas y árboles por delante del personaje

Los nodos `RejaInferior…`, `RejaDerecha…`, `Arbol…` y `Basureros…`, dentro de `Calle`, son capas de profundidad que recuperan los píxeles del fondo original. `ForegroundCutout.gd` alinea sus coordenadas de textura y `foreground_cutout.gdshader` deja transparentes los huecos de la reja y los bordes del follaje. La imagen de Alan y los límites de colisión se conservan.

Para ajustar una silueta en Godot, seleccionar el hijo **Recorte** (`Polygon2D`) y editar sus puntos en la vista 2D. La posición Y del nodo padre fija a partir de qué profundidad Samuel aparece por delante. El frente, la curva y el lateral de cada reja están divididos para poder ajustar sus profundidades por separado.

Estas capas están alineadas con la ilustración completa: corrigen qué se dibuja delante de Samuel. No son objetos independientes para trasladar a otro mapa. Para retirar o mover una reja original habría que reconstruir también el suelo que está dibujado debajo de ella.
