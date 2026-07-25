class_name AchievementManager
extends Node

## Achievement Manager - Tracks and manages player achievements

# Achievements data
var achievements: Dictionary = {}

# Unlocked achievements
var unlocked_achievements: Array = []

# Progress towards achievements
var achievement_progress: Dictionary = {}

# Achievement categories
@export enum AchievementCategory { COMBAT, SURVIVAL, EXPLORATION, SKILL, COLLECTION, MISC }

# Signals
signal achievement_unlocked(achievement_id: String, achievement_data: Dictionary)
signal achievement_progress_updated(achievement_id: String, progress: float, target: float)
signal all_achievements_unlocked()


func _ready() -> void:
	# Initialize achievements
	initialize_achievements()
	
	# Load saved achievements
	load_achievements()


## Initialize achievements
func initialize_achievements() -> void:
	achievements = {
		# Combat Achievements
		"first_blood": {
			"id": "first_blood",
			"name": "First Blood",
			"description": "Kill your first zombie",
			"category": AchievementCategory.COMBAT,
			"points": 10,
			"icon": "res://assets/ui/achievements/first_blood.png",
			"hidden": false,
			"type": "counter",
			"target": 1,
			"progress": 0
		},
		
		"zombie_slayer": {
			"id": "zombie_slayer",
			"name": "Zombie Slayer",
			"description": "Kill 100 zombies",
			"category": AchievementCategory.COMBAT,
			"points": 25,
			"icon": "res://assets/ui/achievements/zombie_slayer.png",
			"hidden": false,
			"type": "counter",
			"target": 100,
			"progress": 0
		},
		
		"headshot_master": {
			"id": "headshot_master",
			"name": "Headshot Master",
			"description": "Get 50 headshots",
			"category": AchievementCategory.COMBAT,
			"points": 30,
			"icon": "res://assets/ui/achievements/headshot_master.png",
			"hidden": false,
			"type": "counter",
			"target": 50,
			"progress": 0
		},
		
		"exterminator": {
			"id": "exterminator",
			"name": "Exterminator",
			"description": "Kill 1000 zombies",
			"category": AchievementCategory.COMBAT,
			"points": 50,
			"icon": "res://assets/ui/achievements/exterminator.png",
			"hidden": false,
			"type": "counter",
			"target": 1000,
			"progress": 0
		},
		
		"dog_hunter": {
			"id": "dog_hunter",
			"name": "Dog Hunter",
			"description": "Kill 50 dogs",
			"category": AchievementCategory.COMBAT,
			"points": 20,
			"icon": "res://assets/ui/achievements/dog_hunter.png",
			"hidden": false,
			"type": "counter",
			"target": 50,
			"progress": 0
		},
		
		"boss_killer": {
			"id": "boss_killer",
			"name": "Boss Killer",
			"description": "Defeat a boss",
			"category": AchievementCategory.COMBAT,
			"points": 40,
			"icon": "res://assets/ui/achievements/boss_killer.png",
			"hidden": false,
			"type": "counter",
			"target": 1,
			"progress": 0
		},
		
		"melee_master": {
			"id": "melee_master",
			"name": "Melee Master",
			"description": "Kill 50 zombies with melee weapons",
			"category": AchievementCategory.COMBAT,
			"points": 30,
			"icon": "res://assets/ui/achievements/melee_master.png",
			"hidden": false,
			"type": "counter",
			"target": 50,
			"progress": 0
		},
		
		"sniper_elite": {
			"id": "sniper_elite",
			"name": "Sniper Elite",
			"description": "Get 20 headshots with a sniper rifle",
			"category": AchievementCategory.COMBAT,
			"points": 35,
			"icon": "res://assets/ui/achievements/sniper_elite.png",
			"hidden": false,
			"type": "counter",
			"target": 20,
			"progress": 0
		},
		
		# Survival Achievements
		"survivor": {
			"id": "survivor",
			"name": "Survivor",
			"description": "Survive 5 minutes",
			"category": AchievementCategory.SURVIVAL,
			"points": 15,
			"icon": "res://assets/ui/achievements/survivor.png",
			"hidden": false,
			"type": "time",
			"target": 300.0,  # 5 minutes in seconds
			"progress": 0.0
		},
		
		"hardened_survivor": {
			"id": "hardened_survivor",
			"name": "Hardened Survivor",
			"description": "Survive 30 minutes",
			"category": AchievementCategory.SURVIVAL,
			"points": 40,
			"icon": "res://assets/ui/achievements/hardened_survivor.png",
			"hidden": false,
			"type": "time",
			"target": 1800.0,  # 30 minutes
			"progress": 0.0
		},
		
		"wave_master": {
			"id": "wave_master",
			"name": "Wave Master",
			"description": "Survive 10 waves",
			"category": AchievementCategory.SURVIVAL,
			"points": 25,
			"icon": "res://assets/ui/achievements/wave_master.png",
			"hidden": false,
			"type": "counter",
			"target": 10,
			"progress": 0
		},
		
		"wave_champion": {
			"id": "wave_champion",
			"name": "Wave Champion",
			"description": "Survive 50 waves",
			"category": AchievementCategory.SURVIVAL,
			"points": 50,
			"icon": "res://assets/ui/achievements/wave_champion.png",
			"hidden": false,
			"type": "counter",
			"target": 50,
			"progress": 0
		},
		
		"no_damage": {
			"id": "no_damage",
			"name": "Untouchable",
			"description": "Survive a wave without taking damage",
			"category": AchievementCategory.SURVIVAL,
			"points": 30,
			"icon": "res://assets/ui/achievements/untouchable.png",
			"hidden": false,
			"type": "flag",
			"target": 1,
			"progress": 0
		},
		
		"perfect_wave": {
			"id": "perfect_wave",
			"name": "Perfect Wave",
			"description": "Clear a wave with 100% accuracy",
			"category": AchievementCategory.SURVIVAL,
			"points": 35,
			"icon": "res://assets/ui/achievements/perfect_wave.png",
			"hidden": false,
			"type": "flag",
			"target": 1,
			"progress": 0
		},
		
		# Exploration Achievements
		"explorer": {
			"id": "explorer",
			"name": "Explorer",
			"description": "Visit 10 different buildings",
			"category": AchievementCategory.EXPLORATION,
			"points": 15,
			"icon": "res://assets/ui/achievements/explorer.png",
			"hidden": false,
			"type": "counter",
			"target": 10,
			"progress": 0
		},
		
		"city_tour": {
			"id": "city_tour",
			"name": "City Tour",
			"description": "Visit all buildings in a city",
			"category": AchievementCategory.EXPLORATION,
			"points": 25,
			"icon": "res://assets/ui/achievements/city_tour.png",
			"hidden": true,  # Hidden until conditions are met
			"type": "counter",
			"target": -1,  # Will be set dynamically
			"progress": 0
		},
		
		"scavenger": {
			"id": "scavenger",
			"name": "Scavenger",
			"description": "Collect 50 powerups",
			"category": AchievementCategory.EXPLORATION,
			"points": 20,
			"icon": "res://assets/ui/achievements/scavenger.png",
			"hidden": false,
			"type": "counter",
			"target": 50,
			"progress": 0
		},
		
		# Skill Achievements
		"critical_strike": {
			"id": "critical_strike",
			"name": "Critical Strike",
			"description": "Get 10 critical hits in a row",
			"category": AchievementCategory.SKILL,
			"points": 30,
			"icon": "res://assets/ui/achievements/critical_strike.png",
			"hidden": false,
			"type": "streak",
			"target": 10,
			"progress": 0
		},
		
		"headshot_streak": {
			"id": "headshot_streak",
			"name": "Headshot Streak",
			"description": "Get 5 headshots in a row",
			"category": AchievementCategory.SKILL,
			"points": 25,
			"icon": "res://assets/ui/achievements/headshot_streak.png",
			"hidden": false,
			"type": "streak",
			"target": 5,
			"progress": 0
		},
		
		"multikill": {
			"id": "multikill",
			"name": "Multikill",
			"description": "Kill 5 zombies in 10 seconds",
			"category": AchievementCategory.SKILL,
			"points": 20,
			"icon": "res://assets/ui/achievements/multikill.png",
			"hidden": false,
			"type": "timed",
			"target": 5,
			"time_limit": 10.0,
			"progress": 0
		},
		
		"megapkill": {
			"id": "megapkill",
			"name": "Megakill",
			"description": "Kill 10 zombies in 20 seconds",
			"category": AchievementCategory.SKILL,
			"points": 35,
			"icon": "res://assets/ui/achievements/megakill.png",
			"hidden": false,
			"type": "timed",
			"target": 10,
			"time_limit": 20.0,
			"progress": 0
		},
		
		"no_scope": {
			"id": "no_scope",
			"name": "No Scope",
			"description": "Get a headshot without zooming",
			"category": AchievementCategory.SKILL,
			"points": 15,
			"icon": "res://assets/ui/achievements/no_scope.png",
			"hidden": false,
			"type": "flag",
			"target": 1,
			"progress": 0
		},
		
		# Collection Achievements
		"weapon_collector": {
			"id": "weapon_collector",
			"name": "Weapon Collector",
			"description": "Unlock all weapon types",
			"category": AchievementCategory.COLLECTION,
			"points": 30,
			"icon": "res://assets/ui/achievements/weapon_collector.png",
			"hidden": false,
			"type": "collection",
			"target": 7,  # Number of weapon types
			"progress": 0
		},
		
		"powerup_collector": {
			"id": "powerup_collector",
			"name": "Powerup Collector",
			"description": "Collect all powerup types",
			"category": AchievementCategory.COLLECTION,
			"points": 40,
			"icon": "res://assets/ui/achievements/powerup_collector.png",
			"hidden": false,
			"type": "collection",
			"target": 15,  # Number of powerup types
			"progress": 0
		},
		
		"enemy_hunter": {
			"id": "enemy_hunter",
			"name": "Enemy Hunter",
			"description": "Kill all enemy types",
			"category": AchievementCategory.COLLECTION,
			"points": 35,
			"icon": "res://assets/ui/achievements/enemy_hunter.png",
			"hidden": false,
			"type": "collection",
			"target": 14,  # Number of enemy types
			"progress": 0
		},
		
		# Misc Achievements
		"first_try": {
			"id": "first_try",
			"name": "First Try",
			"description": "Play your first game",
			"category": AchievementCategory.MISC,
			"points": 5,
			"icon": "res://assets/ui/achievements/first_try.png",
			"hidden": false,
			"type": "flag",
			"target": 1,
			"progress": 0
		},
		
		"veteran": {
			"id": "veteran",
			"name": "Veteran",
			"description": "Play 100 games",
			"category": AchievementCategory.MISC,
			"points": 20,
			"icon": "res://assets/ui/achievements/veteran.png",
			"hidden": false,
			"type": "counter",
			"target": 100,
			"progress": 0
		},
		
		"high_score": {
			"id": "high_score",
			"name": "High Score",
			"description": "Achieve a score of 10000",
			"category": AchievementCategory.MISC,
			"points": 40,
			"icon": "res://assets/ui/achievements/high_score.png",
			"hidden": false,
			"type": "counter",
			"target": 10000,
			"progress": 0
		},
		
		"perfectionist": {
			"id": "perfectionist",
			"name": "Perfectionist",
			"description": "Complete all achievements",
			"category": AchievementCategory.MISC,
			"points": 100,
			"icon": "res://assets/ui/achievements/perfectionist.png",
			"hidden": true,
			"type": "counter",
			"target": -1,  # Will be set to total achievements
			"progress": 0
		}
	}
	
	# Initialize progress tracking
	for achievement_id in achievements:
		achievement_progress[achievement_id] = 0


