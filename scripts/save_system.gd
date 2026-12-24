extends Node

const SAVE_PATH := "user://aetheria_save.cfg"

func save_game(player: Node, quest_started: bool, quest_completed: bool, kills: int) -> bool:
	var config := ConfigFile.new()
	config.set_value("player", "level", player.level)
	config.set_value("player", "experience", player.experience)
	config.set_value("player", "gold", player.gold)
	config.set_value("player", "hp", player.hp)
	config.set_value("player", "player_class", player.current_class)
	config.set_value("player", "x", player.global_position.x)
	config.set_value("player", "y", player.global_position.y)
	config.set_value("player", "z", player.global_position.z)
	config.set_value("quest", "started", quest_started)
	config.set_value("quest", "completed", quest_completed)
	config.set_value("quest", "kills", kills)
	return config.save(SAVE_PATH) == OK

func load_game(player: Node) -> Dictionary:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return {"found": false}
	player.level = int(config.get_value("player", "level", 1))
	player.max_hp = 100.0 + float(maxi(0, player.level - 1)) * 10.0
	player.experience = int(config.get_value("player", "experience", 0))
	player.gold = int(config.get_value("player", "gold", 0))
	player.hp = clampf(float(config.get_value("player", "hp", 100.0)), 0.0, player.max_hp)
	player.global_position = Vector3(
		float(config.get_value("player", "x", 0.0)),
		float(config.get_value("player", "y", 0.1)),
		float(config.get_value("player", "z", 7.0))
	)
	return {
		"found": true,
		"player_class": str(config.get_value("player", "player_class", "SWORD")),
		"quest_started": bool(config.get_value("quest", "started", false)),
		"quest_completed": bool(config.get_value("quest", "completed", false)),
		"kills": int(config.get_value("quest", "kills", 0))
	}
