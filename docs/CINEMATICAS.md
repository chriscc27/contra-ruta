# CONTRA-RUTA — Guía y Biblia de Cinemáticas para IA

> **Proyecto:** *Contra-Ruta* (Godot 4.x · 640×360 base · 16:9)  
> **Propósito:** Especificación de planos, momentos narrativos y prompts listos para generación visual con IA (Midjourney, Flux, Kling, Runway Gen-3, Luma).  
> **Dirección de Arte:** *Noir Andino en Pixel Art Cinematográfico 16-bit / 32-bit* (referencias: *Snatcher*, *Policenauts*, *Katana Zero*, *VA-11 Hall-A*, anime retro ochentero/noventero en pixel art).

---

## 1. Criterios de Dirección de Arte y Recomendaciones de Motor

### 1.1 El peligro del "choque visual" en Game Jams
Un error recurrente al usar IA en juegos pixel art es generar clips 3D fotorrealistas o anime moderno ultra-suavizado. Si el juego es pixel art 2D top-down con resolución `640×360`, meter cinemáticas fotorrealistas destruye la inmersión y la coherencia del proyecto.
Las imágenes y videos generados deben emular **cutscenes de cinemática retro ilustrada (PC-98 / Neo-Geo / Sega CD)**:
- Contornos nítidos o entintado definido (*clean pixel outlines / ink lines*).
- Iluminación dramática claroscuro (*chiaroscuro*, luz de lámparas de tungsteno, faros de autos, neblina fría).
- Paleta andina coherente con `GUIA_ESTILO_PERSONAJES.md` (tonos cálidos de piel paceña, azul cobalto nocturno, gris carbón, amarillo tungsteno).

### 1.2 Formato en Godot 4 (Build Web / Desktop)
Para evitar que la exportación web pese 300 MB o se congele decodificando video:
- **Estrategia A (Recomendada - Motion Comic / Slideshow con Parallax):** Generar 3 o 4 imágenes clave fijas por cinemática a `1280×720` o `640×360`. En Godot se integran con `TextureRect`, usando `Tween` de cámara (paneo lento, zoom suave `1.0 → 1.05`, fundido a negro y textos de subtítulos en tipografía pixel). Pesa menos de 2 MB y corre perfecto en navegadores.
- **Estrategia B (Clips de video cortos):** Generar clips de `3` a `5` segundos máximo en `H.264 / WebM / OGV`, a 24 fps, con compresión alta y sin movimientos de cámara violentos que distorsionen los píxeles.

---

## 2. Mapa General de Cinemáticas (6 Momentos Clave)

| Código | Momento del Juego | Función Narrativa | Formato Sugerido |
| :--- | :--- | :--- | :--- |
| **CIN-01** | **Lunes (18:00 PM)** · Prólogo | El embargo y el pacto en el cuarto de Samuel | 3 viñetas / Slide con paneo |
| **CIN-02** | **Miércoles (Mediodía)** · Pérez Velasco | El encuentro con El Choco y la plantilla | 2 viñetas / Clip corto 4s |
| **CIN-03** | **Viernes (Tarde)** · El Prado | El saco en el mostrador y el café derramado | 2 viñetas de alta tensión |
| **CIN-04** | **Viernes Noche / Sábado Madrugada** | Taller de cerrajería y llegada a Pura Pura | Clip 4s (chispas) + Viñeta paisaje |
| **CIN-05** | **Domingo (06:00 AM)** · Portón exterior | Encrucijada ante los faros de Valdivia | Viñeta dramática de decisión |
| **CIN-06A**| **Epílogo Final A** · "Poner la cara" | La entrega digna ante el barrio y la policía | 3 viñetas resolutivas |
| **CIN-06B**| **Epílogo Final B** · "¡A Contra-Ruta!" | Salto al minibús y plano final en la pisadera | Clip 4s intro + viñeta legendaria |

---

## 3. Fichas Técnicas y Prompts Detallados por Escena

