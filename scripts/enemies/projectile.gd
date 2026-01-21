extends Area2D

# Projectile fired by enemies

var direction: Vector2 = Vector2.RIGHT
var speed: float = 200.0
var damage: int = 10
var lifetime: float = 5.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	body_entered.connect(_on_body_entered)
	
	# Auto-destroy after lifetime
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta):
	position += direction * speed * delta
	
	# Rotate sprite to face direction
	if sprite:
		rotation = direction.angle()

func set_direction(dir: Vector2, spd: float, dmg: int):
	direction = dir.normalized()
	speed = spd
	damage = dmg

func _on_body_entered(body):
	# Check if hit player
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()
	# Check if hit wall/platform
	elif body is StaticBody2D or body is TileMap:
		queue_free()
