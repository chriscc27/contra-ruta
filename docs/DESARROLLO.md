# CONTRA-RUTA — Plan Técnico, Mecánicas y Diseño de Desarrollo (v2 · Semana del Golpe)

> **Motor:** Godot 4.7.x (GDScript) · **Render:** Compatibility · **Base:** `640×360` (escala entera 2× en ventana `1280×720`) · **Duración objetivo:** ~25–35 min.
> La narrativa, lore y calendario semanal completo están en [HISTORIA.md](HISTORIA.md). Este documento detalla **cada sistema, mecánica, personaje, escena y asset** que necesita desarrollarse o migrarse en el repositorio.

---

## 0. Reglas de oro

1. **Jugable antes que bonito.** Cada día nuevo se arma primero con lógica y geometría funcional, se prueba el ritmo y luego se cierra el arte fino.
2. **Sistemas reutilizables entre días.** `VisionCone`, `DialogueBox`, `TrafficVehicle`, `CharacterNPC` y el HUD semanal cubren Lunes a Sábado; las mecánicas únicas de cada día se encapsulan en minijuegos/nodos modulares.
3. **Respeto institucional en diálogos y comportamiento.** Policía, Guardias Municipales, Cebras y PumaKatari actúan de forma honesta y cotidiana; el único grupo antagonista es el personal privado de **Inversiones Valdivia S.A.**
4. **Cero pistas opcionales confusas.** El sábado tiene botín 100% obligatorio y el domingo cierra exactamente con **Final A** o **Final B**.
5. **Cada `.tscn` tiene un dueño en Git.** No editar la misma escena en paralelo sin coordinar.

---

## 1. Roles y Herramientas

| Rol | Responsable de | Herramientas |
| :--- | :--- | :--- |
| **Código / Sistemas** | Godot 4.7, arquitectura semanal, IA, minijuegos, HUD, fuga final, tests headless | Godot 4.7.2, GDScript |
| **Arte / Escenarios / Audio** | Sprites `32×48` (`128×384`), props `3/4` en `32×32`, tilesets, SFX/música, montaje de niveles | Pixelorama / Aseprite / Python `tools/unify_all_npcs.py` |
| **Ambos** | Diálogos en `data/dialogues/*.json`, playtesting de tiempos y dificultad | JSON + `InicioSmoke.gd` |

---

## 2. Especificación Técnica y Perspectiva (Vista 3/4 Frontal)

### 2.1 Configuración base (`project.godot`)
- Resolución base **640×360**, ventana **1280×720**, stretch `viewport` con escala **entera** (`2×`).
- Filtro de texturas **nearest** y **Snap 2D a píxel** activados.
- Renderer **Compatibility** (compatible con web/Windows).
- Autoload **`GameManager`**.
- Controles configurados y extensiones necesarias:

| Acción | Teclas | Función por contexto |
| :--- | :--- | :--- |
| `move_up/down/left/right` | `WASD` / Flechas | Moverse (8 direcciones) · Encuadrar foto (Viernes) · Cambiar carril en fuga (Domingo) |
| `interact` | `E` / `Z` | Hablar, abordar 131, pedir paso a Cebra, atender quiosco, revisar baño/cajas, cortar fusible, abrir bóveda |
| `action_secondary` | `X` / `Espacio` | Vocear onda sonora (Martes) · Capturar foto / Tapar con periódico (Viernes) · Linterna (Sábado) · Bocina aliada (Domingo) |
| `tool_focus_or_decoy` *(nueva/reutilizable `Q`/`C`)* | `Q` / `C` | Ajustar enfoque cámara (Viernes) · Lanzar señuelo sonoro o carne al perro (Sábado) |
| `pause` | `Esc` / `P` | Pausa, Libreta semanal (pistas, objetivos del día, inventario y `Bs.`) |
| `dev_grid` | `F2` | Mostrar/ocultar cuadrícula `32×32` |

### 2.2 Medidas de Pixel Art y Reglas de Perspectiva (Estilo Pokémon Rojo Fuego)
Todo el juego usa **proyección 3/4 frontal ortográfica** sin punto de fuga ni ángulos isométricos:

1. Se ve la superficie superior y la cara frontal (sur) de cada edificio/prop; nunca caras laterales anchas.
2. Todos los bordes arquitectónicos son estrictamente horizontales o verticales.
3. Luz siempre desde arriba a la izquierda; contorno oscuro integrado (marrón/carbón oscuro, no negro puro).
4. Orden de profundidad automático mediante **`y_sort_enabled = true`** dentro de `Mundo`, con origen `(0, 0)` en los pies de personajes y en la base inferior de props.

| Elemento | Tamaño | Notas |
| :--- | :--- | :--- |
| Tiles de suelo (`calle_base.tres`) | **32×32** | Pasto, tierra, acera, adoquín, asfalto, paso peatonal (`asfalto_cebra`) |
| Personajes humanos | **32×48** (hoja `128×384`, `4×8`) | Colisión en pies `12×8` o cápsula `16×10` |
| Perro guardián | **32×32** (hoja `128×128`, `4×4`) | Caminar, correr, olfatear, dormir/comer |
| Vehículos laterales | **128×64** a **160×80** | Minibús 131, micro, taxis, PumaKatari, vagoneta Valdivia |
| Props pequeños / medianos / grandes | **32×32** / **64×48** / **96×112–256×192** | Caja, basurero, poste, árbol, banco, puesto café/salteñas, quiosco, casas |
| Retratos e Ilustraciones | **96×96** / **640×360** | Retratos de diálogo y pantallas de transición de día / finales |

---

## 3. Arquitectura de Sistemas Globales (Qué Programar y Reutilizar)

### 3.1 `GameManager` (Autoload — Estado Semanal y Progresión)
Reemplaza las antiguas variables sueltas del Acto 1 por un estado persistente de toda la semana:

