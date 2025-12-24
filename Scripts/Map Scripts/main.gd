extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventManager.quit_pressed.connect(_quit)

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("quit"):
		EventManager.emit_signal("quit_pressed")

func _quit():
	get_tree().quit()
