extends Control

@onready var start_button: Button = $PushMyButtons/StartButton


func _ready() -> void:
	start_button.grab_focus.call.call_deferred()
