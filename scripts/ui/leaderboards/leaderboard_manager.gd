class_name LeaderboardManager
extends Node

## Leaderboard Manager - Manages game leaderboards

# Leaderboard data
var leaderboards: Dictionary = {}

# Leaderboard types
@export enum LeaderboardType { GLOBAL, FRIENDS, LOCAL, WEEKLY, DAILY }

# Leaderboard entries per board
@export var max_entries: int = 100

# Leaderboard categories
@export enum LeaderboardCategory { SCORE, KILLS, WAVES, TIME, HEADSHOTS, ACCURACY }

# Save directory
var save_dir: String = "user://leaderboards/"

# Signals
signal leaderboard_updated(category: LeaderboardCategory)
signal new_high_score(category: LeaderboardCategory, score: float, rank: int)
signal leaderboard_loaded(category: LeaderboardCategory)
signal leaderboard_saved(category: LeaderboardCategory)


func _ready() -> void:
	# Create save directory if it doesn't exist
	if not DirAccess.dir_exists_absolute(save_dir):
		DirAccess.make_dir_recursive_absolute(save_dir)
	
	# Initialize leaderboards
	initialize_leaderboards()
	
	# Load leaderboards
	load_all_leaderboards()


## Initialize leaderboards
func initialize_leaderboards() -> void:
	leaderboards = {
		LeaderboardCategory.SCORE: {
			"name": "High Scores",
			"description": "Top players by score",
			"category": LeaderboardCategory.SCORE,
			"entries": [],
			"sort_descending": true
		},
		
		LeaderboardCategory.KILLS: {
			"name": "Zombie Killers",
			"description": "Top players by kills",
			"category": LeaderboardCategory.KILLS,
			"entries": [],
			"sort_descending": true
		},
		
		LeaderboardCategory.WAVES: {
			"name": "Wave Survivors",
			"description": "Top players by waves survived",
			"category": LeaderboardCategory.WAVES,
			"entries": [],
			"sort_descending": true
		},
		
		LeaderboardCategory.TIME: {
			"name": "Time Survivors",
			"description": "Top players by time survived",
			"category": LeaderboardCategory.TIME,
			"entries": [],
			"sort_descending": true
		},
		
		LeaderboardCategory.HEADSHOTS: {
			"name": "Headshot Masters",
			"description": "Top players by headshots",
			"category": LeaderboardCategory.HEADSHOTS,
			"entries": [],
			"sort_descending": true
		},
		
		LeaderboardCategory.ACCURACY: {
			"name": "Sharp Shooters",
			"description": "Top players by accuracy",
			"category": LeaderboardCategory.ACCURACY,
			"entries": [],
			"sort_descending": true
		}
	}


## Load all leaderboards
func load_all_leaderboards() -> void:
	for category in leaderboards:
		load_leaderboard(category)


## Load leaderboard
func load_leaderboard(category: LeaderboardCategory) -> void:
	var file_path = get_leaderboard_path(category)
	
	if not FileAccess.file_exists(file_path):
		leaderboard_loaded.emit(category)
		return
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json = file.get_as_text()
	file.close()
	
	var parse_result = JSON.parse_string(json)
	
	if parse_result != null and parse_result is Dictionary:
		leaderboards[category]["entries"] = parse_result.get("entries", [])
	else:
		push_warning("Failed to parse leaderboard file for category %s" % category)
	
	leaderboard_loaded.emit(category)


## Save all leaderboards
func save_all_leaderboards() -> void:
	for category in leaderboards:
		save_leaderboard(category)


## Save leaderboard
func save_leaderboard(category: LeaderboardCategory) -> void:
	var file_path = get_leaderboard_path(category)
	
	var data: Dictionary = {
		"entries": leaderboards[category]["entries"]
	}
	
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	
	leaderboard_saved.emit(category)


## Get leaderboard path
func get_leaderboard_path(category: LeaderboardCategory) -> String:
	var category_name = get_category_name(category)
	return save_dir + "%s.json" % category_name


