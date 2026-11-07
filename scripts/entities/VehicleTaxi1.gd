class_name VehicleTaxi1
extends TrafficVehicle
## Taxi paceño tradicional sedán blanco con casquete iluminado.

func _init() -> void:
	cruising_speed = 82.0
	horn_sound_text = "¡BEEP-BEEP!"
	horn_lines = [
		"¡Taxi libre! ¿A dónde lo llevo jefe?",
		"¡BEEP! ¡Apure el paso!",
		"¡Directo a Miraflores!",
		"¡BEEP-BEEP!"
	]
