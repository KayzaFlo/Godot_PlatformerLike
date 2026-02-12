class_name PlayerMovement2 extends CharacterBody2D

@export_group("Running")
@export var MAXSPEED = 200.0
@export var ACCELERATION = 200.0
@export var DECCELERATION = 200.0
@export var TURNACCELERATION = 400.0

@export_group("Jumping")
@export var JUMP_VELOCITY = -300.0
@export var JUMP_HEIGHT = 32.0
@export var COYOTE_TIME = 0.2
@export var AIR_JUMP_COUNT = 1
@export var JUMP_BUFFER = 0.1

var coyoteTimeTimer = COYOTE_TIME
var airJumpedCount = 0
var jumpInputBuffer = 0

@onready var skin : PlayerSkin = %CharacterSkin


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	running(delta)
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

func jumping(delta) :
	var canJump = false
	
	if is_on_floor():
		canJump = true
		airJumpedCount = 0
		coyoteTimeTimer = COYOTE_TIME
	else :
		coyoteTimeTimer -= delta
		
	jumpInputBuffer -= delta
	if Input.is_action_just_pressed("jump"):
		jumpInputBuffer = JUMP_BUFFER
	
	# Handle jump.
	if jumpInputBuffer > 0:
		if canJump == false && coyoteTimeTimer > 0 :
			canJump = true
		if canJump == false && airJumpedCount < AIR_JUMP_COUNT :
			canJump = true
			airJumpedCount += 1
			
		if canJump :
			coyoteTimeTimer = 0
			velocity.y = jump_velocity
			jumpInputBuffer = 0
		
	pass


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
	get: return -sqrt(2 * get_gravity().y * JUMP_HEIGHT)
