extends CanvasLayer

# UI Elements
@onready var health_bar: ProgressBar = $MarginContainer/VBoxContainer/HealthBar
@onready var health_label: Label = $MarginContainer/VBoxContainer/HealthBar/Label

var player: CharacterBody2D = null

func _ready():
	# Find player
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")

func _process(_delta):
	if player:
		update_health()

func update_health():
	if health_bar and player:
		health_bar.max_value = player.max_health
		health_bar.value = player.current_health
		
		if health_label:
			health_label.text = "%d / %d" % [player.current_health, player.max_health]
