extends Node3D


@onready var mesh : MeshInstance3D = $Plane
var image : Image = Image.load_from_file("res://Prefabs/13-Worlds/Maps/3368370.jpg")

func _ready() -> void:
	image.resize(32,32)