---

### CIN-01: "El Ultimátum de San Pedro" (Prólogo)

* **Ubicación en el juego:** `scenes/levels/Prologo.tscn`, justo al iniciar o al interactuar con la puerta tras los 3 golpes secos.
* **Duración:** ~8 a 12 segundos (o 3 diapositivas interactivas con `Espacio`/clic).
* **Emoción:** Desesperación contenida, lealtad familiar, frío del atardecer paceño.
* **Secuencia de planos:**
  1. **Plano 1 (Medio-Largo):** Interior del modesto cuarto de Samuel en San Pedro. Ventana con vista al atardecer sobre las laderas. Una caldera de aluminio humeando sobre una hornilla rústica.
  2. **Plano 2 (Primer Plano):** Las manos temblorosas y callosas de Don Torrico sosteniendo el documento judicial con el sello rojo de *Inversiones Valdivia S.A.* y la fecha del remate: *"DOMINGO 07:00 AM"*.
  3. **Plano 3 (Plano Medio):** Samuel mirando fijamente el papel con determinación, Don Torrico con la mirada baja y Doña Julia con gesto de angustia. Samuel se ajusta el cuello de la chamarra.

#### Prompt para Generador de Imágenes (Midjourney v6 / Flux):
```text
16-bit retro cinematic pixel art cutscene, late 1980s PC-98 anime adventure game aesthetic, interior of a humble cozy room in La Paz Bolivia, golden hour twilight sunset through a small window with mountain slopes visible outside, steaming aluminum kettle on a vintage stove, an elderly tired indigenous driver with gray hair and a worried middle-aged cholita woman showing an official court eviction paper with red stamp to a determined 20s Bolivian young man, dramatic side lighting, warm amber and cool twilight shadow palette, dithering shading, crisp clean pixel outlines, cinematic 16:9 composition --ar 16:9 --style raw
```

#### Prompt para Video (Runway Gen-3 / Kling 1.5):
```text
Slow cinematic zoom in on a worn eviction notice held by weathered hands, steaming kettle on a small stove in background with steam rising, moody amber sunset lighting through the window, retro pixel art anime style 16-bit, atmospheric dust motes, subtle breathing movement, steady static camera.
```

---

### CIN-02: "El Trato en las Sombras" (Miércoles)

* **Ubicación en el juego:** `scenes/levels/MiercolesPerez.tscn`, al acertar la seña secreta del "cajón tres" con El Choco.
* **Duración:** ~6 segundos (o 2 viñetas).
* **Emoción:** Conspiración clandestina, oficio de cerrajero callejero, desconfianza que se convierte en pacto.
* **Secuencia de planos:**
  1. **Plano 1 (Plano Detalle / Medio Corto):** Rincón techado y sombrío cerca de la Pérez Velasco. El Choco de perfil con su gorra amarilla y negra, morral de cuero gastado del que asoman ganzúas de acero; sonríe de medio lado revelando un destello dorado en su diente de oro.
  2. **Plano 2 (Inserto / Mano a Mano):** Las manos de El Choco, manchadas de aceite de cerradura, deslizan hacia las manos de Samuel una pequeña hoja de papel milimetrado doblada.

#### Prompt para Generador de Imágenes (Midjourney v6 / Flux):
```text
16-bit retro pixel art cutscene, PC-98 adventure game aesthetic, close-up profile of an underground Bolivian street locksmith in a shadowy alley of La Paz, wearing a black and yellow cap, worn leather satchel with gleaming steel lockpicks, showing a subtle smirk with a glimmering gold tooth, greasy fingers holding a pocket graph paper template, urban neon reflection and cool cobblestone shadows, retro anime dithering, sharp pixel art detailing --ar 16:9 --style raw
```

