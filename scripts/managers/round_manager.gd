class_name RoundManager
extends Node

## Round Manager - Manages round-based gameplay
## Handles zombie waves, special rounds, and dog rounds

# Round state
enum RoundState { WAITING, STARTING, RUNNING, ENDING, BOSS }
var current_state: RoundState = RoundState.WAITING

# Current round number
@export var current_round: int = 0

# Round timer
@export var round_time: float = 0.0
@export var round_duration: float = 60.0  # Time between rounds
@export var wave_duration: float = 30.0  # Time for each wave
var round_timer: float = 0.0
var wave_timer: float = 0.0

# Zombie spawn settings
@export var zombies_per_wave: int = 10
@export var zombie_spawn_interval: float = 1.0
@export var max_zombies_alive: int = 50
var spawn_timer: float = 0.0

# Special rounds
@export var dog_round_interval: int = 5  # Every 5 rounds is a dog round
@export var boss_round_interval: int = 10  # Every 10 rounds is a boss round
@export var special_round_interval: int = 3  # Every 3 rounds has special enemies

# Current wave zombies
@export var zombies_to_spawn: int = 0
@export var zombies_spawned: int = 0
@export var zombies_alive: int = 0

# Round modifiers
@export var speed_multiplier: float = 1.0
@export var health_multiplier: float = 1.0
@export var damage_multiplier: float = 1.0

# Special round types
enum SpecialRoundType { NONE, DOG_ROUND, BOSS_ROUND, SPECIAL_ENEMIES, HORDE, STEALTH }
var current_special_round: SpecialRoundType = SpecialRoundType.NONE

# Signals
signal round_started(round_number: int, special_type: SpecialRoundType)
signal round_ended(round_number: int)
signal wave_started(wave_number: int)
signal wave_ended(wave_number: int)
signal zombie_spawned(zombie_entity_id: int)
signal all_zombies_dead()
signal special_round_started(round_type: SpecialRoundType)
signal boss_appeared(boss_entity_id: int)
signal dog_wave_started()
signal round_time_updated(remaining_time: float)


func _ready() -> void:
	# Connect to ECS signals
	var ecs = get_node_or_null("/root/ECS")
	if ecs != null:
		ecs.connect("entity_destroyed", Callable(self, "_on_entity_destroyed"))


func _process(delta: float) -> void:
	# Update timers based on current state
	match current_state:
		RoundState.WAITING:
			# Wait for player to be ready
			pass
			
		RoundState.STARTING:
			# Starting round - spawn initial zombies
			round_timer += delta
			if round_timer >= 3.0:  # 3 second countdown
				current_state = RoundState.RUNNING
				wave_timer = 0.0
				spawn_initial_wave()
			
		RoundState.RUNNING:
			# Spawn zombies during wave
			wave_timer += delta
			spawn_timer += delta
			
			# Spawn zombies at intervals
			if spawn_timer >= zombie_spawn_interval and zombies_spawned < zombies_to_spawn:
				spawn_zombie()
				spawn_timer = 0.0
			
			# Check if wave is complete
			if wave_timer >= wave_duration or (zombies_spawned >= zombies_to_spawn and zombies_alive == 0):
				end_wave()
				
			# Update round time signal
			var remaining_time = max(0, wave_duration - wave_timer)
			round_time_updated.emit(remaining_time)
			
		RoundState.ENDING:
			# End of round - wait before next round
			round_timer += delta
			if round_timer >= round_duration:
				start_next_round()
			
		RoundState.BOSS:
			# Boss round - special handling
			wave_timer += delta
			if wave_timer >= wave_duration * 2:  # Boss rounds are longer
				end_round()


## Start the rounds
func start_rounds() -> void:
	current_round = 0
	current_state = RoundState.WAITING
	start_next_round()


## Start the next round
func start_next_round() -> void:
	current_round += 1
	round_timer = 0.0
	
	# Determine round type
	determine_round_type()
	
	# Set round modifiers based on round number
	update_round_modifiers()
	
	# Calculate zombies for this round
	calculate_zombie_count()
	
	# Start the round
	current_state = RoundState.STARTING
	round_started.emit(current_round, current_special_round)
	
	if current_special_round != SpecialRoundType.NONE:
		special_round_started.emit(current_special_round)


