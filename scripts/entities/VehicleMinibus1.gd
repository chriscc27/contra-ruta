class_name VehicleMinibus1
extends TrafficVehicle
## Minibús paceño clásico Toyota Hiace blanco con franjas celestes y rojas.

func _init() -> void:
	cruising_speed = 70.0
	horn_sound_text = "¡PIIP-PIIP!"
	horn_lines = [
		"¡Péeeerez! ¡San Pedro! ¡Pase caserito!",
		"¡PIIP-PIIP! ¡Avanza taxi!",
		"¡Al fondo hay campo, al fondo!",
		"¡Pisadera libre, suba nomás!"
	]
