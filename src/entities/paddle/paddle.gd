class_name Paddle
extends CharacterBody2D

# used to know how to move the paddle
enum ID {LEFT_PLAYER, RIGHT_PLAYER, AI}

# dynamic speed 
const MAX_SPEED: float = 250.0

var speed: float = MAX_SPEED
var direction: float = 0.0

# allow ID to be set in the editor 
@export var id: ID = ID.AI


func _physics_process(_delta: float) -> void:
	velocity.y = direction * speed

	@warning_ignore("return_value_discarded")
	move_and_slide()
