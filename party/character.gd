class_name Character extends Resource

enum Class { Warrior, Rogue, Wizard, Cleric }
enum Race { Human, Elf, Dwarf, Halfling }

const ICON_DIR: String = "user://textures"
const MAX_ICON_SIZE: int = 512

@export var name: String
@export var bio: String
@export var icon: Texture2D

## Path of this character's icon inside user://.
@export var icon_path: String = ""

## Legacy embedded PNG data, migrated to [member icon_path] when loaded.
@export var icon_data: String = ""

@export var health: int = 100
@export var role: Class
@export var race: Race

## Saves [param new_icon] as a downscaled PNG and makes it this character's icon.
func set_icon(new_icon: Texture2D, slot: int) -> void:
	if new_icon == null:
		return

	var image: Image = new_icon.get_image()
	if image == null:
		return

	_save_icon_image(_downscale(image), slot)

## Loads this character's icon from disk, migrating old embedded icons once.
func load_icon(slot: int) -> void:
	if not icon_path.is_empty() and FileAccess.file_exists(icon_path):
		var image: Image = Image.new()
		var error: Error = image.load(icon_path)
		if error == OK:
			icon = ImageTexture.create_from_image(image)
		else:
			push_error("Failed to load character icon: %s" % error_string(error))
		return

	if icon_data.is_empty():
		return

	# Migrate icons saved by the previous embedded-base64 format.
	var legacy_image: Image = Image.new()
	if legacy_image.load_png_from_buffer(Marshalls.base64_to_raw(icon_data)) != OK:
		return

	icon_data = ""
	_save_icon_image(_downscale(legacy_image), slot)

func _save_icon_image(image: Image, slot: int) -> void:
	DirAccess.make_dir_recursive_absolute(ICON_DIR)

	var new_path: String = "%s/character_%d.png" % [ICON_DIR, slot]
	if not icon_path.is_empty() and icon_path != new_path and FileAccess.file_exists(icon_path):
		DirAccess.remove_absolute(icon_path)
	if FileAccess.file_exists(new_path):
		DirAccess.remove_absolute(new_path)

	var error: Error = image.save_png(new_path)
	if error != OK:
		push_error("Failed to save character icon: %s" % error_string(error))
		return

	icon_path = new_path
	icon = ImageTexture.create_from_image(image)

func _downscale(image: Image) -> Image:
	var largest: int = maxi(image.get_width(), image.get_height())
	if largest <= MAX_ICON_SIZE:
		return image

	var scale: float = float(MAX_ICON_SIZE) / float(largest)
	image.resize(
		maxi(1, roundi(image.get_width() * scale)),
		maxi(1, roundi(image.get_height() * scale)),
		Image.INTERPOLATE_LANCZOS
	)
	return image
