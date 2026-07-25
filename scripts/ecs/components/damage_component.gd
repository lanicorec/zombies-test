class_name DamageComponent
extends ECSComponent

## Damage component - Manages damage dealing properties

# Base damage
@export var base_damage: float = 10.0

# Damage type
@export enum DamageType { NORMAL, PIERCING, BLUNT, FIRE, ICE, ELECTRIC, EXPLOSIVE, POISON }
@export var damage_type: DamageType = DamageType.NORMAL

# Damage multiplier based on type
@export var damage_multiplier: float = 1.0

# Critical hit chance (0-1)
@export var crit_chance: float = 0.05

# Critical hit multiplier
@export var crit_multiplier: float = 2.0

# Damage over time
@export var dot_damage: float = 0.0
@export var dot_duration: float = 0.0
@export var dot_interval: float = 1.0
var dot_timer: float = 0.0
var dot_active: bool = false

# Area of effect
@export var aoe_radius: float = 0.0
@export var aoe_falloff: bool = false

# Knockback
@export var knockback_force: float = 0.0
@export var knockback_direction: Vector3 = Vector3.ZERO

# Hit effects
@export var hit_effect: String = ""
@export var crit_effect: String = ""

# Sound effects
@export var hit_sound: String = ""
@export var crit_sound: String = ""

# Whether this weapon can headshot
@export var can_headshot: bool = false

# Headshot multiplier
@export var headshot_multiplier: float = 2.0

# Signals
signal damage_dealt(target_id: int, amount: float, damage_type: DamageType)
signal critical_hit(target_id: int, amount: float)
signal area_damage_dealt(targets: Array, total_damage: float)


func _init(damage: float = 10.0, dmg_type: DamageType = DamageType.NORMAL) -> void:
	base_damage = damage
	damage_type = dmg_type


## Calculate damage to deal
func calculate_damage(is_crit: bool = false, is_headshot: bool = false) -> float:
	var damage: float = base_damage * damage_multiplier
	
	if is_crit:
		damage *= crit_multiplier
	
	if is_headshot and can_headshot:
		damage *= headshot_multiplier
	
	return damage


## Deal damage to a target
func deal_damage(target_id: int, hit_location: String = "body") -> float:
	if ecs_manager == null:
		return 0.0
	
	# Check for critical hit
	var is_crit: bool = randf() < crit_chance
	var is_headshot: bool = hit_location == "head" and can_headshot
	
	# Calculate damage
	var damage: float = calculate_damage(is_crit, is_headshot)
	
	# Apply damage to target
	var health_system = get_node_or_null("/root/HealthSystem")
	if health_system != null:
		damage = health_system.apply_damage(target_id, damage, damage_type_to_string(damage_type), _get_entity_id(), hit_location)
	
	# Emit signals
	if is_crit:
		critical_hit.emit(target_id, damage)
	
	damage_dealt.emit(target_id, damage, damage_type)
	
	# Apply knockback
	if knockback_force > 0:
		apply_knockback(target_id)
	
	# Apply damage over time
	if dot_damage > 0 and dot_duration > 0:
		apply_dot(target_id)
	
	# Apply area of effect
	if aoe_radius > 0:
		apply_aoe_damage(target_id)
	
	return damage


## Apply knockback to target
func apply_knockback(target_id: int) -> void:
	if ecs_manager == null:
		return
	
	var movement = ecs_manager.get_component(target_id, "Movement")
	if movement != null:
		movement.velocity += knockback_direction * knockback_force


## Apply damage over time
func apply_dot(target_id: int) -> void:
	if dot_active:
		return
	
	dot_active = true
	dot_timer = 0.0
	
	# This would be handled by the health system or a separate DOT system
	# For now, we'll just apply the DOT directly
	var remaining_duration = dot_duration
	
	while remaining_duration > 0:
		# Wait for interval
		await get_tree().create_timer(dot_interval).timeout
		
		# Apply DOT damage
		var health_system = get_node_or_null("/root/HealthSystem")
		if health_system != null:
			health_system.apply_damage(target_id, dot_damage, "dot", _get_entity_id())
		
		remaining_duration -= dot_interval
		dot_active = false


