class_name PowerupSystem
extends ECSSystem

## Powerup System - Manages power-ups and upgrades in the game

# Powerup types
@export enum PowerupType {
	HEALTH,
	AMMO,
	STAMINA,
	ARMOR,
	SPEED_BOOST,
	DAMAGE_BOOST,
	CRIT_BOOST,
	HEADSHOT_BOOST,
	INVISIBILITY,
	INVINCIBILITY,
	DOUBLE_POINTS,
	INSTANT_KILL,
	LIFE_STEAL,
	EXPLOSIVE_AMMO,
	FIRE_AMMO,
	ICE_AMMO,
	POISON_AMMO,
	NUKE
}

# Active powerups
var active_powerups: Dictionary = {}

# Powerup spawn settings
@export var powerup_spawn_interval: float = 30.0
@export var max_powerups: int = 5
@export var powerup_spawn_chance: float = 0.3
var spawn_timer: float = 0.0

# Powerup data
var powerup_data: Dictionary = {}

# ECS reference
var ecs: ECSManager = null

# Signals
signal powerup_spawned(powerup_id: int, powerup_type: PowerupType)
signal powerup_collected(powerup_id: int, player_id: int, powerup_type: PowerupType)
signal powerup_activated(powerup_id: int, player_id: int, powerup_type: PowerupType)
signal powerup_expired(powerup_id: int, player_id: int, powerup_type: PowerupType)


func _init() -> void:
	priority = 40  # Lower priority
	initialize_powerup_data()


func set_ecs_manager(manager: ECSManager) -> void:
	super(manager)
	ecs = manager


