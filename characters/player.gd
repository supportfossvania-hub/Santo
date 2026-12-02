extends CharacterBody2D

const GRAVITY := 1500.0
const MAX_FALL_SPEED := 900.0
const WALK_SPEED := 220.0
const RUN_SPEED := 360.0
const GROUND_ACCELERATION := 1500.0
const GROUND_FRICTION := 850.0
const AIR_ACCELERATION := 700.0
const JUMP_SPEED := 480.0
const JUMP_BUFFER_TIME := 0.12
const JUMP_FRAME_TIME := 0.06
const FALL_FRAME := 5 # Sixth pose in the eight-frame jump.

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var idle_time := 0.0
var run_toggle := false
var jump_buffer_timer := 0.0
var landing_pose_left := 0.0
var landing_probe := KinematicCollision2D.new()

func _floor_ahead(seconds: float) -> bool:
	# Sweep the actual hitbox along the fall path, including horizontal travel.
	var accelerating_time := clampf((MAX_FALL_SPEED - velocity.y) / GRAVITY, 0.0, seconds)
	var drop := velocity.y * accelerating_time + 0.5 * GRAVITY * accelerating_time * accelerating_time
	drop += MAX_FALL_SPEED * (seconds - accelerating_time)
	var travel := Vector2(velocity.x * seconds, drop)
	return test_move(global_transform, travel, landing_probe) and landing_probe.get_normal().dot(Vector2.UP) >= cos(floor_max_angle)

func _air_frame() -> int:
	if velocity.y < 0.0:
		var time_since_takeoff := (velocity.y + JUMP_SPEED) / GRAVITY
		return clampi(int(time_since_takeoff / JUMP_FRAME_TIME), 0, FALL_FRAME)
	if _floor_ahead(JUMP_FRAME_TIME):
		return 7
	if _floor_ahead(2.0 * JUMP_FRAME_TIME):
		return 6
	return FALL_FRAME

func _physics_process(delta: float) -> void:
	var grounded := is_on_floor()
	var axis := Input.get_axis("move_left", "move_right")
	if Input.is_action_just_pressed("toggle_run"):
		run_toggle = not run_toggle
	var speed := RUN_SPEED if run_toggle or Input.is_action_pressed("run") else WALK_SPEED
	var acceleration := GROUND_FRICTION if grounded else GROUND_FRICTION * 0.25
	if not is_zero_approx(axis):
		acceleration = GROUND_ACCELERATION if grounded else AIR_ACCELERATION
		sprite.flip_h = axis > 0
	velocity.x = move_toward(velocity.x, axis * speed, acceleration * delta)

	velocity.y = 0.0 if grounded else minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)
	if Input.is_action_just_pressed("jump") or Input.is_action_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	if grounded and jump_buffer_timer > 0.0:
		velocity.y = -JUMP_SPEED
		jump_buffer_timer = 0.0

	move_and_slide()
	_animate(delta)

func _animate(delta: float) -> void:
	if not is_on_floor():
		idle_time = 0.0
		landing_pose_left = JUMP_FRAME_TIME
		sprite.pause()
		sprite.animation = &"jump"
		sprite.frame = _air_frame()
	elif landing_pose_left > 0.0:
		landing_pose_left -= delta
		sprite.frame = sprite.sprite_frames.get_frame_count(&"jump") - 1
	elif absf(velocity.x) > 1.0:
		idle_time = 0.0
		sprite.play(&"walk", absf(velocity.x) / WALK_SPEED)
	else:
		idle_time += delta
		if idle_time < 4.0:
			sprite.stop()
			sprite.animation = &"idle"
		elif not sprite.is_playing():
			sprite.play(&"idle")
			sprite.frame = 1