## Apply area of effect damage
func apply_aoe_damage(exclude_target: int = -1) -> void:
	if ecs_manager == null or aoe_radius <= 0:
		return
	
	# Get all entities with Health components
	var entities = ecs_manager.get_entities_with_component("Health")
	var my_transform = ecs_manager.get_component(_get_entity_id(), "Transform")
	
	if my_transform == null:
		return
	
	var total_damage: float = 0.0
	var hit_targets: Array = []
	
	for entity_id in entities:
		if entity_id == _get_entity_id() or entity_id == exclude_target:
			continue
		
		var target_transform = ecs_manager.get_component(entity_id, "Transform")
		if target_transform == null:
			continue
		
		# Check distance
		var distance = my_transform.position.distance_to(target_transform.position)
		if distance <= aoe_radius:
			# Calculate falloff
			var damage_ratio: float = 1.0
			if aoe_falloff:
				damage_ratio = 1.0 - (distance / aoe_radius)
			
			var aoe_damage: float = base_damage * damage_multiplier * damage_ratio
			
			# Apply damage
			var health_system = get_node_or_null("/root/HealthSystem")
			if health_system != null:
				var actual_damage = health_system.apply_damage(entity_id, aoe_damage, "aoe", _get_entity_id())
				total_damage += actual_damage
				hit_targets.append(entity_id)
	
	if hit_targets.size() > 0:
		area_damage_dealt.emit(hit_targets, total_damage)


## Convert damage type to string
func damage_type_to_string(dmg_type: DamageType) -> String:
	match dmg_type:
		DamageType.NORMAL:
			return "normal"
		DamageType.PIERCING:
			return "piercing"
		DamageType.BLUNT:
			return "blunt"
		DamageType.FIRE:
			return "fire"
		DamageType.ICE:
			return "ice"
		DamageType.ELECTRIC:
			return "electric"
		DamageType.EXPLOSIVE:
			return "explosive"
		DamageType.POISON:
			return "poison"
		_:
			return "normal"


## Get the entity ID this component belongs to
func _get_entity_id() -> int:
	# This would be set by the ECS manager
	# For now, return -1
	return -1


func serialize() -> Dictionary:
	return {
		"base_damage": base_damage,
		"damage_type": damage_type,
		"damage_multiplier": damage_multiplier,
		"crit_chance": crit_chance,
		"crit_multiplier": crit_multiplier,
		"dot_damage": dot_damage,
		"dot_duration": dot_duration,
		"dot_interval": dot_interval,
		"aoe_radius": aoe_radius,
		"aoe_falloff": aoe_falloff,
		"knockback_force": knockback_force,
		"can_headshot": can_headshot,
		"headshot_multiplier": headshot_multiplier
	}


func deserialize(data: Dictionary) -> void:
	if data.has("base_damage"):
		base_damage = data["base_damage"]
	if data.has("damage_type"):
		damage_type = data["damage_type"]
	if data.has("damage_multiplier"):
		damage_multiplier = data["damage_multiplier"]
	if data.has("crit_chance"):
		crit_chance = data["crit_chance"]
	if data.has("crit_multiplier"):
		crit_multiplier = data["crit_multiplier"]
	if data.has("dot_damage"):
		dot_damage = data["dot_damage"]
	if data.has("dot_duration"):
		dot_duration = data["dot_duration"]
	if data.has("dot_interval"):
		dot_interval = data["dot_interval"]
	if data.has("aoe_radius"):
		aoe_radius = data["aoe_radius"]
	if data.has("aoe_falloff"):
		aoe_falloff = data["aoe_falloff"]
	if data.has("knockback_force"):
		knockback_force = data["knockback_force"]
	if data.has("can_headshot"):
		can_headshot = data["can_headshot"]
	if data.has("headshot_multiplier"):
		headshot_multiplier = data["headshot_multiplier"]
