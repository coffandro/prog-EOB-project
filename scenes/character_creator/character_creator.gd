class_name CharacterCreator extends Control

@export_group("Components")
@export var name_edit: TextEdit
@export var bio_edit: TextEdit
@export var race_dropdown: OptionButton
@export var class_dropdown: OptionButton
@export var image_picker_button: ImagePickerButton
@export var character_tabs: Array[CharacterTab]
@export var return_button: Button
@export var play_button: Button
@export var template_load_button: Button
@export var template_load_dialog: AcceptDialog

var party: Party
var characters: Array[Character]
var current_character: int = 0

func _ready() -> void:
	party = PartyManager.get_or_create_party()
	characters = party.characters

	for index in character_tabs.size():
		var tab: CharacterTab = character_tabs[index]
		tab.set_character(characters[index])
		tab.pressed.connect(_on_character_tab_clicked.bind(index))
	
	image_picker_button.texture_found.connect(_on_texture_found)
	return_button.pressed.connect(_on_return_button_pressed)
	play_button.pressed.connect(_on_play_button_pressed)
	template_load_button.pressed.connect(_on_template_load_pressed)
	template_load_dialog.confirmed.connect(_on_template_load_accept)
	
	change_character(0, false)
	PartyManager.party_changed.connect(_on_party_changed)

func save_changes() -> void:
	if current_character < 0 or current_character >= characters.size():
		return
	
	var character: Character = characters[current_character]
	if character == null:
		return
	
	character.name = name_edit.text
	character.bio = bio_edit.text
	character.race = race_dropdown.selected
	character.role = class_dropdown.selected
	
	party.characters = characters

func change_character(index: int, save_first: bool = true) -> void:
	if index < 0 or index >= characters.size():
		return
	
	if save_first:
		save_changes()
	
	current_character = index
	
	var character: Character = characters[index]
	if character == null:
		return
	
	name_edit.text = character.name
	bio_edit.text = character.bio
	race_dropdown.selected = character.race
	class_dropdown.selected = character.role
	image_picker_button.texture = character.icon

func _on_character_tab_clicked(index: int) -> void:
	if index == current_character:
		return
	
	change_character(index)

func _on_texture_found(texture: Texture2D) -> void:
	save_changes()
	
	var character: Character = characters[current_character]
	if character == null:
		return
	
	character.set_icon(texture, current_character)
	image_picker_button.texture = character.icon
	character_tabs[current_character].set_character(character)

func _on_template_load_pressed() -> void:
	template_load_dialog.popup_centered_clamped()

func _on_template_load_accept() -> void:
	PartyManager.load_template_party()

func _on_party_changed(new_party: Party) -> void:
	party = new_party
	characters = party.characters
	
	for index in character_tabs.size():
		character_tabs[index].set_character(characters[index])
	
	var index: int = clampi(current_character, 0, characters.size() - 1)
	change_character(index, false)

func _on_return_button_pressed() -> void:
	PageStack.go_back()

func _on_play_button_pressed() -> void:
	_save()

func _exit_tree() -> void:
	if party == null or not is_instance_valid(PartyManager):
		return
	
	_save()

func _save() -> void:
	save_changes()
	PartyManager.save_party()
