extends Area2D

# Door/Portal that transitions to another scene

@export_file("*.tscn") var target_scene: String = "res://scenes/levels/boss_arena.tscn"
@export var door_label: String = "Boss Arena"

@onready var label: Label = $Label

var player_nearby: bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	if label:
		label.text = "Presiona E\n" + door_label

func _process(_delta):
	if player_nearby and Input.is_action_just_pressed("ui_interact"):
		enter_door()

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_nearby = true
		if label:
			label.visible = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_nearby = false
		if label:
			label.visible = false

func enter_door():
	if target_scene and target_scene != "":
		get_tree().change_scene_to_file(target_scene)
