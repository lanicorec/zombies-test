class_name EnemyFactory
extends Node

## Enemy Factory - Creates different types of enemies

# ECS reference
@onready var ecs: ECSManager = get_node_or_null("/root/ECS")

# Round manager reference
@onready var round_manager: RoundManager = get_node_or_null("/root/RoundManager")

# City generator reference
@onready var city_generator: CityGenerator = get_node_or_null("/root/CityGenerator")

# Enemy types
@export enum EnemyType {
	ZOMBIE_NORMAL,
	ZOMBIE_RUNNER,
	ZOMBIE_TANK,
	ZOMBIE_SPITTER,
	ZOMBIE_EXPLODER,
	ZOMBIE_CRAWLER,
	DOG_NORMAL,
	DOG_ALPHA,
	BOSS_ZOMBIE,
	BOSS_DOOM,
	SPECIAL_INFECTED,
	SPECIAL_BLOATER,
	SPECIAL_STALKER,
	SPECIAL_CHARGER
}

# Enemy data templates
var enemy_templates: Dictionary = {}

# Signals
signal enemy_created(enemy_id: int, enemy_type: EnemyType)
signal boss_created(boss_id: int, boss_type: EnemyType)


func _ready() -> void:
	# Initialize enemy templates
	initialize_templates()


