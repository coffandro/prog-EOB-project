class_name Main extends Node3D

@export_file("*.tscn") var load_path: String

func _ready() -> void:
	get_tree().call_deferred("change_scene_to_file", load_path)
