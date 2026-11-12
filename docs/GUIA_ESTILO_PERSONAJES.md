# Guía de Estilo y Estandarización de Personajes: Contra-Ruta

Esta guía define el **estándar oficial de diseño, proporciones, paleta y animación** para todos los personajes de *Contra-Ruta*. 

El modelo maestro (plantilla base) es **Samuel Villca** (`assets/sprites/characters/samuel_villca_32x48.png`). Todo nuevo personaje (Dr. Valdivia, Don Torrico, Choco, Vendedora, etc.) debe construirse respetando esta misma línea artística para garantizar coherencia visual absoluta en el juego.

---

## 1. Especificaciones Técnicas de la Hoja de Sprites

* **Tamaño de celda:** 32 píxeles de ancho × 48 píxeles de alto (`32×48`).
* **Tamaño total de la hoja:** 128 píxeles × 384 píxeles (`128×384`).
* **Estructura de cuadrícula:** 4 columnas × 8 filas.
* **Distribución de filas (Estándar Godot `CharacterNPC` y `Player`):**
  * **Fila 0:** Caminar hacia abajo (Frontal / *Walk Down*) – 4 cuadros
  * **Fila 1:** Caminar hacia arriba (Espalda / *Walk Up*) – 4 cuadros
  * **Fila 2:** Caminar de lado (Perfil derecho / *Walk Side*) – 4 cuadros
  * **Fila 3:** Variante lateral / acción de caminata – 4 cuadros
  * **Fila 4:** Quieto hacia abajo (Frontal / *Idle Down*) – 4 cuadros
  * **Fila 5:** Quieto hacia arriba (Espalda / *Idle Up*) – 4 cuadros
  * **Fila 6:** Quieto de lado (Perfil derecho / *Idle Side*) – 4 cuadros
  * **Fila 7:** Variante quieto de lado / gestos – 4 cuadros
* **Orientación lateral:** Siempre se dibuja mirando hacia la **DERECHA**. Godot voltea automáticamente hacia la izquierda usando `flip_h = true`.
* **Punto de anclaje (Pies):** Los pies descansan en la fila `y = 45` de la celda de 48px, permitiendo que el origen `(0, 0)` se posicione directamente en la base del personaje para ordenamiento correcto de profundidad (*Y-sort*).

---

## 2. Anatomía y Proporciones (El "Modelo Samuel")

Contra-Ruta utiliza un estilo retro *chibi estilizado / anime adventure* de **3.2 cabezas de altura**:

```
y = 00..01: [Margen superior libre]
y = 02..15: CABEZA Y ROSTRO (14 píxeles de altura, ~32% del cuerpo)
y = 16..32: TORSO Y BRAZOS (17 píxeles de altura)
y = 33..41: PIERNAS Y PANTALÓN (9 píxeles de altura)
y = 42..45: PIES Y ZAPATOS (4 píxeles de altura)
y = 46..47: [Margen inferior libre]
```

### Características Faciales y de Cabeza (De Perfil)
1. **Volumen de cráneo:** Ancho de 16 a 18 píxeles (`x = 8..24`). Silueta redondeada y carismática, nunca un bloque cuadrado ni una cabeza diminuta.
2. **Estructura del Ojo:**
   * Ubicación fija: `x = 19..20`, `y = 9..10`.
   * Estilo: Ojo expresivo de 2×2 píxeles con **brillo/esclerótica blanca** en `x = 19, y = 10` y **pupila oscura** en `x = 20, y = 9..10`.
   * Rodeado de piel cálida, nunca ojos de 1 solo punto muerto.
3. **Nariz:**
   * Protrusión suave y redondeada de 1 a 2 píxeles en `y = 11..12` (`x = 23..24`).
   * No usar narices triangulares puntiagudas tipo Pinocho ni caras completamente planas.
4. **Mandíbula y Mentón:**
   * Curva redondeada que va desde la nariz hacia el mentón (`y = 14..15`, `x = 20..22`) y regresa al cuello.
5. **Oreja:**
   * Ubicada en `x = 13..14`, `y = 10..12`, con sombreado interno que le da profundidad.
6. **Contorno exterior:**
   * **1 píxel continuo** de color oscuro (`#161214` o `#000000`) bordeando toda la silueta. Sin dobles líneas toscas ni huecos transparentes interiores.

---

## 3. Paleta de Color Oficial (3 Tonos por Material)

Cada material se compone de: **Brillo/Highlight**, **Tono Base**, **Sombra** y **Contorno**.

### Piel Andina (Tono Cálido Paceño)
* `SKIN_LIGHT`: `#D1966A` (`rgb(209, 150, 106)`) – Piel base iluminada, mejilla y puente de nariz.
* `SKIN_MID`: `#C9895B` (`rgb(201, 137, 91)`) – Tono medio de transición.
* `SKIN_SHADOW`: `#97745F` (`rgb(151, 116, 95)`) – Sombra bajo el mentón, cuello y cuenca ocular.
* `SKIN_DARK`: `#745240` (`rgb(116, 82, 64)`) – Sombra profunda de oreja y pliegues.

### Blanco de Ojos y Detalles
* `WHITE_HL`: `#F5F5FA` (`rgb(245, 245, 250)`) – Esclerótica, cuellos de camisa, puños.
* `WHITE_SHADE`: `#B4B4BE` (`rgb(180, 180, 190)`) – Sombra de tela blanca.