## Determine the type of round
func determine_round_type() -> void:
	current_special_round = SpecialRoundType.NONE
	
	if current_round % boss_round_interval == 0:
		current_special_round = SpecialRoundType.BOSS_ROUND
	elif current_round % dog_round_interval == 0:
		current_special_round = SpecialRoundType.DOG_ROUND
	elif current_round % special_round_interval == 0:
		current_special_round = SpecialRoundType.SPECIAL_ENEMIES
	elif current_round % 7 == 0:  # Horde round
		current_special_round = SpecialRoundType.HORDE
	elif current_round % 9 == 0:  # Stealth round (fewer, faster zombies)
		current_special_round = SpecialRoundType.STEALTH


## Update round modifiers based on round number
func update_round_modifiers() -> void:
	# Base modifiers increase with round number
	speed_multiplier = 1.0 + (current_round * 0.05)
	health_multiplier = 1.0 + (current_round * 0.1)
	damage_multiplier = 1.0 + (current_round * 0.05)
	
	# Special round modifiers
	match current_special_round:
		SpecialRoundType.BOSS_ROUND:
			health_multiplier *= 3.0
			damage_multiplier *= 2.0
			
		SpecialRoundType.DOG_ROUND:
			speed_multiplier *= 1.5
			damage_multiplier *= 0.5  # Dogs are fast but weaker
			
		SpecialRoundType.SPECIAL_ENEMIES:
			speed_multiplier *= 1.2
			health_multiplier *= 1.5
			
		SpecialRoundType.HORDE:
			zombies_per_wave *= 2  # Double the zombies
			
		SpecialRoundType.STEALTH:
			speed_multiplier *= 1.8
			health_multiplier *= 0.7


## Calculate zombie count for this round
func calculate_zombie_count() -> void:
	# Base count increases with round number
	zombies_per_wave = int(10 + current_round * 2)
	
	# Special round adjustments
	match current_special_round:
		SpecialRoundType.BOSS_ROUND:
			zombies_per_wave = 1  # Just the boss
			
		SpecialRoundType.DOG_ROUND:
			zombies_per_wave = int(zombies_per_wave * 0.5)  # Fewer dogs
			
		SpecialRoundType.HORDE:
			zombies_per_wave = int(zombies_per_wave * 2)
			
		SpecialRoundType.STEALTH:
			zombies_per_wave = int(zombies_per_wave * 0.6)
	
	zombies_to_spawn = zombies_per_wave
	zombies_spawned = 0
	zombies_alive = 0


## Spawn initial wave of zombies
func spawn_initial_wave() -> void:
	wave_timer = 0.0
	spawn_timer = 0.0
	
	# Spawn a few zombies immediately
	for i in range(min(3, zombies_to_spawn)):
		spawn_zombie()
		zombies_spawned += 1
	
	wave_started.emit(1)


## End the current wave
func end_wave() -> void:
	wave_ended.emit(1)
	
	# Check if all zombies are dead
	if zombies_alive == 0:
		all_zombies_dead.emit()
	
	# Move to ending state
	current_state = RoundState.ENDING
	round_timer = 0.0


## End the current round
func end_round() -> void:
	# Clean up remaining zombies
	cleanup_zombies()
	
	round_ended.emit(current_round)
	
	# Reset special round type
	current_special_round = SpecialRoundType.NONE


