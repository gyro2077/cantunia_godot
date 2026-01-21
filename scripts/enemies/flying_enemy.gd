extends CharacterBody2D

# Enemy type: Flying ranged attacker
# Hovers above player and shoots projectiles

# Enemy Stats
@export var max_health: int = 30
@export var current_health: int = 30
@export var move_speed: float = 100.0
@export var hover_height: float = 150.0
@export var detection_range: float = 250.0
@export var attack_range: float = 200.0
@export var attack_damage: int = 15
@export var projectile_speed: float = 200.0

# State
enum State { IDLE, HOVER, CHASE, ATTACK, HURT, DEAD }
var current_state: State = State.HOVER

# Movement
var hover_target: Vector2
var circle_angle: float = 0.0
var circle_radius: float = 120.0
var facing_right: bool = true

# Combat
var attack_cooldown: float = 2.0
var attack_timer: float = 0.0
var player: CharacterBody2D = null

# Knockback
var knockback_velocity: Vector2 = Vector2.ZERO
var knockback_friction: float = 10.0

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_area: Area2D = $DetectionArea
@onready var projectile_scene = preload("res://scenes/enemies/projectile.tscn")

func _ready():
	hover_target = global_position
	add_to_group("enemies")
	
	if detection_area:
		detection_area.body_entered.connect(_on_detection_body_entered)
		detection_area.body_exited.connect(_on_detection_body_exited)

func _physics_process(delta):
	if current_state == State.DEAD:
		return
	
	# Apply knockback
	if knockback_velocity.length() > 0:
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_friction)
	else:
		# Normal AI movement
		match current_state:
			State.HOVER:
				hover_around(delta)
			State.CHASE:
				chase_player(delta)
			State.ATTACK:
				attack_player(delta)
	
	# Update attack timer
	if attack_timer > 0:
		attack_timer -= delta
	
	move_and_slide()
	update_animation()

func hover_around(delta):
	# Circle around spawn point
	circle_angle += delta * 0.5
	var offset = Vector2(cos(circle_angle), sin(circle_angle)) * circle_radius
	hover_target = global_position + Vector2(offset.x, -hover_height)
	
	velocity = (hover_target - global_position).normalized() * move_speed * 0.5
	flip_sprite(velocity.x > 0)

func chase_player(delta):
	if player:
		# Stay above and behind  player
		var target_pos = player.global_position + Vector2(0, -hover_height)
		velocity = (target_pos - global_position).normalized() * move_speed
		flip_sprite(player.global_position.x > global_position.x)
		
		# Check if in attack range
		if global_position.distance_to(player.global_position) < attack_range:
			current_state = State.ATTACK

func attack_player(delta):
	velocity = Vector2.ZERO
	
	if attack_timer <= 0 and player:
		attack_timer = attack_cooldown
		shoot_projectile()
	
	# Return to chase if player moved away
	if not player or global_position.distance_to(player.global_position) > attack_range:
		current_state = State.CHASE

func shoot_projectile():
	if not projectile_scene or not player:
		return
	
	var projectile = projectile_scene.instantiate()
	get_parent().add_child(projectile)
	projectile.global_position = global_position
	
	# Aim at player
	var direction = (player.global_position - global_position).normalized()
	projectile.set_direction(direction, projectile_speed, attack_damage)
	
	if animation_player and animation_player.has_animation("attack"):
		animation_player.play("attack")

func update_animation():
	if current_state == State.DEAD or not animation_player:
		return
	
	if abs(velocity.x) > 10:
		if animation_player.has_animation("fly"):
			if animation_player.current_animation != "fly":
				animation_player.play("fly")
	else:
		if animation_player.has_animation("idle"):
			if animation_player.current_animation != "idle":
				animation_player.play("idle")

func flip_sprite(right: bool):
	facing_right = right
	if sprite:
		sprite.flip_h = not right

func take_damage(damage: int):
	current_health -= damage
	current_state = State.HURT
	
	if current_health <= 0:
		die()
	else:
		if animation_player and animation_player.has_animation("hurt"):
			animation_player.play("hurt")
		await get_tree().create_timer(0.3).timeout
		current_state = State.HOVER if player == null else State.CHASE

func apply_knockback(knockback: Vector2):
	knockback_velocity = knockback

func die():
	current_state = State.DEAD
	velocity = Vector2.ZERO
	set_physics_process(false)
	
	if animation_player and animation_player.has_animation("death"):
		animation_player.play("death")
	
	await get_tree().create_timer(1.0).timeout
	queue_free()

func _on_detection_body_entered(body):
	if body.is_in_group("player"):
		player = body
		current_state = State.CHASE

func _on_detection_body_exited(body):
	if body.is_in_group("player"):
		player = null
		current_state = State.HOVER
