class_name CombatSystem
extends ECSSystem

## Combat System - Handles combat interactions between entities

# Reference to physics server
var physics_server: PhysicsServer3D = null


func _init() -> void:
	priority = 10  # Lower priority than movement
	physics_server = PhysicsServer3D


## Update combat system
func update(delta: float) -> void:
	if ecs_manager == null:
		return
	
	# Update all weapons
	update_weapons(delta)
	
	# Check for hits
	check_projectile_hits()
	
	# Check for melee hits
	check_melee_hits()


## Update all weapons
func update_weapons(delta: float) -> void:
	var weapon_entities = ecs_manager.get_entities_with_component("Weapon")
	
	for entity_id in weapon_entities:
		var weapon = ecs_manager.get_component(entity_id, "Weapon")
		if weapon != null:
			weapon.update(delta)


## Check for projectile hits
func check_projectile_hits() -> void:
	var projectile_entities = ecs_manager.get_entities_with_components(["Transform", "Collision", "Damage", "Team"])
	
	for entity_id in projectile_entities:
		var transform = ecs_manager.get_component(entity_id, "Transform")
		var collision = ecs_manager.get_component(entity_id, "Collision")
		var damage = ecs_manager.get_component(entity_id, "Damage")
		var team = ecs_manager.get_component(entity_id, "Team")
		
		if transform == null or collision == null or damage == null or team == null:
			continue
		
		# Check if projectile has hit something
		if collision.is_colliding:
			for colliding_id in collision.colliding_entities:
				# Don't hit owner
				var owner_id = get_projectile_owner(entity_id)
				if colliding_id == owner_id:
					continue
				
				# Check if enemy
				var target_team = ecs_manager.get_component(colliding_id, "Team")
				if target_team != null and team.is_enemy(target_team.team_name):
					# Apply damage
					var hit_location = determine_hit_location(colliding_id, transform.position)
					damage.deal_damage(colliding_id, hit_location)
					
					# Create hit effect
					create_hit_effect(transform.position)
				
					# Destroy projectile
					ecs_manager.destroy_entity(entity_id)
					return
			
			# If hit something else (wall, etc.), destroy projectile
			ecs_manager.destroy_entity(entity_id)


## Check for melee hits
func check_melee_hits() -> void:
	# Melee hits are handled by the weapon component itself
	# This is a placeholder for any additional melee hit detection
	pass


## Get the owner of a projectile
func get_projectile_owner(projectile_id: int) -> int:
	# This would be stored in the projectile entity
	# For now, we'll check for an owner component
	var owner_comp = ecs_manager.get_component(projectile_id, "Owner")
	if owner_comp != null:
		return owner_comp.owner_id
	
	return -1


## Determine hit location on target
func determine_hit_location(target_id: int, hit_position: Vector3) -> String:
	if ecs_manager == null:
		return "body"
	
	var target_transform = ecs_manager.get_component(target_id, "Transform")
	var target_collision = ecs_manager.get_component(target_id, "Collision")
	
	if target_transform == null or target_collision == null:
		return "body"
	
	# Calculate relative position
	var relative_pos = hit_position - target_transform.position
	
	# Check height for headshot
	if target_collision.shape_type == CollisionComponent.CollisionShapeType.CAPSULE:
		var head_height = target_collision.height * 0.8  # Top 20% is head
		if relative_pos.y > head_height:
			return "head"
	
	# Check for limb hits (simplified)
	var size = target_collision.size
	if abs(relative_pos.x) > size.x * 0.3:
		return "arm"
	if abs(relative_pos.z) > size.z * 0.3:
		return "leg"
	
	return "body"


## Create a hit effect
func create_hit_effect(position: Vector3) -> void:
	# This would create a visual effect at the hit position
	# For now, this is a placeholder
	pass


## Apply damage from one entity to another
func apply_damage(attacker_id: int, target_id: int, amount: float, damage_type: String = "normal", hit_location: String = "body") -> float:
	if ecs_manager == null:
		return 0.0
	
	# Get attacker's team
	var attacker_team = ecs_manager.get_component(attacker_id, "Team")
	var target_team = ecs_manager.get_component(target_id, "Team")
	
	# Check if teams are enemies
	if attacker_team != null and target_team != null:
		if not attacker_team.is_enemy(target_team.team_name):
			return 0.0  # Friendly fire prevention
	
	# Apply damage through health system
	var health_system = get_node_or_null("/root/HealthSystem")
	if health_system != null:
		return health_system.apply_damage(target_id, amount, damage_type, attacker_id, hit_location)
	
	return 0.0


## Check if entity can attack
func can_attack(entity_id: int) -> bool:
	if ecs_manager == null:
		return false
	
	var weapon = ecs_manager.get_component(entity_id, "Weapon")
	if weapon == null:
		return false
	
	return weapon.can_fire and not weapon.is_reloading


## Perform an attack
func perform_attack(entity_id: int) -> bool:
	if ecs_manager == null:
		return false
	
	var weapon = ecs_manager.get_component(entity_id, "Weapon")
	if weapon == null:
		return false
	
	return weapon.fire()


## Get attack range for entity
func get_attack_range(entity_id: int) -> float:
	if ecs_manager == null:
		return 0.0
	
	var weapon = ecs_manager.get_component(entity_id, "Weapon")
	if weapon != null:
		if weapon.weapon_type == WeaponComponent.WeaponType.MELEE:
			return weapon.melee_range
		else:
			return weapon.max_range
	
	# Default melee range
	return 2.0


## Get damage for entity
func get_damage(entity_id: int) -> float:
	if ecs_manager == null:
		return 0.0
	
	var weapon = ecs_manager.get_component(entity_id, "Weapon")
	if weapon != null:
		return weapon.base_damage
	
	# Default damage
	return 10.0