## Load achievements from save
func load_achievements() -> void:
	var save_manager = get_node_or_null("/root/SaveManager")
	if save_manager == null:
		return
	
	var data = save_manager.load_settings()
	
	if data.has("achievements"):
		var saved_achievements = data["achievements"]
		
		# Load unlocked achievements
		if saved_achievements.has("unlocked"):
			unlocked_achievements = saved_achievements["unlocked"]
		
		# Load progress
		if saved_achievements.has("progress"):
			achievement_progress = saved_achievements["progress"]


## Save achievements
func save_achievements() -> void:
	var save_manager = get_node_or_null("/root/SaveManager")
	if save_manager == null:
		return
	
	var data: Dictionary = {
		"achievements": {
			"unlocked": unlocked_achievements,
			"progress": achievement_progress
		}
	}
	
	save_manager.save_settings(data)


## Get save data
func get_save_data() -> Dictionary:
	return {
		"unlocked": unlocked_achievements,
		"progress": achievement_progress
	}


## Load save data
func load_data(data: Dictionary) -> void:
	if data.has("unlocked"):
		unlocked_achievements = data["unlocked"]
	
	if data.has("progress"):
		achievement_progress = data["progress"]


## Update achievements
func update(delta: float) -> void:
	# Update timed achievements
	update_timed_achievements(delta)


