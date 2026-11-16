# CONTRA-RUTA — Historia Completa y Biblia Narrativa

> **Temática Hackathon:** *"Del otro lado de la ley"* · Pixel art 2D *top-down* · Duración objetivo: **~25–35 minutos**
> **Fuente de verdad narrativa:** Si algo cambia en la historia, personajes o estructura de días, se actualiza primero aquí.

---

## 1. Premisa en una frase

El financista privado **Dr. Valdivia** estafó a **Don Torrico** y a las familias de San Pedro con contratos trampa y el domingo de esa semana pretende rematar sus bienes; como la vía judicial tardará años, **Samuel Villca** decide pasarse **al otro lado de la ley durante una semana** para infiltrarse en el centro, conseguir la llave de la bóveda, asaltar el depósito privado de Valdivia y escapar en minibús por toda La Paz.

---

## 2. Tono y Posición ante la Ciudad

- **Noir andino con ritmo de atraco (*heist*) y sabor paceño.** La ciudad entera respira: minibuses de la 131, PumaKatari cruzando avenidas, cebras en los pasos peatonales, lustrabotas, salteñeras, anticucheras, el Illimani y las laderas.
- **Cero acusaciones a instituciones públicas.** La Policía de Tránsito, los Guardias Municipales, las Cebras y el PumaKatari representan el orden cotidiano y honesto de La Paz. Si frenan o persiguen a Samuel, no es por corrupción, sino porque **él mismo está actuando al margen de la ley** (estacionando en zona prohibida para vigilar, copiando una llave ajena o entrando de noche a propiedad privada).
- **Atractivo para todo público.** Sin enredos burocráticos: un estafador privado abusa de contratos de letra chica, y un barrio unido ejecuta un golpe astuto y arriesgado para recuperar lo suyo antes del remate.
- **Contexto legal y documentos físicos (La Paz, 2026):** En el régimen judicial de cobro coactivo y ejecución de garantías, el remate de inmuebles y líneas de transporte exige obligatoriamente los **títulos ejecutivos y pagarés físicos originales con firma manuscrita**. Valdivia custodia estos pagarés y escrituras originales en su bóveda privada, habiendo adulterado físicamente sobre papel las cláusulas de vencimiento y mora. Ni denuncias verbales ni fotos digitales de celular frenan una subasta judicial programada; solo la recuperación física de las escrituras legítimas y la exhibición de la **Carpeta Roja con los contratos adulterados** ante el juez, notario y medios de comunicación suspende de inmediato la ejecución por fraude documentario flagrante.

---

## 3. Elenco de Personajes

