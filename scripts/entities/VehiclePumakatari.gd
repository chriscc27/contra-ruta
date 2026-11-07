class_name VehiclePumakatari
extends TrafficVehicle
## Bus de Transporte Municipal PumaKatari (La Paz).

func _init() -> void:
	cruising_speed = 60.0
	is_pumakatari = true
	horn_sound_text = "¡HONK-HONK!"
	horn_lines = [
		"Parada PumaKatari: Por favor espere detrás de la línea amarilla.",
		"Servicio Municipal de Transporte La Paz BUS.",
		"¡HONK-HONK! Cedan el paso a las unidades municipales.",
		"Próxima parada: Plaza Camacho."
	]
