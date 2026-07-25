class_name MapManager
extends Node

## Map Manager - Manages different game maps and levels

# Current map
@export var current_map: String = "city"

# Available maps
@export var available_maps: Array = ["city", "suburb", "industrial", "forest", "military_base"]

# Map data
var map_data: Dictionary = {}

# Current level
@export var current_level: int = 1

# Total levels
@export var total_levels: int = 10

# Level data
var level_data: Dictionary = {}

# Map nodes
var map_nodes: Dictionary = {}

# Signals
signal map_loaded(map_name: String)
signal map_unloaded(map_name: String)
signal level_started(level_number: int)
signal level_completed(level_number: int)
signal all_levels_completed()


func _ready() -> void:
	# Initialize map data
	initialize_map_data()
	
	# Initialize level data
	initialize_level_data()
	
	# Load current map
	load_map(current_map)


## Initialize map data
func initialize_map_data() -> void:
	map_data = {
		"city": {
			"name": "City",
			"description": "A sprawling urban environment",
			"scene": "res://scenes/levels/city_level.tscn",
			"size": Vector2(1000, 1000),
			"difficulty": 1.0,
			"spawn_points": [],
			"theme": "urban",
			"music": "city_music",
			"ambient": "city_ambient"
		},
		
		"suburb": {
			"name": "Suburb",
			"description": "Quiet residential area",
			"scene": "res://scenes/levels/suburb_level.tscn",
			"size": Vector2(800, 800),
			"difficulty": 0.8,
			"spawn_points": [],
			"theme": "suburban",
			"music": "suburb_music",
			"ambient": "suburb_ambient"
		},
		
		"industrial": {
			"name": "Industrial Zone",
			"description": "Factories and warehouses",
			"scene": "res://scenes/levels/industrial_level.tscn",
			"size": Vector2(1200, 1200),
			"difficulty": 1.2,
			"spawn_points": [],
			"theme": "industrial",
			"music": "industrial_music",
			"ambient": "industrial_ambient"
		},
		
		"forest": {
			"name": "Forest",
			"description": "Dense woodland area",
			"scene": "res://scenes/levels/forest_level.tscn",
			"size": Vector2(1500, 1500),
			"difficulty": 1.5,
			"spawn_points": [],
			"theme": "forest",
			"music": "forest_music",
			"ambient": "forest_ambient"
		},
		
		"military_base": {
			"name": "Military Base",
			"description": "Abandoned military installation",
			"scene": "res://scenes/levels/military_base_level.tscn",
			"size": Vector2(1000, 1000),
			"difficulty": 2.0,
			"spawn_points": [],
			"theme": "military",
			"music": "military_music",
			"ambient": "military_ambient"
		}
	}


## Initialize level data
func initialize_level_data() -> void:
	level_data = {
		1: {
			"map": "city",
			"waves": 5,
			"special_rounds": [5],
			"objectives": ["Survive 5 waves"],
			"reward": {"score": 1000, "unlock": "suburb"}
		},
		
		2: {
			"map": "suburb",
			"waves": 7,
			"special_rounds": [4, 7],
			"objectives": ["Survive 7 waves", "Kill 50 zombies"],
			"reward": {"score": 2000, "unlock": "industrial"}
		},
		
		3: {
			"map": "industrial",
			"waves": 10,
			"special_rounds": [5, 10],
			"objectives": ["Survive 10 waves", "Get 10 headshots"],
			"reward": {"score": 3000, "unlock": "forest"}
		},
		
		4: {
			"map": "forest",
			"waves": 12,
			"special_rounds": [4, 8, 12],
			"objectives": ["Survive 12 waves", "Collect 5 powerups"],
			"reward": {"score": 4000, "unlock": "military_base"}
		},
		
		5: {
			"map": "military_base",
			"waves": 15,
			"special_rounds": [5, 10, 15],
			"objectives": ["Survive 15 waves", "Defeat a boss"],
			"reward": {"score": 5000, "unlock": ""}
		},
		
		6: {
			"map": "city",
			"waves": 20,
			"special_rounds": [5, 10, 15, 20],
			"objectives": ["Survive 20 waves", "Kill 200 zombies"],
			"reward": {"score": 6000, "unlock": ""}
		},
		
		7: {
			"map": "suburb",
			"waves": 25,
			"special_rounds": [5, 10, 15, 20, 25],
			"objectives": ["Survive 25 waves", "Get 25 headshots"],
			"reward": {"score": 7000, "unlock": ""}
		},
		
		8: {
			"map": "industrial",
			"waves": 30,
			"special_rounds": [5, 10, 15, 20, 25, 30],
			"objectives": ["Survive 30 waves", "Clear a perfect wave"],
			"reward": {"score": 8000, "unlock": ""}
		},
		
		9: {
			"map": "forest",
			"waves": 40,
			"special_rounds": [5, 10, 15, 20, 25, 30, 35, 40],
			"objectives": ["Survive 40 waves", "Collect all powerup types"],
			"reward": {"score": 10000, "unlock": ""}
		},
		
		10: {
			"map": "military_base",
			"waves": 50,
			"special_rounds": [5, 10, 15, 20, 25, 30, 35, 40, 45, 50],
			"objectives": ["Survive 50 waves", "Defeat all boss types"],
			"reward": {"score": 15000, "unlock": "all"}
		}
	}