### Cabello
* **Negro / Castaño Oscuro (Samuel / Jóvenes):**
  * Base: `#1C171D` | Sombra: `#090A0D` | Brillo: `#3D2D2E`
* **Canoso / Plateado (Dr. Valdivia / Don Torrico):**
  * Brillo: `#D0CED6` | Tono Claro: `#A8A5AE` | Base: `#7A7680` | Sombra: `#4E4A54`

### Ropa Formal (Dr. Valdivia)
* **Traje Gris Carbón (Lana Sastre):**
  * Brillo Solapa: `#5F5A64` | Base: `#36323A` | Sombra: `#26222A` | Contorno: `#161218`
* **Corbata Roja Formal:**
  * Brillo: `#DC4148` | Base: `#B92D34` | Sombra: `#821C23`
* **Zapatos de Vestir Negros:**
  * Brillo lustre: `#554E4B` | Base cuero: `#282422` | Suela/Tacón: `#100C0C`

---

## 4. Dinámica de la Animación (Ciclo de Marcha y Respiración)

### Ciclo de Marcha Lateral (Fila 2 - 4 Cuadros)
1. **Cuadro 0 (Zancada A):** Pierna delantera extendida hacia adelante (`x = 18..24`), pierna trasera impulsando atrás (`x = 8..13`). Brazo contrario balanceado adelante. Altura del cuerpo desciende 1px por flexión (*bob = 1*).
2. **Cuadro 1 (Paso intermedio / Contacto):** Piernas pasan juntas bajo el centro de masa (`x = 12..18`). Torso erguido en altura neutra (*bob = 0*).
3. **Cuadro 2 (Zancada B):** Pierna opuesta adelante, pierna delantera atrás. Balanceo inverso de brazos. Altura del cuerpo desciende 1px (*bob = 1*).
4. **Cuadro 3 (Paso intermedio / Retorno):** Retorno de piernas al centro, completando el ciclo fluido de marcha.

### Ciclo de Espera Lateral (Fila 6 - 4 Cuadros)
* **Cuadros 0 y 3:** Pose firme en reposo, pies estables en el suelo.
* **Cuadros 1 y 2:** El pecho y los hombros suben 1 píxel sutilmente simulando la inhalación natural.

---

## 5. Plantillas de Prompts de IA para Generación de Nuevos Personajes

Cuando uses herramientas de IA o subagentes generadores para diseñar nuevos personajes para *Contra-Ruta*, utiliza este formato exacto:

### Prompt Maestro (Sprite Sheet Completo 32×48)
```text
Create an authentic 16-bit retro pixel art character sprite sheet for an adventure game set in La Paz, Bolivia.
Resolution and Grid: Exactly 128x384 pixels, arranged in a 4-column by 8-row grid (each sprite cell is strictly 32x48 pixels).
Art Style: 
- Stylized retro anime adventure aesthetic, 3.2-heads tall chibi proportion matching the master protagonist (Samuel Villca).
- Large expressive head (14 pixels tall), rounded jawline, 1-2 pixel rounded nose protrusion.
- Expressive eye with 2x2 pixels, dark pupil and white catchlight.
- Clean 1-pixel dark perimeter outline, 3-tone shading per material (highlight, midtone, shadow).
- Character feet placed at y=45 of each 48px cell.
- Side-view sprites (rows 2 and 6) strictly face RIGHT.

Character Description:
- Character Name: [NOMBRE DEL PERSONAJE, ej: Don Torrico / Vendedora / Choco]
- Role & Age: [EDAD Y ROL, ej: 55-year-old Bolivian minibus driver / young street hustler]
- Hair & Face: [DETALLES DE CABELLO Y FACIALES, ej: salt-and-pepper hair, thick mustache, Andean skin tone]
- Outfit: [VESTIMENTA DETALLADA, ej: brown wool jacket, sweater vest, corduroy pants, leather shoes]
- Color Palette: Rich Bolivian urban palette (Andean skin: #D1966A, warm clothing tones, crisp contrast).

Row Layout:
- Row 0: Walk Down (4 frames front walk)
- Row 1: Walk Up (4 frames back walk)
- Row 2: Walk Side (4 frames side-walking cycle facing RIGHT)
- Row 4: Idle Down (4 frames front breathing idle)
- Row 6: Idle Side (4 frames side breathing idle facing RIGHT)
```

---

## 6. Procedimiento para Adaptar y Unificar Personajes con Python

Para garantizar que todo personaje nuevo o existente tenga **100% la misma silueta, físicas de caminata, paleta limpia y proporciones que Samuel Villca y el Dr. Valdivia**:

* **Unificador maestro de NPCs:**
```bash
python tools/unify_all_npcs.py
```
Este flujo usa la librería compartida `tools/npc_pixel_lib.py` sobre `samuel_villca_32x48.png` para generar todas las hojas `128×384` (`4×8`, celdas `32×48`), vistas previas `*_preview.png` y cuadros `*_idle.png` estandarizados, evitando cualquier reescalado borroso (`LANCZOS`) o proyección isométrica.

* **Transformación base individual (referencia original de Valdivia):**
```bash
python tools/build_valdivia_from_samuel_base.py
```
