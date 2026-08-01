class_name SaveManager
extends Node

## Save Manager - Handles game saving and loading

# Save directory
var save_dir: String = "user://saves/"

# Current save slot
@export var current_slot: int = 0

# Save data structure
var save_data: Dictionary = {}

# Signals
signal save_started(slot: int)
signal save_completed(slot: int, success: bool)
signal save_failed(slot: int, error: String)
signal load_started(slot: int)
signal load_completed(slot: int, success: bool)
signal load_failed(slot: int, error: String)
signal auto_save_started()
signal auto_save_completed(success: bool)


func _ready() -> void:
	# Create save directory if it doesn't exist
	if not DirAccess.dir_exists_absolute(save_dir):
		DirAccess.make_dir_recursive_absolute(save_dir)


## Save game to slot
func save_game(slot: int = -1) -> void:
	if slot == -1:
		slot = current_slot
	
	save_started.emit(slot)
	
	# Collect save data
	save_data = collect_save_data()
	
	# Add metadata
	save_data["metadata"] = {
		"slot": slot,
		"timestamp": Time.get_unix_time_from_system(),
		"version": "1.0",
		"game_version": "1.0.0"
	}
	
	# Save to file
	var file_path = get_save_path(slot)
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	
	if file == null:
		save_failed.emit(slot, "Failed to open save file")
		return
	
	# Write JSON
	file.store_string(JSON.stringify(save_data))
	file.close()
	
	save_completed.emit(slot, true)


## Load game from slot
func load_game(slot: int = -1) -> Dictionary:
	if slot == -1:
		slot = current_slot
	
	load_started.emit(slot)
	
	var file_path = get_save_path(slot)
	
	if not FileAccess.file_exists(file_path):
		load_failed.emit(slot, "Save file not found")
		return {}
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	
	if file == null:
		load_failed.emit(slot, "Failed to open save file")
		return {}
	
	# Read JSON
	var json = file.get_as_text()
	file.close()
	
	var parse_result = JSON.parse_string(json)
	
	if parse_result == null or not (parse_result is Dictionary):
		load_failed.emit(slot, "Invalid save file")
		return {}
	
	var data: Dictionary = parse_result
	
	# Apply loaded data
	apply_save_data(data)
	
	load_completed.emit(slot, true)
	return data


## Auto-save game
func auto_save() -> void:
	auto_save_started.emit()
	
	# Save to auto-save slot
	save_game(-2)  # Special slot for auto-save
	
	auto_save_completed.emit(true)


## Get save path for slot
func get_save_path(slot: int) -> String:
	if slot == -2:
		return save_dir + "auto_save.json"
	elif slot == -1:
		return save_dir + "quick_save.json"
	else:
		return save_dir + "save_%d.json" % slot


## Collect save data from game
func collect_save_data() -> Dictionary:
	var data: Dictionary = {}
	
	# Game state
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager != null:
		data["game"] = {
			"state": game_manager.current_state,
			"mode": game_manager.game_mode,
			"difficulty": game_manager.difficulty,
			"score": game_manager.score,
			"kills": game_manager.kills,
			"headshots": game_manager.headshots,
			"time_survived": game_manager.time_survived,
			"waves_survived": game_manager.waves_survived
		}
	
	# Round state
	var round_manager = get_node_or_null("/root/RoundManager")
	if round_manager != null:
		data["round"] = {
			"current_round": round_manager.current_round,
			"current_state": round_manager.current_state,
			"zombies_to_spawn": round_manager.zombies_to_spawn,
			"zombies_spawned": round_manager.zombies_spawned,
			"zombies_alive": round_manager.zombies_alive
		}
	
	# City state
	var city_generator = get_node_or_null("/root/CityGenerator")
	if city_generator != null:
		data["city"] = {
			"city_size": city_generator.city_size,
			"block_size": city_generator.block_size,
			"buildings": city_generator.buildings,
			"streets": city_generator.streets
		}
	
	# ECS state
	var ecs = get_node_or_null("/root/ECS")
	if ecs != null:
		data["ecs"] = {
			"entities": {}
		}
		
		# Save all entities
		var entities = ecs.entities
		for entity_id in entities:
			data["ecs"]["entities"][str(entity_id)] = ecs.save_entity(entity_id)
	
	# Player state
	if game_manager != null and game_manager.player_entity_id != -1:
		data["player"] = {
			"entity_id": game_manager.player_entity_id
		}
	
	# Audio state
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		data["audio"] = {
			"master_volume": audio_manager.master_volume,
			"music_volume": audio_manager.music_volume,
			"sfx_volume": audio_manager.sfx_volume,
			"current_music": audio_manager.current_music
		}
	
	# Achievements
	var achievement_manager = get_node_or_null("/root/AchievementManager")
	if achievement_manager != null:
		data["achievements"] = achievement_manager.get_save_data()
	
	# Leaderboards
	var leaderboard_manager = get_node_or_null("/root/LeaderboardManager")
	if leaderboard_manager != null:
		data["leaderboards"] = leaderboard_manager.get_save_data()
	
	return data


