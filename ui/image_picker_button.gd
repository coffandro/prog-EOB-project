@tool
class_name ImagePickerButton extends Control

signal texture_found(texture: Texture)

@export var texture: Texture: 
	set(value):
		update_texture(value)
		texture = value;

@export var preview: TextureRect

func _ready() -> void:
	assure_preview()
	if is_instance_valid(preview):
		preview.texture = texture

func assure_preview() -> void:
	if preview == null or not is_instance_valid(preview):
		preview = $MarginContainer/TextureRect

func update_texture(text: Texture) -> void:
	if not is_node_ready():
		return
	
	assure_preview()
	preview.texture = text

func _on_pressed() -> void:
	DisplayServer.file_dialog_show(
		"Select image",
		"",
		"",
		false,
		DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,
		["*.png", "*.jpg", "*.jpeg", "*.webp"],
		_on_file_selected
	);

func _on_file_selected(found_file: bool, file_paths: Array[String], ..._args: Array) -> void:
	if not found_file or not file_paths.size() > 0:
		return;
	
	var image: Image = Image.new();
	var err: Error = image.load(file_paths[0]);
	if err != Error.OK:
		printerr("Error loading image, ", error_string(err));
		return;
	
	var image_texture: Texture = ImageTexture.create_from_image(image);
	texture = image_texture;
	texture_found.emit(texture)