## Initialize powerup data
func initialize_powerup_data() -> void:
	powerup_data = {
		PowerupType.HEALTH: {
			"name": "Health Pack",
			"description": "Restores 50 health",
			"duration": 0.0,  # Instant
			"value": 50.0,
			"model": "res://assets/models/props/powerups/health_pack.glb",
			"color": Color.RED,
			"spawn_weight": 10,
			"max_stack": 3
		},
		
		PowerupType.AMMO: {
			"name": "Ammo Crate",
			"description": "Refills all ammo",
			"duration": 0.0,
			"value": 1.0,  # Refill percentage
			"model": "res://assets/models/props/powerups/ammo_crate.glb",
			"color": Color.GREEN,
			"spawn_weight": 8,
			"max_stack": 5
		},
		
		PowerupType.STAMINA: {
			"name": "Stamina Boost",
			"description": "Restores all stamina",
			"duration": 0.0,
			"value": 100.0,
			"model": "res://assets/models/props/powerups/stamina_boost.glb",
			"color": Color.CYAN,
			"spawn_weight": 6,
			"max_stack": 3
		},
		
		PowerupType.ARMOR: {
			"name": "Armor Vest",
			"description": "Adds 50 armor",
			"duration": 0.0,
			"value": 50.0,
			"model": "res://assets/models/props/powerups/armor_vest.glb",
			"color": Color.BLUE,
			"spawn_weight": 7,
			"max_stack": 2
		},
		
		PowerupType.SPEED_BOOST: {
			"name": "Speed Boost",
			"description": "Increases movement speed by 50%",
			"duration": 15.0,
			"value": 0.5,  # Speed multiplier
			"model": "res://assets/models/props/powerups/speed_boost.glb",
			"color": Color.YELLOW,
			"spawn_weight": 5,
			"max_stack": 1
		},
		
		PowerupType.DAMAGE_BOOST: {
			"name": "Damage Boost",
			"description": "Increases damage by 50%",
			"duration": 20.0,
			"value": 0.5,  # Damage multiplier
			"model": "res://assets/models/props/powerups/damage_boost.glb",
			"color": Color.ORANGE,
			"spawn_weight": 5,
			"max_stack": 1
		},
		
		PowerupType.CRIT_BOOST: {
			"name": "Critical Hit Boost",
			"description": "Doubles critical hit chance",
			"duration": 25.0,
			"value": 2.0,  # Crit chance multiplier
			"model": "res://assets/models/props/powerups/crit_boost.glb",
			"color": Color.PURPLE,
			"spawn_weight": 4,
			"max_stack": 1
		},
		
		PowerupType.HEADSHOT_BOOST: {
			"name": "Headshot Boost",
			"description": "Increases headshot damage by 50%",
			"duration": 30.0,
			"value": 0.5,  # Headshot multiplier
			"model": "res://assets/models/props/powerups/headshot_boost.glb",
			"color": Color.PINK,
			"spawn_weight": 4,
			"max_stack": 1
		},
		
		PowerupType.INVISIBILITY: {
			"name": "Cloaking Device",
			"description": "Makes you invisible to enemies",
			"duration": 10.0,
			"value": 1.0,
			"model": "res://assets/models/props/powerups/cloaking_device.glb",
			"color": Color(0.5, 0.5, 1.0, 0.5),
			"spawn_weight": 3,
			"max_stack": 1
		},
		
		PowerupType.INVINCIBILITY: {
			"name": "Invincibility",
			"description": "Makes you invincible",
			"duration": 8.0,
			"value": 1.0,
			"model": "res://assets/models/props/powerups/invincibility.glb",
			"color": Color.GOLD,
			"spawn_weight": 2,
			"max_stack": 1
		},
		
		PowerupType.DOUBLE_POINTS: {
			"name": "Double Points",
			"description": "Doubles score for all kills",
			"duration": 30.0,
			"value": 2.0,
			"model": "res://assets/models/props/powerups/double_points.glb",
			"color": Color.GREEN,
			"spawn_weight": 3,
			"max_stack": 1
		},
		
		PowerupType.INSTANT_KILL: {
			"name": "Instant Kill",
			"description": "One-hit kills all enemies",
			"duration": 5.0,
			"value": 1.0,
			"model": "res://assets/models/props/powerups/instant_kill.glb",
			"color": Color.BLACK,
			"spawn_weight": 1,
			"max_stack": 1
		},
		
		PowerupType.LIFE_STEAL: {
			"name": "Life Steal",
			"description": "Heal for a percentage of damage dealt",
			"duration": 20.0,
			"value": 0.2,  # Heal 20% of damage
			"model": "res://assets/models/props/powerups/life_steal.glb",
			"color": Color(1.0, 0.5, 0.5),
			"spawn_weight": 4,
			"max_stack": 1
		},
		
		PowerupType.EXPLOSIVE_AMMO: {
			"name": "Explosive Ammo",
			"description": "All shots cause explosions",
			"duration": 25.0,
			"value": 3.0,  # Explosion radius
			"model": "res://assets/models/props/powerups/explosive_ammo.glb",
			"color": Color.RED,
			"spawn_weight": 3,
			"max_stack": 1
		},
		
		PowerupType.FIRE_AMMO: {
			"name": "Fire Ammo",
			"description": "All shots set enemies on fire",
			"duration": 20.0,
			"value": 5.0,  # Damage over time
			"model": "res://assets/models/props/powerups/fire_ammo.glb",
			"color": Color.ORANGE,
			"spawn_weight": 3,
			"max_stack": 1
		},
		
		PowerupType.ICE_AMMO: {
			"name": "Ice Ammo",
			"description": "All shots slow enemies",
			"duration": 15.0,
			"value": 0.5,  # Slow multiplier
			"model": "res://assets/models/props/powerups/ice_ammo.glb",
			"color": Color.CYAN,
			"spawn_weight": 3,
			"max_stack": 1
		},
		
		PowerupType.POISON_AMMO: {
			"name": "Poison Ammo",
			"description": "All shots poison enemies",
			"duration": 20.0,
			"value": 3.0,  # Damage per second
			"model": "res://assets/models/props/powerups/poison_ammo.glb",
			"color": Color.GREEN,
			"spawn_weight": 3,
			"max_stack": 1
		},
		
		PowerupType.NUKE: {
			"name": "Nuke",
			"description": "Kills all enemies on screen",
			"duration": 0.0,
			"value": 1000.0,  # Damage
			"model": "res://assets/models/props/powerups/nuke.glb",
			"color": Color(0.8, 0.8, 0.8),
			"spawn_weight": 1,
			"max_stack": 1
		}
	}


