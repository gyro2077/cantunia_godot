extends Node

# Global game state
var player_abilities = {
	"double_jump": false,
	"dash": false,
	"wall_jump": false
}

var current_checkpoint: Vector2 = Vector2.ZERO
var player_max_health: int = 100
var player_current_health: int = 100

func save_checkpoint(position: Vector2):
	current_checkpoint = position
	print("Checkpoint saved at: ", position)

func load_checkpoint():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.global_position = current_checkpoint
		player.current_health = player_max_health

func unlock_ability(ability_name: String):
	if ability_name in player_abilities:
		player_abilities[ability_name] = true
		print("Ability unlocked: ", ability_name)

func has_ability(ability_name: String) -> bool:
	return player_abilities.get(ability_name, false)
