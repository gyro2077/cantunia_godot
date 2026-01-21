extends CharacterBody2D

# Enemy Stats
@export var max_health: int = 50
@export var current_health: int = 50
@export var move_speed: float = 80.0
@export var detection_range: float = 200.0
@export var attack_range: float = 40.0
@export var attack_damage: int = 10
@export var patrol_distance: float = 150.0

# State
enum State { IDLE, PATROL, CHASE, ATTACK, HURT, DEAD }
var current_state: State = State.PATROL

# Movement
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var patrol_direction: int = 1
var patrol_start_position: Vector2
var facing_right: bool = true

# Combat
var attack_cooldown: float = 1.5
var attack_timer: float = 0.0
var player: CharacterBody2D = null

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_area: Area2D = $DetectionArea
@onready var attack_area: Area2D = $AttackArea

func _ready():
	patrol_start_position = global_position
	add_to_group("enemies")
	
	# Connect signals
	if detection_area:
		detection_area.body_entered.connect(_on_detection_body_entered)
		detection_area.body_exited.connect(_on_detection_body_exited)
	
	if attack_area:
		attack_area.body_entered.connect(_on_attack_area_entered)

func _physics_process(delta):
	if current_state == State.DEAD:
		return
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Update attack timer
	if attack_timer > 0:
		attack_timer -= delta
	
	# State machine
	match current_state:
		State.PATROL:
			patrol(delta)
		State.CHASE:
			chase_player(delta)
		State.ATTACK:
			attack_player(delta)
		State.IDLE:
			velocity.x = 0
	
	move_and_slide()
	update_animation()

func patrol(delta):
	# Simple patrol between two points
	var distance_from_start = abs(global_position.x - patrol_start_position.x)
	
	if distance_from_start > patrol_distance:
		patrol_direction *= -1
		flip_sprite(patrol_direction > 0)
	
	velocity.x = patrol_direction * move_speed * 0.5

func chase_player(delta):
	if player:
		var direction = sign(player.global_position.x - global_position.x)
		velocity.x = direction * move_speed
		flip_sprite(direction > 0)
		
		# Check if in attack range
		if global_position.distance_to(player.global_position) < attack_range:
			current_state = State.ATTACK

func attack_player(delta):
	velocity.x = 0
	
	if attack_timer <= 0:
		attack_timer = attack_cooldown
		perform_attack()
	
	# Check if player moved away
	if player and global_position.distance_to(player.global_position) > attack_range:
		current_state = State.CHASE

func perform_attack():
	if animation_player:
		animation_player.play("attack")
	
	# Damage player
	if player and global_position.distance_to(player.global_position) < attack_range:
		if player.has_method("take_damage"):
			player.take_damage(attack_damage)

func update_animation():
	if current_state == State.DEAD or not animation_player:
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
	
	if current_health <= 0:
		die()
	else:
		# Flash or shake effect
		if animation_player and animation_player.has_animation("hurt"):
			animation_player.play("hurt")
		await get_tree().create_timer(0.3).timeout
		current_state = State.PATROL if player == null else State.CHASE

func die():
	current_state = State.DEAD
	velocity = Vector2.ZERO
	set_physics_process(false)
	
	if animation_player and animation_player.has_animation("death"):
		animation_player.play("death")
	
	# Remove after death animation
	await get_tree().create_timer(1.0).timeout
	queue_free()

func _on_detection_body_entered(body):
	if body.is_in_group("player"):
		player = body
		current_state = State.CHASE

func _on_detection_body_exited(body):
	if body.is_in_group("player"):
		player = null
		current_state = State.PATROL

func _on_attack_area_entered(body):
	if body.is_in_group("player") and current_state != State.ATTACK:
		current_state = State.ATTACK
