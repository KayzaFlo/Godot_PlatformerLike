class_name PlayerMovement extends CharacterBody2D

@export_group("Running")
@export var MAXSPEED = 200.0
@export var ACCELERATION = 200.0
@export var DECCELERATION = 200.0
@export var TURNACCELERATION = 400.0

@export_group("Jumping")
@export var JUMP_HEIGHT = 32.0
@export var JUMP_HOLD_HEIGHT = 64.0
#@export var JUMP_HOLD_DELAY = 0.15      # seconds to hold for full height
@export var COYOTE_TIME = 0.2
@export var AIR_JUMP_COUNT = 1
@export var JUMP_BUFFER = 0.1

@export var PLAYER_GRAVITY = 600.0
@export var DOWN_GRAVITY = 2.0

var coyoteTimeTimer = COYOTE_TIME
var airJumpedCount = 0
var jumpInputBuffer = 0
#var jumpHoldTimer = 0.0      # counts up while jump is held
var isHoldingJump = false

@onready var skin : PlayerSkin = %CharacterSkin


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		if (velocity.y < 0) :
			velocity += Vector2(0, PLAYER_GRAVITY) * delta
		else :
			velocity += Vector2(0, PLAYER_GRAVITY) * DOWN_GRAVITY * delta
		
	if (is_on_floor()) :
		running(delta)
	else :
		airControl(delta)
	jumping(delta)
	updateSkin()
	move_and_slide()


func running(delta) :
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		if (sign(direction) != sign(velocity.x)) :
			velocity.x += direction * TURNACCELERATION * delta
		else :
			#velocity.x = direction * SPEED
			velocity.x += direction * ACCELERATION * delta
		velocity.x = clamp(velocity.x, -MAXSPEED, MAXSPEED)
		
	else:
		#velocity.x = move_toward(velocity.x, 0, MAXSPEED)
		velocity.x = (max(abs(velocity.x) - (DECCELERATION * delta), 0)) * sign(velocity.x)
		
func airControl(delta) :
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		if (sign(direction) != sign(velocity.x)) :
			velocity.x += direction * TURNACCELERATION * delta
		else :
			#velocity.x = direction * SPEED
			velocity.x += direction * ACCELERATION * delta
		velocity.x = clamp(velocity.x, -MAXSPEED, MAXSPEED)
		
	else:
		#velocity.x = move_toward(velocity.x, 0, MAXSPEED)
		velocity.x = (max(abs(velocity.x) - (DECCELERATION * delta), 0)) * sign(velocity.x)

func jumping(delta):
	var canJump = false

	if is_on_floor():
		canJump = true
		airJumpedCount = 0
		coyoteTimeTimer = COYOTE_TIME
	else:
		coyoteTimeTimer -= delta

	jumpInputBuffer -= delta
	if Input.is_action_just_pressed("jump"):
		jumpInputBuffer = JUMP_BUFFER

	# Handle jump start
	if jumpInputBuffer > 0:
		if canJump == false && coyoteTimeTimer > 0:
			canJump = true
		if canJump == false && airJumpedCount < AIR_JUMP_COUNT:
			canJump = true
			airJumpedCount += 1

		if canJump:
			coyoteTimeTimer = 0
			velocity.y = jump_hold_velocity
			#jumpHoldTimer = 0.0
			isHoldingJump = true
			jumpInputBuffer = 0

	# While holding: count up, do nothing (already at full velocity)
	if isHoldingJump:
		if Input.is_action_pressed("jump"):
			pass
			#jumpHoldTimer += delta
			#if jumpHoldTimer >= JUMP_HOLD_DELAY:
				#isHoldingJump = false
		else:
			#if velocity.y < 0:
				#velocity.y = 0
			if velocity.y < 0:
				velocity.y = max(velocity.y, jump_velocity)
			isHoldingJump = false


func updateSkin() :
	if velocity.x > 0 :
		skin.scale.x = 1
	elif velocity.x < 0 :
		skin.scale.x = -1
	
	if is_on_floor() :
		if abs(velocity.x) > 0.01 :
			skin.run()
		else :
			skin.idle()
	else :
		if abs(velocity.y) < 0 :
			skin.jump()
		else :
			skin.fall()

var jump_velocity: float :
	get: return -sqrt(2 * PLAYER_GRAVITY * JUMP_HEIGHT)

var jump_hold_velocity: float :
	get: return -sqrt(2 * PLAYER_GRAVITY * JUMP_HOLD_HEIGHT)