## Get category name
func get_category_name(category: LeaderboardCategory) -> String:
	match category:
		LeaderboardCategory.SCORE:
			return "score"
		LeaderboardCategory.KILLS:
			return "kills"
		LeaderboardCategory.WAVES:
			return "waves"
		LeaderboardCategory.TIME:
			return "time"
		LeaderboardCategory.HEADSHOTS:
			return "headshots"
		LeaderboardCategory.ACCURACY:
			return "accuracy"
		_:
			return "unknown"


## Submit score to leaderboard
func submit_score(category: LeaderboardCategory, player_name: String, score: float, additional_data: Dictionary = {}) -> int:
	# Check if this is a high score
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return -1
	
	# Create entry
	var entry: Dictionary = {
		"player_name": player_name,
		"score": score,
		"timestamp": Time.get_unix_time_from_system(),
		"data": additional_data
	}
	
	# Add entry to leaderboard
	leaderboard["entries"].append(entry)
	
	# Sort leaderboard
	sort_leaderboard(category)
	
	# Trim to max entries
	if leaderboard["entries"].size() > max_entries:
		leaderboard["entries"].resize(max_entries)
	
	# Find rank
	var rank = get_rank(category, player_name, score)
	
	# Save leaderboard
	save_leaderboard(category)
	
	# Emit signals
	leaderboard_updated.emit(category)
	
	if rank >= 0:
		new_high_score.emit(category, score, rank)
	
	return rank


## Sort leaderboard
func sort_leaderboard(category: LeaderboardCategory) -> void:
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return
	
	var sort_descending = leaderboard.get("sort_descending", true)
	
	if sort_descending:
		leaderboard["entries"].sort_custom(func(a, b):
			return a["score"] > b["score"]
		)
	else:
		leaderboard["entries"].sort_custom(func(a, b):
			return a["score"] < b["score"]
		)


## Get rank for a score
func get_rank(category: LeaderboardCategory, player_name: String, score: float) -> int:
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return -1
	
	for i in range(leaderboard["entries"].size()):
		var entry = leaderboard["entries"][i]
		if entry["player_name"] == player_name and entry["score"] == score:
			return i
	
	return -1


## Get player's rank
func get_player_rank(category: LeaderboardCategory, player_name: String) -> int:
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return -1
	
	for i in range(leaderboard["entries"].size()):
		var entry = leaderboard["entries"][i]
		if entry["player_name"] == player_name:
			return i
	
	return -1


## Get top entries
func get_top_entries(category: LeaderboardCategory, count: int = 10) -> Array:
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return []
	
	return leaderboard["entries"].slice(0, min(count, leaderboard["entries"].size()))


## Get entries around player
func get_entries_around_player(category: LeaderboardCategory, player_name: String, count: int = 5) -> Array:
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return []
	
	var player_rank = get_player_rank(category, player_name)
	if player_rank == -1:
		return get_top_entries(category, count)
	
	var start = max(0, player_rank - count / 2)
	var end = min(leaderboard["entries"].size(), start + count)
	
	return leaderboard["entries"].slice(start, end)


## Get player's best score
func get_player_best_score(category: LeaderboardCategory, player_name: String) -> float:
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return 0.0
	
	var best_score = 0.0
	
	for entry in leaderboard["entries"]:
		if entry["player_name"] == player_name and entry["score"] > best_score:
			best_score = entry["score"]
	
	return best_score


## Get leaderboard by category
func get_leaderboard(category: LeaderboardCategory) -> Dictionary:
	return leaderboards.get(category, {})


## Get all leaderboards
func get_all_leaderboards() -> Dictionary:
	return leaderboards


## Clear leaderboard
func clear_leaderboard(category: LeaderboardCategory) -> void:
	if leaderboards.has(category):
		leaderboards[category]["entries"].clear()
		save_leaderboard(category)
		leaderboard_updated.emit(category)


## Clear all leaderboards
func clear_all_leaderboards() -> void:
	for category in leaderboards:
		clear_leaderboard(category)


