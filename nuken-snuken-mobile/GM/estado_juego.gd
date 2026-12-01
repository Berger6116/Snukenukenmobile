extends Estado
class_name EstadoJugando

var escena_nivel_1 = preload("res://Prefabs/13-Worlds/World-MP-2.tscn")
var escena_nivel_2 = preload("res://Prefabs/13-Worlds/World-MP-3.tscn")
var nivel_actual = null

func enter(juego) -> void:
	var n_nivel := MetaProgression.nivel_actual if is_instance_valid(MetaProgression) else 1
	print("--- ESTADO ACTUAL: PARTIDA NIVEL %d ---" % n_nivel)
	if n_nivel%2==0 :
		nivel_actual =escena_nivel_2.instantiate()
	else:
		nivel_actual = escena_nivel_1.instantiate()
	juego.add_child(nivel_actual)

func update(_juego, _delta) -> void:
	pass

func exit(juego) -> void:
	print("--- SALIENDO DEL NIVEL ---")
	if is_instance_valid(nivel_actual):
		if nivel_actual.get_parent() == juego:
			juego.remove_child(nivel_actual)
		elif nivel_actual.get_parent():
			nivel_actual.get_parent().remove_child(nivel_actual)
		nivel_actual.queue_free()
		nivel_actual = null
