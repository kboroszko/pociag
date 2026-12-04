extends Node
## Bootstrap entry point for main.tscn.


func _ready() -> void:
	call_deferred("_enter_main_menu")


func _enter_main_menu() -> void:
	GameManager.go_to_main_menu(0.0)
