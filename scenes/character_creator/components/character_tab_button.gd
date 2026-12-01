class_name CharacterTab extends Button

@export var character: Character
@export_group("Components")
@export var texture_rect: TextureRect

func set_character(new_character: Character) -> void:
	character = new_character

	if texture_rect == null:
		return

	if character != null:
		texture_rect.texture = character.icon
	else:
		texture_rect.texture = null
