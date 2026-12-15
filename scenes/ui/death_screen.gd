class_name DeathScreen
extends CanvasLayer
## Shown when the player dies: pauses the game and offers a restart.
## Provisional until the result screen (prototype step 7).


func _ready() -> void:
	hide()
	Events.player_died.connect(_on_player_died)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"restart"):
		get_viewport().set_input_as_handled()
		GameSpeed.reset()
		get_tree().reload_current_scene()


func _on_player_died() -> void:
	show()
	GameSpeed.pause(&"death")
