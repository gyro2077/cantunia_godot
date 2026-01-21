extends CanvasLayer

# Boss Health Bar UI - Displays at top of screen during boss battle

@onready var health_bar: ProgressBar = $MarginContainer/VBoxContainer/HealthBar
@onready var boss_name: Label = $MarginContainer/VBoxContainer/BossName
@onready var phase_label: Label = $MarginContainer/VBoxContainer/PhaseLabel

var boss: CharacterBody2D = null
var is_visible: bool = false

func _ready():
	hide()
	# Find boss in scene
	await get_tree().process_frame
	boss = get_tree().get_first_node_in_group("boss")
	
	if boss:
		# Connect to boss signals
		if boss.has_signal("health_changed"):
			boss.health_changed.connect(_on_boss_health_changed)
		if boss.has_signal("phase_changed"):
			boss.phase_changed.connect(_on_boss_phase_changed)
		if boss.has_signal("boss_defeated"):
			boss.boss_defeated.connect(_on_boss_defeated)

func show_boss_bar(boss_name_text: String = "Forest Guardian"):
	if boss_name:
		boss_name.text = boss_name_text
	is_visible = true
	show()

func _on_boss_health_changed(current: int, maximum: int):
	if health_bar:
		health_bar.max_value = maximum
		health_bar.value = current
		
		# Color based on health percentage
		var percent = float(current) / float(maximum)
		if percent > 0.6:
			health_bar.modulate = Color(0.2, 1, 0.2)  # Green
		elif percent > 0.3:
			health_bar.modulate = Color(1, 0.8, 0)  # Yellow
		else:
			health_bar.modulate = Color(1, 0.2, 0.2)  # Red

func _on_boss_phase_changed(phase: int):
	if phase_label:
		match phase:
			1:
				phase_label.text = "Phase 1"
				phase_label.modulate = Color(1, 1, 1)
			2:
				phase_label.text = "Phase 2"
				phase_label.modulate = Color(1, 0.7, 0)
			3:
				phase_label.text = "FINAL PHASE!"
				phase_label.modulate = Color(1, 0, 0)

func _on_boss_defeated():
	# Fade out
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	await tween.finished
	hide()
