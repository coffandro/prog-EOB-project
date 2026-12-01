class_name Main extends Node3D

@export_file("*.tscn") var load_path: String

func _ready() -> void:
	PageStack.go_to_page.call_deferred(load_path)
