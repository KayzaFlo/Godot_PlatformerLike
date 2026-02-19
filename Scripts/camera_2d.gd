extends Camera2D

@export var TARGET_ZOOM = 1.0
@export var ZOOM_DAMPING = 0.0
@export var DAMPING_X = 0.0
@export var DAMPING_Y = 0.0
@export var LOOKAHEAD = 0.0
@export var IGNORE_JUMP = false
@export var OFFSET : Vector2 = Vector2.ZERO

@export var PLAYER : CharacterBody2D

var y_position_lock : float

func _ready() -> void:
	y_position_lock = PLAYER.position.y


func _physics_process (delta: float) -> void:
	if (ZOOM_DAMPING == 0.0) :
		zoom = TARGET_ZOOM * Vector2.ONE
	else :
		var lerp_weight = 1.0 / ZOOM_DAMPING
		zoom = zoom.lerp(TARGET_ZOOM * Vector2.ONE, lerp_weight)
		
	if (PLAYER.is_on_floor()) :
		y_position_lock = PLAYER.position.y
	if PLAYER.position.y > position.y + 20 :
		y_position_lock = PLAYER.position.y
	
	var lookahead = PLAYER.velocity * LOOKAHEAD
	lookahead.y = 0
	var playerpos = PLAYER.position
	playerpos.y = y_position_lock
	var target_look = playerpos + lookahead + OFFSET

	
	if (DAMPING_X == 0.0) :
		position.x = target_look.x
	else :
		var lerp_weight = 1.0 / DAMPING_X
		position.x = lerp(position.x, target_look.x, lerp_weight)
		
	if (DAMPING_Y == 0.0) :
		position.y = target_look.y
	else :
		var lerp_weight = 1.0 / DAMPING_Y
		position.y = lerp(position.y, target_look.y, lerp_weight)