## Update powerup system
func update(delta: float) -> void:
	if ecs == null:
		return
	
	# Update spawn timer
	spawn_timer += delta
	
	# Try to spawn powerups
	if spawn_timer >= powerup_spawn_interval:
		spawn_timer = 0.0
		try_spawn_powerup()
	
	# Update active powerups
	update_active_powerups(delta)


## Try to spawn a powerup
func try_spawn_powerup() -> void:
	if ecs == null:
		return
	
	# Check if we can spawn more powerups
	var powerup_count = get_powerup_count()
	if powerup_count >= max_powerups:
		return
	
	# Random chance to spawn
	if randf() > powerup_spawn_chance:
		return
	
	# Get spawn position
	var city_generator = get_node_or_null("/root/CityGenerator")
	if city_generator == null:
		return
	
	var spawn_pos = city_generator.get_random_supply_drop()
	
	# Choose powerup type based on weights
	var powerup_type = get_random_powerup_type()
	
	# Create powerup entity
	create_powerup_entity(powerup_type, spawn_pos)


## Get random powerup type
func get_random_powerup_type() -> PowerupType:
	# Calculate total weight
	var total_weight: int = 0
	for powerup_type in powerup_data:
		total_weight += powerup_data[powerup_type]["spawn_weight"]
	
	# Random selection
	var random_weight = randi() % total_weight
	var current_weight = 0
	
	for powerup_type in powerup_data:
		current_weight += powerup_data[powerup_type]["spawn_weight"]
		if random_weight < current_weight:
			return powerup_type
	
	return PowerupType.HEALTH


## Create powerup entity
func create_powerup_entity(powerup_type: PowerupType, position: Vector3) -> int:
	if ecs == null:
		return -1
	
	# Get powerup data
	var data = powerup_data.get(powerup_type)
	if data == null:
		return -1
	
	# Create entity
	var powerup_id = ecs.create_entity()
	
	# Add components
	ecs.add_component(powerup_id, "Transform", position)
	ecs.add_component(powerup_id, "Collision")
	ecs.add_component(powerup_id, "Render")
	ecs.add_component(powerup_id, "Powerup")
	
	# Configure transform
	var transform = ecs.get_component(powerup_id, "Transform")
	if transform != null:
		transform.position = position
		transform.position.y = 0.5  # Slightly above ground
	
	# Configure collision
	var collision = ecs.get_component(powerup_id, "Collision")
	if collision != null:
		collision.shape_type = CollisionComponent.CollisionShapeType.SPHERE
		collision.radius = 1.0
		collision.is_trigger = true
		collision.collision_layer = 4  # Powerup layer
		collision.collision_mask = 1  # Collide with player
	
	# Configure render
	var render = ecs.get_component(powerup_id, "Render")
	if render != null:
		render.render_type = RenderComponent.RenderType.MESH_3D
		if ResourceLoader.exists(data.get("model", "")):
			render.mesh = load(data["model"])
		render.color = data.get("color", Color.WHITE)
		
		# Add glow effect
		render.outline_enabled = true
		render.outline_color = Color.YELLOW
		render.outline_width = 0.05
	
	# Configure powerup component
	var powerup = ecs.get_component(powerup_id, "Powerup")
	if powerup != null:
		powerup.powerup_type = powerup_type
		powerup.duration = data.get("duration", 0.0)
		powerup.value = data.get("value", 0.0)
		powerup.name = data.get("name", "Powerup")
		powerup.description = data.get("description", "")
	
	# Emit signal
	powerup_spawned.emit(powerup_id, powerup_type)
	
	return powerup_id