## Apply save data to game
func apply_save_data(data: Dictionary) -> void:
	# Game state
	if data.has("game"):
		var game_manager = get_node_or_null("/root/GameManager")
		if game_manager != null:
			game_manager.score = data["game"].get("score", 0)
			game_manager.kills = data["game"].get("kills", 0)
			game_manager.headshots = data["game"].get("headshots", 0)
			game_manager.time_survived = data["game"].get("time_survived", 0.0)
			game_manager.waves_survived = data["game"].get("waves_survived", 0)
			game_manager.game_mode = data["game"].get("mode", GameManager.GameMode.SURVIVAL)
			game_manager.difficulty = data["game"].get("difficulty", GameManager.Difficulty.NORMAL)
	
	# Round state
	if data.has("round"):
		var round_manager = get_node_or_null("/root/RoundManager")
		if round_manager != null:
			round_manager.current_round = data["round"].get("current_round", 0)
			round_manager.current_state = data["round"].get("current_state", RoundManager.RoundState.WAITING)
			round_manager.zombies_to_spawn = data["round"].get("zombies_to_spawn", 0)
			round_manager.zombies_spawned = data["round"].get("zombies_spawned", 0)
			round_manager.zombies_alive = data["round"].get("zombies_alive", 0)
	
	# City state
	if data.has("city"):
		var city_generator = get_node_or_null("/root/CityGenerator")
		if city_generator != null:
			city_generator.city_size = data["city"].get("city_size", Vector2(1000, 1000))
			city_generator.block_size = data["city"].get("block_size", Vector2(100, 100))
			city_generator.buildings = data["city"].get("buildings", [])
			city_generator.streets = data["city"].get("streets", [])
			# Regenerate city from saved data
			city_generator.clear_city()
			city_generator.generate_from_data(data["city"])
	
	# ECS state
	if data.has("ecs"):
		var ecs = get_node_or_null("/root/ECS")
		if ecs != null:
			# Clear existing entities
			ecs.clear()
			
			# Load saved entities
			for entity_id_str in data["ecs"]["entities"]:
				var entity_data = data["ecs"]["entities"][entity_id_str]
				ecs.load_entity(entity_data)
	
	# Player state
	if data.has("player"):
		var game_manager = get_node_or_null("/root/GameManager")
		if game_manager != null:
			game_manager.player_entity_id = data["player"].get("entity_id", -1)
	
	# Audio state
	if data.has("audio"):
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager != null:
			audio_manager.master_volume = data["audio"].get("master_volume", 1.0)
			audio_manager.music_volume = data["audio"].get("music_volume", 1.0)
			audio_manager.sfx_volume = data["audio"].get("sfx_volume", 1.0)
			if data["audio"].has("current_music"):
				audio_manager.play_music(data["audio"]["current_music"])
	
	# Achievements
	if data.has("achievements"):
		var achievement_manager = get_node_or_null("/root/AchievementManager")
		if achievement_manager != null:
			achievement_manager.load_data(data["achievements"])
	
	# Leaderboards
	if data.has("leaderboards"):
		var leaderboard_manager = get_node_or_null("/root/LeaderboardManager")
		if leaderboard_manager != null:
			leaderboard_manager.load_data(data["leaderboards"])


## Delete save from slot
func delete_save(slot: int = -1) -> bool:
	if slot == -1:
		slot = current_slot
	
	var file_path = get_save_path(slot)
	
	if FileAccess.file_exists(file_path):
		return DirAccess.remove_absolute(file_path) == OK
	
	return false


## Check if save exists
func save_exists(slot: int = -1) -> bool:
	if slot == -1:
		slot = current_slot
	
	return FileAccess.file_exists(get_save_path(slot))


## Get save metadata
func get_save_metadata(slot: int = -1) -> Dictionary:
	if slot == -1:
		slot = current_slot
	
	var file_path = get_save_path(slot)
	
	if not FileAccess.file_exists(file_path):
		return {}
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json = file.get_as_text()
	file.close()
	
	var parse_result = JSON.parse_string(json)
	
	if parse_result != null and parse_result is Dictionary and parse_result.has("metadata"):
		return parse_result["metadata"]
	
	return {}


## List all saves
func list_saves() -> Array:
	var saves: Array = []
	var dir = DirAccess.open(save_dir)
	
	if dir != null:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.get_extension() == "json":
				var metadata = get_save_metadata_from_file(save_dir + file_name)
				if metadata.size() > 0:
					saves.append({
						"file": file_name,
						"slot": metadata.get("slot", -1),
						"timestamp": metadata.get("timestamp", 0),
						"version": metadata.get("version", "1.0")
					})
			file_name = dir.get_next()
		dir.list_dir_end()
	
	return saves


## Get metadata from file
func get_save_metadata_from_file(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		return {}
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json = file.get_as_text()
	file.close()
	
	var parse_result = JSON.parse_string(json)
	
	if parse_result != null and parse_result is Dictionary and parse_result.has("metadata"):
		return parse_result["metadata"]
	
	return {}


## Create quick save
func quick_save() -> void:
	save_game(-1)


## Load quick save
func quick_load() -> Dictionary:
	return load_game(-1)


## Save settings
func save_settings(settings: Dictionary) -> void:
	var settings_path = save_dir + "settings.json"
	var file = FileAccess.open(settings_path, FileAccess.WRITE)
	
	if file != null:
		file.store_string(JSON.stringify(settings))
		file.close()


## Load settings
func load_settings() -> Dictionary:
	var settings_path = save_dir + "settings.json"
	
	if not FileAccess.file_exists(settings_path):
		return {}
	
	var file = FileAccess.open(settings_path, FileAccess.READ)
	var json = file.get_as_text()
	file.close()
	
	var parse_result = JSON.parse_string(json)
	
	if parse_result == null or not (parse_result is Dictionary):
		push_warning("Failed to parse settings file, returning empty dictionary")
		return {}
	
	return parse_result