## Initialize enemy templates
func initialize_templates() -> void:
	enemy_templates = {
		EnemyType.ZOMBIE_NORMAL: {
			"name": "Normal Zombie",
			"health": 100.0,
			"speed": 3.0,
			"sprint_speed": 5.0,
			"damage": 10.0,
			"attack_range": 2.0,
			"attack_cooldown": 1.0,
			"perception_range": 20.0,
			"collision_size": Vector3(0.5, 1.8, 0.5),
			"team": "zombies",
			"model": "res://assets/models/zombies/zombie_normal.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "walk",
				AnimationComponent.AnimationState.RUN: "run",
				AnimationComponent.AnimationState.ATTACK_MELEE: "attack",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			}
		},
		
		EnemyType.ZOMBIE_RUNNER: {
			"name": "Runner Zombie",
			"health": 50.0,
			"speed": 8.0,
			"sprint_speed": 12.0,
			"damage": 5.0,
			"attack_range": 1.5,
			"attack_cooldown": 0.5,
			"perception_range": 25.0,
			"collision_size": Vector3(0.4, 1.7, 0.4),
			"team": "zombies",
			"model": "res://assets/models/zombies/zombie_runner.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "walk",
				AnimationComponent.AnimationState.RUN: "sprint",
				AnimationComponent.AnimationState.ATTACK_MELEE: "attack_fast",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "speed_boost"
		},
		
		EnemyType.ZOMBIE_TANK: {
			"name": "Tank Zombie",
			"health": 300.0,
			"speed": 1.5,
			"sprint_speed": 2.0,
			"damage": 30.0,
			"attack_range": 2.5,
			"attack_cooldown": 2.0,
			"perception_range": 15.0,
			"collision_size": Vector3(1.0, 2.2, 1.0),
			"team": "zombies",
			"model": "res://assets/models/zombies/zombie_tank.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle_heavy",
				AnimationComponent.AnimationState.WALK: "walk_heavy",
				AnimationComponent.AnimationState.RUN: "walk_heavy",
				AnimationComponent.AnimationState.ATTACK_MELEE: "attack_heavy",
				AnimationComponent.AnimationState.HIT: "hit_heavy",
				AnimationComponent.AnimationState.DEATH: "death_heavy"
			},
			"armor": 50.0,
			"special_ability": "high_armor"
		},
		
		EnemyType.ZOMBIE_SPITTER: {
			"name": "Spitter Zombie",
			"health": 80.0,
			"speed": 2.5,
			"sprint_speed": 4.0,
			"damage": 5.0,
			"attack_range": 15.0,
			"attack_cooldown": 3.0,
			"perception_range": 20.0,
			"collision_size": Vector3(0.5, 1.8, 0.5),
			"team": "zombies",
			"model": "res://assets/models/zombies/zombie_spitter.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "walk",
				AnimationComponent.AnimationState.RUN: "run",
				AnimationComponent.AnimationState.ATTACK_RANGED: "spit",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "ranged_attack",
			"projectile_type": "acid"
		},
		
		EnemyType.ZOMBIE_EXPLODER: {
			"name": "Exploder Zombie",
			"health": 60.0,
			"speed": 4.0,
			"sprint_speed": 6.0,
			"damage": 0.0,
			"attack_range": 3.0,
			"attack_cooldown": 5.0,
			"perception_range": 15.0,
			"collision_size": Vector3(0.6, 1.8, 0.6),
			"team": "zombies",
			"model": "res://assets/models/zombies/zombie_exploder.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "walk",
				AnimationComponent.AnimationState.RUN: "run",
				AnimationComponent.AnimationState.ATTACK_MELEE: "explode",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "explode_on_death",
			"explosion_radius": 8.0,
			"explosion_damage": 100.0
		},
		
		EnemyType.ZOMBIE_CRAWLER: {
			"name": "Crawler Zombie",
			"health": 40.0,
			"speed": 2.0,
			"sprint_speed": 4.0,
			"damage": 5.0,
			"attack_range": 1.0,
			"attack_cooldown": 0.3,
			"perception_range": 10.0,
			"collision_size": Vector3(0.8, 0.5, 0.8),
			"team": "zombies",
			"model": "res://assets/models/zombies/zombie_crawler.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle_crawl",
				AnimationComponent.AnimationState.WALK: "crawl",
				AnimationComponent.AnimationState.RUN: "crawl_fast",
				AnimationComponent.AnimationState.ATTACK_MELEE: "bite",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "small_size"
		},
		
		EnemyType.DOG_NORMAL: {
			"name": "Normal Dog",
			"health": 50.0,
			"speed": 8.0,
			"sprint_speed": 12.0,
			"damage": 8.0,
			"attack_range": 1.5,
			"attack_cooldown": 0.5,
			"perception_range": 30.0,
			"collision_size": Vector3(0.4, 0.6, 0.8),
			"team": "dogs",
			"model": "res://assets/models/animals/dog.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "trot",
				AnimationComponent.AnimationState.RUN: "run",
				AnimationComponent.AnimationState.ATTACK_MELEE: "bite",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "fast_movement"
		},
		
		EnemyType.DOG_ALPHA: {
			"name": "Alpha Dog",
			"health": 100.0,
			"speed": 9.0,
			"sprint_speed": 14.0,
			"damage": 15.0,
			"attack_range": 2.0,
			"attack_cooldown": 0.4,
			"perception_range": 35.0,
			"collision_size": Vector3(0.5, 0.7, 1.0),
			"team": "dogs",
			"model": "res://assets/models/animals/dog_alpha.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "trot",
				AnimationComponent.AnimationState.RUN: "run",
				AnimationComponent.AnimationState.ATTACK_MELEE: "bite",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "pack_leader",
			"pack_bonus": 1.5
		},
		
		EnemyType.BOSS_ZOMBIE: {
			"name": "Zombie Boss",
			"health": 1000.0,
			"speed": 4.0,
			"sprint_speed": 6.0,
			"damage": 50.0,
			"attack_range": 3.0,
			"attack_cooldown": 1.5,
			"perception_range": 40.0,
			"collision_size": Vector3(1.5, 2.5, 1.5),
			"team": "boss",
			"model": "res://assets/models/zombies/boss_zombie.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle_boss",
				AnimationComponent.AnimationState.WALK: "walk_boss",
				AnimationComponent.AnimationState.RUN: "run_boss",
				AnimationComponent.AnimationState.ATTACK_MELEE: "attack_boss",
				AnimationComponent.AnimationState.ATTACK_RANGED: "roar",
				AnimationComponent.AnimationState.HIT: "hit_boss",
				AnimationComponent.AnimationState.DEATH: "death_boss"
			},
			"armor": 100.0,
			"special_ability": "boss_abilities",
			"abilities": ["ground_slam", "summon_minions", "rage_mode"]
		},
		
		EnemyType.BOSS_DOOM: {
			"name": "Doom Bringer",
			"health": 2000.0,
			"speed": 3.0,
			"sprint_speed": 5.0,
			"damage": 75.0,
			"attack_range": 4.0,
			"attack_cooldown": 2.0,
			"perception_range": 50.0,
			"collision_size": Vector3(2.0, 3.0, 2.0),
			"team": "boss",
			"model": "res://assets/models/zombies/boss_doom.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle_doom",
				AnimationComponent.AnimationState.WALK: "walk_doom",
				AnimationComponent.AnimationState.RUN: "run_doom",
				AnimationComponent.AnimationState.ATTACK_MELEE: "smash",
				AnimationComponent.AnimationState.ATTACK_RANGED: "fireball",
				AnimationComponent.AnimationState.HIT: "hit_doom",
				AnimationComponent.AnimationState.DEATH: "death_doom"
			},
			"armor": 150.0,
			"special_ability": "boss_abilities",
			"abilities": ["fire_breath", "earthquake", "teleport"]
		},
		
		EnemyType.SPECIAL_INFECTED: {
			"name": "Infected",
			"health": 70.0,
			"speed": 3.5,
			"sprint_speed": 6.0,
			"damage": 12.0,
			"attack_range": 2.0,
			"attack_cooldown": 0.8,
			"perception_range": 25.0,
			"collision_size": Vector3(0.5, 1.8, 0.5),
			"team": "zombies",
			"model": "res://assets/models/zombies/infected.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "walk",
				AnimationComponent.AnimationState.RUN: "run",
				AnimationComponent.AnimationState.ATTACK_MELEE: "attack",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "infection",
			"infection_chance": 0.2
		},
		
		EnemyType.SPECIAL_BLOATER: {
			"name": "Bloater",
			"health": 150.0,
			"speed": 2.0,
			"sprint_speed": 3.0,
			"damage": 0.0,
			"attack_range": 10.0,
			"attack_cooldown": 4.0,
			"perception_range": 15.0,
			"collision_size": Vector3(1.0, 2.0, 1.0),
			"team": "zombies",
			"model": "res://assets/models/zombies/bloater.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "walk",
				AnimationComponent.AnimationState.RUN: "walk",
				AnimationComponent.AnimationState.ATTACK_RANGED: "explode",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "explode_on_attack",
			"explosion_radius": 6.0,
			"explosion_damage": 80.0
		},
		
		EnemyType.SPECIAL_STALKER: {
			"name": "Stalker",
			"health": 60.0,
			"speed": 4.0,
			"sprint_speed": 8.0,
			"damage": 20.0,
			"attack_range": 1.5,
			"attack_cooldown": 0.3,
			"perception_range": 30.0,
			"collision_size": Vector3(0.4, 1.7, 0.4),
			"team": "zombies",
			"model": "res://assets/models/zombies/stalker.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "walk",
				AnimationComponent.AnimationState.RUN: "sprint",
				AnimationComponent.AnimationState.ATTACK_MELEE: "claw",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "invisibility",
			"invisible_when_still": true
		},
		
		EnemyType.SPECIAL_CHARGER: {
			"name": "Charger",
			"health": 200.0,
			"speed": 2.0,
			"sprint_speed": 15.0,
			"damage": 40.0,
			"attack_range": 2.5,
			"attack_cooldown": 5.0,
			"perception_range": 25.0,
			"collision_size": Vector3(0.8, 2.0, 1.2),
			"team": "zombies",
			"model": "res://assets/models/zombies/charger.glb",
			"animation_library": {
				AnimationComponent.AnimationState.IDLE: "idle",
				AnimationComponent.AnimationState.WALK: "walk",
				AnimationComponent.AnimationState.RUN: "charge",
				AnimationComponent.AnimationState.ATTACK_MELEE: "impact",
				AnimationComponent.AnimationState.HIT: "hit",
				AnimationComponent.AnimationState.DEATH: "death"
			},
			"special_ability": "charge_attack",
			"charge_distance": 20.0,
			"charge_knockback": 10.0
		}
	}