## Update active powerups
func update_active_powerups(delta: float) -> void:
	var powerup_entities = ecs.get_entities_with_component("Powerup")
	
	for entity_id in powerup_entities:
		var powerup = ecs.get_component(entity_id, "Powerup")
		if powerup == null:
			continue
		
		# Update powerup timer
		if powerup.is_active:
			powerup.current_duration -= delta
			
			if powerup.current_duration <= 0:
				deactivate_powerup(entity_id)


## Get powerup count
func get_powerup_count() -> int:
	if ecs == null:
		return 0
	
	return ecs.get_entities_with_component("Powerup").size()


## Collect powerup
func collect_powerup(powerup_id: int, player_id: int) -> bool:
	if ecs == null:
		return false
	
	var powerup = ecs.get_component(powerup_id, "Powerup")
	if powerup == null:
		return false
	
	# Check if already collected
	if powerup.is_collected:
		return false
	
	# Mark as collected
	powerup.is_collected = true
	
	# Apply powerup effect
	apply_powerup_effect(powerup_id, player_id)
	
	# Emit signal
	powerup_collected.emit(powerup_id, player_id, powerup.powerup_type)
	
	# Destroy powerup entity
	ecs.destroy_entity(powerup_id)
	
	return true


## Apply powerup effect
func apply_powerup_effect(powerup_id: int, player_id: int) -> void:
	if ecs == null:
		return
	
	var powerup = ecs.get_component(powerup_id, "Powerup")
	if powerup == null:
		return
	
	# Get powerup data
	var data = powerup_data.get(powerup.powerup_type)
	if data == null:
		return
	
	# Activate powerup on player
	activate_powerup_on_player(player_id, powerup.powerup_type, powerup.value, powerup.duration)
	
	# Emit signal
	powerup_activated.emit(powerup_id, player_id, powerup.powerup_type)


## Activate powerup on player
func activate_powerup_on_player(player_id: int, powerup_type: PowerupType, value: float, duration: float) -> void:
	if ecs == null:
		return
	
	# Check if player already has this powerup
	var player_powerups = active_powerups.get(player_id, {})
	
	# Check max stack
	var data = powerup_data.get(powerup_type)
	if data != null:
		var max_stack = data.get("max_stack", 1)
		var current_stack = player_powerups.get(powerup_type, 0)
		
		if current_stack >= max_stack:
			# Reset duration for existing powerup
			if player_powerups.has(powerup_type):
				player_powerups[powerup_type] = {
					"duration": duration,
					"value": value,
					"start_time": Time.get_unix_time_from_system()
				}
			return
	
	# Add or update powerup
	player_powerups[powerup_type] = {
		"duration": duration,
		"value": value,
		"start_time": Time.get_unix_time_from_system()
	}
	
	active_powerups[player_id] = player_powerups
	
	# Apply immediate effect
	apply_powerup_immediate(player_id, powerup_type, value)


## Apply immediate powerup effect
func apply_powerup_immediate(player_id: int, powerup_type: PowerupType, value: float) -> void:
	match powerup_type:
		PowerupType.HEALTH:
			# Heal player
			var health_system = get_node_or_null("/root/HealthSystem")
			if health_system != null:
				health_system.heal_entity(player_id, value)
			
		PowerupType.AMMO:
			# Refill ammo
			refill_player_ammo(player_id, value)
			
		PowerupType.STAMINA:
			# Restore stamina
			restore_player_stamina(player_id, value)
			
		PowerupType.ARMOR:
			# Add armor
			add_player_armor(player_id, value)
			
		PowerupType.SPEED_BOOST:
			# Boost speed
			boost_player_speed(player_id, value)
			
		PowerupType.DAMAGE_BOOST:
			# Boost damage
			boost_player_damage(player_id, value)
			
		PowerupType.CRIT_BOOST:
			# Boost crit chance
			boost_player_crit(player_id, value)
			
		PowerupType.HEADSHOT_BOOST:
			# Boost headshot damage
			boost_player_headshot(player_id, value)
			
		PowerupType.INVISIBILITY:
			# Make invisible
			set_player_invisibility(player_id, true)
			
		PowerupType.INVINCIBILITY:
			# Make invincible
			set_player_invincibility(player_id, true)
			
		PowerupType.DOUBLE_POINTS:
			# Enable double points
			enable_double_points(player_id, true)
			
		PowerupType.INSTANT_KILL:
			# Enable instant kill
			enable_instant_kill(player_id, true)
			
		PowerupType.LIFE_STEAL:
			# Enable life steal
			enable_life_steal(player_id, value)
			
		PowerupType.EXPLOSIVE_AMMO:
			# Enable explosive ammo
			enable_explosive_ammo(player_id, value)
			
		PowerupType.FIRE_AMMO:
			# Enable fire ammo
			enable_fire_ammo(player_id, value)
			
		PowerupType.ICE_AMMO:
			# Enable ice ammo
			enable_ice_ammo(player_id, value)
			
		PowerupType.POISON_AMMO:
			# Enable poison ammo
			enable_poison_ammo(player_id, value)
			
		PowerupType.NUKE:
			# Activate nuke
			activate_nuke(player_id)


