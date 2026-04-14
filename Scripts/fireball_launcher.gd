# Player.gd  (partial — add to your existing player script)
extends Node2D

@export var fireball_scene: PackedScene  # ← assign in Inspector

const LAUNCH_SPEED  := 500.0

@onready var trajectory : Node2D   = $TrajectoryPreview
@onready var muzzle     : Marker2D = $Muzzle

var _aiming := false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("aim"):
		_aiming = true
	elif event.is_action_released("aim"):
		if _aiming:
			_launch()
		_aiming = false
		trajectory.visible = false

func _process(_delta: float) -> void:
	if not _aiming:
		return
	
	trajectory.visible = true
	var direction := (get_global_mouse_position() - muzzle.global_position).normalized()
	var initial_vel := direction * LAUNCH_SPEED
	trajectory.preview(muzzle.global_position, initial_vel)

func _launch() -> void:
	if not fireball_scene:
		print("FAIL: fireball_scene is null")
		return

	var fb := fireball_scene.instantiate()
	fb.global_position = muzzle.global_position
	get_tree().current_scene.add_child(fb)

	var direction   := (get_global_mouse_position() - muzzle.global_position).normalized()
	var initial_vel := direction * LAUNCH_SPEED

	fb.launch(initial_vel)
