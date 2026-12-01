class_name CharacterCreator extends Control

@export_group("Components")
@export var name_edit: TextEdit
@export var bio_edit: TextEdit
@export var race_dropdown: OptionButton
@export var class_dropdown: OptionButton
@export var image_picker_button: ImagePickerButton
@export var character_tabs: Array[CharacterTab]

var party: Party
var characters: Array[Character];
var current_character: int = 0:
	get :
		return current_character;
	set (value) :
		change_character(value, false);
		current_character = value;

func _ready() -> void:
	party = PartyManager.get_party()
	characters = party.characters;
	
	var tab_index := 0
	for tab in character_tabs:
		tab.set_character(characters[tab_index])
		
		character_tabs[tab_index].pressed.connect(
			func() -> void:
				_on_character_tab_clicked(tab_index)
		)
		
		tab_index += 1
	
	image_picker_button.texture_found.connect(_on_texture_found)
	
	current_character = 0;

func save_changes() -> void:
	characters[current_character].name = name_edit.text
	characters[current_character].bio = bio_edit.text
	characters[current_character].race = race_dropdown.selected
	characters[current_character].role = class_dropdown.selected
	
	party.characters = characters

func change_character(index: int, save_first: bool = true) -> void:
	if save_first:
		save_changes()
	
	name_edit.text = characters[current_character].name
	bio_edit.text = characters[current_character].bio
	race_dropdown.selected = characters[current_character].race
	class_dropdown.selected = characters[current_character].role
	image_picker_button.texture = characters[index].icon
	
	var tab_index := 0
	for tab in character_tabs:
		tab.set_character(characters[tab_index])
		
		tab_index += 1

func _on_character_tab_clicked(index: int) -> void:
	current_character = index

func _on_texture_found(texture: Texture) -> void:
	characters[current_character].icon = texture
	
	change_character(current_character)
