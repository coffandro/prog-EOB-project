extends Node

signal party_changed(party: Party)

const SAVE_PATH: String = "user://party.tres"
@export var template_party: Party

var party: Party

func _ready() -> void:
	load_party()

func has_party() -> bool:
	return party != null

func get_party() -> Party:
	return party

## Returns the loaded party, or creates and saves a new one when there is no save.
func get_or_create_party() -> Party:
	if party == null:
		load_party()
	
	if party == null:
		new_party()
	
	return party

func load_template_party() -> Party:
	if template_party == null:
		return null
	
	_clear_icon_files()
	
	var template_characters: Array[Character] = template_party.characters
	party = template_party.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
	
	var characters: Array[Character] = party.characters
	for index in characters.size():
		var character: Character = characters[index]
		var template_character: Character = template_characters[index]
		if character != null and template_character != null and template_character.icon != null:
			character.set_icon(template_character.icon, index)
	
	save_party()
	party_changed.emit(party)
	return party

## Replaces the current party with a fresh one and writes it to disk.
func new_party() -> Party:
	_clear_icon_files()
	party = Party.create_default()
	save_party()
	party_changed.emit(party)
	return party

## Loads the party from user://, returning null when no valid save exists.
func load_party() -> Party:
	if not ResourceLoader.exists(SAVE_PATH):
		party = null
		return null
	
	var resource: Resource = ResourceLoader.load(SAVE_PATH)
	if resource is Party:
		party = resource
		party.load_icons()
	else:
		party = null
	
	if party != null:
		party_changed.emit(party)
	
	return party

## Saves the party. Icon textures live in user:// and only their paths are stored.
func save_party() -> Error:
	if party == null:
		return ERR_UNCONFIGURED
	
	# `icon` is a runtime texture; prevent ResourceSaver from embedding it.
	var cached_icons: Array[Texture2D] = []
	for character in party.characters:
		if character == null:
			cached_icons.append(null)
			continue
	
		cached_icons.append(character.icon)
		character.icon = null
	
	var error: Error = ResourceSaver.save(party, SAVE_PATH)
	
	var saved_characters: Array[Character] = party.characters
	for index in saved_characters.size():
		var character: Character = saved_characters[index]
		if character != null:
			character.icon = cached_icons[index]
	
	return error

func _clear_icon_files() -> void:
	var directory: DirAccess = DirAccess.open(Character.ICON_DIR)
	if directory == null:
		return
	
	for file in directory.get_files():
		directory.remove(file)
