extends Camera2D

# Camera settings
@export var follow_smoothing: float = 5.0
@export var look_ahead_distance: float = 100.0
@export var vertical_offset: float = -50.0

var target: Node2D = null

func _ready():
	# Find player
	await get_tree().process_frame
	target = get_tree().get_first_node_in_group("player")
	
	if target:
		global_position = target.global_position

func _process(delta):
	if target:
		# Calculate target position with look-ahead
		var target_pos = target.global_position
		
		# Add vertical offset
		target_pos.y += vertical_offset
		
		# Smooth follow
		global_position = global_position.lerp(target_pos, follow_smoothing * delta)
