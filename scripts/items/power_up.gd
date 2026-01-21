extends Area2D

# Power-up types
enum PowerUpType { DOUBLE_JUMP, HEALTH, DASH, WALL_JUMP }

@export var power_up_type: PowerUpType = PowerUpType.DOUBLE_JUMP
@export var health_restore: int = 30

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready():
	body_entered.connect(_on_body_entered)
	add_to_group("collectibles")
	
	# Play idle animation
	if animation_player and animation_player.has_animation("idle"):
		animation_player.play("idle")

func _on_body_entered(body):
	if body.is_in_group("player"):
		collect(body)

func collect(player):
	match power_up_type:
		PowerUpType.DOUBLE_JUMP:
			if player.has_method("unlock_double_jump"):
				player.unlock_double_jump()
		PowerUpType.HEALTH:
			if player.has_method("heal"):
				player.heal(health_restore)
		PowerUpType.DASH:
			print("Dash unlocked!")
		PowerUpType.WALL_JUMP:
			print("Wall Jump unlocked!")
	
	# Play collection effect
	if animation_player and animation_player.has_animation("collect"):
		animation_player.play("collect")
		await animation_player.animation_finished
	
	queue_free()
