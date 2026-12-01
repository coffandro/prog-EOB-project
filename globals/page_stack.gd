extends Node

var stack: Array[String]:
	set(value):
		print("Stack changed, ", value)
		stack = value

func go_back() -> void:
	if stack.size() < 2:
		return
	
	stack.pop_back()
	var previous: String = stack[stack.size() - 1]
	get_tree().change_scene_to_file(previous)

func go_to_page(path: String) -> void:
	stack.append(path)
	get_tree().change_scene_to_file(path)
