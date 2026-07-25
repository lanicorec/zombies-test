class_name CutsceneManager
extends Node

## Cutscene Manager - Manages game cutscenes and story sequences

# Current cutscene
@export var current_cutscene: String = ""

# Is cutscene playing
@export var is_playing: bool = false

# Cutscene data
var cutscenes: Dictionary = {}

# Story data
var story: Dictionary = {}

# Current story progress
var story_progress: Dictionary = {}

# Cutscene camera
@export var cutscene_camera: Camera3D = null

# Original camera
var original_camera: Camera3D = null

# Cutscene nodes
var cutscene_nodes: Dictionary = {}

# Signals
signal cutscene_started(cutscene_name: String)
signal cutscene_ended(cutscene_name: String)
signal cutscene_skipped(cutscene_name: String)
signal story_progress_updated(chapter: int, progress: float)


func _ready() -> void:
	# Initialize cutscenes
	initialize_cutscenes()
	
	# Initialize story
	initialize_story()
	
	# Find cameras
	find_cameras()


## Initialize cutscenes
func initialize_cutscenes() -> void:
	cutscenes = {
		"intro": {
			"name": "Intro",
			"description": "Game introduction",
			"scene": "res://scenes/cutscenes/intro.tscn",
			"duration": 30.0,
			"skippable": true,
			"trigger": "game_start",
			"required": true,
			"unlocks": ["tutorial"]
		},
		
		"tutorial": {
			"name": "Tutorial",
			"description": "Basic controls tutorial",
			"scene": "res://scenes/cutscenes/tutorial.tscn",
			"duration": 60.0,
			"skippable": true,
			"trigger": "level_1_start",
			"required": false,
			"unlocks": []
		},
		
		"level_1_intro": {
			"name": "Level 1 Intro",
			"description": "Introduction to level 1",
			"scene": "res://scenes/cutscenes/level_1_intro.tscn",
			"duration": 15.0,
			"skippable": true,
			"trigger": "level_1_start",
			"required": false,
			"unlocks": []
		},
		
		"level_5_intro": {
			"name": "Level 5 Intro",
			"description": "Introduction to the military base",
			"scene": "res://scenes/cutscenes/level_5_intro.tscn",
			"duration": 20.0,
			"skippable": true,
			"trigger": "level_5_start",
			"required": false,
			"unlocks": []
		},
		
		"level_10_intro": {
			"name": "Final Level Intro",
			"description": "Introduction to the final level",
			"scene": "res://scenes/cutscenes/final_intro.tscn",
			"duration": 25.0,
			"skippable": true,
			"trigger": "level_10_start",
			"required": false,
			"unlocks": []
		},
		
		"ending_good": {
			"name": "Good Ending",
			"description": "Good ending cutscene",
			"scene": "res://scenes/cutscenes/ending_good.tscn",
			"duration": 45.0,
			"skippable": false,
			"trigger": "game_complete",
			"required": true,
			"unlocks": ["ending_good"]
		},
		
		"ending_bad": {
			"name": "Bad Ending",
			"description": "Bad ending cutscene",
			"scene": "res://scenes/cutscenes/ending_bad.tscn",
			"duration": 30.0,
			"skippable": false,
			"trigger": "game_over",
			"required": true,
			"unlocks": ["ending_bad"]
		},
		
		"boss_intro": {
			"name": "Boss Introduction",
			"description": "Introduction to a boss fight",
			"scene": "res://scenes/cutscenes/boss_intro.tscn",
			"duration": 10.0,
			"skippable": false,
			"trigger": "boss_spawn",
			"required": true,
			"unlocks": []
		},
		
		"dog_wave_intro": {
			"name": "Dog Wave Introduction",
			"description": "Introduction to dog wave",
			"scene": "res://scenes/cutscenes/dog_wave_intro.tscn",
			"duration": 8.0,
			"skippable": true,
			"trigger": "dog_wave_start",
			"required": false,
			"unlocks": []
		}
	}


