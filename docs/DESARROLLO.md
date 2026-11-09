# CONTRA-RUTA — Plan de desarrollo completo

> **Plazo:** viernes 6 → domingo 15 de noviembre de 2026 (10 días, contando hoy).
> **Equipo:** 2 personas. **Motor:** Godot 4.x (GDScript). **Arte:** pixel art. **Duración del juego:** ~30 min.
> La historia completa está en [HISTORIA.md](HISTORIA.md). Este documento dice **qué se hace, en qué orden y cuándo está terminado**.

---

## 0. Reglas de oro (leer antes de empezar)

1. **Jugable antes que bonito.** Cada acto se construye primero con cuadrados de colores (*greybox*), se prueba, y **solo entonces** se le pone arte.
2. **Un solo sistema, tres variaciones.** Sospecha + cono de visión + interacción + diálogo sirven para los tres actos. No se programan mecánicas sueltas por acto si se puede reutilizar.
3. **Exportar a web desde el día 1.** Si la build web falla el último día, no hay juego.
4. **Feature freeze el viernes 13 a las 23:59.** Después de eso solo se arreglan bugs, se pule y se añade audio. Nada de mecánicas nuevas.
5. **Entregar el sábado 14 por la noche.** El domingo 15 es colchón, no día de trabajo.
6. **Si algo se atrasa, se recorta según la lista de la sección 9.** No se recorta sueño hasta el último día.
7. **Cada uno es dueño de sus escenas.** Dos personas editando el mismo `.tscn` a la vez = conflicto de git roto. Ver sección 3.4.

---

## 1. Roles

Los nombres se asignan al empezar. Si alguno sabe hacer las dos cosas, se ayuda donde haga falta, pero **cada tarea tiene un solo dueño**.

| Rol | Responsable de |
|---|---|
| **Dev A — Código** | Godot, sistemas, niveles (montaje), UI, exportación, git. |
| **Dev B — Arte y audio** | Pixel art (personajes, tilesets, retratos, ilustraciones), música, SFX, página de itch.io. |
| **Ambos** | Diálogos (escritos en `data/dialogues/`), playtesting, decisiones de diseño, lista de recortes. |

> Si Dev B termina un bloque de arte antes, **monta niveles** en Godot (colocar tiles y props en escenas que Dev A ya dejó con la lógica). Si Dev A va adelantado, hace **SFX** y la **página de itch**.

---

## 2. Herramientas

