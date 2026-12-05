class_name Ball
extends Area2D


const SPEED: float = 150.0

@onready var paddle_hit_sound: AudioStreamPlayer = $PaddleHitSound
@onready var wall_hit_sound: AudioStreamPlayer = $WallHitSound

@export var velocity: Vector2 = Vector2(SPEED, SPEED)


func _ready() -> void:
	# connect signal
	@warning_ignore("return_value_discarded")
	body_entered.connect(_on_body_entered)

	# random start 
	velocity.x *= 1 if randf() >= 0.5 else -1
	velocity.y *= 1 if randf() >= 0.5 else -1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	position += velocity * delta
	rotation += delta


func kill() -> void:
	queue_free()


# handle collisions
func _on_body_entered(body: Node2D) -> void:
	# top/bottom collisions
	if body is StaticBody2D:
		# play hit sound
		wall_hit_sound.play()
		velocity.y = -velocity.y
	elif body is Paddle:
		# play hit sounds
		paddle_hit_sound.play()

		# increase the speed over time
		velocity *= randf_range(1, 1.05)

		# type cast
		var paddle: Paddle = body as Paddle

		# because of how AI direction is handled 
		var paddle_direction: int = 1 if paddle.velocity.y > 0 else -1 

		# bounce towards the other paddle
		velocity.x = -velocity.x 

		# follow same direction as paddle
		if paddle.direction != 0:
			velocity.y = abs(velocity.y) * paddle_direction