## Update timed achievements
func update_timed_achievements(delta: float) -> void:
	# This would track time-based achievements
	# For now, this is a placeholder
	pass


## Unlock achievement
func unlock_achievement(achievement_id: String) -> bool:
	if not achievements.has(achievement_id):
		return false
	
	if unlocked_achievements.has(achievement_id):
		return false
	
	# Add to unlocked list
	unlocked_achievements.append(achievement_id)
	
	# Emit signal
	achievement_unlocked.emit(achievement_id, achievements[achievement_id])
	
	# Save achievements
	save_achievements()
	
	# Check if all achievements unlocked
	if unlocked_achievements.size() == achievements.size():
		all_achievements_unlocked.emit()
		unlock_achievement("perfectionist")
	
	return true


## Update achievement progress
func update_achievement_progress(achievement_id: String, amount: float = 1.0) -> bool:
	if not achievements.has(achievement_id):
		return false
	
	var achievement = achievements[achievement_id]
	var current_progress = achievement_progress.get(achievement_id, 0)
	
	# Update progress based on type
	match achievement["type"]:
		"counter":
			achievement_progress[achievement_id] = current_progress + amount
			
		"time":
			achievement_progress[achievement_id] = current_progress + amount
			
		"streak":
			achievement_progress[achievement_id] = current_progress + amount
			
		"flag":
			achievement_progress[achievement_id] = achievement["target"]
			
		"collection":
			# For collection, we track unique items
			# This would need special handling
			pass
		
		_:
			achievement_progress[achievement_id] = current_progress + amount
	
	# Check if achievement is unlocked
	var target = achievement["target"]
	if target > 0 and achievement_progress[achievement_id] >= target:
		unlock_achievement(achievement_id)
	
	# Emit progress update
	achievement_progress_updated.emit(achievement_id, achievement_progress[achievement_id], target)
	
	return true


