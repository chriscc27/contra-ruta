class_name FerreteriaShopUI
extends Control
## Menú interactivo de compras tácticas en la Ferretería "La Tuerca de Oro".
##
## Permite a Samuel adquirir herramientas reales para el golpe del Sábado:
## - Linterna táctica regulada (15 Bs.)
## - Alicate aislado (15 Bs.)
## - Señuelo sonoro (10 Bs.)
## - Carne para perro guardián (12 Bs.)

signal closed

var _buttons: Array[Button] = []
var _info_label: Label
var _money_label: Label
var _items: Array[Dictionary] = [
	{
		"id": "has_tactical_flashlight",
		"name": "Linterna Táctica Regulada",
		"price": 15,
		"desc": "Luz focal que reduce en 55% la detección por guardias en Pura Pura.",
		"type": "unique"
	},
	{
		"id": "has_wire_cutters",
		"name": "Alicate Aislado de Corte",
		"price": 15,
		"desc": "Corta cajas de fusibles en silencio para apagar reflectores.",
		"type": "unique"
	},
	{
		"id": "decoy_charges",
		"name": "Señuelo Sonoro (Despertador)",
		"price": 10,
		"desc": "Lánzalo con Q para desviar patrullas hacia otra habitación.",
		"type": "consumable"
	},
	{
		"id": "dog_meat_charges",
		"name": "Trozo de Carne de Tienda",
		"price": 12,
		"desc": "Lánzalo al perro guardián de Pura Pura para neutralizarlo.",
		"type": "consumable"
	},
	{
		"id": "coffee_charges",
		"name": "Termo de Café de los Yungas",
		"price": 8,
		"desc": "Bébete un sorbo caliente con [T] para recuperar +45 de Energía al correr.",
		"type": "consumable"
	}
]


static func open(parent: Node) -> FerreteriaShopUI:
	var shop := FerreteriaShopUI.new()
	parent.add_child(shop)
	return shop


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	# Fondo oscurecido
	UIKit.rect(self, Vector2.ZERO, Vector2(640, 360), Color(0.02, 0.03, 0.05, 0.72))
	
	# Panel principal
	var panel := Panel.new()
	panel.position = Vector2(40, 24)
	panel.size = Vector2(560, 312)
	panel.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.PANEL, UIKit.BORDER, 2))
	add_child(panel)
	
	# Encabezado
	UIKit.label(self, "FERRETERÍA 'LA TUERCA DE ORO' · Don Hilarión", Vector2(56, 32), Vector2(400, 22), 16, UIKit.GOLD)
	_money_label = UIKit.label(self, "Dinero: %d Bs." % GameManager.money_bs, Vector2(440, 32), Vector2(140, 22), 16, UIKit.GOLD_BRIGHT)
	_money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
	# Cuadro de descripción
	_info_label = UIKit.label(self, "Selecciona una herramienta para el sábado.", Vector2(56, 56), Vector2(528, 28), 14, UIKit.MUTED)
	_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	# Lista de botones de compra
	for i in _items.size():
		var it = _items[i]
		var btn_y = 86 + i * 36
		var btn = UIKit.button(self, "", Vector2(56, btn_y), Vector2(528, 32), _on_item_pressed.bind(i))
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.focus_entered.connect(_on_button_focused.bind(i))
		_buttons.append(btn)
	
	# Botón de Salir
	var exit_btn = UIKit.button(self, "Listo / Salir de la ferretería", Vector2(56, 272), Vector2(528, 32), _close)
	exit_btn.focus_entered.connect(func(): _info_label.text = "Cerrar el mostrador y guardar el equipo.")
	_buttons.append(exit_btn)
	
	# Configurar navegación por teclado
	for i in _buttons.size():
		_buttons[i].focus_neighbor_top = _buttons[(i - 1 + _buttons.size()) % _buttons.size()].get_path()
		_buttons[i].focus_neighbor_bottom = _buttons[(i + 1) % _buttons.size()].get_path()
	
	_refresh_buttons()
	_buttons[0].grab_focus.call_deferred()


func _refresh_buttons() -> void:
	_money_label.text = "Dinero: %d Bs." % GameManager.money_bs
	for i in _items.size():
		var it = _items[i]
		var btn = _buttons[i]
		var status_str := ""
		if it["type"] == "unique":
			if GameManager.has_item(it["id"]):
				status_str = "[COMPRADO]"
			else:
				status_str = "%d Bs." % it["price"]
		else:
			var count: int = GameManager.inventory.get(it["id"], 0)
			status_str = "%d Bs. (Cargas: %d)" % [it["price"], count]
		
		btn.text = "  %s  ·  %s" % [it["name"], status_str]


func _on_button_focused(index: int) -> void:
	if index >= 0 and index < _items.size():
		_info_label.text = _items[index]["desc"]


func _on_item_pressed(index: int) -> void:
	var it = _items[index]
	
	# Si ya tiene el ítem único
	if it["type"] == "unique" and GameManager.has_item(it["id"]):
		_info_label.text = "Ya tienes %s en tu bolsillo." % it["name"]
		return
	
	var price: int = it["price"]
	var affordable := GameManager.money_bs >= price
	
	if affordable:
		GameManager.spend_money(price)
	else:
		# Regla anti-softlock de solidaridad barrial
		GameManager.money_bs = 0
		_info_label.text = "Don Hilarión: 'Te lo fío por Don Torrico. Mañana recuperamos lo nuestro.'"
	
	if it["type"] == "unique":
		GameManager.set_item(it["id"], true)
	else:
		GameManager.inventory[it["id"]] = GameManager.inventory.get(it["id"], 0) + 1
	
	GameManager.complete_plan(&"equipo_noche")
	_refresh_buttons()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	GameManager.complete_plan(&"equipo_noche")
	closed.emit()
	queue_free()
