extends CharacterBody2D

# BOSS: Forest Guardian
# Multi-phase boss with 5 unique attack patterns

# Boss Stats
@export var max_health: int = 500
@export var current_health: int = 500

# Phase thresholds
const PHASE_2_THRESHOLD: int = 350
const PHASE_3_THRESHOLD: int = 150

# State
enum State { IDLE, PHASE_1, PHASE_2, PHASE_3, DEAD }
enum AttackPattern { GROUND_SLAM, CHARGE, SUMMON_MINIONS, PROJECTILE_SPRAY, BERSERK_RUSH }

var current_state: State = State.IDLE
var current_attack: AttackPattern = AttackPattern.GROUND_SLAM
var facing_right: bool = false

# Movement
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var move_speed: float = 120.0
var charge_speed: float = 300.0
var is_charging: bool = false

# Combat
var attack_timer: float = 0.0
var attack_cooldown: float = 3.0
var player: CharacterBody2D = null

# Phase-specific
var phase_2_minion_count: int = 0
var phase_3_berserk_count: int = 0

# Knockback resistance
var knockback_resistance: float = 0.8

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_area: Area2D = $DetectionArea
@onready var slam_area: Area2D = $SlamArea
@onready var projectile_scene = preload("res://scenes/enemies/projectile.tscn")
@onready var minion_scene = preload("res://scenes/enemies/basic_enemy.tscn")

# Boss Health Bar
signal health_changed(current: int, maximum: int)
signal phase_changed(phase: int)
signal boss_defeated

func _ready():
	add_to_group("boss")
	add_to_group("enemies")
	
	if detection_area:
		detection_area.body_entered.connect(_on_player_detected)
	
	emit_signal("health_changed", current_health, max_health)

func _physics_process(delta):
	if current_state == State.DEAD:
		return
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# boss AI
	update_phase()
	
	if attack_timer > 0:
		attack_timer -= delta
	
	# Find player if not found
	if not player:
		player = get_tree().get_first_node_in_group("player")
	
	# Execute phase-specific behavior
	match current_state:
		State.PHASE_1:
			phase_1_behavior(delta)
		State.PHASE_2:
			phase_2_behavior(delta)
		State.PHASE_3:
			phase_3_behavior(delta)
	
	move_and_slide()
	update_animation()

func update_phase():
	var old_state = current_state
	
	if current_health > PHASE_2_THRESHOLD:
		current_state = State.PHASE_1
	elif current_health > PHASE_3_THRESHOLD:
		current_state = State.PHASE_2
	else:
		current_state = State.PHASE_3
	
	# Phase transition
	if old_state != current_state and old_state != State.IDLE:
		on_phase_change()

func on_phase_change():
	print("Boss entering phase: ", current_state)
	emit_signal("phase_changed", current_state)
	
	# Visual effect or animation
	if sprite:
		sprite.modulate = Color(1.5, 1, 1)  # Red flash
		await get_tree().create_timer(0.3).timeout
		sprite.modulate = Color(1, 1, 1)
	
	# Heal slightly on phase change
	current_health = min(current_health + 50, max_health)
	emit_signal("health_changed", current_health, max_health)

# PHASE 1: Ground Slam & Charge
func phase_1_behavior(delta):
	if not player or attack_timer > 0:
		velocity.x = 0
		return
	
	# Choose attack
	if randf() < 0.6:
		perform_ground_slam()
	else:
		perform_charge()

# PHASE 2: Summons Minions + Projectiles
func phase_2_behavior(delta):
	if not player or attack_timer > 0:
		velocity.x = 0
		return
	
	var rand_attack = randf()
	if rand_attack < 0.3:
		perform_summon_minions()
	elif rand_attack < 0.7:
		perform_projectile_spray()
	else:
		perform_ground_slam()

# PHASE 3: Berserk Mode - Fast attacks
func phase_3_behavior(delta):
	if not player:
		velocity.x = 0
		return
	
	# Reduced cooldowns in phase 3
	if attack_timer > 0:
		return
	
	var rand = randf()
	if rand < 0.4:
		perform_berserk_rush()
	elif rand < 0.7:
		perform_projectile_spray()
	else:
		perform_ground_slam()

