class_name MainMenu
extends Control


signal start_button_pressed
signal single_button_pressed
signal double_button_pressed
signal neither_button_pressed

@onready var start_button: Button = $Background/StartButton
@onready var single_button: Button = $Background/SingleButton
@onready var double_button: Button = $Background/DoubleButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	@warning_ignore("return_value_discarded")
	start_button.pressed.connect(_on_start_button_pressed)
	@warning_ignore("return_value_discarded")
	single_button.pressed.connect(_on_single_button_pressed)
	@warning_ignore("return_value_discarded")
	double_button.pressed.connect(_on_double_button_pressed)


func _on_start_button_pressed() -> void:
	start_button_pressed.emit()

	# no player selection
	if not single_button.button_pressed and not double_button.button_pressed:
		neither_button_pressed.emit()


func _on_single_button_pressed() -> void:
	# only emit when checked
	if single_button.button_pressed:
		single_button_pressed.emit()

	# only one at a time
	double_button.button_pressed = false


func _on_double_button_pressed() -> void:
	# only emit when checked
	if double_button.button_pressed:
		double_button_pressed.emit()

	# only one at a time
	single_button.button_pressed = false