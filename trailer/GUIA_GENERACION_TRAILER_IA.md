# Guía de Generación de Trailer con IA — Contra-Ruta

> **Proyecto:** *Contra-Ruta* (Game Jam — Tema: "Al otro lado de la ley")  
> **Formato:** Video 16:9 (1280×720 / 1920×1080), 90 segundos, 19 tomas (1 toma cada 5 s).  
> **Herramientas de IA recomendadas:** Runway (Gen-3 Alpha / Gen-2), Luma Dream Machine, Kling AI, Pika Labs, Hailuo Minimax.  
> **Modo de trabajo:** **Image-to-Video (I2V)** utilizando cada fotograma de `trailer/frames/` como **Start Frame (First Frame)**.

---

## 1. Configuración General para Herramientas de IA

- **Modo:** Image-to-Video (I2V). Sube el fotograma correspondiente como imagen de inicio.
- **Motion / Intensidad de Movimiento:** Valor medio-bajo (`3` a `5` de 10) para evitar que la IA deforme el estilo pixel art.
- **Prompt Base de Estilo (Prefix obligatorio):**  
  `Cinematic 16-bit pixel art style, high quality animation, moody atmospheric lighting, La Paz Bolivia neo-noir aesthetic, preserve pixel art consistency, no blur.`
- **Negative Prompt:**  
  `3D CGI, photorealistic, blurry, distorted faces, deformed limbs, modern western city, overexposed.`

---

## 2. Desglose Toma a Toma (Cada 5 Segundos)

### ACTO 1: La Herida y el Ultimátum (0:00 - 0:15)

#### Toma 01 (00:00 - 00:05) — El Aviso de Embargo
- **Fotograma base:** `frames/shot_01_aviso_embargo.png`
- **Prompt IA:** `Slow macro zoom into legal document on rustic wooden table, soft steam rising from ceramic tea mug, warm flickering lantern light, dark shadows.`
- **Movimiento de cámara:** Zoom lento hacia adelante (*Camera zoom in*).
- **SFX:** Silbido suave de tetera hirviendo, goteo lejano, tictac sordo de reloj de pared.
- **Música:** Nota grave de sintetizador drone con rasgueo lento de charango en tono menor.
- **Texto en pantalla:** *"Hay deudas que no se pagan con dinero..."*

#### Toma 02 (00:05 - 00:10) — La Desesperación de Don Torrico
- **Fotograma base:** `frames/shot_02_torrico_desesperacion.png`
- **Prompt IA:** `Atmospheric pixel art room, elderly man sitting with head in hands grieving, young man in jacket standing resolute, old radio dial softly glowing.`
- **Movimiento de cámara:** Paneo lateral muy suave de derecha a izquierda (*Dolly left*).
- **SFX:** Crujido de madera, estática suave de radio Zenith, suspiro entrecortado de Torrico.
- **Música:** Melodía triste de quena andina acompañada de bajo eléctrico pausado.
- **Texto en pantalla:** *"El sindicato 131 lo perdió todo ante Valdivia."*

#### Toma 03 (00:10 - 00:15) — La Decisión y el Illimani
- **Fotograma base:** `frames/shot_03_decision_chamarra.png`
- **Prompt IA:** `Young man takes dark jacket from rack, silhouette looking through colonial window at dusk, snowy Illimani mountain in sunset, city hillside lights flickering.`
- **Movimiento de cámara:** Ligero tilt hacia arriba hacia la silueta del monte nevado (*Tilt up*).
- **SFX:** Cremallera de chamarra cerrándose, viento frío de la cordillera silbando en la ventana.
- **Música:** Entrada súbita de percusión sorda de bombo legüero marcando tensión.
- **Texto en pantalla:** *"Plazo límite: Domingo 07:00 AM."*

---

### ACTO 2: La Conspiración en las Calles de La Paz (0:15 - 0:40)

