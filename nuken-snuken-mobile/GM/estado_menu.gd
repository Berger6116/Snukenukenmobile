extends Estado
class_name EstadoMenu

func enter(juego):
	print("--- ESTADO ACTUAL: MENÚ PRINCIPAL ---")
	if juego and juego.maquina_estados and juego.maquina_estados.jugando_local and juego.maquina_estados.jugando_local.has_method("descartar_precarga"):
		juego.maquina_estados.jugando_local.descartar_precarga()
	if juego.has_method("cargar_recursos_menu"):
		juego.cargar_recursos_menu()
	if juego.has_node("MenuUI"):
		juego.get_node("MenuUI").show()

func update(_juego, _delta):
	pass

func exit(juego):
	print("--- SALIENDO DEL MENÚ ---")
	if juego.has_node("MenuUI"):
		juego.get_node("MenuUI").hide()
	if juego.has_method("liberar_recursos_menu"):
		juego.liberar_recursos_menu()
