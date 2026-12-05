extends Node2D


const BALL: PackedScene = preload("uid://dxv6xn3apg8e3")

# ai tuning value
@export var ai_distance_adjustment: float = 10

# current scores
var left_score: int = 0
var right_score: int = 0

const MAX_SCORE: int = 3

# paddles
@onready var paddles: Node = $Paddles

@onready var left_paddle: Paddle = %LeftPaddle
@onready var right_paddle: Paddle = %RightPaddle

# ball stuff
@onready var current_ball: Ball = $Ball
@onready var ball_spawn_position: Marker2D = $BallSpawnPosition

@onready var ball_reset_timer: Timer = $BallRestTimer
@onready var count_down_label: Label = $UI/CountDownLabel

# score stuff
@onready var left_score_zone: Area2D = %LeftScoreZone
@onready var right_score_zone: Area2D = %RightScoreZone

@onready var left_score_label: Label = %LeftScoreLabel
@onready var right_score_label: Label = %RightScoreLabel

# menu stuffs
@onready var main_menu: MainMenu = %MainMenu
@onready var retry_menu: RetryMenu = %RetryMenu

@onready var score_sound: AudioStreamPlayer = $ScoreSound


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# connect signals
	@warning_ignore("return_value_discarded")
	left_score_zone.area_entered.connect(_on_left_score_zone_area_entered)
	@warning_ignore("return_value_discarded")
	right_score_zone.area_entered.connect(_on_right_score_zone_area_entered)

	@warning_ignore("return_value_discarded")
	ball_reset_timer.timeout.connect(_on_ball_rest_timer_timeout)

	# main menu signals
	@warning_ignore("return_value_discarded")
	main_menu.start_button_pressed.connect(_on_start_button_pressed)
	@warning_ignore("return_value_discarded")
	main_menu.single_button_pressed.connect(_on_single_button_pressed)
	@warning_ignore("return_value_discarded")
	main_menu.double_button_pressed.connect(_on_double_button_pressed)
	@warning_ignore("return_value_discarded")
	main_menu.neither_button_pressed.connect(_on_neither_button_pressed)

	# set new instance values
	left_score = 0
	right_score = 0

	left_score_label.text = "0"
	right_score_label.text = "0"

	# only show between ball spawns
	count_down_label.visible = false

	# to do start menu
	main_menu.visible = true
	get_tree().paused = true


func _physics_process(_delta: float) -> void:
	# loop through each paddle 
	for paddle: Paddle in paddles.get_children():
		# get the correct input for each paddle
		match paddle.id:
			Paddle.ID.LEFT_PLAYER:
				paddle.direction = Input.get_axis("p1_up", "p1_down")
			Paddle.ID.RIGHT_PLAYER:
				paddle.direction = Input.get_axis("p2_up", "p2_down")
			Paddle.ID.AI:
				var distance: float = paddle.position.y - current_ball.position.y
				paddle.direction = clamp(-distance / ai_distance_adjustment, -1, 1)
					
			_:
				print("SOMETHING IS WRONG")


func _unhandled_input(event: InputEvent) -> void:
	# maybe ball stuck
	if event.is_action_pressed("reset"):
		reset_ball(current_ball)
	# change player count without full game
	elif event.is_action_pressed("main_menu"):
		@warning_ignore("return_value_discarded")
		get_tree().reload_current_scene()


func reset_ball(ball: Ball) -> void:
		# remove the current_ball
		ball.kill()

		# pause physics
		get_tree().paused = true

		# start next round
		spawn_new_ball()


func spawn_new_ball() -> void:
	# create a new ball
	current_ball = BALL.instantiate()
	# put it in the starting position
	current_ball.position = ball_spawn_position.position
	# set scale like it was
	current_ball.scale = Vector2(2, 2)
	# add back to scene tree
	call_deferred("add_child", current_ball)

	# really this logic should be else where, but eh
	if left_score < MAX_SCORE and right_score < MAX_SCORE:
		# small buffer between rounds
		ball_reset_timer.start()
		count_down_label.visible = true
	# but I do here since I want the ball on the retry screen
	else:
		game_over()


# when score gets high enough
func game_over() -> void:
	# don't need to pause since `reset_ball()` pauses 
	retry_menu.visible = true


# right player has scored
func _on_left_score_zone_area_entered(area: Area2D) -> void:
	# play score sound
	score_sound.play()

	if area is Ball:
		right_score += 1
		right_score_label.text = str(right_score)

		# remove the current_ball
		reset_ball(area as Ball)


# left player has scored
func _on_right_score_zone_area_entered(area: Area2D) -> void:
	# play score sound
	score_sound.play()

	if area is Ball:
		left_score += 1
		left_score_label.text = str(left_score)

		reset_ball(area as Ball)


func _on_ball_rest_timer_timeout() -> void:
	# only do when needed
	ball_reset_timer.stop()
	# actually start the game back
	get_tree().paused = false
	# hide the countdown label
	count_down_label.visible = false


func _on_start_button_pressed() -> void:
	# start game
	get_tree().paused = false
	main_menu.visible = false
	

# so this is probably not the most efficient
# but since I am sticking on one main scene that is the level
# and it is a small game, it should be fine
func _on_single_button_pressed() -> void:
	# set players
	left_paddle.id = Paddle.ID.LEFT_PLAYER
	right_paddle.id = Paddle.ID.AI

# I mean that this sets every time the button is pressed
# would be better to collect the final decision
# which I could do with the main menu script, but eh
func _on_double_button_pressed() -> void:
	# set players
	left_paddle.id = Paddle.ID.LEFT_PLAYER
	right_paddle.id = Paddle.ID.RIGHT_PLAYER


func _on_neither_button_pressed() -> void:
	# set players
	left_paddle.id = Paddle.ID.AI
	right_paddle.id = Paddle.ID.AI