#### Prompt para Video (Runway Gen-3 / Kling 1.5):
```text
Close-up of a sly street locksmith in a yellow-black cap leaning from the shadows, subtle gold tooth glint when smiling, passing a folded grid paper blueprint, gritty urban noir pixel art animation, subtle city traffic lights blinking in background bokeh, 24fps retro cutscene.
```

---

### CIN-03: "El Saco en el Mostrador" (Viernes)

* **Ubicación en el juego:** `scenes/levels/ElPrado.tscn`, justo al iniciar el minijuego `KeyPhotoMinigame.tscn`.
* **Duración:** ~5 segundos (o 2 viñetas rápidas de tensión).
* **Emoción:** Tensión de atraco (*heist suspense*), adrenalina, cuenta regresiva silenciosa.
* **Secuencia de planos:**
  1. **Plano 1 (Corte Rápido):** La taza de café tambaleándose y salpicando la manga del Lic. Méndez. El contador, irritado, quitándose el saco formal en el mostrador del quiosco.
  2. **Plano 2 (Plano Cenital / Macro):** El saco gris oscuro doblado sobre el mostrador de madera. Del bolsillo entreabierto cuelga el llavero dorado con la llave maestra de alta seguridad. A pocos centímetros, la mano de Samuel lista con la plantilla milimetrada y la cámara del celular.

#### Prompt para Generador de Imágenes (Midjourney v6 / Flux):
```text
Cinematic pixel art cutscene, top-down angled close-up view on a weathered wooden kiosk counter, a charcoal wool suit jacket resting on the counter with a shiny brass master key on a golden keychain slipping out of the pocket, beside it a millimeter graph paper and a modern smartphone camera lens, high-tension heist moment, sharp contrast, dramatic shadow cast, PC-98 retro graphic adventure style, precise 16-bit pixel aesthetics --ar 16:9 --style raw
```

#### Prompt para Video (Runway Gen-3 / Kling 1.5):
```text
Top-down macro shot, golden master key on a charcoal suit pocket lying on a wooden kiosk counter, camera slightly vibrating with suspense, running water sound implied, subtle steam from a spilled coffee cup nearby, pixel art retro aesthetic, slow rack focus.
```

---

### CIN-04: "Punto de No Retorno" (Noche del Viernes / Madrugada del Sábado)

* **Ubicación en el juego:** Transición entre `TallerChoco.tscn` y la llegada a `scenes/levels/PuraPura.tscn`.
* **Duración:** ~8 segundos (o 2 viñetas consecutivas con música de tensión baja).
* **Emoción:** Determinación fría, misterio nocturno, escala monumental de la noche paceña.
* **Secuencia de planos:**
  1. **Plano 1 (Plano Detalle / Acción):** Primer plano de la máquina duplicadora de llaves en el taller oscuro de El Choco. La muela giratoria talla la réplica de bronce arrojando una lluvia brillante de chispas anaranjadas sobre el metal.
  2. **Plano 2 (Plano General Nocturno):** Plano panorámico exterior de los galpones y patios ferroviarios de Pura Pura. Siluetas de vagones viejos, reflectores de seguridad barriendo el suelo con conos de luz fría, neblina baja y al fondo la silueta majestuosa y nevada del Illimani bajo la luna.

#### Prompt para Generador de Imágenes (Midjourney v6 / Flux):
```text
16-bit retro cinematic pixel art, wide panoramic establishing shot of Pura Pura train depot in La Paz at 2 AM, abandoned rusty train cars and corrugated iron warehouses, rotating security searchlights cutting through dense low fog, towering snow-capped Mount Illimani in the background bathed in cold moonlight and distant hillside city lights, moody noir palette of deep midnight blue, industrial amber, and crisp cold white, dithering shadows, vintage adventure cutscene --ar 16:9 --style raw
```

#### Prompt para Video (Runway Gen-3 / Kling 1.5):
```text
Wide cinematic night shot of an industrial warehouse train depot in the mountains, security spotlights slowly scanning across misty abandoned train tracks, majestic snowy Illimani mountain in distance under the starry sky, gentle fog drifting, retro pixel art anime cutscene style, slow camera tilt down.
```

