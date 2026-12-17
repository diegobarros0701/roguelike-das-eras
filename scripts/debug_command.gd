class_name DebugCommand
extends RefCounted
## A debug option: its button text (a function, so it can show the current
## state) and what it does. The same commands are run by the debug keys, the
## buttons on the side of the screen and the debug menu (Esc).

var text: Callable
var action: Callable


func _init(text_function: Callable, run_function: Callable) -> void:
	text = text_function
	action = run_function


func label() -> String:
	return str(text.call())


func run() -> void:
	action.call()
