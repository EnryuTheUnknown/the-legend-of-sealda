extends Control

const CAR_PARKING_LOT_PATH: String = "res://scenes/world/car_parking_lot.tscn"

@onready var start_button: Button = $PushMyButtons/StartButton
@onready var quit_button: Button = $PushMyButtons/QuitButton


func _ready() -> void:
	start_button.grab_focus.call_deferred()
	start_button.pressed.connect(_start_my_game_i_pressed)
	quit_button.pressed.connect(_quit_my_game_i_go)


func _start_my_game_i_pressed() -> void:
	var error: Error = get_tree().change_scene_to_file(CAR_PARKING_LOT_PATH)
	if error != OK:
		push_error("Scene wasnt able to load: %s (Fehler %d)" % [CAR_PARKING_LOT_PATH, error])


func _quit_my_game_i_go() -> void:
	get_tree().quit()