- `enum Day { LUNES, MARTES, MIERCOLES, JUEVES, VIERNES, SABADO, DOMINGO }`
- `current_day: Day`
- `money_bs: int` — Dinero acumulado por Samuel (`Bs.`). Gana en Martes (vocear/pasajes) y Jueves–Viernes (quiosco); se gasta en Lustrabotas (Martes), adelanto y pago a El Choco (Miércoles/Viernes) y ferretería/tienda nocturna (Viernes noche).
- `suspicion: float` (`0.0` a `100.0`) — Señales `suspicion_changed(value)` y `caught(reason)`.
- `inventory: Dictionary` — Items físicos reales del golpe:
  - `has_photo_key: bool` (foto a escala cara A + B tomada el Viernes)
  - `has_master_key: bool` (llave tallada por El Choco el Viernes noche)
  - `has_lockpicks: bool` (estuche de ganzúas de El Choco)
  - `has_tactical_flashlight: bool` (linterna regulada comprada en ferretería)
  - `has_wire_cutters: bool` (alicate aislado para fusibles)
  - `decoy_charges: int` (señuelos sonoros de ferretería)
  - `dog_meat_charges: int` (carne de tienda para el perro)
  - `has_fraud_folder: bool` (Carpeta Roja obligatoria del Despacho de Valdivia)
  - `has_deeds_box: bool` (Escrituras y Pagarés obligatorios de la Bóveda)
- `notebook_entries: Array[String]` — Pistas reales recolectadas (ej. rasgos reales de El Choco, seña del *"cajón tres"*, horario del Lic. Méndez, clave numérica semanal de Pura Pura).
- `ending: Ending` (`NONE`, `A_PONER_LA_CARA`, `B_CONTRARUTA`).
- **Regla anti-bloqueo económico:** Si el jugador termina Martes o Jueves con menos dinero del mínimo requerido para el trato siguiente, Torrico o Doña Julia completan el faltante con un diálogo de apoyo para no soft-lockear la partida nunca.

### 3.2 `DayTransition` / Calendario Semanal
- Escena/overlay reusable (`640×360`) entre días: muestra el calendario **LUNES → DOMINGO**, contador **"FALTAN X DÍAS PARA EL REMATE"**, resumen breve de dinero (`Bs.`) y piezas del plan completadas en el tablero de Samuel.