## Initialize story
func initialize_story() -> void:
	story = {
		"chapters": [
			{
				"id": 1,
				"name": "The Outbreak",
				"description": "The zombie outbreak begins",
				"cutscenes": ["intro", "tutorial"],
				"levels": [1, 2],
				"unlocked": true
			},
			{
				"id": 2,
				"name": "Spreading Chaos",
				"description": "The infection spreads through the city",
				"cutscenes": ["level_1_intro"],
				"levels": [3, 4],
				"unlocked": false,
				"unlock_condition": "complete_chapter_1"
			},
			{
				"id": 3,
				"name": "Desperate Measures",
				"description": "Fight through the industrial zone",
				"cutscenes": [],
				"levels": [5, 6],
				"unlocked": false,
				"unlock_condition": "complete_chapter_2"
			},
			{
				"id": 4,
				"name": "The Forest",
				"description": "Survive in the wilderness",
				"cutscenes": [],
				"levels": [7, 8],
				"unlocked": false,
				"unlock_condition": "complete_chapter_3"
			},
			{
				"id": 5,
				"name": "The Final Stand",
				"description": "Confront the source of the outbreak",
				"cutscenes": ["level_5_intro", "level_10_intro"],
				"levels": [9, 10],
				"unlocked": false,
				"unlock_condition": "complete_chapter_4"
			}
		],
		
		"characters": [
			{
				"id": "player",
				"name": "Player",
				"description": "The survivor",
				"role": "protagonist"
			},
			{
				"id": "scientist",
				"name": "Dr. Elena Carter",
				"description": "Scientist trying to find a cure",
				"role": "ally"
			},
			{
				"id": "general",
				"name": "General Harris",
				"description": "Military commander",
				"role": "ally"
			},
			{
				"id": "zombie_king",
				"name": "The Zombie King",
				"description": "Source of the outbreak",
				"role": "antagonist"
			}
		],
		
		"dialogue": {
			"intro": [
				{"character": "scientist", "text": "We need to find a cure before it's too late!"},
				{"character": "player", "text": "I'll do what I can to survive."},
				{"character": "general", "text": "Hold the line, soldier!"}
			],
			
			"tutorial": [
				{"character": "scientist", "text": "Use WASD to move, mouse to look around."},
				{"character": "scientist", "text": "Left click to shoot, R to reload."},
				{"character": "scientist", "text": "Stay alive as long as you can!"}
			],
			
			"boss_intro": [
				{"character": "zombie_king", "text": "You dare challenge me?"},
				{"character": "player", "text": "I'll put an end to this!"}
			]
		}
	}
	
	# Initialize story progress
	story_progress = {
		"current_chapter": 1,
		"completed_chapters": [],
		"unlocked_cutscenes": ["intro"],
		"seen_cutscenes": []
	}


## Find cameras
func find_cameras() -> void:
	# Find all cameras in the scene
	var cameras = get_tree().get_nodes_in_group("camera")
	
	for camera in cameras:
		if camera is Camera3D:
			if camera.name == "CutsceneCamera":
				cutscene_camera = camera
			else:
				original_camera = camera


## Play cutscene
func play_cutscene(cutscene_name: String) -> bool:
	if is_playing:
		return false
	
	if not cutscenes.has(cutscene_name):
		return false
	
	# Check if cutscene is unlocked
	if not is_cutscene_unlocked(cutscene_name):
		return false
	
	# Get cutscene data
	var cutscene = cutscenes[cutscene_name]
	
	# Load cutscene scene
	var scene_path = cutscene.get("scene", "")
	if scene_path != "" and ResourceLoader.exists(scene_path):
		var scene = load(scene_path)
		if scene != null:
			# Store current camera
			if original_camera == null:
				original_camera = get_viewport().get_camera_3d()
			
			# Create cutscene node
			var cutscene_node = scene.instantiate()
			cutscene_node.name = cutscene_name + "_Cutscene"
			add_child(cutscene_node)
			cutscene_nodes[cutscene_name] = cutscene_node
			
			# Set cutscene camera as active
			if cutscene_camera != null:
				cutscene_camera.make_current()
			
			# Set state
			current_cutscene = cutscene_name
			is_playing = true
			
			# Mark as seen
			if not story_progress["seen_cutscenes"].has(cutscene_name):
				story_progress["seen_cutscenes"].append(cutscene_name)
			
			# Emit signal
			cutscene_started.emit(cutscene_name)
			
			# Start cutscene timer
			var duration = cutscene.get("duration", 0.0)
			if duration > 0:
				get_tree().create_timer(duration).timeout.connect(_on_cutscene_timer_timeout.bind(cutscene_name))
			
			return true
	
	return false


## Stop cutscene
func stop_cutscene() -> void:
	if not is_playing:
		return
	
	# Restore original camera
	if original_camera != null:
		original_camera.make_current()
	
	# Remove cutscene node
	if cutscene_nodes.has(current_cutscene):
		var cutscene_node = cutscene_nodes[current_cutscene]
		if cutscene_node != null:
			cutscene_node.queue_free()
			cutscene_nodes.erase(current_cutscene)
	
	# Reset state
	is_playing = false
	current_cutscene = ""
	
	# Emit signal
	cutscene_ended.emit(current_cutscene)


## Skip cutscene
func skip_cutscene() -> void:
	if not is_playing:
		return
	
	# Check if skippable
	var cutscene = cutscenes.get(current_cutscene)
	if cutscene == null or not cutscene.get("skippable", true):
		return
	
	# Stop cutscene
	stop_cutscene()
	
	# Emit skip signal
	cutscene_skipped.emit(current_cutscene)