## Reset achievement progress
func reset_achievement_progress(achievement_id: String) -> void:
	if achievements.has(achievement_id):
		achievement_progress[achievement_id] = 0


## Reset all progress
func reset_all_progress() -> void:
	for achievement_id in achievement_progress:
		achievement_progress[achievement_id] = 0
	
	# Remove unlocked achievements that are not permanent
	var new_unlocked: Array = []
	for achievement_id in unlocked_achievements:
		var achievement = achievements.get(achievement_id)
		if achievement != null and achievement.get("permanent", false):
			new_unlocked.append(achievement_id)
	
	unlocked_achievements = new_unlocked


## Get achievement by ID
func get_achievement(achievement_id: String) -> Dictionary:
	return achievements.get(achievement_id, {})


## Get all achievements
func get_all_achievements() -> Dictionary:
	return achievements


## Get unlocked achievements
func get_unlocked_achievements() -> Array:
	return unlocked_achievements


## Get achievement progress
func get_achievement_progress(achievement_id: String) -> float:
	return achievement_progress.get(achievement_id, 0)


## Is achievement unlocked
func is_achievement_unlocked(achievement_id: String) -> bool:
	return unlocked_achievements.has(achievement_id)


## Get total achievements
func get_total_achievements() -> int:
	return achievements.size()


## Get unlocked count
func get_unlocked_count() -> int:
	return unlocked_achievements.size()


## Get total points
func get_total_points() -> int:
	var total = 0
	for achievement_id in unlocked_achievements:
		if achievements.has(achievement_id):
			total += achievements[achievement_id].get("points", 0)
	return total


## Get achievements by category
func get_achievements_by_category(category: AchievementCategory) -> Array:
	var result: Array = []
	for achievement_id in achievements:
		if achievements[achievement_id].get("category") == category:
			result.append(achievements[achievement_id])
	return result


## Get unlocked achievements by category
func get_unlocked_by_category(category: AchievementCategory) -> Array:
	var result: Array = []
	for achievement_id in unlocked_achievements:
		if achievements.has(achievement_id) and achievements[achievement_id].get("category") == category:
			result.append(achievements[achievement_id])
	return result


## Check achievement conditions
func check_achievement_conditions() -> void:
	# This would be called periodically to check for achievements
	# For now, this is a placeholder
	pass


## Event handlers

## On zombie killed
func on_zombie_killed(zombie_type: String, is_headshot: bool, is_crit: bool) -> void:
	# Update kill counter
	update_achievement_progress("first_blood")
	update_achievement_progress("zombie_slayer")
	update_achievement_progress("exterminator")
	
	# Update headshot counter
	if is_headshot:
		update_achievement_progress("headshot_master")
		update_achievement_progress("sniper_elite")
		
		# Check for no scope achievement
		# Would need to check if player was zoomed
	
	# Update crit counter
	if is_crit:
		update_achievement_progress("critical_strike")
	
	# Update dog counter
	if zombie_type == "dog":
		update_achievement_progress("dog_hunter")
	
	# Update boss counter
	if zombie_type == "boss":
		update_achievement_progress("boss_killer")


## On wave completed
func on_wave_completed(wave_number: int) -> void:
	update_achievement_progress("wave_master")
	update_achievement_progress("wave_champion")


## On game started
func on_game_started() -> void:
	update_achievement_progress("first_try")
	update_achievement_progress("veteran")


## On score updated
func on_score_updated(new_score: int) -> void:
	update_achievement_progress("high_score", new_score)


## On powerup collected
func on_powerup_collected(powerup_type: int) -> void:
	update_achievement_progress("scavenger")
	update_achievement_progress("powerup_collector")


## On building entered
func on_building_entered(building_id: int) -> void:
	update_achievement_progress("explorer")
	update_achievement_progress("city_tour")


## On weapon unlocked
func on_weapon_unlocked(weapon_type: int) -> void:
	update_achievement_progress("weapon_collector")


## On enemy type killed
func on_enemy_type_killed(enemy_type: String) -> void:
	update_achievement_progress("enemy_hunter")
