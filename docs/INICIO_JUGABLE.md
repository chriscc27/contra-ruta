# Prólogo y primer acto de Contra-Ruta *(Histórico v1 en código)*

> [!NOTE]
> Este documento describe el **prototipo v1** que todavía reside en `Main.gd`, `Prologo.gd`, `Parada.gd` y `data/dialogues/inicio.json` antes de migrar el código. La historia oficial actualizada, mecánicas semanales y diseño de niveles v2 están en [HISTORIA.md](HISTORIA.md) y [DESARROLLO.md](DESARROLLO.md).

**F5** ejecuta `scenes/core/Main.tscn`: menú → cuarto de Samuel → San Pedro → Obelisco → Pérez Velasco → entrega de la botella y objetivo de ir a El Prado.

Esta versión desarrolla el prólogo y el recorrido del Acto 1. **Los actos 2 y 3, el clímax y los finales todavía no están implementados.**

## Contenido

- Cuarto propio a 640×360, con tetera, periódicos, sobre, placa y ventana. Samuel recibe a Valdivia; tres golpes, entrada del fiscal y placa que se vuelve al cerrar el pacto.
- Tres escenas de parada sobre una plantilla compartida, derivada del montaje de `EjemploPerspectiva.tscn`. Se reutilizan los tiles de 32×32 y los objetos originales, con el mismo punto de vista. La escena de muestra sigue intacta.
- Minibús lateral de 128×64 a escala nativa, llegada animada, Torrico y puerta para continuar la ruta. Obelisco con monumento; Pérez Velasco con más puestos.
- Cuatro, cinco y seis pasajeros por parada. Los datos se registran en la libreta.
- Voceo con burbuja, sonido, 4 s de tapadera y 1,5 s de espera entre llamadas.
- Guardia con patrulla y cono visible. La visión respeta colisiones mediante raycast. Sin tapadera, sube 25 puntos de sospecha por segundo; a cubierto, baja 5 por segundo.
- Interrogar dentro del cono sube sospecha durante la conversación. La pausa detiene todo. Una pista de radio se obtiene permaneciendo tres segundos detrás del guardia.
- Dos cebras con campos de visión. Cruzar fuera del paso peatonal bajo su mirada suma 30 puntos, una vez por cruce.
- Cuatro hombres de gorra amarilla y negra. E permite observar sin penalización; después se elige entre acercarse o seguir buscando. Solo uno lleva vaso y muestra diente de oro. Equivocarse suma 40; tres errores o sospecha máxima reinician la parada.
- Temporizador de 90 s por parada, con aviso a los 80 s. Las conversaciones detienen el reloj. Las dos primeras paradas avanzan al agotarlo; la última permite reintentar. También se puede subir por la puerta del minibús.
- Corte a la pisadera para la entrega de la botella y cierre narrativo del acto. El siguiente objetivo es doña Julia en El Prado.
- Fundidos, objetivos, indicadores de interacción, libreta, pausa y sonidos sintetizados originales.

No hay guardado persistente: los checkpoints conservan la libreta y las pistas mientras se mantiene la partida abierta.

## Controles

| Acción | Teclas |
|---|---|
| Mover | WASD / flechas |
| Hablar, observar o subir | E / Z |
| Vocear | X / Espacio |
| Mostrar texto completo / siguiente línea | E / Z / Enter / clic izquierdo |
| Pausa y libreta | Esc / P |
| Cuadrícula de montaje | F2 |

La primera pulsación revela el texto y la segunda avanza. Los botones también admiten ratón y foco de teclado. La pausa ofrece reanudar, menú y sonido.

## Escenas y sistemas

`Prologo.tscn` contiene el cuarto y sus actores. `Parada.tscn` hereda el suelo y objetos de la muestra y añade el minibús como instancia editable. `SanPedro.tscn`, `Obelisco.tscn` y `PerezVelasco.tscn` heredan esa plantilla; su contenido se configura al entrar desde `Main.gd`.

`CharacterNPC.gd` usa imágenes de 32×48, sin escalado, con origen en los pies y colisión de 12×8. `VisionCone.gd` comparte detección entre guardias y cebras. `DialogueBox.gd` consume los textos de `data/dialogues/inicio.json`.

El disfraz de voceador usa un shader sobre la hoja existente de Samuel para conservar movimiento, silueta y animaciones. Los NPC nuevos usan por ahora un cuadro frontal; las patrullas desplazan ese cuadro. Quedan pendientes sus animaciones direccionales y retratos de diálogo.

## Arte y licencias

Se generaron **11 recursos finales** con la herramienta integrada `image_gen`: cuarto, siete personajes, minibús lateral, monumento y botella. No se modificaron los assets originales. Las imágenes se prepararon con nearest a tamaño nativo; en los sprites se recortó el margen transparente y se normalizó el alfa para evitar halos.

| Recurso | Archivo | Medidas |
|---|---|---|
| Cuarto | `assets/sprites/cutscenes/cuarto_samuel_ortografico.png` | 640×360 |
| Valdivia, Torrico, vendedora, guardia, Choco, pasajero, cebra | `assets/sprites/characters/*_idle.png` | 32×48 |
| Minibús lateral | `assets/sprites/props/base/minibus_131.png` | 128×64 |
| Obelisco | `assets/sprites/props/base/obelisco.png` | 64×128 |
| Botella | `assets/sprites/props/botella_caiman.png` | 16×32 |

Los **prompts completos y las rutas finales** están en [inicio_manifest.json](../data/art/inicio_manifest.json). El primer minibús generado de frente se descartó para este montaje; se usa la variante lateral revisada. El cuarto anterior con punto de fuga tampoco se usa.

Fuente: **Pixelify Sans**, autores del proyecto Pixelify Sans, licencia SIL Open Font License 1.1. Archivo y licencia en `assets/fonts/pixelify_sans/`; origen: repositorio oficial [google/fonts](https://github.com/google/fonts/tree/main/ofl/pixelifysans). Se verificaron `ñ á é í ó ú ü ¿ ¡`. Los SFX de `GameAudio.gd` se generan en memoria, sin recursos de audio externos.

## Validación

Godot **4.7.2**, Windows, renderizador **Compatibility**. Prueba de integración:

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://scripts/tests/InicioSmoke.gd
```

Capturas en `export/`:

```powershell
Godot_v4.7.2-stable_win64_console.exe --path . --script res://scripts/tests/InicioSmoke.gd -- --capture
```

La prueba recorre los diálogos con eventos de teclado, las tres paradas, la ruta a pie al api, pausa, distancia de interacción, tapadera, oclusión física, interrogatorio bajo vigilancia, pista de radio, cebras, identificación equivocada y correcta, checkpoint, temporizador, entrega de la botella y nueva partida. También verifica caracteres españoles y que **todos** los textos del JSON quepan en la caja.

Las capturas se revisan a resolución base. **Falta exportar y probar en navegador**: este entorno no tiene plantillas de exportación instaladas. Tampoco se ha hecho todavía un playtest externo de duración y dificultad.

