class_name PlayerSkin extends Node2D

@onready var animatedSprite : AnimatedSprite2D = %CharacterAnimations

func _ready() -> void:
	animatedSprite.play("idle")

func doubleJump():
	animatedSprite.play("doubleJump")
	
func fall():
	animatedSprite.play("fall")

func hit():
	animatedSprite.play("hit")

func idle():
	animatedSprite.play("idle")
	
func jump():
	animatedSprite.play("jump")

func run():
	animatedSprite.play("run")

func wallJump():
	animatedSprite.play("wallJump")
