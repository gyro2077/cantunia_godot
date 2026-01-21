extends CharacterBody2D

# Player Stats
@export var max_health: int = 100
@export var current_health: int = 100
@export var move_speed: float = 200.0
@export var jump_velocity: float = -400.0
@export var double_jump_velocity: float = -350.0

# Combat Stats
@export var light_attack_damage: int = 20
@export var heavy_attack_damage: int = 40
@export var air_attack_damage: int = 25

# Movement flags
var can_double_jump: bool = false
var has_double_jump: bool = false
var is_attacking: bool = false
var facing_right: bool = true

# Combat System
enum AttackType { LIGHT, HEAVY, AIR }
var current_attack_type: AttackType = AttackType.LIGHT
var attack_cooldown: float = 0.4
var heavy_attack_cooldown: float = 0.8
var attack_timer: float = 0.0

# Combo System
var combo_count: int = 0
var combo_timer: float = 0.0
var max_combo: int = 3
var combo_window: float = 0.8

# Air Attack
var can_air_attack: bool = true
var air_attack_used: bool = false

# Attack Buffering
var attack_buffer: float = 0.0
var attack_buffer_time: float = 0.2

# Knockback
var knockback_force: float = 200.0

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var attack_area: Area2D = $AttackArea

# Get the gravity from the project settings
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready():
	attack_area.body_entered.connect(_on_attack_hit)
	add_to_group("player")

func _physics_process(delta):
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		can_double_jump = false
		air_attack_used = false
	
	# Handle timers
	if attack_timer > 0:
		attack_timer -= delta
	
	if combo_timer > 0:
		combo_timer -= delta
	else:
		combo_count = 0
	
	if attack_buffer > 0:
		attack_buffer -= delta
	
	# Handle jump
	if Input.is_action_just_pressed("ui_accept") and not is_attacking:
		if is_on_floor():
			velocity.y = jump_velocity
			can_double_jump = has_double_jump
		elif can_double_jump:
			velocity.y = double_jump_velocity
			can_double_jump = false
	
	# Handle attack input - supports combos and air attacks
	if Input.is_action_just_pressed("ui_attack"):
		# Air attack
		if not is_on_floor() and not air_attack_used and can_air_attack:
			perform_air_attack()
		# Ground attack
		elif attack_timer <= 0 and is_on_floor():
			# Check for heavy attack (hold)
			if Input.is_action_pressed("ui_heavy_attack"):
				perform_heavy_attack()
			else:
				perform_light_attack()
		# Buffer attack if in cooldown
		elif is_on_floor():
			attack_buffer = attack_buffer_time
	
	# Process buffered attack
	if attack_buffer > 0 and attack_timer <= 0 and is_on_floor() and not is_attacking:
		perform_light_attack()
		attack_buffer = 0
	
	# Get horizontal input
	var direction = Input.get_axis("ui_left", "ui_right")
	
	# Apply movement (only if not attacking)
	if direction != 0 and not is_attacking:
		velocity.x = direction * move_speed
		
		# Flip sprite based on direction
		if direction > 0 and not facing_right:
			flip_sprite(true)
		elif direction < 0 and facing_right:
			flip_sprite(false)
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
	
	move_and_slide()
	update_animation()

func update_animation():
	if is_attacking:
		return
	
	if not is_on_floor():
		if velocity.y < 0:
			play_animation("jump")
		else:
			play_animation("fall")
	elif abs(velocity.x) > 10:
		play_animation("run")
	else:
		play_animation("idle")

func play_animation(anim_name: String):
	if animation_player and animation_player.has_animation(anim_name):
		if animation_player.current_animation != anim_name:
			animation_player.play(anim_name)

func flip_sprite(right: bool):
	facing_right = right
	sprite.flip_h = not right
	# Flip attack area too
	attack_area.scale.x = 1 if right else -1

# Light Attack (Combo System)
func perform_light_attack():
	is_attacking = true
	attack_timer = attack_cooldown
	current_attack_type = AttackType.LIGHT
	
	# Increment combo
	combo_count = min(combo_count + 1, max_combo)
	combo_timer = combo_window
	
	play_animation("attack")
	attack_area.monitoring = true
	
	# Attack duration varies with combo
	var duration = 0.25 + (combo_count * 0.05)
	await get_tree().create_timer(duration).timeout
	
	attack_area.monitoring = false
	is_attacking = false

# Heavy Attack
func perform_heavy_attack():
	is_attacking = true
	attack_timer = heavy_attack_cooldown
	current_attack_type = AttackType.HEAVY
	combo_count = 0  # Reset combo
	
	play_animation("heavy_attack")
	attack_area.monitoring = true
	
	# Longer wind-up and duration
	await get_tree().create_timer(0.5).timeout
	
	attack_area.monitoring = false
	is_attacking = false

# Air Attack
func perform_air_attack():
	is_attacking = true
	air_attack_used = true
	current_attack_type = AttackType.AIR
	
	play_animation("air_attack")
	attack_area.monitoring = true
	
	# Slight downward boost on air attack
	velocity.y = 100
	
	await get_tree().create_timer(0.3).timeout
	
	attack_area.monitoring = false
	is_attacking = false

func _on_attack_hit(body):
	if body.is_in_group("enemies"):
		if body.has_method("take_damage"):
			# Calculate damage based on attack type
			var damage = light_attack_damage
			match current_attack_type:
				AttackType.LIGHT:
					damage = light_attack_damage * combo_count
				AttackType.HEAVY:
					damage = heavy_attack_damage
				AttackType.AIR:
					damage = air_attack_damage
			
			body.take_damage(damage)
			
			# Apply knockback
			if body.has_method("apply_knockback"):
				var knockback_dir = 1 if facing_right else -1
				var knockback_strength = knockback_force
				if current_attack_type == AttackType.HEAVY:
					knockback_strength *= 1.5
				body.apply_knockback(Vector2(knockback_dir * knockback_strength, -100))
			
			# Spawn hit effect
			spawn_hit_effect(body.global_position)

func take_damage(damage: int):
	current_health -= damage
	play_animation("hurt")
	
	if current_health <= 0:
		die()
	else:
		# Brief invulnerability after taking damage
		await get_tree().create_timer(0.1).timeout

func die():
	set_physics_process(false)
	play_animation("death")
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()

func heal(amount: int):
	current_health = min(current_health + amount, max_health)

func unlock_double_jump():
	has_double_jump = true
	print("Double Jump Unlocked!")

# Spawn hit effect at position (will add particle later)
func spawn_hit_effect(position: Vector2):
	# TODO: Instantiate hit particle scene when created
	print("Hit at: ", position)