| Personaje | Rol | Descripción, Lore y Motivación | Sprite / Estado Visual |
| :--- | :--- | :--- | :--- |
| **Samuel Villca** | Protagonista | Joven ex-despachador e investigador informal de San Pedro. Fue criado y apoyado desde chico por su padrino **Don Torrico**, quien le enseñó a ganarse la vida en la ruta. Pragmático, ingenioso y leal. Decide cruzar la línea por iniciativa propia para salvar al padrino y a los vecinos. | `samuel_villca_32x48.png` (+ variante chaleco voceador y ropa oscura de noche). |
| **Dr. Valdivia** | Antagonista | Prestamista y dueño de **Inversiones Valdivia S.A.** Impecable, frío y calculador. Usa contratos con cláusulas abusivas escondidas para quedarse con vehículos y casas del centro antes de que los dueños puedan apelar. | `valdivia_32x48.png` (traje gris carbón, corbata roja). |
| **Don Torrico** | Padrino y Aliado | Veterano chofer de la **Línea 131** y figura paterna para Samuel. Valdivia está a punto de rematarle su minibús y su casa el domingo a las 07:00 AM. Al inicio intenta frenar a Samuel para no meterlo en líos, pero termina siendo su chofer de fuga. | `torrico_32x48.png` / `torrico_idle.png`. |
| **Doña Julia** | Aliada / Estratega | Comadre del barrio y vecina de toda la vida en San Pedro, también afectada por el embargo. Dueña de un quiosco tradicional de café, masitas y periódicos en **El Prado**, justo frente a las oficinas de Valdivia y pegado a una galería con baño trasero. Provee la coartada del jueves y viernes. | `vendedora_32x48.png` / `cholita_32x48.png` (se recomienda diferenciar paleta o usar una fija para Julia). |
| **El Choco** | Contacto / Cerrajero | Cerrajero clandestino experto que para oculto en la **Pérez Velasco**. Antiguo conocido del centro al que Don Torrico perdió la pista. Rasgos reales obligatorios: **gorra amarilla y negra**, **morral gastado de herramientas metálicas**, **manos manchadas de grasa/aceite de cerradura** y **un diente de oro** al hablar. *No lleva vaso de api.* | `choco_32x48.png` / `choco_idle.png` (actualizar sprite/código para quitar vaso de api y añadir detalle de herramientas). |
| **Lic. Méndez (El Contador)** | Objetivo (Jue–Vie) | Contador jefe y encargado de archivos de *Inversiones Valdivia S.A.* Estresado, formal y rutinario. Baja cada tarde desde las oficinas de El Prado al quiosco de Julia por su café y periódico. Carga en el saco el **llavero dorado con la llave maestra** del depósito de Pura Pura. | Reutilizar paleta alternativa de `valdivia_32x48.png` o `pasajero_32x48.png` con maletín. |
| **Cobradores y Guardias Privados de Valdivia** | Obstáculo (Mar, Vie, Sáb) | Seguridad privada y recuperadores contratados por *Inversiones Valdivia S.A.* Rondan el centro buscando retener el minibús 131, escoltan al Contador hasta el auto y custodian el depósito de Pura Pura de noche. | Reutilizar `guardia_32x48.png` con tinte oscuro/traje privado corporativo (distinto del uniforme vial público). |
| **Lustrabotas del Obelisco** | Aliado Informante | Trabaja en la esquina del Obelisco (*"Cajón Tres"*). Conoce a todo el centro porque lustra calzado a obreros, oficinistas y al mismo El Choco. Da a Samuel los rasgos reales de El Choco y la **seña secreta** para abordarlo. | `lustrabotas_32x48.png`. |
| **Policías de Tránsito y Guardias Viales** | Autoridad Urbana Honesta (Mar–Mié) | Ordenan las paradas y controlan infracciones viales reales (no dejar estacionar la 131 en zona prohibida o vigilar conductas sospechosas cerca de transeúntes). Nunca son corruptos. | `policia_transito_32x48.png`, `guardia_municipal_32x48.png`. |
| **Cebras Viales** | Aliadas Urbanas (Mar–Mié) | Educadoras viales paceñas en los pasos peatonales. Detienen el tráfico (`PARE`) para ayudar a Samuel a cruzar rápido la avenida cuando sigue sospechosos, y llaman la atención con su silbato si cruzas imprudentemente fuera de la cebra. | `cebra_vial_32x48.png`. |
| **Anticuchera, Salteñera, Yatiri y Abuelito** | Red Viva de Calle | Vendedores y vecinos que dan vida, humor y ventajas orgánicas al mapa (ej. el humo real del brasero de la anticuchera que corta línea de visión en el Obelisco, palomas que vuelan al correr). *No venden objetos forzados para el sábado.* | `anticuchera_32x48.png`, `saltenera_32x48.png`, `yatiri_32x48.png`, `abuelito_palomas_32x48.png`. |
| **Perro Guardián** | Obstáculo Nocturno (Sáb) | Perro de guardia dentro del galpón privado de Pura Pura. Detecta movimiento por sonido/olfato; puede evitarse en silencio o distraerse con carne comprada en tienda. | `perro_32x32.png`. |

---

## 4. La Semana del Golpe (Lunes a Domingo)

La historia transcurre a lo largo de **una semana completa**. Entre cada jornada se muestra una transición de calendario (*"DÍA X · FALTAN Y DÍAS PARA EL REMATE"*). El dinero (`Bs.`) y datos conseguidos durante la semana se conservan para preparar el asalto del sábado.

