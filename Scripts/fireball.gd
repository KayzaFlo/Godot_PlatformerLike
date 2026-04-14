# Fireball.gd
extends CharacterBody2D

const GRAVITY := 980.0
var damage := 10

func launch(initial_velocity: Vector2) -> void:
	velocity = initial_velocity

func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	
	var collision := move_and_collide(velocity * delta)
	if collision:
		_on_hit(collision)

func _on_hit(collision: KinematicCollision2D) -> void:
	# TODO: apply damage, spawn explosion VFX, etc.
	queue_free()
