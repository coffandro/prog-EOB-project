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
