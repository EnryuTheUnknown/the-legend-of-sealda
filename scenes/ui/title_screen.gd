extends Control

@onready var start_button: Button = $PushMyButtons/StartButton
@onready var quit_button: Button = $PushMyButtons/QuitButton


func _ready() -> void:
	start_button.grab_focus.call_deferred()
	start_button.pressed.connect(_start_my_game_i_pressed)
	quit_button.pressed.connect(_quit_my_game_i_go)


func _start_my_game_i_pressed() -> void:
	print("pressed start, no game tho rip")


func _quit_my_game_i_go() -> void:
	get_tree().quit()