| Necesidad | Herramienta sugerida | Nota |
|---|---|---|
| Motor | **Godot 4.x estable** | **Ambos con la misma versión exacta** (ej. 4.5.1). Mínimo 4.3. |
| Control de versiones | **Git + GitHub** (repo privado) | Ver flujo en 3.4. |
| Pixel art | Aseprite / LibreSprite / Pixelorama | Exportar PNG a `assets/sprites/...`. Guardar el `.aseprite` fuera de `assets/` o en una carpeta `source_art/` ignorada por Godot. |
| Paleta | Una paleta de [Lospec](https://lospec.com/palette-list) de 24–32 colores | Elegirla el día 1 y **no cambiarla**. |
| Fuente | Fuente pixel con licencia libre | **Verificar que tenga `ñ á é í ó ú ü ¿ ¡`.** Probarla en Godot el día 1. |
| SFX | jsfxr / ChipTone / grabaciones propias | Silbato, pasos, motor de minibús: grabaciones reales con el celular quedan geniales. |
| Música | BeepBox / Bosca Ceoil / FamiStudio | 4 loops cortos (ver 7.2). |
| Tareas | Un tablero simple (Trello, GitHub Projects o una hoja compartida) | Copiar las tareas de la sección 8. |

---

## 3. Especificación técnica

### 3.1 Configuración del proyecto (ya está en `project.godot`)

- Resolución base **640×360**, ventana de 1280×720, stretch `viewport` con escala **entera** (2×).
- Filtro de texturas **nearest** (pixel nítido).
- Snap 2D a píxel activado.
- Renderer **Compatibility** (obligatorio para web).
- Autoload `GameManager` (sospecha, pistas, acto actual, final).
- Acciones de input ya creadas:

| Acción | Teclas | Uso |
|---|---|---|
| `move_up/down/left/right` | WASD / flechas | Moverse |
| `interact` | E / Z | Hablar, recoger, atender, usar |
| `action_secondary` | X / Espacio | Vocear (Acto 1), cargar tarima (Acto 2) |
| `pause` | Esc / P | Pausa |

### 3.2 Medidas de pixel art

| Elemento | Tamaño | Notas |
|---|---|---|
| Tiles | **32×32** | Adoquín, acera, asfalto, pasto, piso de galpón. |
| Personajes | **32×48** | Vista 3/4 top-down; Samuel y NPC de tamaño comparable. |
| Perro | **32×32** | |
| Minibús | **~128×64** | De lado con el techo visible (ver 3.6); otra versión de frente/espalda si sube o baja en pantalla. |
| Retratos de diálogo | **96×96** | Con 1–3 expresiones. |
| Ilustraciones de cinemática | **640×360** | Solo prólogo, revelación, clímax y finales. |
| Íconos de UI | **16×16 o 32×32** | Ojo de sospecha, ítems, pistas. |
| Props pequeños | **32×32** | Caja, producto, señal; botella ~16×32 dentro de un cuadro. |
| Props medianos | **64×32 a 64×64** | Tarima ~64×32, puesto ~64×64, caja fuerte ~64×64. |
| Props grandes | **64×96 a 128×64** | Palmera ~64×96, quiosco ~96×96, camioneta ~128×64. |
| Fuente y UI | **12–16 px** de alto para texto; márgenes de **8–16 px** | Revisar legibilidad en la ventana 1280×720 y todos los caracteres del español. |
| Fondos de nivel | Múltiplos de **32×32** | Crear por tiles; si es una ilustración completa, diseñarla para 640×360 o más. |

Todas estas medidas duplican la escala original del plan: **32×48 en 640×360 ocupa la misma proporción de pantalla que 16×24 en 320×180**. Mantener el filtro nearest y exportar PNG a tamaño nativo; evitar escalar cada sprite al 50 % dentro del juego.

Las colisiones se ajustan a la parte que toca el suelo, no al cuadro completo: para Samuel, empezar con una cápsula de aproximadamente **16×10 px** bajo los pies; para interactuar, probar un alcance de **32–48 px** delante de él. Duplicar también las distancias espaciales que se copien de prototipos hechos a 320×180 (patrullas, visión y posiciones); los tiempos, probabilidades y valores de sospecha se mantienen.

**Animaciones de personaje:** 3 direcciones (abajo, arriba, lado; el otro lado se voltea con `flip_h`).

- Idle: 2 frames.
- Caminar: 4 frames.

### 3.3 Convenciones de nombres

- Archivos y carpetas: `snake_case` → `samuel_voceador.png`, `guard_vision.gd`.
- Escenas: `PascalCase.tscn` → `Player.tscn`, `Acto1_Voceador.tscn`.
- Scripts con el mismo nombre que su escena: `Player.tscn` ↔ `Player.gd`.
- Clases: `class_name` en `PascalCase`.
- Señales en pasado: `caught`, `clue_collected`, `customer_served`.
- Sprites con sufijo de animación: `samuel_voceador_walk.png` (hoja horizontal).

### 3.4 Flujo de git para dos personas

1. `git init`, primer commit con esta estructura, subir a GitHub.
2. Ramas cortas: `dev-a/acto1`, `dev-b/arte-acto1`. Merge a `main` **al menos una vez al día**.
3. **Regla de dueños:** cada `.tscn` tiene un dueño. Si el otro necesita tocarla, avisa por chat primero.
4. El arte entra como PNG en `assets/`; **Godot genera los `.import`**, que sí se suben a git. La carpeta `.godot/` no se sube (ya está en `.gitignore`).
5. Antes de mergear: abrir el proyecto, correr la escena principal, confirmar que no hay errores.

### 3.5 Estructura de carpetas (ya creada)

```
res://
├── assets/
│   ├── tilesets/           # recursos TileSet (.tres): calle_base.tres
│   ├── sprites/
│   │   ├── characters/     # samuel_voceador, samuel_ambulante, samuel_sereno, guardia, cebra, inspector, seguridad, perro, npcs
│   │   ├── environments/   # hojas de tiles 32x32: tiles_base, calle_dia, prado_tarde, deposito_noche
│   │   ├── props/          # minibus, puesto, tarima, quiosco, palmera, caja, reflector, caja_fuerte, botella_caiman
│   │   │   └── base/       # props en vista 3/4 frontal: casas, quiosco, puesto de api, banco, poste, árbol, reja...
│   │   ├── portraits/      # retratos 96x96 para diálogos
│   │   └── cutscenes/      # ilustraciones 640x360
│   ├── ui/                 # caja de diálogo (nine-patch), HUD, íconos
│   ├── fonts/
│   └── audio/
│       ├── music/
│       └── sfx/
├── data/
│   └── dialogues/          # diálogos en JSON
├── docs/                   # HISTORIA.md, DESARROLLO.md
├── export/                 # builds (ignorada por git)
├── scenes/
│   ├── core/               # Main.tscn
│   ├── ui/                 # DialogueBox, HUD, PauseMenu, TitleScreen, ChoiceMenu
│   ├── entities/           # Player, Guard, Cebra, Dog, NPC, Customer, Searchlight
│   ├── props/              # un .tscn por objeto reutilizable: CasaRoja, Quiosco, PuestoApi, Banco, Poste...
│   ├── levels/             # Prologo, Acto1_Voceador, Acto2_Prado, Acto3_Deposito, Climax, EjemploPerspectiva
│   └── cutscenes/          # Cutscene genérica (imagen + texto), FinalA, FinalB, Creditos
└── scripts/
    ├── autoload/           # GameManager, SceneManager, DialogueManager, AudioManager
    ├── components/         # VisionCone, Interactable, SuspicionSource, PatrolPath
    ├── entities/
    ├── levels/
    └── ui/
```

### 3.6 Guía de perspectiva: vista 3/4 frontal (estilo Pokémon Rojo Fuego)

**Todo el juego usa una sola perspectiva.** La cámara está fija, arriba y un poco adelante, mirando siempre hacia el norte, y **nunca gira**. Gracias a eso, cualquier objeto se ve igual en cualquier parte del mapa y se puede reutilizar.

Referencias con esta misma vista: Pokémon Rojo Fuego / Esmeralda, Stardew Valley, Zelda: The Minish Cap, Golden Sun, Eastward.

#### Las 6 reglas (cada asset tiene que cumplirlas todas)

1. **Se ve la parte de arriba** del objeto: el techo, el asiento del banco, la tapa de la caja.
2. **Se ve la cara de frente**, la que mira hacia abajo de la pantalla: la fachada, la puerta, el canto del asiento.
3. **No se ven los lados.** Como mucho, una franja de 1–2 px.
4. **Nada en diagonal.** Las líneas verticales son verticales y las horizontales son horizontales. No hay punto de fuga ni objetos girados 45° (eso es isométrico y **no sirve**).
5. **Los objetos lejanos no se achican.** Una casa arriba de la pantalla mide lo mismo que una abajo.
6. **La luz viene siempre de arriba a la izquierda**: brillos arriba e izquierda, sombras abajo y a la derecha.

#### Estilo visual (además de la perspectiva)

La perspectiva es la de Rojo Fuego, pero la **estética es detallada y realista**, como `calle_san_pedro.png` y los props de Alan, no caricaturesca:

- **Colores apagados y terrosos**, sacados de la referencia: estuco rojo y beige, piedra, asfalto gris azulado, madera oscura. Nada de colores saturados de caricatura, salvo los objetos que lo son de verdad (aguayo, productos, revistas).
- **Desgaste:** manchas, humedad que sube del zócalo, desconchados, óxido, grietas, bacheo, pintura vial gastada.
- **Contorno oscuro pero no negro** (marrón o gris muy oscuro), integrado en el color del objeto.
- **Detalle a escala de píxel:** puertas con tableros, montantes con rayos, balcones de hierro, adoquines de 4 px de alto con brillo arriba y sombra abajo.
- **Escala de detalle de la referencia:** `calle_san_pedro.png` reducida al 25 % (688×384) tiene exactamente la densidad de píxeles del juego. Es la mejor guía para saber cuánto detalle cabe.

**Consecuencia para el suelo:** solo se ven las caras que miran al sur. El cordón de la acera de arriba de una calle muestra su cara (tile `acera_cordon`); el de la acera de abajo no.

#### Qué sirve y qué no

| ✅ Sirve | ❌ No sirve |
|---|---|
| Banco visto de frente: respaldo arriba, asiento, patas | Banco en diagonal |
| Quiosco: techo arriba + fachada con mostrador | Quiosco girado mostrando dos caras |
| Minibús de lado con el techo visible (versión de frente/espalda aparte) | Minibús en 3/4 girado |
| Calle armada con tiles de 32×32 | Ilustración de la calle con perspectiva y punto de fuga |

> Los assets en alta resolución que se usan hoy en `TestMovimiento` (banco, minibús, quiosco, puesto de api, poste, `calle_san_pedro.png`) están en diagonal o con punto de fuga. **Hay que rehacerlos con esta vista.** No se pueden "girar" por código. `StreetProp` queda solo para esa escena de prueba; los niveles nuevos usan `Prop`.

#### Tamaños (todo alineado a la cuadrícula de 32 px)

| Objeto | Dibujo | Base (colisión) |
|---|---|---|
| Caja, basurero, tramo de reja | 32×44 a 32×48 | 1×1 tile |
| Poste de luz (con transformador) | 32×128 | 1×1 |
| Árbol | 64×112 | 1×1 (solo el tronco) |
| Banco | 64×48 | 2×1 |
| Jardinera | 64×40 | 2×1 |
| Puesto de api (con sombrilla) | 64×96 | 2×1 |
| Quiosco | 96×112 | 3×2 |
| Minibús de lado | 128×64 a 128×80 | 4×2 |
| Casa colonial de dos pisos | 256×192 | 8×2 |
| Personaje | 32×48 | colisión 18×10 en los pies |

El **ancho del dibujo** suele ser la base en tiles × 32. Excepción: los objetos con copa o sombrilla (árbol) pueden ser más anchos que su base. El **alto** puede ser cualquiera: lo que sobra por encima de la base es el techo o la parte alta, que el jugador puede tapar al pasar por detrás.

#### Prompt base para generar arte con IA

Añadirlo siempre, cambiando solo el objeto y el tamaño:

> *"[OBJETO], detailed realistic pixel art, muted earthy colors, weathered and worn textures (stains, rust, chipped paint), La Paz Bolivia colonial street style, top-down 3/4 view like Pokémon FireRed, front-facing, orthographic, no perspective, no vanishing point, no rotation, not isometric, straight horizontal and vertical edges, top surface and front face visible, light from top-left, dark brown outline (not pure black), transparent background, fits a 32x32 pixel grid, [N] tiles wide"*

Si la herramienta acepta imagen de referencia de estilo, adjuntar `calle_san_pedro.png` o un recorte de `EjemploPerspectiva`: así copia los colores y el nivel de detalle.

Después de generar:

1. **Revisar que ningún borde vaya en diagonal.** Es el error más común.
2. Reducir al tamaño final con *nearest* (sin suavizado).
3. Limpiar a mano los píxeles sueltos en Aseprite.

#### Cómo se usa en Godot

- **Suelo:** nodo `TileMapLayer` con el tileset `assets/tilesets/calle_base.tres` (tiles de 32×32). Se pinta con el pincel en la pestaña *TileMap*. Tiles disponibles (las variantes `_b` sirven para romper la repetición):

  | Grupo | Tiles |
  |---|---|
  | Pasto y tierra | `pasto`, `pasto_b`, `tierra`, `tierra_b` |
  | Aceras | `acera`, `acera_b`, `acera_cordon`, `podotactil` |
  | Pisos de plaza | `adoquin`, `adoquin_b`, `plaza` |
  | Calzada | `asfalto`, `asfalto_b` (con bacheo y grieta), `asfalto_linea`, `asfalto_cebra` |
- **Objetos:** una escena por objeto en `scenes/props/` (`CasaRoja`, `CasaBeige`, `Quiosco`, `PuestoApi`, `Banco`, `Poste`, `Arbol`, `Jardinera`, `Reja`, `Basurero`, `Caja`), todas con el script `Prop.gd`:
  - **Origen** en el centro del borde inferior de la base (donde toca el suelo).
  - **Colisión** solo en la base (`footprint_tiles`), no en todo el dibujo.
  - **Sprite** a tamaño nativo, sin escalar.
  - **Alineación:** al arrastrarlo en el editor se alinea solo a la cuadrícula de 32 px.
  - **Decoración atravesable:** `solid = false` (flores, charcos).
- **Objeto nuevo:** duplicar una escena de `scenes/props/`, cambiar `texture` y `footprint_tiles`. Nada más.
- **Orden de dibujo:** objetos y personajes van dentro de un nodo `Mundo` con **`y_sort_enabled = true`**. El que está más abajo en pantalla se dibuja delante.
- **Ejemplo completo:** `scenes/levels/EjemploPerspectiva.tscn`. En el juego, **F2** muestra la cuadrícula de 32 px.

#### Checklist antes de meter un asset al juego

- [ ] ¿Se ve la parte de arriba y la cara de frente, y nada de los lados?
- [ ] ¿Todos los bordes son horizontales o verticales?
- [ ] ¿El ancho es múltiplo de 32 y está a tamaño nativo (sin escalar en Godot)?
- [ ] ¿La luz viene de arriba a la izquierda?
- [ ] ¿Tiene contorno oscuro (no negro puro), colores apagados como la referencia y algo de desgaste?
- [ ] Puesto junto a los tiles y props de `EjemploPerspectiva`, ¿parece del mismo juego?
- [ ] ¿Su escena en `scenes/props/` tiene la base (`footprint_tiles`) correcta?

---

## 4. Diseño de sistemas (lo que se programa una vez y se reutiliza)

### 4.1 `GameManager` (autoload, ya creado)

- `suspicion` de 0 a 100. `add_suspicion(x)`, `reset_suspicion()`. Al llegar a 100 emite `caught`.
- `clues` (diccionario de pistas encontradas). `collect_clue(id)`, `clue_count()`.
- `current_act`, `ending`.

### 4.2 `SceneManager` (autoload)

- `change_scene(path)` con **fundido a negro** (CanvasLayer + ColorRect + Tween, 0.4 s).
- `reload_checkpoint()` para reiniciar tras ser descubierto.

### 4.3 `DialogueManager` + `DialogueBox`

- Lee diálogos desde JSON en `data/dialogues/`.
- Caja en la parte inferior, retrato a la izquierda, texto letra por letra con SFX de "blip".
- `interact` avanza / completa la línea. Soporta **opciones** (se usa en el Clímax).
- Mientras hay diálogo: el jugador no se mueve y la sospecha no sube.

**Formato de diálogo:**

```json
{
  "id": "climax",
  "lines": [
    { "speaker": "Valdivia", "portrait": "valdivia_amable", "text": "Buen trabajo, Villca. Sabía que eras el indicado." },
    { "speaker": "Samuel", "portrait": "samuel_preocupado", "text": "El contrabando nunca existió." },
    { "speaker": "Samuel", "portrait": "samuel_decidido", "text": "Lo sabía desde la 131, doctor.",
      "if_clues_gte": 2 },
    { "choice": [
        { "text": "Entregar el archivo", "set": "ending_a", "goto": "final_a" },
        { "text": "Romper el cerco",    "set": "ending_b", "goto": "final_b" }
    ] }
  ]
}
```

`if_clues_gte` permite mostrar líneas solo si el jugador tiene N pistas (sección 12 de la historia).

### 4.4 `Player`

- `CharacterBody2D`, movimiento en 8 direcciones, **velocidad 120 px/s**.
- `AnimatedSprite2D` con idle/walk en 3 direcciones.
- Una `Area2D` de interacción delante del jugador; muestra un ícono "E" sobre el objeto interactuable más cercano.
- Variable `costume` (voceador / ambulante / sereno) que cambia el `SpriteFrames`.
- Variable `carrying` (Acto 2): si carga la tarima, **velocidad 70 px/s**.

### 4.5 Componente `VisionCone` (el corazón del juego)

Se usa en guardias, cebras, inspectores, reflectores y seguridad privada.

- Un `Polygon2D` semitransparente para que el jugador **vea** el cono + `Area2D` con la misma forma para detectar.
- Un `RayCast2D` hacia el jugador para que las paredes y cajas **tapen la visión**.
- Parámetros exportados: `range` (px), `angle` (grados), `suspicion_per_second`, `rotate_speed` (para reflectores), `color`.
- Mientras el jugador está dentro y visible: llama `GameManager.add_suspicion(suspicion_per_second * delta)` **solo si la condición del acto lo permite** (ver cada acto). El cono expone una señal `player_spotted(delta)` y **el nivel decide** si sube la sospecha.
- El cono cambia de color: amarillo (tranquilo) → naranja (te está viendo) → rojo (sospecha > 75).

### 4.6 `PatrolPath`

- Un `Path2D` con `PathFollow2D`; el guardia recorre los puntos, se detiene X segundos en cada uno y gira el cono.

### 4.7 Sospecha y derrota

- **HUD:** un ojo arriba a la derecha que se llena y cambia de color.
- La sospecha **baja sola** 8/s cuando nadie te ve (excepto en el Acto 3, donde baja 4/s).
- Al llegar a 100: congelar, silbato o ladrido, pantalla "**¡Te descubrieron!**", y `SceneManager.reload_checkpoint()`.
- **Checkpoints:** inicio de cada parada (Acto 1), inicio de cada batida (Acto 2), inicio de cada sala (Acto 3). Fallar nunca devuelve al jugador más de 2 minutos atrás.

### 4.8 UI general

- `TitleScreen`: título, "Pulsa una tecla para empezar" (**necesario en web para activar el audio**), Jugar, Créditos.
- `HUD`: ojo de sospecha, objetivo actual (texto corto arriba a la izquierda), contador de pistas (0/3).
- `PauseMenu`: Continuar, Volumen música/SFX, Glosario, Salir al título.
- `ChoiceMenu`: dos opciones grandes para el Clímax.
- `Cutscene`: muestra una secuencia de imágenes 640×360 con texto debajo, avanzando con `interact`.

---

## 5. Diseño de cada nivel (con números para ajustar)

> Los números son un punto de partida. Se ajustan en el playtest.

### 5.0 Prólogo (~2 min)

- **Escena:** cuarto de Samuel (una sola pantalla). Samuel está sentado; no se controla.
- **Contenido:** diálogo `prologo.json` con Valdivia. Al final, ilustración de la placa dada vuelta.
- **Técnico:** fondo + 2 retratos + caja de diálogo. Es lo primero que prueba el `DialogueManager`.

### 5.1 Acto 1 — El Voceador de la 131 (~8 min)

**Estructura:** 3 paradas, cada una es una escena pequeña (1–1,5 pantallas de ancho) creada a partir de **una plantilla común** `Parada.tscn`.

**Flujo de cada parada:**

1. El minibús entra a la pantalla y se detiene (tween). Samuel baja.
2. **Temporizador de 90 s** (Torrico grita "¡Ya, ya, vamos!" a los 80 s).
3. Samuel camina por la acera, habla con pasajeros (E) y vocea (X).
4. Al acabar el tiempo (o al pulsar E en la puerta del minibús), sube y pasa a la siguiente parada.

**Mecánica de tapadera:**

- **Vocear (X):** Samuel grita la ruta ("¡San Pedro, Obelisco, Pérez!"). Burbuja de texto + SFX. Le da **4 s de "tapadera"**.
- Si un **guardia municipal** te ve **sin tapadera activa** → la sospecha sube (25/s).
- Si te ve **voceando** → no sube: eres un voceador más.
- Vocear tiene un **cooldown de 1,5 s** para que no se pueda spamear.
- **Hablar con un pasajero dentro de un cono** sube la sospecha aunque tengas tapadera (un voceador no se pone a interrogar).
- **Cebras:** patrullan el paso peatonal. Si cruzas la calzada **fuera** del paso peatonal y una cebra te ve → +30 de sospecha instantánea y silbato.

**Pistas sobre El Choco (sistema de deducción):**

- Cada pasajero con quien hablas tiene un diálogo. Algunos dan un **rasgo** del Choco:
  - "Gorra amarilla y negra" (ya se sabe por el prólogo).
  - "Lleva una bolsa de yute".
  - "Tiene un diente de oro".
  - "Siempre come un api con pastel antes de subir" (lleva un vaso en la mano).
- Los rasgos se anotan solos en una **libreta** (se ve en pausa o con una tecla).
- **Parada 3:** hay 4 hombres con gorra amarilla y negra. Solo uno cumple todos los rasgos. Hablar con el equivocado: +40 de sospecha y ese sospechoso se va. Con 3 errores, reinicio de la parada.

**Las paradas:**

| Parada | Novedad | Contenido |
|---|---|---|
| 1. San Pedro | Tutorial | 4 pasajeros, sin guardias. Se enseña: moverse, hablar, vocear. 1 rasgo. |
| 2. Obelisco | Guardias | 5 pasajeros, 1 guardia con patrulla. 1–2 rasgos. **Pista oculta 1** (guardia con radio). |
| 3. Pérez Velasco | Cebras + deducción | 6 pasajeros + 4 sospechosos, 1 guardia, 2 cebras. Identificar a El Choco. |

**Cierre:** cinemática corta del Choco subiendo a la pisadera y entregando la botella (puede ser con sprites en el nivel + diálogo).

### 5.2 Acto 2 — El Puesto Bajo Sombra (~9 min)

**Escena:** El Prado, 1 pantalla y media. De izquierda a derecha: palmeras y jardineras (escondite), **puesto de Samuel**, **quiosco de Julia**, acera por donde pasa la batida, calzada.

**Fase de atención (entre batidas, ~90 s cada una):**

- Llegan clientes y se paran frente al puesto con un **globo** que muestra lo que quieren: 🍬 dulce, 📰 periódico, 🥤 refresco.
- El puesto tiene 3 casillas (una por producto). Samuel va a la casilla, pulsa E para tomar el producto y E de nuevo frente al cliente para entregarlo.
- Cada cliente tiene una **barra de paciencia** (10 s). Bien atendido: +confianza. Mal o tarde: el cliente se va, sin penalización de sospecha.
- **Confianza de Julia:** barra de 0 a 100 en el HUD. Meta para la revelación: **60** (se ajusta en playtest).

**Fase de batida:**

1. Suena el **silbato** + la camioneta aparece en la esquina. Cuenta regresiva visible.
2. Samuel debe **cargar la tarima (X)** y llevarla detrás de las palmeras. Cargando se mueve a 70 px/s.
3. Los inspectores entran y su **cono barre la acera** de derecha a izquierda.
4. Si el cono toca la tarima o a Samuel con la tarima → **decomiso** → reinicio de la batida (checkpoint).
5. Si todo está escondido cuando pasa el cono → se van, **+15 de confianza**.

| Batida | Tiempo para esconder | Dificultad |
|---|---|---|
| 1 | 8 s | Solo tu tarima. Cono lento. |
| 2 | 6 s | Cono más largo. **Pista oculta 2** (planilla) cae en la zona del cono. |
| 3 | 9 s | Tu tarima **y** 2 bultos del quiosco de Julia (3 viajes). Cono rápido. |

**Cierre:** tras la batida 3 (y con confianza ≥ meta) → diálogo de Julia → **cinemática de la revelación** (ilustración de la botella con la base abierta) → diálogo largo del callejón.

> Si el jugador no llega a la meta de confianza tras la batida 3, se repite una fase de atención extra corta. Nunca bloquear al jugador.

### 5.3 Acto 3 — Turno Clandestino (~8 min)

**Ambientación:** oscuridad con `CanvasModulate` azul oscuro, `PointLight2D` en reflectores y en la linterna de Samuel, partículas de **neblina**, vagones y rieles en desuso, skyline con el Illimani y las luces de las laderas de Pura Pura al fondo (parallax).

**Reglas del acto:**

- **Cualquier** cono que te vea sube la sospecha (no hay tapadera). Sube a 40/s; baja a 4/s.
- **Perro:** detecta con un **círculo** (radio 80 px) si Samuel **se mueve** dentro. Si te quedas quieto, no te detecta. Al detectarte, ladra: +35 instantáneo y los guardias cercanos van al punto.
- **Linterna (X):** encenderla deja ver objetos y pistas en zonas oscuras, pero **duplica el rango** en que los guardias te ven. Decisión de riesgo.

**Salas (cada una es checkpoint):**

| Sala | Contenido |
|---|---|
| 1. Patio de carga | 2 reflectores giratorios, cajas como cobertura, 1 guardia estático. Enseña: los conos se tapan con objetos. |
| 2. Galpón | 2 guardias con patrulla cruzada + 1 perro dormido/despierto. Pasillos de cajas. |
| 3. Archivo | 1 guardia que entra y sale. **Caja fuerte:** al pulsar E, UI con 4 ruedas de números; la combinación viene del diálogo de Julia (también en la libreta). **Pista oculta 3** en el escritorio. |
| 4. Pasarela de carga | Sin enemigos. Al llegar al borde → transición al Clímax. |

### 5.4 Clímax (~2 min) + Final (~1 min)

- Ilustración de las luces altas de la vagoneta → diálogo con retratos → `ChoiceMenu`.
- Líneas condicionadas a pistas (`if_clues_gte: 2`).
- **Final A** y **Final B**: 3–4 ilustraciones cada uno + texto de cierre (variante según pistas) → créditos.

---

## 6. Lista de escenas y scripts

| Escena | Script | Dueño | Prioridad |
|---|---|---|---|
| `scenes/core/Main.tscn` | — | A | P0 |
| `scenes/ui/TitleScreen.tscn` | `TitleScreen.gd` | A | P0 |
| `scenes/ui/DialogueBox.tscn` | `DialogueBox.gd` | A | P0 |
| `scenes/ui/HUD.tscn` | `HUD.gd` | A | P0 |
| `scenes/ui/PauseMenu.tscn` | `PauseMenu.gd` | A | P1 |
| `scenes/ui/ChoiceMenu.tscn` | `ChoiceMenu.gd` | A | P0 |
| `scenes/ui/CaughtScreen.tscn` | `CaughtScreen.gd` | A | P0 |
| `scenes/ui/SafeDial.tscn` | `SafeDial.gd` | A | P1 |
| `scenes/entities/Player.tscn` | `Player.gd` | A | P0 |
| `scenes/entities/Guard.tscn` | `Guard.gd` + `VisionCone.gd` + `PatrolPath` | A | P0 |
| `scenes/entities/Cebra.tscn` | hereda de `Guard` | A | P1 |
| `scenes/entities/Dog.tscn` | `Dog.gd` | A | P1 |
| `scenes/entities/Searchlight.tscn` | `VisionCone.gd` con rotación | A | P0 |
| `scenes/entities/NPC.tscn` | `NPC.gd` (diálogo, rasgos) | A | P0 |
| `scenes/entities/Customer.tscn` | `Customer.gd` | A | P0 |
| `scenes/levels/Prologo.tscn` | `Prologo.gd` | A | P0 |
| `scenes/levels/Parada.tscn` (plantilla) | `Parada.gd` | A | P0 |
| `scenes/levels/Acto1_SanPedro.tscn` / `_Obelisco` / `_PerezVelasco` | heredan `Parada` | A (lógica) / B (decorado) | P0 |
| `scenes/levels/Acto2_Prado.tscn` | `Acto2_Prado.gd` | A / B | P0 |
| `scenes/levels/Acto3_Deposito.tscn` | `Acto3_Deposito.gd` | A / B | P0 |
| `scenes/levels/Climax.tscn` | `Climax.gd` | A | P0 |
| `scenes/cutscenes/Cutscene.tscn` | `Cutscene.gd` | A | P0 |
| Autoloads | `GameManager` ✅, `SceneManager`, `DialogueManager`, `AudioManager` | A | P0 |

---

## 7. Lista de assets

**Prioridad:** **P0** = sin esto no hay juego · **P1** = el juego se ve/oye bien · **P2** = solo si sobra tiempo.

### 7.1 Arte

**Personajes (32×48, idle 2f + walk 4f, 3 direcciones salvo indicación):**

| Asset | Prioridad | Nota |
|---|---|---|
| Samuel voceador | P0 | + pose de vocear (1–2 frames) |
| Samuel ambulante | P0 | + pose cargando tarima |
| Samuel sereno | P0 | linterna |
| Guardia municipal | P0 | Acto 1 |
| Cebra | P1 | ¡Icónico! Vale la pena. Sin él, usar otro guardia. |
| Inspector de la Intendencia | P0 | Acto 2 |
| Seguridad privada | P0 | Acto 3 |
| Perro | P1 | 32×32 |
| Pasajero/cliente genérico ×4 | P0 | **Mismos sprites con cambio de paleta** (ropa, pelo, sombrero, pollera). |
| El Choco | P0 | Variante con diente de oro y bolsa de yute. |
| Sospechosos con gorra ×3 | P0 | Variantes del genérico con gorra. |
| Doña Julia | P0 | Puede ser solo idle (no camina mucho). |
| Don Torrico | P2 | Basta con su retrato. |

**Retratos (96×96):**

| Retrato | Prioridad |
|---|---|
| Samuel (neutral, preocupado, decidido) | P0 (neutral) / P1 (resto) |
| Valdivia (amable, frío) | P0 |
| Doña Julia (seria, desconfiada) | P0 |
| El Choco | P1 |
| Don Torrico | P1 |

**Entornos y props:**

| Asset | Prioridad |
|---|---|
| Tileset calle de día (acera, adoquín, asfalto, paso peatonal) | P0 |
| Minibús | P0 |
| Fondos de las 3 paradas (fachadas: mercado de San Pedro, Obelisco, Pérez Velasco) | P1 (P0 = fachada genérica) |
| Tileset Prado de tarde (acera, jardineras, palmeras) | P0 |
| Puesto plegable + tarima + quiosco de Julia | P0 |
| Camioneta de la Intendencia | P1 |
| Tileset depósito de noche (piso, muros, rejas, cajas) | P0 |
| Reflector | P0 |
| Caja fuerte + escritorio | P0 |
| Skyline del Illimani + laderas y vías de Pura Pura (parallax) | P1 |
| Cuarto de Samuel (prólogo) | P0 |
| Botella "Caimán 96°" (ítem e ícono) | P0 |
| Íconos: ojo de sospecha, producto (dulce, periódico, refresco), pista, tecla E | P0 |
| Caja de diálogo (nine-patch) | P0 |

**Ilustraciones 640×360 (cinemáticas):**

| Ilustración | Prioridad | Si no hay tiempo… |
|---|---|---|
| Logo / pantalla de título | P0 | Texto con la fuente + minibús. |
| Placa dada vuelta (prólogo) | P2 | Diálogo sobre el fondo del cuarto. |
| Botella abierta con planillas (revelación) | P1 | Ítem grande centrado en pantalla. |
| Luces altas de la vagoneta (clímax) | P1 | Pantalla blanca + vagoneta en el nivel. |
| Final A: patrulla en la lluvia / Julia baja la persiana / ventanilla | P0 (al menos 2) | Una sola con texto. |
| Final B: salto al minibús / radio / pisadera al amanecer | P0 (al menos 2) | Una sola con texto. |

### 7.2 Audio

**Música (loops de 30–60 s):**

| Pista | Uso | Prioridad |
|---|---|---|
| Tema principal | Título, prólogo, créditos | P0 |
| Día en la calle | Acto 1 (rítmico, bocinas) | P0 |
| Tarde en El Prado | Acto 2 (más tensión en batidas: subir tempo o capa extra) | P1 (puede reusar el del Acto 1) |
| Noche | Acto 3 (lenta, grave) | P0 |
| Finales | Clímax/finales (melancólico) | P1 |

**SFX (P0 salvo indicación):** silbato, blip de diálogo, paso, voceo (grito corto o 3 voces grabadas), sospecha subiendo (tono), "¡Te descubrieron!", entregar producto / caja registradora, levantar tarima, motor y bocina de minibús, puerta, ladrido (P1), reflector zumbido (P2), clic de caja fuerte, recoger pista, chispazo (final B, P1), lluvia (final A, P1).

---

## 8. Cronograma día por día

> Fechas de 2026. Si los días de semana tienen clases o trabajo, **los fines de semana son los días fuertes** y entre semana se cumplen solo los P0 del día.
> Al final de cada día: **merge a `main` + build web de prueba.**

### Día 1 — Viernes 6 (hoy, noche): Arranque

**Ambos:**

- [ ] Leer HISTORIA.md y este documento. Acordar roles.
- [ ] Instalar la **misma versión** de Godot 4.x.
- [ ] Crear repo en GitHub, subir esta estructura, que el otro haga clone y abra el proyecto sin errores.
- [ ] Revisar las reglas y fecha/hora exacta de entrega de la jam.

**Dev A:**

- [ ] Crear `Main.tscn` como escena principal y una escena de prueba con un cuadrado que se mueve.
- [ ] **Exportar a web y probar en el navegador** (y subir a itch.io como borrador privado). Opciones: plantilla web de la misma versión de Godot, **Thread Support desactivado** (así no hace falta SharedArrayBuffer en itch).

**Dev B:**

- [ ] Elegir **paleta** (24–32 colores) y **fuente** (verificar tildes, ñ, ¿¡).
- [ ] Juntar fotos de referencia: minibuses, San Pedro, Obelisco, Pérez Velasco, El Prado, galpones y maestranza ferroviaria de noche.
- [ ] Revisar a Samuel 32×48 dentro de una escena para fijar el estilo.

**Terminado cuando:** los dos abren el mismo proyecto desde git y hay una build web funcionando en itch (aunque sea un cuadrado).

### Día 2 — Sábado 7: Sistemas base

**Dev A:**

- [ ] `Player` (movimiento, animación con placeholders, área de interacción).
- [ ] `VisionCone` (polígono visible + detección + raycast que choca con paredes).
- [ ] `Guard` con `PatrolPath`.
- [ ] Sospecha en `GameManager` + `HUD` con el ojo.
- [ ] `CaughtScreen` + `SceneManager` con fundido y checkpoint.
- [ ] `DialogueManager` + `DialogueBox` leyendo JSON (sin opciones aún).

**Dev B:**

- [ ] **Samuel voceador** completo (idle, walk, vocear).
- [ ] **Guardia municipal** completo.
- [ ] Tileset calle de día.
- [ ] Caja de diálogo nine-patch + íconos HUD.

**Ambos (30 min):** escribir `prologo.json` y los diálogos de pasajeros del Acto 1 en `data/dialogues/`.

**Terminado cuando:** en una escena de prueba, Samuel camina, un guardia patrulla, si te ve la sospecha sube, a 100 se reinicia, y se puede hablar con un NPC.

### Día 3 — Domingo 8: Acto 1 jugable (greybox)

**Dev A:**

- [ ] Plantilla `Parada.tscn` (llegada del minibús, temporizador, subir para irse).
- [ ] Vocear + tapadera.
- [ ] `NPC` con diálogo y rasgos → libreta.
- [ ] Las 3 paradas montadas con placeholders.
- [ ] Deducción de El Choco en la parada 3.
- [ ] Cebras (reutilizando `Guard`).
- [ ] Prólogo con diálogo.
- [ ] Pista oculta 1.

**Dev B:**

- [ ] Minibús.
- [ ] NPC genérico + 4 variantes de paleta + El Choco + sospechosos.
- [ ] Retratos: Samuel neutral, Valdivia, Julia.
- [ ] Cebra (si hay tiempo).

**Terminado cuando:** se puede jugar Prólogo → Acto 1 de principio a fin **con cuadrados**, y dura entre 7 y 10 min.

### Día 4 — Lunes 9: Acto 1 con arte → **HITO 1**

**Dev A:**

- [ ] Integrar todo el arte del Acto 1. Ajustar colisiones y conos.
- [ ] `TitleScreen` con "pulsa una tecla".
- [ ] Playtest propio del Acto 1 y ajuste de números.

**Dev B:**

- [ ] Fachadas de las paradas.
- [ ] Cuarto de Samuel (prólogo).
- [ ] Empezar **Samuel ambulante** + tarima.
- [ ] Música: **tema principal** o **día en la calle**.

**🏁 HITO 1:** build web con Título → Prólogo → Acto 1 completo **con arte**. Que **una persona externa** lo juegue. Anotar dónde se pierde o se aburre.

### Día 5 — Martes 10: Acto 2 jugable (greybox)

**Dev A:**

- [ ] `Customer` con globo de pedido y paciencia.
- [ ] Puesto con 3 casillas; tomar y entregar productos.
- [ ] Barra de confianza.
- [ ] Batidas: silbato, cuenta regresiva, cargar tarima, cono que barre, decomiso.
- [ ] Las 3 batidas con su progresión.
- [ ] Pista oculta 2.
- [ ] Diálogo de la revelación.

**Dev B:**

- [ ] Samuel ambulante completo.
- [ ] Inspector.
- [ ] Tileset Prado + puesto + quiosco + palmeras.
- [ ] Doña Julia.

**Terminado cuando:** el Acto 2 se juega de principio a fin con placeholders o arte parcial.

### Día 6 — Miércoles 11: Acto 2 con arte → **HITO 2**

**Dev A:**

- [ ] Integrar arte del Acto 2.
- [ ] `Cutscene.tscn` genérica (imagen + texto).
- [ ] `PauseMenu` con volumen y glosario.
- [ ] `ChoiceMenu`.

**Dev B:**

- [ ] Ilustración de la revelación (o ítem grande).
- [ ] Camioneta de la Intendencia.
- [ ] Empezar **tileset depósito de noche** + Samuel sereno.

**🏁 HITO 2:** build web con Prólogo + Acto 1 + Acto 2. Segundo playtest externo.

### Día 7 — Jueves 12: Acto 3 + Clímax (greybox)

**Dev A:**

- [ ] Iluminación nocturna (`CanvasModulate`, `PointLight2D`).
- [ ] Reflectores giratorios.
- [ ] Perro.
- [ ] Linterna.
- [ ] Las 4 salas.
- [ ] Caja fuerte (`SafeDial`).
- [ ] Pista oculta 3.
- [ ] Clímax con elección y líneas condicionadas.
- [ ] Finales A y B con placeholders.

**Dev B:**

- [ ] Samuel sereno.
- [ ] Seguridad privada.
- [ ] Perro.
- [ ] Reflector.
- [ ] Caja fuerte.
- [ ] Música de **noche**.

**Terminado cuando:** **el juego se puede terminar de principio a fin**, por ambos finales, aunque el Acto 3 y los finales tengan placeholders.

### Día 8 — Viernes 13: Arte final + finales → **HITO 3 / FEATURE FREEZE**

**Dev A:**

- [ ] Integrar el arte del Acto 3 y de los finales.
- [ ] Créditos.
- [ ] Conectar todos los SFX que haya.
- [ ] Partida completa cronometrada: **¿dura ~30 min?** Si dura menos de 22 o más de 38, ajustar temporizadores y número de clientes/pasajeros.

**Dev B:**

- [ ] Ilustraciones de los finales (al menos 2 por final).
- [ ] Skyline del Illimani y laderas de Pura Pura.
- [ ] SFX restantes.
- [ ] Música de finales.

**🏁 HITO 3 — 23:59:** contenido completo. **A partir de aquí no se añaden mecánicas.**

### Día 9 — Sábado 14: Pulido, playtest y **ENTREGA**

**Mañana — playtest:**

- [ ] 2–3 personas externas juegan la build web completa sin ayuda. Anotar: dónde se atascan, qué no entienden, cuánto tardan, si algún paso los bloquea.

**Tarde — arreglos (por prioridad):**

1. Bugs que bloquean el avance o crashean.
2. Cosas que el playtest no entendió (textos del objetivo, tutorial).
3. Dificultad (normalmente hay que **bajarla**).
4. **Juice:** pequeño temblor de cámara al ser descubierto, parpadeo del ojo, partículas de polvo al correr, rebote en los globos de diálogo.

**Dev B en paralelo — página de itch.io:**

- [ ] Portada 630×500.
- [ ] 3–5 capturas.
- [ ] Descripción corta.
- [ ] Controles.
- [ ] Créditos (incluida la fuente y la música si son de terceros).
- [ ] Tags.

**Noche:**

- [ ] Build web final + build Windows (.exe).
- [ ] Probar la build web en **Chrome y Firefox**, en pantalla completa y en ventana.
- [ ] **ENTREGAR.**

### Día 10 — Domingo 15: Colchón

- [ ] Solo si hay un bug grave: arreglar, volver a exportar, resubir (si la jam lo permite).
- [ ] Nada nuevo. Descansar. Jugar los juegos de otros y votar.

---

## 9. Lista de recortes (en este orden)

Si un hito se atrasa más de medio día, se recorta **desde arriba**. Cada recorte está pensado para no romper la historia.

| # | Se recorta | Se reemplaza por | Ahorro |
|---|---|---|---|
| 1 | Ilustración de la placa (prólogo) | Diálogo sobre el fondo del cuarto | Arte |
| 2 | Camioneta de la Intendencia | Solo silbato + inspectores entrando a pie | Arte |
| 3 | Perro | Un guardia extra | Código + arte |
| 4 | Linterna como mecánica | Linterna solo decorativa (luz fija) | Código |
| 5 | Música propia del Acto 2 y finales | Reusar la de día y la principal | Audio |
| 6 | Cebras | Guardias municipales normales | Arte |
| 7 | Pistas ocultas y variantes de texto | Un único texto por final | Código + diálogos |
| 8 | Caja fuerte con ruedas | Pulsar E y "Samuel abre la caja con la combinación de Julia" | Código |
| 9 | Una parada del Acto 1 (de 3 a 2) | Juntar rasgos en 2 paradas | Nivel (~2–3 min de juego) |
| 10 | Una sala del Acto 3 (el galpón) | Patio → Archivo directo | Nivel (~2 min de juego) |
| 11 | Ilustraciones de los finales | 1 imagen por final + texto | Arte |

> **Nunca se recorta:** el cono de visión, la sospecha, la batida del Acto 2, la revelación, el Clímax con la elección y los dos finales. Eso **es** el juego.

---

## 10. Checklist de entrega

- [ ] El juego se puede terminar por **ambos finales** en la build web.
- [ ] No hay errores en la consola del navegador al empezar.
- [ ] El audio suena después del primer clic/tecla.
- [ ] Todos los textos tienen tildes y ñ correctas y ninguno se sale de la caja.
- [ ] Los controles se explican en el juego y en la página.
- [ ] Hay forma de volver a intentar tras ser descubierto sin perder más de 2 minutos.
- [ ] Créditos con el nombre de ambos + recursos de terceros con su licencia.
- [ ] La página de itch tiene portada, capturas, descripción y está **pública** antes de la hora de cierre.
- [ ] Probado en al menos dos navegadores.
- [ ] Se entregó con **horas** de margen, no minutos.

---

## 11. Riesgos y cómo prevenirlos

| Riesgo | Señal de alarma | Qué hacer |
|---|---|---|
| El arte no da abasto | Al final del día 4 el Acto 1 no tiene arte | Recortes 1, 2, 6 y 11. Más variantes de paleta, menos sprites nuevos. |
| El cono de visión da problemas | Al final del día 2 no funciona | Simplificarlo: `Area2D` en forma de cono **sin raycast** (las paredes no tapan). Sigue siendo jugable. |
| La build web falla | Cualquier error en el navegador | Probar el primer día y en **cada hito**. Renderer Compatibility y sin hilos. |
| El juego dura mucho menos de 30 min | Partida completa < 20 min el día 8 | Subir temporizadores de paradas, número de clientes y meta de confianza. **No añadir contenido nuevo.** |
| El juego es muy difícil | Los playtesters fallan más de 3 veces seguidas en un punto | Bajar `suspicion_per_second`, ampliar tiempos de batida, más checkpoints. |
| Conflictos de git | Escenas que no abren tras un merge | Respetar dueños de escenas. Hacer merge al menos una vez al día. |
| Agotamiento | Alguien no duerme | El último día es para pulir, no para crear. Dormir la noche del 13. |

---

## 12. Qué está hecho

- [x] Estructura de carpetas.
- [x] `project.godot` configurado (640×360, escala entera, Compatibility, inputs).
- [x] `GameManager` (sospecha, pistas, acto, final).
- [x] `.gitignore` y `.gitattributes`.
- [x] `docs/HISTORIA.md` y `docs/DESARROLLO.md`.
- [x] `Player` con movimiento en 8 direcciones, animación y gesto 67 con globo de cómic (`SpeechBubble`).
- [x] Base de la perspectiva 3/4 frontal (sección 3.6): tileset `calle_base.tres`, componente `Prop`, escenas en `scenes/props/` y `EjemploPerspectiva.tscn`.

### Avance del 7 de noviembre: inicio jugable

- [x] Menú inicial y controles.
- [x] Prólogo en el cuarto de Samuel, con entrada de Valdivia, golpes y placa.
- [x] Diálogos en JSON y caja reutilizable con revelado progresivo.
- [x] Plantilla `Parada.tscn`, derivada del montaje ortográfico de `EjemploPerspectiva.tscn`.
- [x] San Pedro, Obelisco y Pérez Velasco con minibús lateral, NPC y pasajeros.
- [x] Voceo, tapadera, sospecha, conos con oclusión, cebras y pista de radio.
- [x] Libreta, cuatro sospechosos, elección de El Choco y entrega de la botella.
- [x] Temporizador, fundidos y checkpoint por parada.
- [x] Once assets nuevos a tamaño nativo, fuente pixel con español y SFX originales.
- [x] Objetivos, pausa y reinicio de partida.
- [x] Recorrido automático y revisión visual con Compatibility.

**Siguiente paso:** playtest del Acto 1 (duración, dificultad y legibilidad), preparar la build web al disponer de las plantillas y desarrollar El Prado. Los NPC nuevos usan por ahora un cuadro frontal; quedan pendientes sus animaciones direccionales y los retratos. Alcance y validación en [INICIO_JUGABLE.md](INICIO_JUGABLE.md).