## Remove entry from leaderboard
func remove_entry(category: LeaderboardCategory, player_name: String, timestamp: float) -> bool:
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return false
	
	for i in range(leaderboard["entries"].size()):
		var entry = leaderboard["entries"][i]
		if entry["player_name"] == player_name and entry["timestamp"] == timestamp:
			leaderboard["entries"].remove_at(i)
			save_leaderboard(category)
			leaderboard_updated.emit(category)
			return true
	
	return false


## Update entry in leaderboard
func update_entry(category: LeaderboardCategory, player_name: String, timestamp: float, new_score: float) -> bool:
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return false
	
	for i in range(leaderboard["entries"].size()):
		var entry = leaderboard["entries"][i]
		if entry["player_name"] == player_name and entry["timestamp"] == timestamp:
			leaderboard["entries"][i]["score"] = new_score
			sort_leaderboard(category)
			save_leaderboard(category)
			leaderboard_updated.emit(category)
			return true
	
	return false


## Get leaderboard statistics
func get_leaderboard_stats(category: LeaderboardCategory) -> Dictionary:
	var leaderboard = leaderboards.get(category)
	if leaderboard == null:
		return {}
	
	var entries = leaderboard["entries"]
	
	if entries.size() == 0:
		return {
			"entry_count": 0,
			"highest_score": 0,
			"lowest_score": 0,
			"average_score": 0
		}
	
	var highest = entries[0]["score"]
	var lowest = entries[-1]["score"]
	var total = 0.0
	
	for entry in entries:
		total += entry["score"]
	
	return {
		"entry_count": entries.size(),
		"highest_score": highest,
		"lowest_score": lowest,
		"average_score": total / entries.size()
	}


## Get save data
func get_save_data() -> Dictionary:
	var data: Dictionary = {}
	
	for category in leaderboards:
		data[get_category_name(category)] = leaderboards[category]["entries"]
	
	return data


## Load save data
func load_data(data: Dictionary) -> void:
	for category in leaderboards:
		var category_name = get_category_name(category)
		if data.has(category_name):
			leaderboards[category]["entries"] = data[category_name]
			sort_leaderboard(category)


## Submit game results to leaderboards
func submit_game_results(player_name: String, game_data: Dictionary) -> void:
	# Submit to score leaderboard
	if game_data.has("score"):
		submit_score(LeaderboardCategory.SCORE, player_name, float(game_data["score"]))
	
	# Submit to kills leaderboard
	if game_data.has("kills"):
		submit_score(LeaderboardCategory.KILLS, player_name, float(game_data["kills"]))
	
	# Submit to waves leaderboard
	if game_data.has("waves_survived"):
		submit_score(LeaderboardCategory.WAVES, player_name, float(game_data["waves_survived"]))
	
	# Submit to time leaderboard
	if game_data.has("time_survived"):
		submit_score(LeaderboardCategory.TIME, player_name, game_data["time_survived"])
	
	# Submit to headshots leaderboard
	if game_data.has("headshots"):
		submit_score(LeaderboardCategory.HEADSHOTS, player_name, float(game_data["headshots"]))
	
	# Calculate and submit accuracy
	if game_data.has("kills") and game_data.has("shots_fired"):
		var kills = game_data["kills"]
		var shots = game_data["shots_fired"]
		if shots > 0:
			var accuracy = (kills / shots) * 100.0
			submit_score(LeaderboardCategory.ACCURACY, player_name, accuracy)


## Get player's position in leaderboard
func get_player_position(category: LeaderboardCategory, player_name: String) -> Dictionary:
	var rank = get_player_rank(category, player_name)
	
	if rank == -1:
		return {"rank": -1, "score": 0, "total_entries": 0}
	
	var leaderboard = leaderboards.get(category)
	
	return {
		"rank": rank + 1,  # 1-based index
		"score": get_player_best_score(category, player_name),
		"total_entries": leaderboard["entries"].size()
	}