---

### CIN-05: "Los Faros en el Portón" (Domingo 06:00 AM — La Elección)

* **Ubicación en el juego:** `scenes/levels/ClimaxPorton.tscn`, justo antes de que aparezca la UI de elección `ChoiceMenu` (**[PONER LA CARA]** vs **[¡CONTRA-RUTA!]**).
* **Duración:** ~6 segundos.
* **Emoción:** Clímax absoluto, confrontación, sonido ensordecedor de motores y sirenas lejanas.
* **Secuencia de planos:**
  1. **Plano Medio Frontal / Contrapicado:** Samuel parado en la pasarela del portón sosteniendo la carpeta roja bajo el brazo y la caja de pagarés en la mano.
  2. Frente a él, dos conos de luz cegadora de los faros de la vagoneta negra de Valdivia que bloquea la reja. A lo lejos, destellos de balizas azules y rojas de patrullas policiales subiendo la curva.

#### Prompt para Generador de Imágenes (Midjourney v6 / Flux):
```text
Dramatic 16-bit pixel art cutscene, low-angle shot, young Bolivian protagonist standing at the metal gate of an industrial depot at dawn holding a red evidence folder and an antique tin document box, blinded by powerful high-beam headlights from a luxury black SUV blocking the exit, red and blue police beacon reflections in distant morning mist, high contrast silhouette, retro noir thriller anime aesthetic, cinematic 16:9 --ar 16:9 --style raw
```

#### Prompt para Video (Runway Gen-3 / Kling 1.5):
```text
Low-angle dramatic shot, harsh car headlights illuminating a young man standing with documents, glaring high beams cutting through dawn mist, distant flashing police sirens reflections, camera handheld shake, tense retro pixel art anime aesthetic.
```

---

### CIN-06A: Epílogo "Poner la Cara" (Final A)

* **Ubicación en el juego:** Secuencia final tras elegir entregarse en `ChoiceMenu`.
* **Duración:** ~10 a 15 segundos (3 diapositivas narradas).
* **Emoción:** Justicia moral, dignidad popular, redención comunitaria.
* **Secuencia de planos:**
  1. **Plano 1 (Plano Medio):** Samuel entregando en mano los títulos de propiedad a Don Torrico y Doña Julia rodeados por los vecinos de San Pedro. Don Torrico lo abraza con lágrimas en los ojos.
  2. **Plano 2 (Plano Detalle):** El Dr. Valdivia siendo intervenido por dos policías que revisan las pruebas falsificadas de la carpeta roja; Valdivia con rostro descompuesto.
  3. **Plano 3 (Plano Final):** Samuel sentado en la parte trasera de una patrulla policial abierta, con la frente en alto y una sonrisa tranquila, mientras el sol de la mañana ilumina la Plaza San Pedro llena de gente aplaudiendo.

#### Prompt para Generador de Imágenes (Midjourney v6 / Flux):
```text
16-bit retro pixel art victory cutscene, emotional morning scene in San Pedro square La Paz, smiling young man in a jacket sitting respectfully in the open back of a police patrol car with his head held high, looking at an elderly minibus driver and neighborhood cholita holding their recovered deed papers, bright morning sunlight breaking over the colonial church, warm triumphant atmosphere, PC-98 anime style, clean pixel art --ar 16:9 --style raw
```

---

### CIN-06B: Epílogo "¡A Contra-Ruta!" (Final B)

* **Ubicación en el juego:**
  - **Parte 1 (Intro Escape):** Inmediatamente al elegir la opción en `ChoiceMenu` (transición al minijuego de conducción `EscapeContraRuta.tscn`).
  - **Parte 2 (Outro Legendario):** Al superar los 45 segundos de persecución y llegar a la radio comunitaria.