## Create an enemy
func create_enemy(enemy_type: EnemyType, position: Vector3 = Vector3.ZERO, target_id: int = -1) -> int:
	if ecs == null:
		return -1
	
	# Get template
	var template = enemy_templates.get(enemy_type)
	if template == null:
		push_error("Enemy template not found for type: %d" % enemy_type)
		return -1
	
	# Create entity
	var enemy_id = ecs.create_entity()
	
	# Add components
	ecs.add_component(enemy_id, "Transform", position)
	ecs.add_component(enemy_id, "Health", template.get("health", 100.0))
	ecs.add_component(enemy_id, "Movement")
	ecs.add_component(enemy_id, "Collision")
	ecs.add_component(enemy_id, "Render")
	ecs.add_component(enemy_id, "Animation")
	ecs.add_component(enemy_id, "Team")
	ecs.add_component(enemy_id, "AIController")
	ecs.add_component(enemy_id, "NavAgent")
	ecs.add_component(enemy_id, "Damage")
	
	# Configure transform
	var transform = ecs.get_component(enemy_id, "Transform")
	if transform != null:
		transform.position = position
	
	# Configure health
	var health = ecs.get_component(enemy_id, "Health")
	if health != null:
		health.max_health = template.get("health", 100.0)
		health.current_health = health.max_health
		health.armor = template.get("armor", 0.0)
	
	# Configure movement
	var movement = ecs.get_component(enemy_id, "Movement")
	if movement != null:
		movement.move_speed = template.get("speed", 3.0)
		movement.sprint_speed = template.get("sprint_speed", 5.0)
		movement.acceleration = 10.0
		movement.deceleration = 10.0
	
	# Configure collision
	var collision = ecs.get_component(enemy_id, "Collision")
	if collision != null:
		collision.shape_type = CollisionComponent.CollisionShapeType.CAPSULE
		var size = template.get("collision_size", Vector3(0.5, 1.8, 0.5))
		collision.radius = size.x
		collision.height = size.y
		collision.collision_layer = 2  # Enemy layer
		collision.collision_mask = 1 | 4  # Collide with player and world
	
	# Configure render
	var render = ecs.get_component(enemy_id, "Render")
	if render != null:
		if ResourceLoader.exists(template.get("model", "")):
			render.mesh = load(template["model"])
			render.render_type = RenderComponent.RenderType.MESH_3D
	
	# Configure animation
	var animation = ecs.get_component(enemy_id, "Animation")
	if animation != null and template.has("animation_library"):
		animation.animation_library = template["animation_library"].duplicate()
	
	# Configure team
	var team = ecs.get_component(enemy_id, "Team")
	if team != null:
		team.team_name = template.get("team", "zombies")
		team.is_npc = true
	
	# Configure AI
	var ai = ecs.get_component(enemy_id, "AIController")
	if ai != null:
		ai.ai_type = AIControllerComponent.AIType.ZOMBIE
		ai.perception_range = template.get("perception_range", 20.0)
		ai.attack_range = template.get("attack_range", 2.0)
		ai.target_entity_id = target_id
		
		# Set behavior based on type
		match enemy_type:
			EnemyType.ZOMBIE_RUNNER, EnemyType.DOG_NORMAL, EnemyType.DOG_ALPHA, EnemyType.SPECIAL_STALKER:
				ai.behavior = AIControllerComponent.AIBehavior.AGGRESSIVE
			
			EnemyType.ZOMBIE_TANK, EnemyType.BOSS_ZOMBIE, EnemyType.BOSS_DOOM:
				ai.behavior = AIControllerComponent.AIBehavior.DEFENSIVE
			
			EnemyType.ZOMBIE_SPITTER, EnemyType.ZOMBIE_EXPLODER, EnemyType.SPECIAL_BLOATER, EnemyType.SPECIAL_CHARGER:
				ai.behavior = AIControllerComponent.AIBehavior.HUNTING
			
			_:
				ai.behavior = AIControllerComponent.AIBehavior.AGGRESSIVE
	
	# Configure damage
	var damage = ecs.get_component(enemy_id, "Damage")
	if damage != null:
		damage.base_damage = template.get("damage", 10.0)
		damage.can_headshot = false
		
		# Special abilities
		if template.has("special_ability"):
			configure_special_ability(enemy_id, template["special_ability"], template)
	
	# Apply round modifiers
	if round_manager != null:
		apply_round_modifiers(enemy_id, enemy_type)
	
	# Emit signal
	enemy_created.emit(enemy_id, enemy_type)
	
	# Check if boss
	if enemy_type == EnemyType.BOSS_ZOMBIE or enemy_type == EnemyType.BOSS_DOOM:
		boss_created.emit(enemy_id, enemy_type)
	
	return enemy_id


