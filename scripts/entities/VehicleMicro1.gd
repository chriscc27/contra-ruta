class_name VehicleMicro1
extends TrafficVehicle
## Micro colectivo tradicional paceño multicolor (Dodge / Mercedes) Línea 2 Chasquipampa.

func _init() -> void:
	cruising_speed = 52.0
	is_micro = true
	horn_sound_text = "¡MHOOOOO-PIIP!"
	horn_lines = [
		"¡CHASQUIPAMPA! ¡LÍNEA 2!",
		"¡MHOOOO! ¡Abran paso al micro!",
		"¡Agárrense de los pasamanos!",
		"¡Bajan en la Pérez!"
	]
