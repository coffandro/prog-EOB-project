class_name CharacterTab extends Button

@export var character: Character
@export_group("Components")
@export var texture_rect: TextureRect

func set_character(new_character: Character) -> void:
	character = new_character
	
	texture_rect.texture = character.icon
