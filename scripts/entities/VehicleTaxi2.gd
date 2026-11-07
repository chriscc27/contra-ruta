class_name VehicleTaxi2
extends TrafficVehicle
## Taxi paceño sedán blanco con franjas a cuadros en puertas y radio móvil.

func _init() -> void:
	cruising_speed = 85.0
	horn_sound_text = "¡PII-PIIP!"
	horn_lines = [
		"¡Radio móvil disponible!",
		"¡PII-PIIP! ¡Avanza que cambia la luz!",
		"¿San Pedro? ¡Suba casero!",
		"¡Pase rápido por favor!"
	]
