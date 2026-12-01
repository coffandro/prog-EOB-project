@tool
class_name ImagePickerButton extends Control

signal texture_found(texture: Texture2D)

const FILE_FILTERS: PackedStringArray = ["*.png", "*.jpg", "*.jpeg", "*.webp"]
const WEB_FILE_TYPES: String = "image/png,image/jpeg,image/webp"

@export var texture: Texture2D:
	set(value):
		update_texture(value)
		texture = value

@export var preview: TextureRect

var _web_file_input: JavaScriptObject
var _web_file_reader: JavaScriptObject
var _web_change_callback: JavaScriptObject
var _web_load_callback: JavaScriptObject

func _ready() -> void:
	assure_preview()
	if is_instance_valid(preview):
		preview.texture = texture

func assure_preview() -> void:
	if preview == null or not is_instance_valid(preview):
		preview = $MarginContainer/TextureRect

func update_texture(text: Texture2D) -> void:
	if not is_node_ready():
		return

	assure_preview()
	preview.texture = text

func _on_pressed() -> void:
	# The Web platform does not implement DisplayServer file dialogs, so use a
	# hidden HTML file input instead.
	if OS.has_feature("web"):
		_open_web_file_dialog()
		return

	DisplayServer.file_dialog_show(
		"Select image",
		"",
		"",
		false,
		DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,
		FILE_FILTERS,
		_on_file_selected
	)

func _on_file_selected(found_file: bool, file_paths: Array[String], ..._args: Array) -> void:
	if not found_file or not file_paths.size() > 0:
		return

	var image: Image = Image.new()
	var err: Error = image.load(file_paths[0])
	if err != Error.OK:
		printerr("Error loading image, ", error_string(err))
		return

	_set_image(image)

func _open_web_file_dialog() -> void:
	if not is_instance_valid(_web_file_input):
		_create_web_file_input()

	if not is_instance_valid(_web_file_input):
		return

	# Clear the value so picking the same file again still triggers "change".
	_web_file_input.set("value", "")
	_web_file_input.call("click")

func _create_web_file_input() -> void:
	var document: JavaScriptObject = JavaScriptBridge.get_interface("document")
	if document == null:
		return

	_web_file_input = document.call("createElement", "input")
	_web_file_input.set("type", "file")
	_web_file_input.set("accept", WEB_FILE_TYPES)

	var style: JavaScriptObject = _web_file_input.get("style")
	if style != null:
		style.set("display", "none")

	_web_change_callback = JavaScriptBridge.create_callback(_on_web_file_selected)
	_web_file_input.call("addEventListener", "change", _web_change_callback)

	_web_file_reader = JavaScriptBridge.create_object("FileReader")
	_web_load_callback = JavaScriptBridge.create_callback(_on_web_file_loaded)
	_web_file_reader.call("addEventListener", "load", _web_load_callback)

	var body: JavaScriptObject = document.get("body")
	if body != null:
		body.call("appendChild", _web_file_input)

func _on_web_file_selected(_event: Array) -> void:
	if not is_instance_valid(_web_file_input) or not is_instance_valid(_web_file_reader):
		return

	var files: JavaScriptObject = _web_file_input.get("files")
	if files == null:
		return

	var file_count: int = files.get("length")
	if file_count <= 0:
		return

	var file: Variant = files.call("item", 0)
	_web_file_reader.call("readAsArrayBuffer", file)

func _on_web_file_loaded(_event: Array) -> void:
	if not is_instance_valid(_web_file_reader):
		return

	var result: Variant = _web_file_reader.get("result")
	if not (result is JavaScriptObject):
		return

	var buffer: JavaScriptObject = result
	if not JavaScriptBridge.is_js_buffer(buffer):
		return

	var data: PackedByteArray = JavaScriptBridge.js_buffer_to_packed_byte_array(buffer)
	if data.is_empty():
		return

	var image: Image = Image.new()
	var err: Error = image.load_png_from_buffer(data)
	if err != Error.OK:
		err = image.load_jpg_from_buffer(data)
	if err != Error.OK:
		err = image.load_webp_from_buffer(data)
	if err != Error.OK:
		printerr("Error loading image, ", error_string(err))
		return

	_set_image(image)

func _set_image(image: Image) -> void:
	var image_texture: Texture2D = ImageTexture.create_from_image(image)
	texture = image_texture
	texture_found.emit(texture)

func _exit_tree() -> void:
	if not is_instance_valid(_web_file_input):
		return

	_web_file_input.call("remove")
	_web_file_input = null

	if is_instance_valid(_web_file_reader):
		_web_file_reader.call("abort")
	_web_file_reader = null
	_web_change_callback = null
	_web_load_callback = null