### Lunes (18:00 PM · Tarde → Noche) — Prólogo: "El Ultimátum"
* **Escenario:** Cuarto arrendado de Samuel (**Sam**) en San Pedro al caer la tarde (`18:00 PM`).
* **Desarrollo:**
  1. Sam regresa a su cuarto tras el turno de la tarde y se sirve un té caliente junto a la caldera cuando **Don Torrico** y **Doña Julia** tocan con urgencia la puerta. No vienen a pedirle que cometa ningún delito: acaban de salir del abogado y vienen desesperados a desahogarse.
  2. Muestran la orden de embargo de **Inversiones Valdivia S.A.**: por letras chicas ocultas en sus préstamos, el **domingo a las 07:00 AM** rematarán las casas del barrio y la línea de minibús 131 de Torrico. Los abogados les dijeron que impugnarlo llevará años.
  3. Torrico se resigna e insiste en que **Sam** no se meta en problemas. **Por iniciativa propia y gratitud hacia su padrino**, Sam decide recuperar los pagarés originales y los contratos alterados dentro del depósito de Valdivia antes del domingo, y acuerda encontrarse con Don Torrico **mañana martes a las 06:00 AM en la Plaza San Pedro**.
* **Objetivo:** Recoger tu chamarra en el cuarto, revisar el aviso de embargo sobre el escritorio (con inspecciones opcionales de entorno) y **acostarte a dormir en tu cama** para descansar y pasar al **Martes** (la puerta no permite salir directo al día siguiente).

---

### Martes (Todo el día) — "Cobradores en la Mira"
* **Escenarios:** San Pedro → Obelisco.
* **Por qué pasa esto:** Torrico necesita trabajar la 131 para juntar dinero diario (`Bs.`), pero desde el lunes **dos cobradores privados de Valdivia** rondan el centro buscando el minibús para inmovilizarlo/notificarlo y recogiendo maletines de cobranza. Samuel sube como voceador para ayudar a juntar plata y vigilar a esos cobradores.
* **Por qué interviene la Policía (100% lógico):** No existe ningún permiso de voceador. El riesgo nace porque Torrico detiene el 131 brevemente en **zonas prohibidas (parada roja)** del Obelisco para que Samuel baje a espiar, y porque merodear mirando autos/bolsos sin hacer nada alerta a la Policía de Tránsito como posible carterista. **Vocear es tu coartada natural mientras cargas pasajeros rápido.**
* **Desarrollo y Conexión con El Choco:**
  1. En el **Obelisco**, Samuel rastrea discretamente a los dos cobradores de Valdivia (escondiéndose tras el humo de la anticuchera, el paso de micros/PumaKatari y grupos de gente cuando voltean a revisar si alguien los sigue). Escucha que **los pagarés están guardados en el depósito privado de Pura Pura**, y que **solo el Contador de Valdivia baja al centro con el manojo de llaves maestras** cada tarde en El Prado.
  2. De vuelta junto a la 131, Samuel pregunta quién podría duplicar una llave de alta seguridad. Don Torrico recuerda a un antiguo cerrajero clandestino del centro (**El Choco**), pero le perdió el rastro hace años; le recomienda ir con el **Lustrabotas del Obelisco**, ya que *"ese chico lustra los zapatos de medio centro y conoce a todo el que pasa por aquí"*.
  3. Samuel le paga unas monedas (`Bs.`) ganadas en la ruta al **Lustrabotas**. Él confirma que El Choco sigue bajando por el sector (*"me debe dos lustres del mes pasado"*), describe sus rasgos reales (**gorra amarilla y negra, morral gastado con herramientas, dedos manchados de aceite de cerradura y diente de oro**) y le da la **seña secreta** para que no escape: *"Acércate tranquilo sin guardias cerca y dile: 'Busco un duplicado sin factura, vengo del cajón tres del Obelisco'."*

---

### Miércoles (Mañana) — "Cazar al Cerrajero"
* **Escenario:** Plaza Pérez Velasco (tráfico denso y peatones en movimiento).
* **Desarrollo:**
  1. Samuel busca a El Choco contrastando los datos del Lustrabotas con testimonios en la plaza (descartando un rumor falso de un transeúnte distraído).
  2. Cuatro hombres con gorra amarilla y negra caminan por sus rutinas entre la plaza y las aceras. Si Samuel corre hacia El Choco o lo aborda frente a un policía/guardia, el cerrajero desconfía y huye cruzando la avenida, obligando a Samuel a usar la ayuda de las **Cebras** para parar el tráfico y cortarle el paso.
  3. Al alcanzarlo caminando en calma en una esquina despejada y decirle la **seña del "cajón tres"**, El Choco acepta hacer el trabajo.
* **El Trato:** El Choco ya tiene ganzúas para la caja interna, pero para tallar la **llave maestra física** del portón de Pura Pura exige: **pago en efectivo** y una **fotografía nítida a escala (frente y dorso sobre papel milimetrado)** de la llave original del Contador. Te entrega una plantilla milimetrada de bolsillo.