#### Toma 04 (00:15 - 00:20) — El Obelisco y la Ciudad Caótica
- **Fotograma base:** `frames/shot_04_obelisco_anticuchera.png`
- **Prompt IA:** `Busy street plaza at dusk, street food brazier smoking with glowing embers, flock of pigeons flying upwards, loan shark guards watching crowd.`
- **Movimiento de cámara:** Paneo rápido horizontal (*Pan right*), palomas cruzando la lente.
- **SFX:** Chisporroteo de carne sobre brasas, aleteo de palomas, murmullo bullicioso de transeúntes.
- **Música:** Rápido arpegio de charango fusionado con arpegiador synthwave ochentero.

#### Toma 05 (00:20 - 00:25) — El Prado y la Cebra Vial
- **Fotograma base:** `frames/shot_05_prado_cebra_trafico.png`
- **Prompt IA:** `Urban avenue traffic in pixel art, iconic zebra crossing guard holding stop sign, colorful minibuses and city bus waiting, exhaust smoke.`
- **Movimiento de cámara:** Cámara estática a nivel de calle con vibración sutil (*Static street level*).
- **SFX:** Bocinazos agudos de minibús, silbato enérgico de la cebra vial, motor diésel regulando.
- **Música:** Ritmo constante acelerando hacia compás de 120 BPM.
- **Texto en pantalla:** *"AL OTRO LADO DE LA LEY"*

#### Toma 06 (00:25 - 00:30) — Cafetería Doña Julia
- **Fotograma base:** `frames/shot_06_cafeteria_julia_rutina.png`
- **Prompt IA:** `Warm coffee shop interior, waiter carrying tray with steaming coffee cups, customers talking, espresso machine releasing vapor plume.`
- **Movimiento de cámara:** Travellling lateral siguiendo el movimiento del mozo (*Tracking shot right*).
- **SFX:** Tintineo de tazas y cucharillas de café, vapor a presión de máquina espresso.
- **Música:** Contrabajo acústico y piano eléctrico de fondo estilo jazz andino tenso.

#### Toma 07 (00:30 - 00:35) — El Descuido del Contador Méndez
- **Fotograma base:** `frames/shot_07_mendez_accidente_saco.png`
- **Prompt IA:** `Close-up on wooden coat rack, alpaca jacket hanging with shiny brass key ring sticking out of pocket, accountant in background cleaning coffee spill.`
- **Movimiento de cámara:** Enfoque selectivo (*Rack focus*): de Méndez alterado al llavero dorado que brilla.
- **SFX:** Sonido de tela frotándose, queja ahogada de Méndez, tintineo metálico de llaves.
- **Música:** Golpe seco de sintetizador con reverb anunciando la oportunidad de infiltración.

#### Toma 08 (00:35 - 00:40) — La Foto Espía de la Llave Maestra
- **Fotograma base:** `frames/shot_08_foto_llave_milimetrada.png`
- **Prompt IA:** `Camera viewfinder overlay, macro shot of brass master key on blue millimeter grid paper, bright camera flash explosion lighting up metal teeth.`
- **Movimiento de cámara:** Zoom digital súbito con destello de flash (*Flash pop and snap zoom*).
- **SFX:** Obturador mecánico de cámara analógica (*¡Click-Flash!*), pitido de confirmación electrónica.
- **Música:** Silencio momentáneo de un compás, seguido por bajo sintetizado pulsante.
- **Texto en pantalla:** *"42.5 mm — Cerradura Chubb 6-Pines"*

---

### ACTO 3: El Barrio Colonial y el Pacto Clandestino (0:40 - 0:55)

#### Toma 09 (00:40 - 00:45) — Calle Linares Bajo las Sombrillas
- **Fotograma base:** `frames/shot_09_calle_linares_sombrillas.png`
- **Prompt IA:** `Cobblestone colonial alley at night, hanging canopy of illuminated colorful umbrellas glowing, wet pavement reflecting amber lantern light.`
- **Movimiento de cámara:** Grúa descendente suave pasando bajo las sombrillas (*Crane down*).
- **SFX:** Pasos apresurados sobre adoquines mojados, llovizna fina rebotando en tela.
- **Música:** Vientos andinos (zampoña cromática) con eco cavernoso y acordes menores.