## Configure special ability
func configure_special_ability(enemy_id: int, ability: String, template: Dictionary) -> void:
	if ecs == null:
		return
	
	match ability:
		"speed_boost":
			# Runner zombies are faster
			var movement = ecs.get_component(enemy_id, "Movement")
			if movement != null:
				movement.move_speed *= 1.2
				movement.sprint_speed *= 1.2
				
		"high_armor":
			# Tank zombies have high armor
			var health = ecs.get_component(enemy_id, "Health")
			if health != null:
				health.armor = template.get("armor", 50.0)
				
		"ranged_attack":
			# Spitter zombies have ranged attack
			var weapon = ecs.add_component(enemy_id, "Weapon")
			if weapon != null:
				weapon.weapon_type = WeaponComponent.WeaponType.GRENADE_LAUNCHER
				weapon.base_damage = template.get("damage", 10.0)
				weapon.max_range = template.get("attack_range", 15.0)
				weapon.fire_rate = 0.5
				
		"explode_on_death":
			# Exploder zombies explode when they die
			var health = ecs.get_component(enemy_id, "Health")
			if health != null:
				health.connect("died", Callable(self, "_on_exploder_died").bind(enemy_id, template))
				
		"explode_on_attack":
			# Bloater zombies explode when attacking
			var ai = ecs.get_component(enemy_id, "AIController")
			if ai != null:
				# Would connect to attack signal
				pass
				
		"infection":
			# Infected zombies can infect players
			var damage = ecs.get_component(enemy_id, "Damage")
			if damage != null:
				damage.damage_type = DamageComponent.DamageType.POISON
				
		"pack_leader":
			# Alpha dogs boost nearby dogs
			pass  # Would be handled by AI system
			
		"boss_abilities":
			# Boss enemies have special abilities
			pass  # Would be handled by boss AI
			
		"invisibility":
			# Stalkers are hard to see when still
			var render = ecs.get_component(enemy_id, "Render")
			if render != null:
				render.opacity = 0.5
				
		"charge_attack":
			# Chargers have high speed when attacking
			var movement = ecs.get_component(enemy_id, "Movement")
			if movement != null:
				movement.sprint_speed = template.get("sprint_speed", 15.0)
				
		"fast_movement":
			# Dogs are fast
			var movement = ecs.get_component(enemy_id, "Movement")
			if movement != null:
				movement.move_speed *= 1.3
				movement.sprint_speed *= 1.3