### 3.3 `VisionCone` + `VisibilityOcclusion` (Sigilo Urbano y Nocturno)
- Se conserva el raycast físico de [`VisionCone.gd`](file:///c:/Proyectos/contra-ruta/scripts/components/VisionCone.gd), ampliado con **tres nuevas capas de interacción**:
  1. **Alertas escalonadas:** Amarillo (patrulla normal) → Naranja (curioso/mirando `?`, puede acercarse al origen de un ruido) → Rojo (detectando `!`, sube sospecha).
  2. **Oclusión dinámica por `TrafficVehicle`:** Los vehículos en movimiento (especialmente `VehiclePumakatari` y `VehicleMinibus`) bloquean el raycast físico del cono mientras pasan entre un vigilante y Samuel.
  3. **`SmokeZone` (Humo de Brasero / Parrilla):** Área colocada sobre el puesto de la **Anticuchera** (y opcionalmente vapores de calle). Mientras Samuel está dentro del polígono de humo, los conos de visión externos ignoran su detección (permite ocultarse a plena vista durante el rastreo del Martes).

### 3.4 `VoceoWave` (Onda Sonora del Minibús 131)
- Al pulsar `X` / `Espacio`:
  - Emite un anillo visual pixel art en el suelo con radio **`150 px`** expandiéndose en `0.5 s` + `SpeechBubble` (*"¡Centro, Obelisco, Pérez!"*) + SFX de voceo.
  - **Efecto sobre pasajeros (`pasajero_idle` / `pasajero_32x48`):** Los pasajeros en reposo dentro del radio giran hacia la 131 y caminan hacia la puerta del minibús para abordar (otorgando `+5 Bs.` por pasajero y reduciendo la prisa de la policía de tránsito en zona roja).
  - **Efecto de camuflaje:** Otorga `4.0 s` de coartada de trabajador siempre que te mantengas a menos de `140 px` del minibús o rodeado de pasajeros subiendo.

### 3.5 `ShopAndWalletUI` (Tienda de Ferretería / Barrio — Viernes Noche)
- Panel limpio (`640×360`) al salir del taller de El Choco para gastar los `Bs.` acumulados entre Martes y Viernes en equipo nocturno real para el Sábado.

---

## 4. Detalle Profundo de Mecánicas y Escenarios por Día

---

### DÍA 1: LUNES (18:00 PM · Tarde → Noche) — Prólogo *"El Ultimátum"*
* **Escena:** `scenes/levels/Prologo.tscn` (Cuarto de Sam en San Pedro, `640×360` fijo, iluminado con luz cálida de atardecer `18:00 PM`).
* **Actores en escena:** Samuel (**Sam**, `Player`), **Don Torrico** y **Doña Julia** (`vendedora_32x48.png`, ambos `128×384`). *Se elimina por completo al Fiscal Valdivia y la placa policial del escritorio.*
* **Flujo y Mecánicas:**
  1. **Llegada de tarde (`18:00 PM`):** Sam entra tras su jornada frente a la caldera sirviéndose un té → 3 golpes secos sacuden la puerta (`knock`) → Don Torrico y Doña Julia llaman a **Sam** desde afuera → Sam camina a abrirles.
  2. **Escena narrativa:** Entran Don Torrico (padrino) y Doña Julia (comadre). Muestran la notificación de embargo de *Inversiones Valdivia S.A.* para el **domingo a las 07:00 AM** y la dejan en el escritorio. Torrico intenta disuadir a **Sam** para que no arruine su futuro, pero **Sam** toma la iniciativa propia y acuerdan verse **mañana martes 06:00 AM en Plaza San Pedro**.
  3. **Exploración y preparación en el cuarto (`can_move = true`):**
     - Colisiones físicas reales con paredes, cama y escritorio + inspecciones opcionales (caldera, periódicos, foto volteada).
     - Recoger la **chamarra** (`E`).
     - Leer el **aviso de embargo** sobre el escritorio (`DocumentViewer` legible → anota entrada en Libreta `Esc`/`P`).
     - La **puerta** (`E`) queda bloqueada en Lunes recordando que primero debe descansar para madrugar el martes.
     - Al interactuar con la **cama** (`E`) tras completar ambos requisitos, **Sam se acuesta a dormir**, oscurece el cuarto, funde a **negro** y muestra la transición **`DÍA 2 · MARTES`** antes de abrir [`SanPedro.tscn`](../scenes/levels/SanPedro.tscn).

---

### DÍA 2: MARTES (Todo el día) — *"Cobradores en la Mira"*
* **Escenarios:** `SanPedro.tscn` (tutorial callejero) → `Obelisco.tscn` (núcleo del día).
* **Situación Lógica:** Torrico sale a trabajar su ruta para juntar fondos. Dos **cobradores privados de Valdivia** rondan el Obelisco buscando el minibús 131 y recogiendo maletines de locales. Para vigilarlos sin alejarse, Torrico detiene la 131 en **zona prohibida (línea roja)** del Obelisco mientras un **Policía de Tránsito** vigila la esquina.

#### Mecánicas detalladas del Martes:
1. **Voceo y Cuota de Salida (San Pedro & Obelisco):**
   * En San Pedro aprendes `VoceoWave` (`X`): subir al menos **3 pasajeros** a la 131 te da **`15 Bs.`** iniciales y enseña cómo los pasajeros corren al minibús al oírte.
   * En Obelisco, mientras Torrico espera en parada prohibida (`Reloj de Tolerancia Vial`: `75 s` que se recargan `+8 s` cada vez que subes un pasajero con `X`), el Policía de Tránsito patrulla la acera mirando hacia el minibús. Si el policía ve a Samuel merodeando parado detrás de la gente sin vocear cerca del 131, sube la sospecha (`22/s`).
2. **Rastreo de Cobradores ("Sombra Activa" — Obelisco):**
   * Dos **Cobradores Privados de Valdivia** (sprite guardia re-tinteado en traje oscuro + maletín) recorren una ruta de 3 paradas comerciales en la plaza (tienda → quiosco → esquina de vagoneta).
   * **HUD del rastreo:** Aparece una **barra de "Escucha / Intel (0% → 100%)"** cuando Samuel se mantiene dentro de un anillo de distancia óptimo (`55 px` a `135 px` del cobrador).
   * **Chequeo de espalda:** Cada `6–8 s`, el cobrador se detiene 2.5 s y **gira 180° su cono de visión** hacia atrás para comprobar si alguien lo sigue (aviso visual `¡?` un segundo antes de girar).
   * **Cómo evadir el chequeo de espalda:**
     - Entrar a la **`SmokeZone`** del brasero de la **Anticuchera**.
     - Poner un **`TrafficVehicle`** (`VehiclePumakatari`, `VehicleTaxi1` o `VehicleMicro1`) entre el cobrador y Samuel mientras cruza la calzada.
     - Estar dentro de un grupo de pasajeros voceando (`X`) junto a la parada.
   * Al llegar al `100%` de escucha: descubres que los pagarés están en el **depósito privado de Pura Pura** y que el **Contador (Lic. Méndez)** baja todas las tardes al centro con el manojo de llaves maestras.
3. **La Conexión con el Lustrabotas:**
   * Vuelves con Torrico, quien recuerda a un cerrajero secreto llamado **El Choco**, pero no sabe su esquina actual y te manda con el **Lustrabotas** de la plaza del Obelisco (*"Cajón Tres"*).
   * Hablas con `NPCLustrabotas` (`E`) y le pagas **`10 Bs.`** de lo recaudado en el minibús. Te cuenta que El Choco siempre baja a lustrar sus botas viejas ahí, anota automáticamente en tu Libreta sus **rasgos verdaderos** (*gorra amarilla y negra, morral gastado de herramientas metálicas, manos manchadas de aceite de chapa, diente de oro*) y te enseña la **seña exacta**: *"Busco un duplicado sin factura, vengo del cajón tres del Obelisco."*
4. **Cierre del día:** Subes a la 131 (`E`) para avanzar a **MIÉRCOLES**.

---

### DÍA 3: MIÉRCOLES (Mañana) — *"Cazar al Cerrajero"*
* **Escenario:** `PerezVelasco.tscn` (pasarela/plaza comercial dividida por una avenida de 2 carriles con tráfico vivo y 2 pasos peatonales vigilados por **Cebras**).
* **Meta:** Localizar al auténtico **El Choco** en medio de una plaza agitada, evitar que huya y cerrar el trato.

#### Mecánicas detalladas del Miércoles:
1. **Tráfico Activo y Cebras Aliadas (`NPCCebraVial`):**
   * Por el centro de la avenida circulan continuamente `VehicleTaxi1`, `VehicleTaxi2` y `VehicleMinibus1/2`. Cruzar a ciegas entre autos te hace tropezar/frenar al tráfico (bocinazo + guardia cercano alerta).
   * Acercarte a una **Cebra** en la esquina y pulsar **`E`** activa su estado `HOLD_SIGN` (cartel de **PARE**) durante **`7.0 s`**: todos los vehículos de tráfico frenan en línea antes del paso peatonal, creando un puente rápido y seguro para perseguir sospechosos.
2. **Pistas Cruzadas y Rumor Falso:**
   * 4 peatones (`Pasajero`, `Salteñera`, `Yatiri` ambiental, `Cholita`) dan pistas al hablarles. **Tres** confirman rasgos coherentes con el Lustrabotas (*herramientas que suenan, manos con grasa oscura, diente de oro al reír*), pero **uno suelta un rumor falso** (*"lo vi cargando una caja blanca de cartón"*). El jugador debe cotejar con su libreta para no caer en señuelos falsos.
3. **4 Sospechosos en Rutina Dinámica (Sin fila estática ni vaso de api):**
   * Los 4 hombres de gorra amarilla y negra (`choco_32x48.png` con variantes visuales en código/props) **caminan entre 3 puntos de la plaza** cada uno (quiosco, puesto de calle, banca, esquina).
   * Cada vez que un sospechoso se detiene en un puesto a hablar/revisar algo (`4 s`), muestra su animación/detalle real:
     - **Sospechoso A (Falso):** Lleva gorra, bolsa de compras común (sin herramientas ni grasa ni diente).
     - **Sospechoso B (Falso):** Lleva gorra y morral, pero manos limpias y sin diente de oro.
     - **Sospechoso C (Falso):** Lleva gorra y caja blanca (el del rumor falso), sin diente de oro.
     - **El Choco Real:** Lleva gorra amarilla y negra, **morral de herramientas** (suena ligero clic metálico al caminar), **manos oscuras con grasa de cerradura** y al detenerse a charlar con un vendedor **destella su diente de oro** (`gold_tooth`). *(Eliminar `cup` / vaso de api completamente).*
4. **Mecánica de Desconfianza y Persecución:**
   * Cada sospechoso tiene un **radio de alerta personal (`75 px`)**.
   * Si Samuel llega **corriendo en línea recta** muy cerca o intenta hablar con El Choco mientras el cono de un Policía/Guardia vial apunta hacia esa acera, **El Choco se asusta (`State.FLEEING`)**, cruza corriendo la avenida hacia el lado opuesto de la Pérez y te obliga a activar la Cebra para cortarle el camino.
   * **Abordaje correcto:** Acercarse caminando normal en una esquina tranquila sin conos encima y elegir en diálogo la **seña secreta aprendida el Martes** (*"Vengo del cajón tres del Obelisco"*). Si aciertas a un falso sospechoso: penalización de sospecha (`+30`) y el tipo se aleja molesto.
5. **Cierre del Miércoles:** El Choco te entrega la **plantilla milimetrada**, te pide la **foto a escala (frente y dorso)** de la llave del Contador y fija su tarifa final (`40 Bs.` en total al entregar la foto el viernes).

---

### DÍA 4: JUEVES (Tarde) — *"El Sobrino de la Cafetería"*
* **Escenario:** `scenes/levels/ElPrado.tscn` (**NUEVO**).
  * *Layout (1.5 pantallas de ancho):* En la acera superior está el edificio acristalado de **Inversiones Valdivia S.A.** (con puerta de vidrio, zona de estacionamiento lateral para vagoneta negra y esquina derecha); en la acera central/bulevar está la **Cafetería de Doña Julia** (`Cafeteria.tscn`) adosada a la entrada de una galería comercial con un **Baño trasero**, jardineras, bancos y avenida inferior con tráfico y **PumaKatari**.
* **Contexto Lógico:** Julia simula un golpe en la rodilla y presenta públicamente a Samuel ante la gente de la acera como su sobrino ayudante por jueves y viernes.

#### Mecánica sencilla y entretenida de Venta (Jueves):
* **3 Estaciones en el mostrador (`Cafetera/Termo`, `Masitas/Salteñas`, `Campana de Queque Casero`):**
  1. Los clientes llegan en cola (máx. 3 en espera, barra de paciencia **`14 s`**) mostrando globos de pedido claro de 1 o 2 ítems (ej. `[Café + Queque]` o `[2 Masitas]`).
  2. Para **Queque** o **Masita**: te colocas frente a su casilla y pulsas `E` (instantáneo; Samuel carga hasta 2 ítems visibles sobre su icono de mano en HUD).
  3. Para **Café caliente**: mantienes `E` frente al termo `1.2 s` viendo una barra pequeña con **zona verde** en el centro (`60%–85%`); soltar en verde da café perfecto (combo + propina); pasarte o soltar muy pronto obliga a vaciar/repetir (`1 s`).
  4. Pulsa `E` frente al cliente para entregar.
* **Sistema de Combos y Propinas:**
  - Pedido exacto = `+6 Bs.` (+`3 Bs.` extra desde combo ×3). Meta cómoda del día: juntar fondos suficientes para el viernes (`~40–60 Bs.`) y completar el turno sin que se vayan demasiados clientes insatisfechos.
* **Evento Guiado Final (Lic. Méndez — El Contador):**
  - Al terminar el turno vespertino llega el **Contador de Valdivia** apurado mientras un escolta se queda esperando en la puerta del edificio mirando el teléfono.
  - Si le sirves su pedido (`Café cargado + Queque Casero`) sin fallar, baja la guardia, apoya un segundo la cartera y **su llavero dorado asoma del bolsillo del saco**, comentando en diálogo que **el viernes volverá a esa misma hora por su café antes de llevar los archivos al depósito de Pura Pura**.

---

### DÍA 5: VIERNES (Tarde → Noche) — *"La Foto en el Mostrador y El Taller"*
* **Escenarios:** `ElPrado.tscn` (tarde) → `TallerChoco.tscn` (**NUEVO**, taller oculto en la Pérez) → UI `TiendaFerreteria` (noche).

#### Fase 1 — Distracción Sencilla en la Esquina (`ElPrado.tscn`):
* Baja el Contador acompañado de un **escolta privado** que espera junto a la vagoneta negra estacionada en la esquina observando el quiosco.
* En lugar de distracciones recargadas, debes ejecutar **una distracción realista de esquina**:
  - **Mecánica:** En la esquina derecha hay unas **cajas de periódicos / bultos apilados junto a la rampa de salida** de la vagoneta (y Don Torrico o un aliado pasa despacio por el borde). Cuando Samuel camina hasta las cajas y pulsa `E` (o activa la señal a su aliado cuando la vagoneta va a maniobrar), **las cajas caen derramándose frente al parachoques con gran estruendo** (iniciando una discusión rápida de tránsito / choque leve fingido).
  - El escolta gira inmediatamente (`State.INVESTIGATING`) y camina a la esquina para apartar las cajas y despejar el paso de la vagoneta durante **`22 segundos`**, dejando al Contador sin escolta frente al quiosco.

#### Fase 2 — El Café, el Baño y el Minijuego de Foto en el Mostrador (`ElPrado.tscn` + `KeyPhotoMinigame.tscn`):
* El Contador llega al quiosco a recoger su café. Al entregárselo (`E`), Samuel finge un tropiezo con la taza y **mancha accidentalmente la manga de su camisa**.
* Molesto, el Contador pide entrar un momento al **baño de la galería detrás del quiosco** a lavarse. Para no mojar el saco ni perder sus cosas en el lavamanos, **se quita el saco, deja su llavero dorado sobre el mostrador junto a Julia/Samuel** y cierra la puerta del baño (`"Cuídame esto un segundo, ahorita salgo"`).
* **Se abre el Minijuego Cenital `KeyPhotoMinigame.tscn` (`18–22 s` totales):**
  - **Vista en pantalla:** Plano cercano del mostrador de madera con la **plantilla milimetrada de El Choco**, el **llavero dorado** y el visor de la cámara del celular.
  - **Dos indicadores de riesgo:**
    1. *Audio/Barra del Grifo (Baño):* Mientras suena el chorro continuo, estás seguro. Cuando el sonido del agua se corta, el Contador va a salir en `2.0 s`!
    2. *Icono del Escolta (Esquina):* Cuando termina de apartar las cajas, vuelve a mirar hacia el quiosco.
  - **Controles interactivos del minijuego:**
    1. **`WASD` / Flechas:** Deslizar la llave maestra del llavero hasta alinear su contorno dentro del **marco rojo→verde de la hoja milimetrada** (tolerancia ±4 px).
    2. **`Q` / `E` (o barra deslizante):** Ajustar el **anillo de enfoque** hasta que los dientes queden nítidos (`Sharpness >= 90%`).
    3. **`Espacio`:** Dispara el obturador para tomar la **Foto Cara A**. Luego voltea la llave con un toque y repite rápidamente la alineación/enfoque para tomar la **Foto Cara B**.
    4. **Botón de Pánico (`Shift` o clic derecho — "Tapar con periódico"):** Si ves la alerta de que el escolta giró la vista o la perilla del baño suena, tapas el montaje instantáneamente con un periódico abierto sobre el mostrador para aparentar que ordenas la mesa (`0.8 s`). Si te descubren tomando la foto, reinicias la secuencia del Viernes desde el inicio del café (checkpoint inmediato).
  - Al terminar ambas fotos, la llave regresa al bolsillo del saco; el Contador sale del baño secándose las manos, agarra su saco y se retira sin sospechar nada.

#### Fase 3 — Visita Presencial al Taller de El Choco y Compras de Ferretería (`TallerChoco.tscn`):
* **Escena de Entrega (Taller de El Choco):** Al anochecer, Samuel llega al taller clandestino en la Pérez. En escena ves el encuentro real: Samuel le muestra las fotos de ambos lados en su celular y le paga los **`Bs.`** acordados. El Choco fija una llave en bruto en su **máquina duplicadora**, la talla con chispas/SFX metálico (`1.5 s`) y te entrega en mano la **Llave Maestra de Pura Pura + Estuche de Ganzúas** *(cero botella Caimán)*.
* **Equipamiento Nocturno en Ferretería / Tienda de Barrio:** Antes de salir hacia Pura Pura, gastas tus ganancias de la semana en herramientas reales y coherentes:
  - **Linterna táctica de luz regulada (`15 Bs.`):** Ilumina trampas y claves reduciendo un 40% la distancia a la que los guardias detectan tu haz de luz.
  - **Alicate aislado (`15 Bs.`):** Permite cortar las cajas de fusibles de Pura Pura en silencio para apagar reflectores sin activar alertas.
  - **Señuelo sonoro — despertador mecánico / bolsa de tuercas (`10 Bs.` c/u):** Se lanza con `Q` para producir ruido a distancia y atraer a un guardia privado o al perro lejos de una puerta.
  - **Trozo de carne de carnicería (`12 Bs.`):** Comprado de paso; si se lo lanzas (`Q`) al perro guardián en Pura Pura, lo neutraliza pacíficamente el resto del nivel.

---

### DÍA 6: SÁBADO (Noche / Madrugada) — *"El Golpe en Pura Pura"*
* **Escenario:** `scenes/levels/PuraPura.tscn` (**NUEVO** · 4 áreas conectadas con checkpoint automático al entrar en cada área).
* **Ambientación:** `CanvasModulate` nocturno azulado (`#2b3448`), `PointLight2D` en reflectores y linternas, neblina suave (`CPUParticles2D`), vagones y rieles de tren en desuso junto a un galpón privado cerrado de *Inversiones Valdivia S.A.*, y silueta del Illimani al fondo.

#### Mecánicas detalladas de Infiltración Unificada (Todo Obligatorio):
1. **Linterna (`X` / `Espacio`):**
   * *Apagada:* Tu radio de visibilidad por guardias es corto (`65 px`), pero las zonas oscuras ocultan **cables de alarma en el piso** (si los pisas suman `+35` de sospecha instantánea y hacen sonar un timbre corto) y notas de código.
   * *Encendida:* Revela los cables y cerraduras, pero extiende el alcance efectivo de los conos de visión sobre ti (`+80%` con linterna normal; solo `+25%` si compraste la **linterna táctica** en ferretería).
2. **Zona 1 — Patio de Carga (Reflectores y Fusibles):**
   * 2 reflectores giratorios (`VisionCone` amplio de `160 px`) + 1 guardia privado en ronda. Vagones y cajas de madera sirven de cobertura física.
   * **Cajas de Fusibles (`FuseBox`):** Si tienes el **alicate aislado**, pulsar `E` apaga un sector completo de reflectores sin ruido. *(Sin alicate, forzar la caja toma más tiempo y emite un zumbido que atrae al guardia más cercano con `?` para investigar).*
3. **Zona 2 — Despacho Privado de Valdivia (BOTÍN OBLIGATORIO 1):**
   * Solo entras aquí antes de acceder a la bóveda principal. 1 guardia privado que entra y sale del pasillo.
   * En el escritorio recoges obligatoriamente:
     - La **Carpeta Roja de Contratos Truchos** (`has_fraud_folder = true`, pruebas de estafa a todo el barrio).
     - La **Nota de Clave Semanal de Bóveda** (4 dígitos visibles para la libreta).
4. **Zona 3 — Galpón de Carga y el Perro Guardián (`NPCDog`):**
   * 2 guardias privados en patrulla cruzada + 1 **Perro Guardián** en un pasillo estrecho.
   * **Funcionamiento del perro:** Emite anillos visuales de olfato/escucha (`radio 85 px`).
     - *Solución con compra:* Lanzas el **trozo de carne** (`Q`); el perro corre al bocado y pasa a estado `EATING` permanente (anulado).
     - *Solución con señuelo sonoro:* Tiras un **despertador/tuerca** al rincón opuesto (`Q`), atrayendo al perro y al guardia durante `8 s`.
     - *Solución sigilo puro:* Si no tienes consumibles, debes soltar el movimiento y quedarte **completamente inmóvil** cada vez que el perro entra en estado `SNIFFING` hasta que vuelva a dormir/echarse.
5. **Zona 4 — La Bóveda (BOTÍN OBLIGATORIO 2):**
   * Requiere `has_fraud_folder == true` para poder completar la extracción final (si intentas ir a la pasarela sin la carpeta o sin las escrituras, Samuel recuerda lo que falta y bloquea la salida).
   * **Apertura en 2 pasos:**
     1. Usas la **Llave Maestra tallada por El Choco** (`E`) para liberar la cerradura física de la puerta blindada.
     2. Se abre **`SafeDial.tscn` (4 tambores numéricos)**: giras cada rueda con clic o flechas sintiendo un *clic* más grave cuando encaja cada dígito de la nota del Despacho.
   * Recoges la **Caja de Escrituras y Pagarés Originales** (`has_deeds_box = true`) y avanzas por la **Pasarela de Salida** → salta la alarma silenciosa y transición inmediata a `DOMINGO`.

---

### DÍA 7: DOMINGO (06:00 AM) — Clímax y Exactamente 2 Finales (A y B)
* **Escenario:** `ClimaxPorton.tscn` (pasarela exterior de Pura Pura) + `EscapeContraRuta.tscn` (**NUEVO** para Final B).
* **Situación:** Valdivia y sus escoltas bloquean el portón con luces altas mientras a lo lejos se oyen patrullas reales de policía acercándose por el aviso de alarma del recinto privado.
* **UI `ChoiceMenu` (2 botones definitivos):**
  - **[ PONER LA CARA ] (Final A)**
  - **[ ¡ROMPER EL CERCO! — CONTRA-RUTA ] (Final B)**

#### Detalle Final A — "Poner la Cara" (`Cutscene` secuencial)
- Samuel camina hacia afuera con ambos botines obligatorios en mano frente a **Doña Julia, Don Torrico y los vecinos** reunidos antes del remate de las 07:00 AM, mientras llegan los oficiales atendiendo el llamado nocturno.
- Entrega los pagarés a los vecinos y abre la **Carpeta Roja de contratos falsos** ante las cámaras matinales y los oficiales.
- Cierre en 3 cuadros ilustrados: intervención de Valdivia por estafa documentaria, suspensión del remate dominical, y Samuel subiendo esposado voluntariamente a responder por el allanamiento nocturno entre los aplausos y el abrazo de su padrino Torrico y todo el barrio.

#### Detalle Final B — "¡A Contra-Ruta!" (`EscapeContraRuta.tscn` — Minijuego Arcade 45 seg)
- Cinemática breve (`3 s`): Samuel lanza un objeto metálico contra el transformador del portón → chispazo y apagón → salta la reja al techo del **minibús 131 de Don Torrico** que ya esperaba encendido en la bajada.
- **Mecánicas exactas de `EscapeContraRuta.tscn`:**
  - **Vista:** Scroll horizontal rápido (derecha a izquierda o izquierda a derecha) de una avenida paceña en bajada de 3 carriles (`y = carril_arriba / medio / abajo`) al amanecer.
  - **Control del Minibús 131:**
    - `W` / `S` (o Flechas Arriba/Abajo): Cambio ágil entre los 3 carriles (`tween` rápido `0.15 s`).
    - `X` / `Espacio` (**Bocina / Voceo Aliado**, recarga `4 s`): Pide ayuda a los **taxis y minibuses que ya circulan hacia la izquierda** (indicador `X`). No se crean vehículos ni paradas adicionales. El aliado puede cambiar a un carril vecino detrás de la 131 si la trayectoria está libre; continúa con el tráfico. La persecución baja cuando una vagoneta realmente frena ante el aliado; el alivio dura `2 s`.
    - La 131 se mantiene centrada (`x = 320` en 640 px) para dar visibilidad al tráfico delantero y a las vagonetas traseras. Valdivia comprueba el tráfico durante todo el cambio de carril; si no hay paso, frena y se rezaga hasta poder esquivar.
  - **Obstáculos en Contra-Ruta:**
    - `VehicleTaxi1/2` circulando hacia la izquierda, de frente a la 131.
    - `VehiclePumakatari` ocupando 1 carril amplio de bajada/subida.
    - Conos de desvío nocturno.
    - **Vagoneta Negra de Valdivia** intentando empatarte por el carril trasero.
  - **Salud / Tolerancia:** El minibús aguanta **3 impactos** antes de pinchar llanta/detenerse (si choca 3 veces, reinicia instantáneamente la fuga de 45 seg sin repetir todo Pura Pura).
  - **Meta y Epílogo:** Al cruzar la barra de `45 s`, llegan a la **radio comunitaria** antes de las 07:00 AM. Se difunden las pruebas, el remate cae y Valdivia huye de la ciudad. Como Samuel huyó tras forzar un local privado, desaparece del radar oficial y termina en el plano final colgado en la pisadera de un minibús rumbo a las laderas con el Illimani de fondo: ***"¡Contra-ruta, contra-ruta, sube, sube!"***

---

## 5. Personajes y Entidades a Desarrollar / Actualizar (Estado Técnico)

| Script / Escena Actual | Qué sirve tal cual | Qué necesita desarrollarse o limpiarse para v2 |
| :--- | :--- | :--- |
| `Player.gd` / `Player.tscn` | Movimiento 8 direcciones, `facing`, animación `4×8` | Añadir sprint suave o caminata lenta sigilo (`Shift`), sprites/shader para variante nocturna de Sábado (descartar poses de cargar tarima Acto 2 vieja) y revisar si se mantiene o quita el easter egg `SixSeven.gd`. |
| `CharacterNPC.gd` | Base animada `4×8`, pies como origen, indicador `E` | **Eliminar `cup`** (vaso de api). Añadir soporte visual de **morral de herramientas** y **manos con grasa** para El Choco, soporte de ruta dinámica (`PATROL` / `FLEEING`) y estado `checked_back` para Cobradores. |
| `NPCCebraVial.gd` | Estados `DANCING`, `HOLD_SIGN`, calma de sospecha | Agregar interacción directa `E`: cuando el jugador la llama, entra en `HOLD_SIGN` `7.0 s` y emite señal `traffic_halt(duration)` a todos los `TrafficVehicle` cercanos al cruce. |
| `TrafficVehicle.gd` | Conducción por carriles, frenado frontal, bocinas, `is_pumakatari` | Hacer que su colisión/cuerpo bloquee el raycast de `VisionCone` (ocluir vista detrás de PumaKatari y micros) y que reaccione a la señal `traffic_halt` de las Cebras. |
| `NPCGuardiaMunicipal.gd` / `NPCPoliciaTransito.gd` | Patrullas, animaciones de silbato/libreta/dirección | **Actualizar diálogos** para quitar menciones a "batidas de comercio informal" y enfocarlos en control vial honesto (parada prohibida en Obelisco / orden peatonal en Pérez). |
| `NPCLustrabotas.gd` | Estados idle, caminata y lustrando en cajón | **Limpiar línea vieja** (*"andan de batida los pacos"*). Conectar en Obelisco la interacción de pago (`10 Bs.`) → desbloqueo de rasgos de El Choco + seña secreta *"cajón tres"*. |
| `NPCCholita.gd` | Deambulación y diálogo en plaza | **Limpiar línea vieja** (*"Cuidado con la batida"*). Adaptar frases a rumor/observación en Pérez Velasco y ambiente de El Prado. |
| `NPCAnticuchera.gd` | Animaciones atizando brasero y untando maní | Añadir nodo hijo `SmokeZone` (`Area2D` + partículas de humo de carbón) que otorgue invisibilidad ante los conos del Obelisco mientras Samuel está en el humo. |
| `NPCAbuelitoPalomas.gd` | Palomas y espantada al correr cerca | Mantener en San Pedro/Obelisco como vida urbana y detalle ambiental divertido. |
| `NPCSaltenera.gd` / `NPCYatiri.gd` | Caminata, animaciones y globos de diálogo | Mantener como personajes ambientales y testigos opcionales en paradas/plazas. *(No venden ítems forzados para el sábado).* |
| `NPCDog.gd` | Hoja `4×4` con caminar, correr, olfatear, dormir | Añadir modo `GUARD_DOG` para Pura Pura: emisión de ondas de audición/olfato si `player.velocity > 0` y estado `EATING` si detecta ítem de carne lanzado. |
| **Nuevos NPCs/Entidades requeridos** | — | 1. **Cobrador / Guardia Privado Valdivia** (tinte oscuro corporativo + lógica "chequeo de espalda").<br>2. **Lic. Méndez / Contador** (saco, maletín, lógica de café y baño).<br>3. **Doña Julia** (idle/atención en mostrador y diálogo en Prólogo/Clímax). |

---

## 6. Escenarios a Desarrollar / Adaptar

| Escenario (`.tscn`) | Estado Actual | Trabajo Técnico y Artístico Necesario |
| :--- | :--- | :--- |
| `scenes/levels/Prologo.tscn` | Base v1 creada (`cuarto_samuel_ortografico.png`) | Reemplazar entrada de Fiscal Valdivia y placa por llegada de **Don Torrico y Doña Julia**, activar control libre al terminar el diálogo para recoger chamarra, revisar cartel de embargo y salir por la puerta. |
| `scenes/levels/MartesSanPedro.tscn` | **HECHO** (`scripts/days/MartesSanPedro.gd`) | Martes mañana: Torrico, `VoceoWave` (X) con pasajeros reales que suben a la 131 (+5 Bs. c/u, meta 3 = 15 Bs.), tráfico suave, cebra, abuelito y vendedora de api. |
| `scenes/levels/MartesObelisco.tscn` | **HECHO** (`scripts/days/MartesObelisco.gd`) | Martes mediodía: zona roja + Reloj de Tolerancia (75 s, +8 s/pasajero), Policía de Tránsito con cono (22/s), 2 Cobradores con barra de ESCUCHA (55–135 px) y chequeo de espalda (aviso `¡?`), anticuchera con `SmokeZone`, PumaKatari/micros que tapan la vista, vagoneta de Valdivia, Lustrabotas (10 Bs. → rasgos + seña; Torrico presta si falta). |
| `scenes/levels/MiercolesPerez.tscn` | **HECHO** (`scripts/days/MiercolesPerez.gd`) | Miércoles: avenida de 2 carriles con tráfico denso, 2 `NPCCebraVial` con PARE 7 s (`Crosswalk`), Guardia y Policía con conos, 4 testigos (rumor falso del transeúnte), 4 sospechosos con rutinas y sprites propios, huida/nervios/acorralamiento de El Choco, seña y trato (plantilla milimetrada + adelanto 10 Bs.). |
| `scenes/levels/SanPedro.tscn` / `Obelisco.tscn` / `PerezVelasco.tscn` | v1 (solo fondo del título si no hay video) | Ya no forman parte del flujo jugable. |
| `scenes/levels/ElPrado.tscn` | **POR CREAR** | Montar con `calle_base.tres` y `Prop.gd`: fachada de *Inversiones Valdivia S.A.*, estacionamiento lateral con vagoneta, bulevar con `Quiosco.tscn` de Julia + puerta a baño trasero/galería + acera con cajas para distracción del Viernes + avenida con tráfico. Conectar minijuego de ventas (Jueves) y minijuego `KeyPhotoMinigame.tscn` (Viernes). |
| `scenes/levels/TallerChoco.tscn` | **POR CREAR** *(o interior compacto `640×360`)* | Pequeño interior/esquina con banco de llaves y máquina duplicadora. Secuencia donde Samuel entrega la foto, El Choco talla la llave, y se abre la UI de compra en Ferretería de barrio para el Sábado. |
| `scenes/levels/PuraPura.tscn` | **POR CREAR** | 4 zonas enlazadas con `CanvasModulate` nocturno y `PointLight2D`: Patio (reflectores + fusibles + vagones/cajas), Despacho (Carpeta Roja obligatoria + nota de clave), Galpón (`NPCDog` + patrulla doble), Bóveda (Llave Maestra + `SafeDial`) y Pasarela de salida. |
| `scenes/levels/EscapeContraRuta.tscn` | **POR CREAR** | Pista horizontal nocturna/amanecer de 3 carriles con scroll infinito por `45 s`. Control del minibús 131 (`W`/`S`), bocina aliada (`X`), spawns de tráfico (`VehicleTaxi`, `VehiclePumakatari`), vagonetas de Valdivia y meta en la Radio Comunitaria. |

---

### 6.1 Arquitectura de días jugables (implementada)

- **`scripts/days/DayLevel.gd`**: base de cada tramo. Arma en código la calle (tiles 32 px, avenida de 2 carriles, cebras), jugador + cámara, `DayHUD`, diálogos JSON, `Notebook` (Esc/P), registro de interacciones `register(nodo, texto, acción)` y pantalla de "tapadera descubierta". Emite `stage_completed`, `retry_requested`, `menu_requested`.
- **`scripts/core/Main.gd`**: `DAY_STAGES` lista los tramos de cada día. Al terminar el último tramo de un día muestra `DayTransition` y pasa al siguiente. Reintentar restaura `GameManager.snapshot()` tomado al inicio del tramo. Para añadir el Jueves: crear `scenes/levels/ElPrado*.tscn` que herede `DayLevel` y agregarlo a `DAY_STAGES`.
- **Componentes nuevos:** `StreetNPC` (rutas, paradas con fila de detalle/charla, huida), `Crosswalk`, `SmokeZone`, `VoceoWave`, `ChoiceMenu`, `DayHUD`, `Notebook`, `DayTransition`.
- **Sprites nuevos** (`tools/build_week_npcs.py`): `choco_real`, `sospechoso_bolsa`, `sospechoso_morral`, `sospechoso_caja`, `cobrador`, `vagoneta_valdivia` e iconos en `assets/sprites/items/`. Filas 3 = DETALLE y 7 = CHARLA.
- **Controles nuevos:** `Shift` = correr (`sprint`).
- **Menú DÍAS** en el título: entra directo a Martes o Miércoles con la libreta de los días anteriores (`GameManager.load_checkpoint`).
- **Tests:** `scripts/tests/SemanaSmoke.gd` (Martes + Miércoles) e `InicioSmoke.gd` (título + prólogo → calendario del Martes). Panorámicas: `tools/preview_week.gd`.
- **El Lunes (Prólogo)** termina llamando a `start_day(GameManager.Day.MARTES)` en `Main._after_samuel_departure()`.

### 6.2 Ciudad viva (arte y sistemas de calle)

- **Vehículos v2** (`tools/build_city_vehicles.py` → `assets/sprites/vehicles/v2/`): minibús Hiace (la 131 de Torrico y otras líneas), taxis, autos, vagonetas, micros y PumaKatari a escala de los personajes, con ruedas animadas y versión `_izq` (letreros legibles en ambos sentidos). Se crean con `TrafficVehicle.create(tipo, dirección)`.
- **Tráfico continuo y denso:** `DayLevel.add_traffic_lane(y, dir, tipos, gap)`. Los choferes NO frenan por Samuel y él choca contra su carrocería (no se atraviesan); si se les cruza: empujón a la acera, tropiezo y sospecha fuera de la cebra. Cruzar sin la Cebra es prácticamente imposible: su PARE es la única forma de detener el tráfico. Ningún vehículo cambia de carril.
- **Bahía de parada:** `DayLevel.add_bus_bay(x0, x1)` convierte el borde de la acera sur en asfalto; la 131 (`MartesBase.setup_bus(x)`) se estaciona ahí, fuera de los carriles.
- **Obelisco:** monumento grande (`obelisco_grande`) al centro de la plaza; el Lustrabotas camina a su alrededor; la vagoneta de Valdivia y los cobradores empiezan frente a la parada de Torrico y hacen una ronda compacta (se detienen 2,5 s al mirar atrás).
- **Samuel** ya no usa el shader `voceador.gdshader` (pintaba un rectángulo oliva sobre la chamarra).
- **Peatones de fondo:** `DayLevel.setup_walkers(...)` con 7 sprites nuevos (`tools/build_city_people.py`): oficinista, estudiante, señora, joven, obrero, cambista y el abuelito de las palomas rediseñado. En el Martes, el voceo también atrae a transeúntes de la acera sur.
- **Fachadas y props por barrio** (`tools/build_city_facades.py`, `tools/build_city_props.py` → `assets/sprites/props/city/`): San Pedro (Mercado Rodríguez, salteñería, casa con balcón, abarrotes, fuente y monumento), Obelisco (oficinas, casa de cambio, banco, hotel), Pérez (galería, celulares, pensión, ferretería, toldos de ropa) y fondo de ladera con el Illimani. Se colocan con `add_facade()` y `add_city_prop()`.
- **Profundidad:** `Prop.collision_size` deja la colisión solo en la base (postes, basureros, árboles, bancas): se puede pasar por detrás.
- **Bancas:** `DayLevel.add_bench()` → E para sentarse (hoja `samuel_villca_sentado_32x48.png`, fila 7); moverse lo levanta. Sentado, la sospecha baja.

---

## 7. Auditoría de Migración (Rastros v1 en el Código Actual → Qué hacer luego)

> **Estado actual del repositorio:** `Main.gd`, `Prologo.gd`, `Parada.gd`, `data/dialogues/inicio.json` y `scripts/tests/InicioSmoke.gd` contienen la **v1 jugable** (Prólogo + Acto 1 antiguos). Cuando se inicie el refactor de código, habrá que intervenir exactamente estos puntos:

1. **`data/dialogues/inicio.json` y futuros JSONs (`dias/*.json`):** Reescribir por completo diálogos de `prologo`, `torrico`, `api` (ya no da el dato de vaso de api), `choco` (pasa de mensajero de botella a cerrajero de la seña "cajón tres"), `radio` (se reemplaza pista opcional de Valdivia por escucha a cobradores de Valdivia en Obelisco) y sospechosos.
2. **`scripts/levels/Prologo.gd` y `scripts/core/Main.gd`:** Quitar `_after_fiscal_talk()`, `reveal_badge()`, referencias a `botella_caiman.png`, texto *"ACTO 1 COMPLETADO / LA BOTELLA"*, y reestructurar la máquina de estados por los **7 días de la semana (`Lunes..Domingo`)** con `money_bs` e inventario.
3. **`scripts/entities/CharacterNPC.gd` y `scripts/levels/Parada.gd`:** Retirar propiedades `cup` / vaso de api y cambiar el montaje estático de los 4 sospechosos por rutinas móviles + estado `FLEEING`.
4. **Diálogos heredados en NPCs ambientales:** Limpiar referencias a "batidas" en [`NPCLustrabotas.gd`](file:///c:/Proyectos/contra-ruta/scripts/entities/NPCLustrabotas.gd) (`L31`), [`NPCCholita.gd`](file:///c:/Proyectos/contra-ruta/scripts/entities/NPCCholita.gd) (`L55`) y [`NPCGuardiaMunicipal.gd`](file:///c:/Proyectos/contra-ruta/scripts/entities/NPCGuardiaMunicipal.gd) (`L3`, `L8-9`, `L32-33`).
5. **`scripts/autoload/GameManager.gd`:** Sustituir el sistema de `clues` opcionales (`radio_131`) y `A_SISTEMA` por estado semanal unificado (`current_day`, `money_bs`, `inventory`, `A_PONER_LA_CARA`, `B_CONTRARUTA`).
6. **`assets/sprites/props/botella_caiman.png` y `data/art/inicio_manifest.json`:** La botella pasa a quedar en desuso en el flujo principal (puede conservarse en el repo como histórico o archivarse); actualizar nombres en [`GUIA_ESTILO_PERSONAJES.md`](file:///c:/Proyectos/contra-ruta/docs/GUIA_ESTILO_PERSONAJES.md) (`Fiscal Valdivia` → `Dr. Valdivia`).
7. **`scripts/tests/InicioSmoke.gd`:** Actualizar los asertos automáticos conforme entren las mecánicas v2 (voceo magnético, rastreo, seña del cajón tres, venta, foto de llave, golpe Pura Pura y fuga).