## Spawn a zombie
func spawn_zombie() -> void:
	if zombies_spawned >= zombies_to_spawn:
		return
	
	# Get spawn point from city generator
	var city_gen = get_node_or_null("/root/CityGenerator")
	var spawn_pos: Vector3
	
	if city_gen != null:
		spawn_pos = city_gen.get_random_zombie_spawn()
	else:
		# Fallback spawn position
		var player_pos = get_player_position()
		spawn_pos = player_pos + Vector3(randf_range(-20, 20), 0, randf_range(-20, 20))
	
	# Create zombie entity using ECS
	var ecs = get_node_or_null("/root/ECS")
	if ecs != null:
		var zombie_id = create_zombie_entity(spawn_pos)
		zombies_spawned += 1
		zombies_alive += 1
		zombie_spawned.emit(zombie_id)
		
		# Apply round modifiers to zombie
		apply_round_modifiers_to_zombie(zombie_id)
		
		# Handle special round zombies
		handle_special_round_zombie(zombie_id)


## Create a zombie entity using ECS
func create_zombie_entity(position: Vector3) -> int:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return -1
	
	# Create entity
	var entity_id = ecs.create_entity()
	
	# Add components
	ecs.add_component(entity_id, "Transform", position)
	ecs.add_component(entity_id, "Health", 100.0)
	ecs.add_component(entity_id, "Movement")
	ecs.add_component(entity_id, "Collision")
	ecs.add_component(entity_id, "Render")
	ecs.add_component(entity_id, "Animation")
	ecs.add_component(entity_id, "AIController")
	ecs.add_component(entity_id, "NavAgent")
	ecs.add_component(entity_id, "Team")
	
	# Configure components
	var health = ecs.get_component(entity_id, "Health")
	if health != null:
		health.max_health = 100.0 * health_multiplier
		health.current_health = health.max_health
	
	var movement = ecs.get_component(entity_id, "Movement")
	if movement != null:
		movement.move_speed = 3.0 * speed_multiplier
		movement.sprint_speed = 5.0 * speed_multiplier
	
	var collision = ecs.get_component(entity_id, "Collision")
	if collision != null:
		collision.shape_type = CollisionComponent.CollisionShapeType.CAPSULE
		collision.radius = 0.5
		collision.height = 1.8
		collision.collision_layer = 2  # Zombie layer
		collision.collision_mask = 1 | 4  # Collide with player and world
	
	var team = ecs.get_component(entity_id, "Team")
	if team != null:
		team.team_name = "zombies"
	
	var ai = ecs.get_component(entity_id, "AIController")
	if ai != null:
		ai.target_entity_id = get_player_entity_id()
		ai.behavior = AIControllerComponent.AIBehavior.AGGRESSIVE
	
	return entity_id


## Apply round modifiers to a zombie
func apply_round_modifiers_to_zombie(zombie_id: int) -> void:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	var health = ecs.get_component(zombie_id, "Health")
	if health != null:
		health.max_health *= health_multiplier
		health.current_health = health.max_health
		health.damage_multiplier = damage_multiplier
	
	var movement = ecs.get_component(zombie_id, "Movement")
	if movement != null:
		movement.move_speed *= speed_multiplier
		movement.sprint_speed *= speed_multiplier


## Handle special round zombies
func handle_special_round_zombie(zombie_id: int) -> void:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	match current_special_round:
		SpecialRoundType.DOG_ROUND:
			convert_to_dog(zombie_id)
			
		SpecialRoundType.BOSS_ROUND:
			if zombies_spawned == 1:  # First zombie is the boss
				convert_to_boss(zombie_id)
				boss_appeared.emit(zombie_id)
				
		SpecialRoundType.SPECIAL_ENEMIES:
			convert_to_special(zombie_id)
			
		SpecialRoundType.HORDE:
			# Horde zombies are faster
			var movement = ecs.get_component(zombie_id, "Movement")
			if movement != null:
				movement.move_speed *= 1.5
				
		SpecialRoundType.STEALTH:
			# Stealth zombies are faster but die quicker
			var health = ecs.get_component(zombie_id, "Health")
			if health != null:
				health.max_health *= 0.5
				health.current_health = health.max_health