#### Toma 10 (00:45 - 00:50) — La Mirilla de Hierro y el Torno de El Choco
- **Fotograma base:** `frames/shot_10_mirilla_choco_chispas.png`
- **Prompt IA:** `Heavy iron wicket door opens, artisan craftsman using mechanical lathe, violent shower of bright orange sparks flying in dark workshop.`
- **Movimiento de cámara:** Acercamiento a la rendija de hierro (*Dolly in through wicket*).
- **SFX:** Rechinido de corredera metálica pesada, zumbido agudo de torno esmerilando bronce.
- **Música:** Percusión industrial metálica marcando el pulso.

#### Toma 11 (00:50 - 00:55) — Entrega de la Llave y Equipamiento
- **Fotograma base:** `frames/shot_11_entrega_llave_equipamiento.png`
- **Prompt IA:** `Workbench table with hand-drawn blueprint, gloved hands sliding freshly cut brass key, tactical flashlight and heavy wire cutters ready.`
- **Movimiento de cámara:** Plano cenital giratorio lento (*Top-down slow rotation*).
- **SFX:** Golpe metálico seco de herramientas sobre madera, interruptor de linterna encendiéndose (*click*).
- **Música:** Crescendo orquestal con redoble militar andino.
- **Texto en pantalla:** *"Todo listo para la medianoche."*

---

### ACTO 4: La Infiltración Nocturna en Pura Pura (0:55 - 1:15)

#### Toma 12 (00:55 - 01:00) — El Patio Ferroviario en la Niebla
- **Fotograma base:** `frames/shot_12_purapura_niebla_patio.png`
- **Prompt IA:** `Abandoned railyard at 3 AM in thick fog, rusted freight trains, giant security searchlight beam scanning across wet gravel and tracks.`
- **Movimiento de cámara:** Movimiento panorámico siguiendo el haz del reflector (*Tracking searchlight*).
- **SFX:** Zumbido de reflector de alta tensión, viento gélido aullando entre vagones de carga.
- **Música:** Sub-bass profundo y ritmo tenso de sintetizador analógico.

#### Toma 13 (01:00 - 01:05) — El Sabotaje Eléctrico
- **Fotograma base:** `frames/shot_13_sabotaje_caja_fusibles.png`
- **Prompt IA:** `Industrial fuse box opened, heavy cutters snip thick power cable, violent bright blue electrical sparks exploding, sudden blackout.`
- **Movimiento de cámara:** Cámara temblorosa en primer plano (*Handheld shake on spark*).
- **SFX:** Chasquido cortante de alicate, explosión de arco voltaico (*¡BZZZT-CRACK!*), corte súbito de energía.
- **Música:** Caída repentina de la música hacia un zumbido grave de tensión.

#### Toma 14 (01:05 - 01:10) — La Distracción del Perro Guardián
- **Fotograma base:** `frames/shot_14_distraccion_perro_senuelo.png`
- **Prompt IA:** `Alleyway between freight containers, fierce guard dog eating raw meat slice, mechanical wind-up clock ticking in shadows, stealthy silhouette passing behind.`
- **Movimiento de cámara:** Paneo bajo horizontal siguiendo a la sombra de Samuel (*Low pan right*).
- **SFX:** Gruñido y masticar de perro, tictac metálico resonante del despertador.
- **Música:** Pulso cardíaco rítmico (latido de corazón acelerándose).

#### Toma 15 (01:10 - 01:15) — La Bóveda de Valdivia
- **Fotograma base:** `frames/shot_15_boveda_carpeta_roja.png`
- **Prompt IA:** `Massive vault door open in dark office, narrow flashlight beam pointing inside reinforced safe, illuminating red leather dossier labeled with gold letters.`
- **Movimiento de cámara:** Push in lento hacia la carpeta roja (*Slow push in*).
- **SFX:** Chirrido de goznes pesados de caja fuerte, haz de luz barriendo polvo suspendido.
- **Música:** Acorde solemne y emotivo de zampoñas con cuerdas sintetizadas.
- **Texto en pantalla:** *"Las escrituras de 30 familias."*

