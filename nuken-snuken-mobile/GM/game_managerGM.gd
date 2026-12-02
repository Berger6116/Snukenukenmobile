extends Node

const RUTA_FONDO_MENU := "res://Recursos/fondo dibujado.jpeg"
const RUTA_CREDITOS := "res://Recursos/creditos.png"

var escena_maquina = preload("res://GM/maquina_de_estados.tscn")
var maquina_estados: MaquinaDeEstados = null

func _ready() -> void:
	maquina_estados = escena_maquina.instantiate() as MaquinaDeEstados
	add_child(maquina_estados)
	maquina_estados.init(self)
	AdManagerSingleton.create_banner_ad(AdPosition.BOTTOM)

func _process(delta: float) -> void:
	if maquina_estados:
		maquina_estados.update(delta)

func cargar_recursos_menu() -> void:
	if has_node("MenuUI/PantallaMenu") and $MenuUI/PantallaMenu.texture == null:
		$MenuUI/PantallaMenu.texture = load(RUTA_FONDO_MENU)

func liberar_recursos_menu() -> void:
	if has_node("MenuUI/PantallaMenu"):
		$MenuUI/PantallaMenu.texture = null
	if has_node("MenuUI/PantallaCreditos"):
		$MenuUI/PantallaCreditos.hide()
		$MenuUI/PantallaCreditos.texture = null
	if has_node("MenuUI/VOLVER"):
		$MenuUI/VOLVER.hide()

func iniciar_nivel() -> void:
	print(">> Acción: Botón JUGAR presionado -> Pasando a Personalización de Personaje")
	AdManagerSingleton.hide_banner_ad()
	if maquina_estados:
		maquina_estados.change_state(maquina_estados.personalizacion)

func _on_creditos_pressed() -> void:
	if has_node("MenuUI/PantallaCreditos"):
		$MenuUI/PantallaCreditos.texture = load(RUTA_CREDITOS)
		$MenuUI/PantallaCreditos.show()
	if has_node("MenuUI/VOLVER"):
		$MenuUI/VOLVER.show()

func _on_volver_pressed() -> void:
	if has_node("MenuUI/PantallaCreditos"):
		$MenuUI/PantallaCreditos.hide()
		$MenuUI/PantallaCreditos.texture = null
	if has_node("MenuUI/VOLVER"):
		$MenuUI/VOLVER.hide()