## Apply round modifiers
func apply_round_modifiers(enemy_id: int, enemy_type: EnemyType) -> void:
	if round_manager == null:
		return
	
	# Get round modifiers
	var speed_mult = round_manager.speed_multiplier
	var health_mult = round_manager.health_multiplier
	var damage_mult = round_manager.damage_multiplier
	
	# Apply to health
	var health = ecs.get_component(enemy_id, "Health")
	if health != null:
		health.max_health *= health_mult
		health.current_health = health.max_health
		health.armor *= health_mult
	
	# Apply to movement
	var movement = ecs.get_component(enemy_id, "Movement")
	if movement != null:
		movement.move_speed *= speed_mult
		movement.sprint_speed *= speed_mult
	
	# Apply to damage
	var damage = ecs.get_component(enemy_id, "Damage")
	if damage != null:
		damage.base_damage *= damage_mult
		damage.damage_multiplier *= damage_mult
	
	# Special round modifiers
	match round_manager.current_special_round:
		RoundManager.SpecialRoundType.DOG_ROUND:
			# Dogs are faster in dog rounds
			if enemy_type == EnemyType.DOG_NORMAL or enemy_type == EnemyType.DOG_ALPHA:
				if movement != null:
					movement.move_speed *= 1.5
					movement.sprint_speed *= 1.5
				
			RoundManager.SpecialRoundType.BOSS_ROUND:
			# Boss is stronger in boss rounds
			if enemy_type == EnemyType.BOSS_ZOMBIE or enemy_type == EnemyType.BOSS_DOOM:
				if health != null:
					health.max_health *= 2.0
					health.current_health = health.max_health
					health.armor *= 2.0
				if damage != null:
					damage.base_damage *= 2.0
					
			RoundManager.SpecialRoundType.HORDE:
			# All enemies are faster in horde rounds
			if movement != null:
				movement.move_speed *= 1.3
				movement.sprint_speed *= 1.3
				
			RoundManager.SpecialRoundType.STEALTH:
			# Enemies are faster but weaker in stealth rounds
			if movement != null:
				movement.move_speed *= 1.5
				movement.sprint_speed *= 1.5
				if health != null:
					health.max_health *= 0.7
					health.current_health = health.max_health