---

### Jueves (Tarde) — "El Sobrino de la Cafetería"
* **Escenario:** El Prado (acera frente al edificio de *Inversiones Valdivia S.A.* y cafetería de Doña Julia junto a una galería con baño al fondo).
* **Por qué Samuel está vendiendo (lógica real):** Todo el personal de Valdivia conoce de años a Doña Julia y baja a su cafetería por café y repostería. Para infiltrarse sin levantar sospechas, Julia finge un dolor en la rodilla/espalda y **presenta públicamente a Samuel como su sobrino que la ayudará jueves y viernes**.
* **Desarrollo:**
  1. Samuel atiende de verdad el puesto (café del termo, salteñas/masitas y queque casero) acumulando propinas para el pago de El Choco y el equipo del sábado.
  2. Al final de la tarde llega el **Contador de Valdivia (Lic. Méndez)** estresado mientras su escolta espera afuera junto a la entrada/auto. Al atenderlo con un pedido perfecto (*café caliente + queque casero*), se relaja, deja ver el **llavero dorado** en su saco y comenta que **el viernes volverá a la misma hora por su café antes de ir a cerrar inventarios a Pura Pura**.

---

### Viernes (Tarde → Noche) — "La Foto en el Mostrador y El Taller"
* **Escenarios:** El Prado (tarde) → Taller de El Choco y Tienda/Ferretería en Calle Linares · Mercado de las Brujas (noche).
* **Desarrollo en 3 fases lógicas:**
  1. **Llegada y distracción del escolta con Tránsito:** Samuel llega por la esquina inferior (acera sur) y cruza la calzada de El Prado en plena hora pico para cumplir su segundo día de turno en la cafetería de Doña Julia. Al aproximarse a la acera norte, descubre que la vagoneta blindada de Valdivia está aparcada en la rampa exterior custodiada por escoltas armados (los viernes vienen a recoger archivos y bultos de la oficina para llevarlos a Pura Pura). Al notar que la vagoneta está en infracción sobre la rampa peatonal y la franja amarilla, Samuel avisa al Varita de Tránsito del cruce central. El oficial acude con el silbato en mano y se enzarza en una acalorada discusión con los escoltas exigiendo documentos, dejando la entrada libre para que Samuel ingrese a la cafetería.
  2. **El Café, el Baño Cerrado y el Mostrador:** La cafetería opera en su ambiente normal de viernes, pero solo llega Méndez a las 17:00 en punto pidiendo su café negro y queque casero. Al servirle, Samuel finge un tropiezo y salpica café en la manga de su camisa. Molesto y apurado por no manchar su saco de alpaca, Méndez se quita el saco con el llavero dorado, lo deja en el mostrador al cuidado de Julia y Samuel (*"Cuídenme esto un segundo, ahorita salgo"*) y corre al baño público de la galería contigua.
     - Samuel tiene el tiempo contado para colocar la llave sobre la **plantilla milimetrada de El Choco** y tomar las **fotos de frente y dorso** con su cámara/celular.
     - Méndez se encuentra con que el baño público de la galería **está cerrado con candado por mantenimiento**; apurado por el colapso de la autopista y los estrictos horarios de Valdivia, decide viajar manchado a Pura Pura, recoge su saco (donde la llave ya fue devuelta intacta), deja propina y se marcha apresurado.
  3. **Entrega a El Choco y Suministros en Calle Linares:** Al terminar, Samuel se dirige a la **Calle Linares (Mercado de las Brujas / Calle de las Sombrillas)** a la cita clandestina de las 20:30. Con el santo y seña correcto, entra al zaguán colonial de El Choco, le muestra las fotos y paga el saldo. El Choco **talla en su torno la Llave Maestra física de Pura Pura** y le entrega un estuche de ganzúas. Luego, en la Ferretería *La Tuerca de Oro* de Don Hilarión, Samuel compra su equipo nocturno: **linterna táctica**, **alicate aislado**, **señuelo sonoro** y **carne fresca** para el perro guardián.

---

