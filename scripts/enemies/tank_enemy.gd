extends CharacterBody2D

# Enemy type: Tank - Slow but extremely tough
# High HP, slow movement, powerful charge attack

# Enemy Stats
@export var max_health: int = 120
@export var current_health: int = 120
@export var walk_speed: float = 50.0
@export var charge_speed: float = 250.0
@export var detection_range: float = 200.0
@export var charge_range: float = 150.0
@export var attack_damage: int = 25

# State
enum State { IDLE, PATROL, CHASE, CHARGE_PREP, CHARGING, ATTACK, HURT, DEAD }
var current_state: State = State.PATROL

# Movement
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var patrol_direction: int = 1
var patrol_start_position: Vector2
var facing_right: bool = true

# Charge attack
var charge_direction: Vector2 = Vector2.ZERO
var charge_duration: float = 1.5
var charge_timer: float = 0.0
var charge_prep_time: float = 0.8

# Combat
var attack_cooldown: float = 2.5
var attack_timer: float = 0.0
var player: CharacterBody2D = null

# Knockback
var knockback_velocity: Vector2 = Vector2.ZERO
var knockback_resistance: float = 0.5  # Tanks resist knockback

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_area: Area2D = $DetectionArea
@onready var attack_area: Area2D = $AttackArea

func _ready():
	patrol_start_position = global_position
	add_to_group("enemies")
	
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
	
	# Apply knockback (with resistance)
	if knockback_velocity.length() > 0:
		velocity.x = knockback_velocity.x
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO,knockback_resistance * 10)
	else:
		# Update attack timer
		if attack_timer > 0:
			attack_timer -= delta
		
		# State machine
		match current_state:
			State.PATROL:
				patrol(delta)
			State.CHASE:
				chase_player(delta)
			State.CHARGE_PREP:
				prepare_charge(delta)
			State.CHARGING:
				execute_charge(delta)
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
	
	velocity.x = patrol_direction * walk_speed * 0.5

func chase_player(delta):
	if player:
		var direction = sign(player.global_position.x - global_position.x)
		velocity.x = direction * walk_speed
		flip_sprite(direction > 0)
		
		# Check if close enough to charge
		var distance = global_position.distance_to(player.global_position)
		if distance < charge_range and attack_timer <= 0:
			current_state = State.CHARGE_PREP

func prepare_charge(delta):
	velocity.x = 0
	charge_prep_time -= delta
	
	if charge_prep_time <= 0:
		# Calculate charge direction
		if player:
			charge_direction = (player.global_position - global_position).normalized()
			flip_sprite(charge_direction.x > 0)
		current_state = State.CHARGING
		charge_timer = charge_duration
		charge_prep_time = 0.8  # Reset for next time

func execute_charge(delta):
	# Charge in direction at high speed
	velocity.x = charge_direction.x * charge_speed
	
	charge_timer -= delta
	if charge_timer <= 0 or is_on_wall():
		current_state = State.CHASE
		attack_timer = attack_cooldown

func attack_player(delta):
	velocity.x = 0
	
	if attack_timer <= 0:
		attack_timer = attack_cooldown
		perform_attack()
	
	if player and global_position.distance_to(player.global_position) > 60:
		current_state = State.CHASE

func perform_attack():
	if animation_player and animation_player.has_animation("attack"):
		animation_player.play("attack")
	
	# Damage player if in range
	if player and global_position.distance_to(player.global_position) < 60:
		if player.has_method("take_damage"):
			player.take_damage(attack_damage)

func update_animation():
	if current_state == State.DEAD or not animation_player:
		return
	
	match current_state:
		State.CHARGING:
			if animation_player.has_animation("charge"):
				if animation_player.current_animation != "charge":
					animation_player.play("charge")
		State.CHARGE_PREP:
			if animation_player.has_animation("charge_prep"):
				if animation_player.current_animation != "charge_prep":
					animation_player.play("charge_prep")
		_:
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
	
	# Flash red or play hurt effect
	if sprite:
		sprite.modulate = Color(1, 0.5, 0.5)
		await get_tree().create_timer(0.1).timeout
		sprite.modulate = Color(1, 1, 1)
	
	if current_health <= 0:
		die()

func apply_knockback(knockback: Vector2):
	# Tanks resist knockback
	knockback_velocity = knockback * knockback_resistance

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
		current_state = State.PATROL

func _on_attack_area_entered(body):
	if body.is_in_group("player") and current_state != State.ATTACK:
		current_state = State.ATTACK