## Get random enemy type for current round
func get_random_enemy_type() -> EnemyType:
	if round_manager == null:
		return EnemyType.ZOMBIE_NORMAL
	
	# Determine enemy types based on round
	var round = round_manager.current_round
	
	# Special rounds
	match round_manager.current_special_round:
		RoundManager.SpecialRoundType.DOG_ROUND:
			# Only dogs in dog rounds
			var dog_types = [EnemyType.DOG_NORMAL, EnemyType.DOG_ALPHA]
			return dog_types[randi() % dog_types.size()]
			
		RoundManager.SpecialRoundType.BOSS_ROUND:
			# Boss in boss rounds
			var boss_types = [EnemyType.BOSS_ZOMBIE, EnemyType.BOSS_DOOM]
			return boss_types[randi() % boss_types.size()]
			
		RoundManager.SpecialRoundType.SPECIAL_ENEMIES:
			# Special enemies in special rounds
			var special_types = [
				EnemyType.ZOMBIE_SPITTER,
				EnemyType.ZOMBIE_EXPLODER,
				EnemyType.SPECIAL_INFECTED,
				EnemyType.SPECIAL_BLOATER,
				EnemyType.SPECIAL_STALKER,
				EnemyType.SPECIAL_CHARGER
			]
			return special_types[randi() % special_types.size()]
			
		_:
			# Normal rounds - mix of enemies based on round number
			var weights: Dictionary = {}
			
			# Always include normal zombies
			weights[EnemyType.ZOMBIE_NORMAL] = 10
			
			# Add runners after round 3
			if round >= 3:
				weights[EnemyType.ZOMBIE_RUNNER] = 5
			
			# Add tanks after round 5
			if round >= 5:
				weights[EnemyType.ZOMBIE_TANK] = 3
			
			# Add spitters after round 7
			if round >= 7:
				weights[EnemyType.ZOMBIE_SPITTER] = 4
			
			# Add exploders after round 10
			if round >= 10:
				weights[EnemyType.ZOMBIE_EXPLODER] = 2
			
			# Add crawlers after round 4
			if round >= 4:
				weights[EnemyType.ZOMBIE_CRAWLER] = 3
			
			# Convert weights to array
			var types: Array = []
			var total_weight: int = 0
			for enemy_type in weights:
				total_weight += weights[enemy_type]
				for i in range(weights[enemy_type]):
					types.append(enemy_type)
			
			# Random selection
			return types[randi() % types.size()]


## Spawn enemy at random location
func spawn_random_enemy(target_id: int = -1) -> int:
	if city_generator == null:
		return -1
	
	# Get spawn position
	var spawn_pos = city_generator.get_random_zombie_spawn()
	
	# Get random enemy type
	var enemy_type = get_random_enemy_type()
	
	# Create enemy
	return create_enemy(enemy_type, spawn_pos, target_id)


## Spawn boss
func spawn_boss() -> int:
	if city_generator == null:
		return -1
	
	# Get spawn position (center of city)
	var spawn_pos = city_generator.player_spawn_point + Vector3(randf_range(-10, 10), 0, randf_range(-10, 10))
	
	# Choose boss type
	var boss_types = [EnemyType.BOSS_ZOMBIE, EnemyType.BOSS_DOOM]
	var boss_type = boss_types[randi() % boss_types.size()]
	
	# Create boss
	return create_enemy(boss_type, spawn_pos, -1)


## Exploder died callback
func _on_exploder_died(enemy_id: int, template: Dictionary) -> void:
	# Create explosion
	create_explosion(enemy_id, template.get("explosion_radius", 8.0), template.get("explosion_damage", 100.0))


## Create explosion
func create_explosion(source_id: int, radius: float, damage: float) -> void:
	if ecs == null:
		return
	
	# Get source position
	var source_transform = ecs.get_component(source_id, "Transform")
	if source_transform == null:
		return
	
	# Get all entities with Health components
	var entities = ecs.get_entities_with_component("Health")
	
	# Apply damage to all entities in radius
	for entity_id in entities:
		if entity_id == source_id:
			continue
		
		var target_transform = ecs.get_component(entity_id, "Transform")
		if target_transform == null:
			continue
		
		# Check distance
		var distance = source_transform.position.distance_to(target_transform.position)
		if distance <= radius:
			# Calculate damage falloff
			var damage_ratio = 1.0 - (distance / radius)
			var actual_damage = damage * damage_ratio
			
			# Apply damage
			var health_system = get_node_or_null("/root/HealthSystem")
			if health_system != null:
				health_system.apply_damage(entity_id, actual_damage, "explosive", source_id)
	
	# Create explosion effect
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		audio_manager.play_sfx("explosion", source_transform.position)
