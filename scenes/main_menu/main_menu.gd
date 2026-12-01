class_name MainMenu extends Node3D

@export_file("*.tscn") var load_path: String
@export var cube: Node3D
@export var cube_spin_time: float = 5.0
@export var continue_button: Button

func _ready() -> void:
	continue_button.disabled = not PartyManager.has_party()
	play_box_anim()

func play_box_anim() -> void:
	cube.rotation = Vector3.ZERO
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(cube, "rotation", Vector3(0, -360, 0), cube_spin_time)
	tween.tween_callback(play_box_anim)

func _start_game() -> void:
	get_tree().change_scene_to_file(load_path)

func _on_new_game_button_pressed() -> void:
	PartyManager.new_party()
	_start_game()

func _on_continue_button_pressed() -> void:
	if PartyManager.get_party() == null and PartyManager.load_party() == null:
		return
	
	_start_game()

func _on_quit_button_pressed() -> void:
	get_tree().quit()