# ATTACK 1: Ground Slam (AOE damage)
func perform_ground_slam():
	attack_timer = attack_cooldown
	velocity.x = 0
	
	if animation_player and animation_player.has_animation("slam"):
		animation_player.play("slam")
	
	await get_tree().create_timer(0.8).timeout
	
	# Damage players in slam area
	if slam_area:
		for body in slam_area.get_overlapping_bodies():
			if body.is_in_group("player") and body.has_method("take_damage"):
				body.take_damage(30)
				# Knockback upward
				if body.has_method("apply_knockback"):
					body.velocity.y = -300

# ATTACK 2: Charge Attack
func perform_charge():
	attack_timer = attack_cooldown * 1.2
	is_charging = true
	
	if not player:
		return
	
	# Face player
	flip_sprite(player.global_position.x > global_position.x)
	
	var charge_direction = 1 if facing_right else -1
	
	if animation_player and animation_player.has_animation("charge"):
		animation_player.play("charge")
	
	# Charge for 1.5 seconds
	var charge_time = 1.5
	while charge_time > 0:
		velocity.x = charge_direction * charge_speed
		charge_time -= get_physics_process_delta_time()
		await get_tree().process_frame
		
		if is_on_wall():
			break
	
	velocity.x = 0
	is_charging = false

# ATTACK 3: Summon Minions
func perform_summon_minions():
	attack_timer = attack_cooldown * 2.0
	velocity.x = 0
	
	if animation_player and animation_player.has_animation("summon"):
		animation_player.play("summon")
	
	await get_tree().create_timer(1.0).timeout
	
	# Spawn 2-3 minions
	var minion_count = randi() % 2 + 2
	for i in range(minion_count):
		if minion_scene:
			var minion = minion_scene.instantiate()
			get_parent().add_child(minion)
			var offset = Vector2((i - 1) * 80, -50)
			minion.global_position = global_position + offset

# ATTACK 4: Projectile Spray (8 directions)
func perform_projectile_spray():
	attack_timer = attack_cooldown * 1.5
	velocity.x = 0
	
	if animation_player and animation_player.has_animation("spray"):
		animation_player.play("spray")
	
	await get_tree().create_timer(0.6).timeout
	
	# Shoot in 8 directions
	if projectile_scene:
		for i in range(8):
			var angle = (PI * 2 / 8) * i
			var direction = Vector2(cos(angle), sin(angle))
			
			var projectile = projectile_scene.instantiate()
			get_parent().add_child(projectile)
			projectile.global_position = global_position
			projectile.set_direction(direction, 180.0, 20)
			
			await get_tree().create_timer(0.05).timeout

# ATTACK 5: Berserk Rush (Phase 3 only)
func perform_berserk_rush():
	attack_timer = attack_cooldown * 0.5  # Faster cooldown!
	
	if not player:
		return
	
	# Quick dash toward player
	var direction = sign(player.global_position.x - global_position.x)
	flip_sprite(direction > 0)
	
	velocity.x = direction * charge_speed * 1.2
	
	if animation_player and animation_player.has_animation("berserk"):
		animation_player.play("berserk")
	
	await get_tree().create_timer(0.4).timeout
	velocity.x = 0

func update_animation():
	if current_state == State.DEAD:
		return
	# Animations handled in attack functions

func flip_sprite(right: bool):
	facing_right = right
	if sprite:
		sprite.flip_h = not right

func take_damage(damage: int):
	current_health = max(0, current_health - damage)
	emit_signal("health_changed", current_health, max_health)
	
	# Flash effect
	if sprite:
		sprite.modulate = Color(1.2, 0.8, 0.8)
		await get_tree().create_timer(0.1).timeout
		sprite.modulate = Color(1, 1, 1)
	
	if current_health <= 0:
		die()

func apply_knockback(knockback: Vector2):
	# Boss heavily resists knockback
	velocity += knockback * (1.0 - knockback_resistance)

func die():
	current_state = State.DEAD
	velocity = Vector2.ZERO
	set_physics_process(false)
	
	if animation_player and animation_player.has_animation("death"):
		animation_player.play("death")
	
	emit_signal("boss_defeated")
	
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _on_player_detected(body):
	if body.is_in_group("player"):
		player = body
		if current_state == State.IDLE:
			current_state = State.PHASE_1
			print("Boss battle started!")