---

### ACTO 5: Clímax, Fuga y Contra-Ruta (1:15 - 1:35)

#### Toma 16 (01:15 - 01:20) — ¡Alarma y Salto hacia el Minibús!
- **Fotograma base:** `frames/shot_16_alarma_salto_techo.png`
- **Prompt IA:** `Red flashing strobe alarm lights in high ceiling warehouse, man leaping from high industrial catwalk toward roof of waiting white and blue minibus.`
- **Movimiento de cámara:** Cámara rápida hacia abajo acompañando el salto (*Whip tilt down*).
- **SFX:** Sirena de alarma estridente, motor diésel rugiendo en aceleración a fondo.
- **Música:** Entrada explosiva de rock andino rápido (batería enérgica, bajo rápido, charango eléctrico).

#### Toma 17 (01:20 - 01:25) — Persecución a Contra-Ruta
- **Fotograma base:** `frames/shot_17_fuga_contra_ruta.png`
- **Prompt IA:** `Minibus drifting down steep mountain avenue against incoming traffic, tire smoke, glaring headlights dodging pursuit black SUVs and orange construction barrels.`
- **Movimiento de cámara:** Cámara dinámica de seguimiento lateral (*Fast tracking drift shot*).
- **SFX:** Chirrido violento de neumáticos quemando caucho, impacto contra cono de tráfico, bocinas histéricas.
- **Música:** Solo frenético de charango y guitarras con percusión a 140 BPM.
- **Texto en pantalla:** *"EN SENTIDO CONTRARIO"*

#### Toma 18 (01:25 - 01:30) — Pantalla de Título Principal: CONTRA-RUTA
- **Fotograma base:** `frames/shot_18_logo_contra_ruta.png`
- **Prompt IA:** `Bold retro title splash screen, glowing neon blue and gold borders, animated horizontal speed lines, chrome title letters CONTRA-RUTA vibrating.`
- **Movimiento de cámara:** Zoom out dramático con golpe de pantalla (*Impact shake zoom out*).
- **SFX:** Rugido de motor pasando a toda velocidad (*Doppler pass-by*), golpe de impacto metálico de título.
- **Música:** Remate orquestal y de bombo legüero con acorde final en suspensión.
- **Texto en pantalla:** *"CONTRA-RUTA — Un Heist Criollo en las Calles de La Paz"*

#### Toma 19 (01:30 - 01:35) — Epílogo: Amanecer en la Pisadera
- **Fotograma base:** `frames/shot_19_amanecer_pisadera_illimani.png`
- **Prompt IA:** `Golden dawn sunrise over La Paz mountains, snow-covered Illimani mountain peak in morning light, young man riding on exterior minibus footboard with breeze in hair holding red folder.`
- **Movimiento de cámara:** Aleje suave y majestuoso hacia el cielo amaneciendo (*Slow pull out to sunrise*).
- **SFX:** Viento fresco de la mañana silbando suave, rumor tranquilo del motor del minibús alejándose.
- **Música:** Melodía serena y esperanzadora de zampoña andina y guitarra acústica solista.
- **Texto en pantalla:** *"DISPONIBLE EN ITCH.IO — NOVIEMBRE 2026"*

---

## 3. Instrucciones de Montaje y Edición

1. **Software de edición recomendado:** DaVinci Resolve (gratuito), Premiere Pro o CapCut.
2. **Línea de tiempo:** 90 segundos a 24 o 30 fps.
3. **Cortes:**
   - Actos 1 y 3: Cortes directos o transiciones suaves de disolvencia (8-12 cuadros).
   - Actos 2 y 4: Cortes rítmicos exactos en el pulso musical (cada 5 segundos).
   - Acto 5: Cortes rápidos de acción con pequeños golpes de flash blanco (1 cuadro) en el salto y los derrapes.
4. **Grading de Color:** Mantener la estética andina nocturna (azules cobalto y sombras profundas para la noche; amarillos cálidos de tungsteno para los faroles y el taller; tonos dorados y violetas para el amanecer del Illimani).
