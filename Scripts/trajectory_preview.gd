# TrajectoryPreview.gd
extends Node2D

const GRAVITY        := 980.0
const STEPS          := 60     # simulation steps — raise for longer arcs
const STEP_DELTA     := 0.05   # seconds per step (total: 3s lookahead)
const FIREBALL_RADIUS := 6.0   # must match your fireball CollisionShape

@onready var line      : Line2D   = $Line2D
@onready var hit_marker: Sprite2D = $HitMarker  # small X or crosshair sprite

# The PhysicsBody2D we borrow for collision queries (invisible, never added to tree)
var _query_body: RID

func _ready() -> void:
	# Create a temporary physics body just for raycasting/motion tests
	_query_body = PhysicsServer2D.body_create()
	PhysicsServer2D.body_set_mode(_query_body, PhysicsServer2D.BODY_MODE_KINEMATIC)
	PhysicsServer2D.body_set_space(_query_body, get_world_2d().space)
	
	var shape := CircleShape2D.new()
	shape.radius = FIREBALL_RADIUS
	var shape_rid := shape.get_rid()
	PhysicsServer2D.body_add_shape(_query_body, shape_rid)

func _exit_tree() -> void:
	PhysicsServer2D.free_rid(_query_body)

## Call this every frame while aiming.
func preview(start: Vector2, initial_velocity: Vector2) -> void:
	var points  : PackedVector2Array = []
	var pos     := start
	var vel     := initial_velocity
	var hit_pos : Vector2 = Vector2.ZERO
	var hit     := false

	for i in STEPS:
		vel.y += GRAVITY * STEP_DELTA
		var motion := vel * STEP_DELTA

		var transform := Transform2D(0.0, pos)
		PhysicsServer2D.body_set_state(
			_query_body,
			PhysicsServer2D.BODY_STATE_TRANSFORM,
			transform
		)

		var params := PhysicsTestMotionParameters2D.new()
		params.from   = transform
		params.motion = motion
		params.exclude_bodies = [get_owner().get_rid()]

		var result   := PhysicsTestMotionResult2D.new()
		var collided := PhysicsServer2D.body_test_motion(_query_body, params, result)

		if collided:
			# ↓ convert global → local before storing
			points.append(to_local(result.get_collision_point()))
			hit_pos = result.get_collision_point()
			hit = true
			break

		pos += motion
		# ↓ convert global → local before storing
		points.append(to_local(pos))

	line.points         = points
	hit_marker.visible  = hit
	# ↓ hit marker is a child so it also needs local space
	hit_marker.position = to_local(hit_pos) if hit else Vector2.ZERO
