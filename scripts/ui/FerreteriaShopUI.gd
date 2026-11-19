class_name FerreteriaShopUI
extends Control
## Menú interactivo de compras tácticas en la Ferretería "La Tuerca de Oro".
##
## Permite a Samuel adquirir herramientas mecánicas y eléctricas para el Sábado:
## - Linterna táctica regulada (15 Bs.)
## - Alicate aislado (15 Bs.)
## - Señuelo sonoro (10 Bs.)

signal closed

var _buttons: Array[Button] = []
var _info_label: Label
var _money_label: Label
var _items: Array[Dictionary] = [
	{
		"id": "has_tactical_flashlight",
		"name": "Linterna Táctica Regulada",
		"price": 15,
		"desc": "Al encenderla, te ven desde 81 px en vez de 117 px. Apagada: 65 px, salvo zonas iluminadas.",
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
		"name": "Señuelo Sonoro (Despertador Mecánico)",
		"price": 10,
		"desc": "Lánzalo con Q para desviar patrullas hacia otra habitación.",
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
	panel.position = Vector2(40, 30)
	panel.size = Vector2(560, 300)
	panel.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.PANEL, UIKit.BORDER, 2))
	add_child(panel)
	
	# Encabezado
	UIKit.label(self, "FERRETERÍA 'LA TUERCA DE ORO' · Don Hilarión", Vector2(56, 38), Vector2(400, 22), 16, UIKit.GOLD)
	_money_label = UIKit.label(self, "Dinero: %d Bs." % GameManager.money_bs, Vector2(440, 38), Vector2(140, 22), 16, UIKit.GOLD_BRIGHT)
	_money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
	# Cuadro de descripción
	_info_label = UIKit.label(self, "Herramientas tácticas para Pura Pura: linterna, alicate y señuelos.", Vector2(56, 64), Vector2(528, 30), 14, UIKit.MUTED)
	_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	# Lista de botones de compra
	for i in _items.size():
		var it = _items[i]
		var btn_y = 100 + i * 46
		var btn = UIKit.button(self, "", Vector2(56, btn_y), Vector2(528, 38), _on_item_pressed.bind(i))
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.focus_entered.connect(_on_button_focused.bind(i))
		_buttons.append(btn)
	
	# Botón de Salir
	var exit_btn = UIKit.button(self, "Listo / Salir de la ferretería", Vector2(56, 260), Vector2(528, 36), _close)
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
	if it["type"] == "consumable" and not GameManager.can_afford_optional(price):
		_info_label.text = "Primero reserva el saldo de la llave y las dos herramientas. El señuelo es opcional."
		return
	if not GameManager.spend_money(price):
		_info_label.text = "No alcanza. La compra no se realizó y conservas tu dinero."
		return
	
	if it["type"] == "unique":
		GameManager.set_item(it["id"], true)
	else:
		GameManager.set_count(it["id"], GameManager.item_count(it["id"]) + 1)
	
	if GameManager.has_item("has_tactical_flashlight") and GameManager.has_item("has_wire_cutters"):
		GameManager.complete_plan(&"equipo_noche")
	_refresh_buttons()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	closed.emit()
	queue_free()
