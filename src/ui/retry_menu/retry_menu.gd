class_name RetryMenu
extends Control


@onready var retry_button: Button = $Background/RetryButton

@onready var background: ColorRect = $Background


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	@warning_ignore("return_value_discarded")
	retry_button.pressed.connect(_on_retry_button_pressed)


func _on_retry_button_pressed() -> void:
	@warning_ignore("return_value_discarded")
	get_tree().reload_current_scene()