* **Duración:** Clip de 3s (intro) + Viñeta final fija de créditos.
* **Emoción:** Adrenalina pura, libertad callejera, folklore urbano y picardía paceña.
* **Secuencia de planos:**
  1. **Intro (Plano de Acción):** Samuel arroja una llave de tuercas al tablero eléctrico; chispazo eléctrico azul, salto acrobático sobre la reja metálica y aterrizaje en el techo blanco de la Línea 131 de Don Torrico que arranca quemando llanta.
  2. **Outro Final (Plano Ícono):** El amanecer dorado tiñe La Paz. Samuel colgado de una sola mano en la pisadera del minibús 131 que baja curveando por la ladera, con medio cuerpo afuera, chamarra al viento, gritando hacia la calle con el Illimani resplandeciente al fondo.

#### Prompt para Generador de Imágenes (Midjourney v6 / Flux) — Intro del Salto:
```text
Dynamic action 16-bit pixel art cutscene, a young man jumping from a chain-link industrial fence amidst electric blue sparks from a blown transformer, landing on the roof of a classic white and green Toyota Hiace minibus speeding away, dawn horizon, high kinetic energy, retro anime action sequence, sharp pixel outlines --ar 16:9 --style raw
```

#### Prompt para Generador de Imágenes (Midjourney v6 / Flux) — Plano Legendario Final:
```text
Iconic retro 16-bit anime pixel art ending cutscene, full view of a young Bolivian man hanging daringly from the open side door step (pisadera) of a classic Bolivian public minibus speeding along a mountain road in La Paz, jacket fluttering in the morning wind, shouting with joy towards the valley, breathtaking sunrise illuminating the snowy peaks of Mount Illimani in pink and gold, urban mountain slopes dotted with brick houses, inspiring, legendary folk hero vibe, PC-98 graphic adventure masterpiece --ar 16:9 --style raw
```

#### Prompt para Video (Runway Gen-3 / Kling 1.5) — Plano Legendario Final:
```text
Side panning tracking shot of a colorful vintage minibus cruising down a winding mountain avenue at sunrise, young man hanging from the side door smiling and waving, wind in hair, golden morning light on towering snowy Andean mountains in background, retro 90s pixel art animation aesthetic, smooth 24fps motion.
```

---

## 4. Negative Prompts Globales (Obligatorios para todas las IAs)

Para evitar que la IA rompa el estilo retro de Contra-Ruta, usar siempre estos términos en el campo negativo:

```text
3D render, photorealistic, modern CGI, smooth vector, blur, bloom overdrive, western cartoon, flat modern corporate art, deformed anatomy, extra fingers, plastic skin, 4k unreal engine, antialiasing blur, oversaturated neon, modern digital painting without pixels.
```

---

## 5. Implementación Rápida en Godot 4 (`CinematicPlayer.gd`)

Para no complicar el cronograma de la Jam, la implementación ideal es una escena reutilizable `CutsceneOverlay.tscn`:

```gdscript
# CutsceneOverlay.gd
extends CanvasLayer

signal cutscene_finished

@onready var texture_rect: TextureRect = $TextureRect
@onready var subtitle_label: Label = $SubtitlePanel/Label
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var slides: Array[Dictionary] = []
var current_slide: int = 0

func play_slideshow(slide_data: Array[Dictionary]) -> void:
	slides = slide_data
	current_slide = 0
	show()
	_display_slide(current_slide)

func _display_slide(index: int) -> void:
	if index >= slides.size():
		emit_signal("cutscene_finished")
		hide()
		return
	
	var data = slides[index]
	texture_rect.texture = load(data["image_path"])
	subtitle_label.text = data["text"]
	
	# Efecto suave de zoom o paneo con Tween
	var tween = create_tween()
	texture_rect.scale = Vector2(1.0, 1.0)
	tween.tween_property(texture_rect, "scale", Vector2(1.04, 1.04), 4.0)

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		current_slide += 1
		_display_slide(current_slide)
```