## Cutscene timer timeout
func _on_cutscene_timer_timeout(cutscene_name: String) -> void:
	if current_cutscene == cutscene_name:
		stop_cutscene()


## Is cutscene unlocked
func is_cutscene_unlocked(cutscene_name: String) -> bool:
	if not cutscenes.has(cutscene_name):
		return false
	
	# Check if in unlocked list
	if story_progress["unlocked_cutscenes"].has(cutscene_name):
		return true
	
	# Check if required
	var cutscene = cutscenes[cutscene_name]
	if cutscene.get("required", false):
		return true
	
	return false


## Unlock cutscene
func unlock_cutscene(cutscene_name: String) -> bool:
	if not cutscenes.has(cutscene_name):
		return false
	
	if story_progress["unlocked_cutscenes"].has(cutscene_name):
		return false
	
	story_progress["unlocked_cutscenes"].append(cutscene_name)
	return true


## Unlock cutscenes by trigger
func unlock_cutscenes_by_trigger(trigger: String) -> void:
	for cutscene_name in cutscenes:
		var cutscene = cutscenes[cutscene_name]
		if cutscene.get("trigger", "") == trigger:
			unlock_cutscene(cutscene_name)


## Play cutscene by trigger
func play_cutscene_by_trigger(trigger: String) -> bool:
	for cutscene_name in cutscenes:
		var cutscene = cutscenes[cutscene_name]
		if cutscene.get("trigger", "") == trigger:
			return play_cutscene(cutscene_name)
	
	return false


## Complete chapter
func complete_chapter(chapter_id: int) -> void:
	if not story.has("chapters"):
		return
	
	for chapter in story["chapters"]:
		if chapter["id"] == chapter_id:
			# Mark as completed
			if not story_progress["completed_chapters"].has(chapter_id):
				story_progress["completed_chapters"].append(chapter_id)
			
			# Unlock next chapter
			var next_chapter_id = chapter_id + 1
			for next_chapter in story["chapters"]:
				if next_chapter["id"] == next_chapter_id:
					next_chapter["unlocked"] = true
					
					# Unlock cutscenes for next chapter
					for cutscene_name in next_chapter.get("cutscenes", []):
						unlock_cutscene(cutscene_name)
					break
			
			# Update current chapter
			story_progress["current_chapter"] = next_chapter_id
			
			# Emit progress update
			update_story_progress()
			break


## Update story progress
func update_story_progress() -> void:
	var total_chapters = story["chapters"].size()
	var completed = story_progress["completed_chapters"].size()
	var progress = float(completed) / float(total_chapters)
	
	story_progress_updated.emit(story_progress["current_chapter"], progress)


## Get current chapter
func get_current_chapter() -> Dictionary:
	var current_chapter_id = story_progress["current_chapter"]
	
	for chapter in story["chapters"]:
		if chapter["id"] == current_chapter_id:
			return chapter
	
	return {}


## Get all chapters
func get_all_chapters() -> Array:
	return story["chapters"]


## Get chapter by ID
func get_chapter_by_id(chapter_id: int) -> Dictionary:
	for chapter in story["chapters"]:
		if chapter["id"] == chapter_id:
			return chapter
	
	return {}


## Is chapter unlocked
func is_chapter_unlocked(chapter_id: int) -> bool:
	for chapter in story["chapters"]:
		if chapter["id"] == chapter_id:
			return chapter.get("unlocked", false)
	
	return false


## Get story progress
func get_story_progress() -> Dictionary:
	return story_progress


## Get cutscene data
func get_cutscene_data(cutscene_name: String) -> Dictionary:
	return cutscenes.get(cutscene_name, {})


## Get all cutscenes
func get_all_cutscenes() -> Dictionary:
	return cutscenes


## Get dialogue
func get_dialogue(cutscene_name: String) -> Array:
	if story.has("dialogue") and story["dialogue"].has(cutscene_name):
		return story["dialogue"][cutscene_name]
	
	return []


## Get character data
func get_character(character_id: String) -> Dictionary:
	if story.has("characters"):
		for character in story["characters"]:
			if character["id"] == character_id:
				return character
	
	return {}


## Save story progress
func save_story_progress() -> void:
	var save_manager = get_node_or_null("/root/SaveManager")
	if save_manager == null:
		return
	
	var data: Dictionary = {
		"story_progress": story_progress
	}
	
	save_manager.save_settings(data)


## Load story progress
func load_story_progress() -> void:
	var save_manager = get_node_or_null("/root/SaveManager")
	if save_manager == null:
		return
	
	var data = save_manager.load_settings()
	
	if data.has("story_progress"):
		story_progress = data["story_progress"]