## Convert a zombie to a dog
func convert_to_dog(zombie_id: int) -> void:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	# Update movement for dog
	var movement = ecs.get_component(zombie_id, "Movement")
	if movement != null:
		movement.move_speed = 8.0  # Dogs are very fast
		movement.sprint_speed = 12.0
		movement.acceleration = 20.0
	
	# Update collision for smaller size
	var collision = ecs.get_component(zombie_id, "Collision")
	if collision != null:
		collision.radius = 0.3
		collision.height = 0.8
	
	# Update health for dog
	var health = ecs.get_component(zombie_id, "Health")
	if health != null:
		health.max_health = 50.0
		health.current_health = 50.0
	
	# Update team
	var team = ecs.get_component(zombie_id, "Team")
	if team != null:
		team.team_name = "dogs"
	
	# Emit dog wave signal on first dog
	if zombies_spawned == 1:
		dog_wave_started.emit()


## Convert a zombie to a boss
func convert_to_boss(zombie_id: int) -> void:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	# Update health for boss
	var health = ecs.get_component(zombie_id, "Health")
	if health != null:
		health.max_health = 500.0
		health.current_health = 500.0
		health.armor = 50.0
		health.damage_multiplier = 2.0
	
	# Update movement for boss
	var movement = ecs.get_component(zombie_id, "Movement")
	if movement != null:
		movement.move_speed = 4.0
		movement.sprint_speed = 6.0
	
	# Update collision for larger size
	var collision = ecs.get_component(zombie_id, "Collision")
	if collision != null:
		collision.radius = 1.0
		collision.height = 3.0
	
	# Update team
	var team = ecs.get_component(zombie_id, "Team")
	if team != null:
		team.team_name = "boss"


## Convert a zombie to a special enemy
func convert_to_special(zombie_id: int) -> void:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	# Random special type
	var special_types = ["runner", "tank", "spitter", "exploder"]
	var special_type = special_types[randi() % special_types.size()]
	
	match special_type:
		"runner":
			# Very fast, low health
			var movement = ecs.get_component(zombie_id, "Movement")
			if movement != null:
				movement.move_speed = 10.0
				movement.sprint_speed = 15.0
			
			var health = ecs.get_component(zombie_id, "Health")
			if health != null:
				health.max_health = 50.0
				health.current_health = 50.0
				
		"tank":
			# Slow, high health, high damage
			var movement = ecs.get_component(zombie_id, "Movement")
			if movement != null:
				movement.move_speed = 2.0
				movement.sprint_speed = 3.0
			
			var health = ecs.get_component(zombie_id, "Health")
			if health != null:
				health.max_health = 200.0
				health.current_health = 200.0
				health.armor = 30.0
				health.damage_multiplier = 1.5
				
		"spitter":
			# Ranged attacker
			# Would need to add a ranged attack component
			pass
			
		"exploder":
			# Explodes on death
			# Would need to add an explosion component
			pass


## Cleanup all zombies at end of round
func cleanup_zombies() -> void:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	# Get all zombie entities
	var zombie_entities = ecs.get_entities_with_component("Team")
	
	for entity_id in zombie_entities:
		var team = ecs.get_component(entity_id, "Team")
		if team != null and (team.team_name == "zombies" or team.team_name == "dogs" or team.team_name == "boss"):
			ecs.destroy_entity(entity_id)
			zombies_alive = 0


## Get player position
func get_player_position() -> Vector3:
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager != null and game_manager.player_entity_id != -1:
		var ecs = get_node_or_null("/root/ECS")
		if ecs != null:
			var transform = ecs.get_component(game_manager.player_entity_id, "Transform")
			if transform != null:
				return transform.position
	
	return Vector3.ZERO


## Get player entity ID
func get_player_entity_id() -> int:
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager != null:
		return game_manager.player_entity_id
	return -1


## Entity destroyed callback
func _on_entity_destroyed(entity_id: int) -> void:
	# Check if this was a zombie
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	var team = ecs.get_component(entity_id, "Team")
	if team != null and (team.team_name == "zombies" or team.team_name == "dogs" or team.team_name == "boss"):
		zombies_alive = max(0, zombies_alive - 1)
		
		# Check if all zombies are dead
		if zombies_alive == 0 and zombies_spawned >= zombies_to_spawn:
			all_zombies_dead.emit()