## Load map
func load_map(map_name: String) -> bool:
	if not available_maps.has(map_name):
		return false
	
	# Unload current map
	if current_map != "" and current_map != map_name:
		unload_map(current_map)
	
	# Load new map
	var map_data_entry = map_data.get(map_name)
	if map_data_entry == null:
		return false
	
	# Load the scene
	var scene_path = map_data_entry.get("scene", "")
	if scene_path != "" and ResourceLoader.exists(scene_path):
		var scene = load(scene_path)
		if scene != null:
			# Add scene to tree
			var map_node = scene.instantiate()
			map_node.name = map_name + "_Map"
			add_child(map_node)
			map_nodes[map_name] = map_node
			
			# Set current map
			current_map = map_name
			
			# Play map music
			play_map_music(map_name)
			
			# Emit signal
			map_loaded.emit(map_name)
			return true
	
	return false


## Unload map
func unload_map(map_name: String) -> bool:
	if not map_nodes.has(map_name):
		return false
	
	# Remove map node
	var map_node = map_nodes[map_name]
	if map_node != null:
		map_node.queue_free()
		map_nodes.erase(map_name)
		
		# Emit signal
		map_unloaded.emit(map_name)
		
		# Stop map music
		stop_map_music(map_name)
		
		# Clear current map if this was the current one
		if current_map == map_name:
			current_map = ""
		
		return true
	
	return false


## Play map music
func play_map_music(map_name: String) -> void:
	var map_data_entry = map_data.get(map_name)
	if map_data_entry == null:
		return
	
	var music_name = map_data_entry.get("music", "")
	if music_name != "":
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager != null:
			audio_manager.play_music(music_name)


## Stop map music
func stop_map_music(map_name: String) -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		audio_manager.stop_music()


## Start level
func start_level(level_number: int) -> bool:
	if level_number < 1 or level_number > total_levels:
		return false
	
	# Set current level
	current_level = level_number
	
	# Get level data
	var level = level_data.get(level_number)
	if level == null:
		return false
	
	# Load the map for this level
	var map_name = level.get("map", "city")
	if not load_map(map_name):
		return false
	
	# Configure round manager for this level
	configure_round_manager(level)
	
	# Emit signal
	level_started.emit(level_number)
	
	return true


## Configure round manager for level
func configure_round_manager(level: Dictionary) -> void:
	var round_manager = get_node_or_null("/root/RoundManager")
	if round_manager == null:
		return
	
	# Set waves for this level
	round_manager.zombies_per_wave = 10 + (current_level * 2)
	
	# Configure special rounds
	if level.has("special_rounds"):
		# Would need to modify round manager to support custom special rounds
		pass


## Complete level
func complete_level() -> void:
	# Get level data
	var level = level_data.get(current_level)
	if level == null:
		return
	
	# Award rewards
	award_level_rewards(level)
	
	# Emit signal
	level_completed.emit(current_level)
	
	# Check if all levels completed
	if current_level >= total_levels:
		all_levels_completed.emit()


## Award level rewards
func award_level_rewards(level: Dictionary) -> void:
	if level.has("reward"):
		var reward = level["reward"]
		
		# Award score
		if reward.has("score"):
			var game_manager = get_node_or_null("/root/GameManager")
			if game_manager != null:
				game_manager.add_score(reward["score"])
			
		# Unlock maps
		if reward.has("unlock"):
			var unlock = reward["unlock"]
			if unlock == "all":
				unlock_all_maps()
			elif available_maps.has(unlock):
				unlock_map(unlock)


## Unlock map
func unlock_map(map_name: String) -> bool:
	if not available_maps.has(map_name):
		return false
	
	# Map is already available
	return true


## Unlock all maps
func unlock_all_maps() -> void:
	# All maps are already in available_maps
	pass


## Is map unlocked
func is_map_unlocked(map_name: String) -> bool:
	return available_maps.has(map_name)


## Get current map data
func get_current_map_data() -> Dictionary:
	return map_data.get(current_map, {})


## Get current level data
func get_current_level_data() -> Dictionary:
	return level_data.get(current_level, {})


## Get next level
func get_next_level() -> int:
	return min(current_level + 1, total_levels)


## Get previous level
func get_previous_level() -> int:
	return max(current_level - 1, 1)


## Go to next level
func go_to_next_level() -> bool:
	var next_level = get_next_level()
	return start_level(next_level)


## Go to previous level
func go_to_previous_level() -> bool:
	var prev_level = get_previous_level()
	return start_level(prev_level)


## Restart current level
func restart_current_level() -> bool:
	return start_level(current_level)


## Get all maps
func get_all_maps() -> Array:
	return available_maps


## Get all levels
func get_all_levels() -> Array:
	return level_data.keys()


## Select random map
func select_random_map() -> String:
	return available_maps[randi() % available_maps.size()]


## Select random level
func select_random_level() -> int:
	return randi() % total_levels + 1


## Get map by index
func get_map_by_index(index: int) -> String:
	if index >= 0 and index < available_maps.size():
		return available_maps[index]
	return ""


## Get level by index
func get_level_by_index(index: int) -> int:
	if index >= 0 and index < level_data.size():
		return level_data.keys()[index]
	return 1
