extends Area3D

class_name AreaSalud

@onready var cavernoso_padre : Cavernoso = $".."

func recibir_danio():
	cavernoso_padre.desactivar_ciclo()
