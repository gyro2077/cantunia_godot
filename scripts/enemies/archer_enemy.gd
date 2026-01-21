extends CharacterBody2D

# Enemy type: Archer - Keeps distance and shoots arrows
# Medium HP, retreats when player gets close

# Enemy Stats
@export var max_health: int = 40
@export var current_health: int = 40
@export var move_speed: float = 90.0
@export var detection_range: float = 250.0
@export var min_distance: float = 120.0  # Retreat if player closer than this
@export var max_distance: float = 180.0  # Optimal shooting distance
@export var attack_damage: int = 12
@export var arrow_speed: float = 250.0

# State
enum State { IDLE, PATROL, POSITION, RETREAT, ATTACK, HURT, DEAD }
var current_state: State = State.PATROL

# Movement
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var patrol_direction: int = 1
var patrol_start_position: Vector2
var facing_right: bool = true

# Combat
var attack_cooldown: float = 1.8
var attack_timer: float = 0.0
var player: CharacterBody2D = null

# Knockback
var knockback_velocity: Vector2 = Vector2.ZERO

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_area: Area2D = $DetectionArea
@onready var projectile_scene = preload("res://scenes/enemies/projectile.tscn")

func _ready():
	patrol_start_position = global_position
	add_to_group("enemies")
	
	if detection_area:
		detection_area.body_entered.connect(_on_detection_body_entered)
		detection_area.body_exited.connect(_on_detection_body_exited)

func _physics_process(delta):
	if current_state == State.DEAD:
		return
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Apply knockback
	if knockback_velocity.length() > 0:
		velocity.x = knockback_velocity.x
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, 10)
	else:
		# Update attack timer
		if attack_timer > 0:
			attack_timer -= delta
		
		# State machine
		match current_state:
			State.PATROL:
				patrol(delta)
			State.POSITION:
				maintain_distance(delta)
			State.RETREAT:
				retreat_from_player(delta)
			State.ATTACK:
				attack_player(delta)
			State.IDLE:
				velocity.x = 0
	
	move_and_slide()
	update_animation()

func patrol(delta):
	var distance_from_start = abs(global_position.x - patrol_start_position.x)
	
	if distance_from_start > 100:
		patrol_direction *= -1
		flip_sprite(patrol_direction > 0)
	
	velocity.x = patrol_direction * move_speed * 0.4

func maintain_distance(delta):
	if not player:
		current_state = State.PATROL
		return
	
	var distance = global_position.distance_to(player.global_position)
	
	# Too close - retreat
	if distance < min_distance:
		current_state = State.RETREAT
	# In optimal range - attack
	elif distance <= max_distance and attack_timer <= 0:
		current_state = State.ATTACK
	# Too far - move closer
	elif distance > max_distance:
		var direction = sign(player.global_position.x - global_position.x)
		velocity.x = direction * move_speed * 0.6
		flip_sprite(direction > 0)
	else:
		velocity.x = 0

func retreat_from_player(delta):
	if not player:
		current_state = State.PATROL
		return
	
	# Move away from player
	var direction = sign(global_position.x - player.global_position.x)
	velocity.x = direction * move_speed
	flip_sprite(direction < 0)
	
	# When far enough, go back to positioning
	var distance = global_position.distance_to(player.global_position)
	if distance >= min_distance + 20:
		current_state = State.POSITION

func attack_player(delta):
	velocity.x = 0
	
	if attack_timer <= 0 and player:
		attack_timer = attack_cooldown
		shoot_arrow()
		current_state = State.POSITION

func shoot_arrow():
	if not projectile_scene or not player:
		return
	
	var arrow = projectile_scene.instantiate()
	get_parent().add_child(arrow)
	arrow.global_position = global_position
	
	# Aim at player with arc
	var direction = (player.global_position - global_position).normalized()
	arrow.set_direction(direction, arrow_speed, attack_damage)
	
	if animation_player and animation_player.has_animation("attack"):
		animation_player.play("attack")

func update_animation():
	if current_state == State.DEAD or not animation_player:
		return
	
	if current_state == State.ATTACK:
		# Animation handled in shoot_arrow
		return
	
	if abs(velocity.x) > 10:
		if animation_player.has_animation("walk"):
			if animation_player.current_animation != "walk":
				animation_player.play("walk")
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
	
	# Flash effect
	if sprite:
		sprite.modulate = Color(1, 0.5, 0.5)
		await get_tree().create_timer(0.1).timeout
		sprite.modulate = Color(1, 1, 1)
	
	if current_health <= 0:
		die()
	else:
		await get_tree().create_timer(0.2).timeout
		# Retreat after taking damage
		current_state = State.RETREAT if player != null else State.PATROL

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
		current_state = State.POSITION

func _on_detection_body_exited(body):
	if body.is_in_group("player"):
		player = null
		current_state = State.PATROL