### Sábado (Noche / Madrugada) — "El Golpe en Pura Pura"
* **Escenario:** Depósito y oficinas privadas de *Inversiones Valdivia S.A.* en Pura Pura (neblina nocturna, rieles en desuso, reflectores giratorios e Illimani de fondo).
* **Recorrido unificado con botín 100% obligatorio:**
  1. **Patio de carga:** Evadir reflectores usando vagones/cajas; cortar cajas de fusibles con el alicate; desviar guardias privados con señuelos sonoros.
  2. **Despacho de Valdivia (Obligatorio):** Conseguir la **Carpeta Roja con los contratos adulterados y la lista de víctimas** + la nota con la combinación semanal de la bóveda.
  3. **Galpón de Vigilancia:** Burlar al guardia privado y al **Perro Guardián** (neutralizándolo con la carne comprada en tienda o congelándose al sonido/olfato).
  4. **La Bóveda (Obligatorio):** Abrir la cerradura física con la **Llave Maestra de El Choco** y resolver el dial giratorio (`SafeDial`) con la clave del despacho para sacar la caja con **todos los Pagarés y Escrituras Originales** del barrio. Avanzar hacia la pasarela de salida.

---

### Domingo (06:00 AM) — Clímax y Dos Finales Únicos (Final A y Final B)

Al cruzar la pasarela de salida con **el botín completo (Pagarés Originales + Carpeta Roja de Estafas)**, salta la alarma silenciosa del recinto. **Valdivia** llega en su vagoneta negra con escoltas bloqueando el portón exterior, al mismo tiempo que se escuchan **sirenas de patrullas de policía normales** acudiendo al reporte de robo nocturno.

Samuel no tiene salidas intermedias ni variantes confusas; elige entre **dos únicos finales**:

#### Final A — "Poner la Cara" *(Entregarse con las pruebas)*
Samuel se niega a entregarle los documentos a Valdivia y decide tampoco huir de la autoridad. Frente al portón ya esperan **Doña Julia, Don Torrico y los vecinos del barrio** congregados antes del remate de las 07:00 AM. Cuando llegan las patrullas, Samuel entrega las escrituras a sus legítimos dueños y abre ante todos la **Carpeta Roja con las adulteraciones de Valdivia**.
* **Cierre:** El remate queda suspendido por fraude documentario y Valdivia es intervenido. Samuel acepta ir detenido voluntariamente para declarar por el allanamiento nocturno (pagando el costo legal de cruzar la ley), pero cruza hacia la patrulla con la frente en alto entre los aplausos y el abrazo de su padrino y todo su barrio.

#### Final B — "¡A Contra-Ruta!" *(Fuga Arcade Jugable en Minibús)*
Samuel provoca un cortocircuito en el tablero del portón, salta el cerco en medio de las chispas y aterriza directo en el **minibús 131 de Don Torrico** que lo esperaba con el motor rugiendo.
* **Persecución Final Jugable (45 seg):** El jugador controla la 131 cambiando de carril a toda velocidad bajando **en contra-ruta** por La Paz antes del amanecer, esquivando las vagonetas negras de Valdivia, taxis madrugadores y un **PumaKatari** iniciando turno. Al tocar bocina/vocear (`X`) cerca de un taxi o minibús que ya circula hacia la izquierda, su chofer ayuda a frenar a los perseguidores. Puede cambiar de carril detrás de la 131 si hay espacio y continúa su recorrido normal; nunca queda estacionado bloqueando la avenida. Las vagonetas también deben esquivar el tráfico o frenar cuando no tienen paso.
* **Cierre:** Llegan antes de las 07:00 AM a la radio comunitaria y difunden copias de los contratos truchos. El remate cae por escándalo público y Valdivia huye de la ciudad. Como Samuel forzó el depósito y escapó de un reporte policial, desaparece de los archivos oficiales y pasa a ser leyenda paceña: el plano final lo muestra al amanecer colgado en la pisadera de una línea rumbo a las laderas con el Illimani de fondo, gritando como al principio: ***"¡Contra-ruta, contra-ruta, sube, sube!"***

---

## 5. Glosario Paceño

* **Voceador:** Quien anuncia la ruta desde la puerta del minibús para atraer pasajeros.
* **Pisadera:** El escalón de acceso en la puerta del minibús.
* **Cebras:** Educadores viales paceños que cuidan los pasos peatonales y frenan el tráfico con humor.
* **Chamarra:** Chaqueta.
* **Caserito / Casera:** Tratamiento afectuoso entre vendedor y cliente frecuente.
* **Quiosco:** Puesto callejero fijo de periódicos, café y dulces en avenidas principales como El Prado.