## Deactivate powerup
func deactivate_powerup(entity_id: int) -> void:
	if ecs == null:
		return
	
	var powerup = ecs.get_component(entity_id, "Powerup")
	if powerup == null:
		return
	
	# Find which player has this powerup
	for player_id in active_powerups:
		if active_powerups[player_id].has(powerup.powerup_type):
			# Remove powerup
			active_powerups[player_id].erase(powerup.powerup_type)
			
			# Remove player entry if empty
			if active_powerups[player_id].size() == 0:
				active_powerups.erase(player_id)
			
			# Deactivate effect
			deactivate_powerup_on_player(player_id, powerup.powerup_type)
			
			# Emit signal
			powerup_expired.emit(entity_id, player_id, powerup.powerup_type)
			break


## Deactivate powerup on player
func deactivate_powerup_on_player(player_id: int, powerup_type: PowerupType) -> void:
	match powerup_type:
		PowerupType.SPEED_BOOST:
			reset_player_speed(player_id)
			
		PowerupType.DAMAGE_BOOST:
			reset_player_damage(player_id)
			
		PowerupType.CRIT_BOOST:
			reset_player_crit(player_id)
			
		PowerupType.HEADSHOT_BOOST:
			reset_player_headshot(player_id)
			
		PowerupType.INVISIBILITY:
			set_player_invisibility(player_id, false)
			
		PowerupType.INVINCIBILITY:
			set_player_invincibility(player_id, false)
			
		PowerupType.DOUBLE_POINTS:
			enable_double_points(player_id, false)
			
		PowerupType.INSTANT_KILL:
			enable_instant_kill(player_id, false)
			
		PowerupType.LIFE_STEAL:
			enable_life_steal(player_id, 0.0)
			
		PowerupType.EXPLOSIVE_AMMO:
			enable_explosive_ammo(player_id, 0.0)
			
		PowerupType.FIRE_AMMO:
			enable_fire_ammo(player_id, 0.0)
			
		PowerupType.ICE_AMMO:
			enable_ice_ammo(player_id, 1.0)
			
		PowerupType.POISON_AMMO:
			enable_poison_ammo(player_id, 0.0)


## Check if player has powerup
func has_powerup(player_id: int, powerup_type: PowerupType) -> bool:
	if not active_powerups.has(player_id):
		return false
	
	return active_powerups[player_id].has(powerup_type)


## Get player powerup value
func get_powerup_value(player_id: int, powerup_type: PowerupType) -> float:
	if not active_powerups.has(player_id):
		return 0.0
	
	if not active_powerups[player_id].has(powerup_type):
		return 0.0
	
	return active_powerups[player_id][powerup_type].get("value", 0.0)


## Helper functions

func refill_player_ammo(player_id: int, percentage: float) -> void:
	var ammo = ecs.get_component(player_id, "Ammo")
	if ammo != null:
		for ammo_type in ammo.current_ammo:
			ammo.current_ammo[ammo_type] = int(ammo.max_ammo[ammo_type] * percentage)


