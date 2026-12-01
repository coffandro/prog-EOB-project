class_name Character extends Resource

enum Class { Warrior, Rogue, Wizard, Cleric }
enum Race { Human, Elf, Dwarf, Halfling }

@export var name: String
@export var bio: String
@export var icon: Texture

@export var health: int = 100
@export var role: Class
@export var race: Race
