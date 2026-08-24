extends Timer


@onready var count_down_label: Label = get_parent().get_node("UI/CountDownLabel")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	count_down_label.text = str(int(time_left) + 1)