func restore_player_stamina(player_id: int, amount: float) -> void:
	var movement = ecs.get_component(player_id, "Movement")
	if movement != null:
		movement.current_stamina = min(movement.max_stamina, movement.current_stamina + amount)


func add_player_armor(player_id: int, amount: float) -> void:
	var health = ecs.get_component(player_id, "Health")
	if health != null:
		health.armor = min(100.0, health.armor + amount)


func boost_player_speed(player_id: int, multiplier: float) -> void:
	var movement = ecs.get_component(player_id, "Movement")
	if movement != null:
		movement.move_speed *= (1.0 + multiplier)
		movement.sprint_speed *= (1.0 + multiplier)


func reset_player_speed(player_id: int) -> void:
	# This would reset to base values
	# In a real implementation, we'd store base values
	pass


func boost_player_damage(player_id: int, multiplier: float) -> void:
	var weapon = ecs.get_component(player_id, "Weapon")
	if weapon != null:
		weapon.base_damage *= (1.0 + multiplier)


func reset_player_damage(player_id: int) -> void:
	# Reset to base damage
	pass


func boost_player_crit(player_id: int, multiplier: float) -> void:
	var damage = ecs.get_component(player_id, "Damage")
	if damage != null:
		damage.crit_chance = min(1.0, damage.crit_chance * multiplier)


func reset_player_crit(player_id: int) -> void:
	# Reset to base crit chance
	pass


func boost_player_headshot(player_id: int, multiplier: float) -> void:
	var damage = ecs.get_component(player_id, "Damage")
	if damage != null:
		damage.headshot_multiplier *= (1.0 + multiplier)


func reset_player_headshot(player_id: int) -> void:
	# Reset to base headshot multiplier
	pass


func set_player_invisibility(player_id: int, enabled: bool) -> void:
	var render = ecs.get_component(player_id, "Render")
	if render != null:
		render.opacity = 0.3 if enabled else 1.0


func set_player_invincibility(player_id: int, enabled: bool) -> void:
	var health = ecs.get_component(player_id, "Health")
	if health != null:
		health.invincible = enabled


func enable_double_points(player_id: int, enabled: bool) -> void:
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager != null:
		# Would need to modify game manager to track double points
		pass


func enable_instant_kill(player_id: int, enabled: bool) -> void:
	# Would need to modify damage system
	pass


func enable_life_steal(player_id: int, percentage: float) -> void:
	# Would need to modify combat system
	pass


func enable_explosive_ammo(player_id: int, radius: float) -> void:
	var weapon = ecs.get_component(player_id, "Weapon")
	if weapon != null:
		# Would need to modify weapon to have explosive effect
		pass


func enable_fire_ammo(player_id: int, dot_damage: float) -> void:
	var weapon = ecs.get_component(player_id, "Weapon")
	if weapon != null:
		# Would need to modify weapon to have fire effect
		pass


func enable_ice_ammo(player_id: int, slow_multiplier: float) -> void:
	var weapon = ecs.get_component(player_id, "Weapon")
	if weapon != null:
		# Would need to modify weapon to have ice effect
		pass


func enable_poison_ammo(player_id: int, dot_damage: float) -> void:
	var weapon = ecs.get_component(player_id, "Weapon")
	if weapon != null:
		# Would need to modify weapon to have poison effect
		pass


func activate_nuke(player_id: int) -> void:
	# Kill all enemies
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	# Get all zombie entities
	var zombie_entities = ecs.get_entities_with_component("Team")
	
	for entity_id in zombie_entities:
		var team = ecs.get_component(entity_id, "Team")
		if team != null and (team.team_name == "zombies" or team.team_name == "dogs" or team.team_name == "boss"):
			# Apply massive damage
			var health_system = get_node_or_null("/root/HealthSystem")
			if health_system != null:
				health_system.apply_damage(entity_id, 1000.0, "explosive", player_id)
	
	# Play explosion sound
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		var player_transform = ecs.get_component(player_id, "Transform")
		if player_transform != null:
			audio_manager.play_sfx("nuke_explosion", player_transform.position)
