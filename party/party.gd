class_name Party extends Resource

@export var first_character: Character
@export var second_character: Character
@export var third_character: Character
@export var fourth_character: Character

# Interface to get and set characters as a list
var characters: Array[Character]:
	get:
		return [first_character, second_character, third_character, fourth_character]
	set (value):
		first_character  = value[0]
		second_character = value[1]
		third_character  = value[2]
		fourth_character = value[3]

## Creates a new party with four blank characters.
static func create_default() -> Party:
	var party: Party = Party.new()
	var default_characters: Array[Character] = []
	
	for _index in 4:
		var character: Character = Character.new()
		character.name = ""
		character.health = 100
		character.role = Character.Class.Warrior
		character.race = Character.Race.Human
		default_characters.append(character)
	
	party.characters = default_characters
	return party

## Loads every character's icon from its user:// path.
func load_icons() -> void:
	for index in characters.size():
		var character: Character = characters[index]
		if character != null:
			character.load_icon(index)
