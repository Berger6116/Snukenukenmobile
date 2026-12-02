extends Estado
class_name EstadoJugando

const RUTA_NIVEL_1 := "res://Prefabs/13-Worlds/World-MP-2.tscn"
const RUTA_NIVEL_2 := "res://Prefabs/13-Worlds/World-MP-3.tscn"

var nivel_actual: Node = null
var _ruta_precargando: String = ""
var _capa_carga: CanvasLayer = null
var _lbl_carga: Label = null
var _cancelar_entrada: bool = false


func obtener_ruta_nivel(n_nivel: int) -> String:
	return RUTA_NIVEL_2 if (n_nivel % 2 == 0) else RUTA_NIVEL_1


## Inicia la carga asíncrona en hilo secundario del nivel indicado (ideal mientras se muestra un Ad).
func precargar_nivel_en_segundo_plano(n_nivel: int = -1) -> void:
	if n_nivel <= 0:
		n_nivel = MetaProgression.nivel_actual if is_instance_valid(MetaProgression) else 1
	var ruta := obtener_ruta_nivel(n_nivel)
	var estado := ResourceLoader.load_threaded_get_status(ruta)
	if estado == ResourceLoader.THREAD_LOAD_IN_PROGRESS or estado == ResourceLoader.THREAD_LOAD_LOADED:
		_ruta_precargando = ruta
		return

	var err := ResourceLoader.load_threaded_request(ruta)
	if err == OK:
		_ruta_precargando = ruta
		print("[EstadoJugando] Precarga en segundo plano iniciada: ", ruta)
	else:
		push_warning("[EstadoJugando] Falló load_threaded_request (%d) para %s" % [err, ruta])


## Libera una precarga pendiente si el usuario canceló y volvió al menú principal.
func descartar_precarga() -> void:
	if _ruta_precargando.is_empty():
		return
	var estado := ResourceLoader.load_threaded_get_status(_ruta_precargando)
	if estado == ResourceLoader.THREAD_LOAD_LOADED:
		# Extraer y no guardar referencia permite a Godot liberar el PackedScene de caché de carga.
		var _descartado = ResourceLoader.load_threaded_get(_ruta_precargando)
	_ruta_precargando = ""


func enter(juego) -> void:
	_cancelar_entrada = false
	var n_nivel := MetaProgression.nivel_actual if is_instance_valid(MetaProgression) else 1
	var ruta := obtener_ruta_nivel(n_nivel)
	print("--- ESTADO ACTUAL: PARTIDA NIVEL %d (%s) ---" % [n_nivel, ruta])
	_entrar_con_carga_asincrona(juego, ruta, n_nivel)


func _entrar_con_carga_asincrona(juego, ruta: String, n_nivel: int) -> void:
	var estado := ResourceLoader.load_threaded_get_status(ruta)
	if estado == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE or estado == ResourceLoader.THREAD_LOAD_FAILED:
		ResourceLoader.load_threaded_request(ruta)
		estado = ResourceLoader.load_threaded_get_status(ruta)

	if estado != ResourceLoader.THREAD_LOAD_LOADED:
		_mostrar_pantalla_carga(juego, n_nivel)
		var progreso: Array = []
		while not _cancelar_entrada:
			estado = ResourceLoader.load_threaded_get_status(ruta, progreso)
			if estado == ResourceLoader.THREAD_LOAD_LOADED or estado == ResourceLoader.THREAD_LOAD_FAILED or estado == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				break
			if progreso.size() > 0 and is_instance_valid(_lbl_carga):
				_lbl_carga.text = "CARGANDO NIVEL %d... %d%%" % [n_nivel, int(round(progreso[0] * 100.0))]
			await juego.get_tree().process_frame

	_ocultar_pantalla_carga()

	if _cancelar_entrada or not is_instance_valid(juego):
		return

	var escena_nivel: PackedScene = null
	if estado == ResourceLoader.THREAD_LOAD_LOADED:
		escena_nivel = ResourceLoader.load_threaded_get(ruta) as PackedScene
	else:
		escena_nivel = load(ruta) as PackedScene

	_ruta_precargando = ""

	if escena_nivel == null:
		push_error("[EstadoJugando] No se pudo cargar el nivel: " + ruta)
		return

	nivel_actual = escena_nivel.instantiate()
	juego.add_child(nivel_actual)


func update(_juego, _delta) -> void:
	pass


func exit(juego) -> void:
	print("--- SALIENDO DEL NIVEL ---")
	_cancelar_entrada = true
	_ocultar_pantalla_carga()
	if is_instance_valid(nivel_actual):
		if nivel_actual.get_parent() == juego:
			juego.remove_child(nivel_actual)
		elif nivel_actual.get_parent():
			nivel_actual.get_parent().remove_child(nivel_actual)
		nivel_actual.queue_free()
		nivel_actual = null


func _mostrar_pantalla_carga(juego, n_nivel: int) -> void:
	_ocultar_pantalla_carga()
	_capa_carga = CanvasLayer.new()
	_capa_carga.name = "LoadingNivelLayer"
	_capa_carga.layer = 100

	var fondo := ColorRect.new()
	fondo.color = Color(0.06, 0.04, 0.12, 1.0)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_capa_carga.add_child(fondo)

	_lbl_carga = Label.new()
	_lbl_carga.text = "CARGANDO NIVEL %d..." % n_nivel
	_lbl_carga.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_carga.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lbl_carga.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lbl_carga.add_theme_font_size_override("font_size", 28)
	fondo.add_child(_lbl_carga)

	juego.add_child(_capa_carga)


func _ocultar_pantalla_carga() -> void:
	if is_instance_valid(_capa_carga):
		_capa_carga.queue_free()
	_capa_carga = null
	_lbl_carga = null
