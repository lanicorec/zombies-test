class_name HealthSystem
extends ECSSystem

## Health System - Updates health components and handles damage


func _init() -> void:
	priority = 50  # Medium priority


## Update all entities with Health components
func update(delta: float) -> void:
	if ecs_manager == null:
		return
	
	var entities = ecs_manager.get_entities_with_component("Health")
	
	for entity_id in entities:
		var health = ecs_manager.get_component(entity_id, "Health")
		
		if health == null:
			continue
		
		# Update health component (regeneration, invincibility timers)
		health.update(delta)
		
		# Check for death and handle cleanup
		if health.is_dead:
			handle_death(entity_id, health)


## Handle entity death
func handle_death(entity_id: int, health: HealthComponent) -> void:
	# Emit death signal
	# This would be handled by the entity itself or other systems
	
	# Remove from collision system
	var collision = ecs_manager.get_component(entity_id, "Collision")
	if collision != null:
		collision.can_collide = false
		collision.clear_collisions()
	
	# Stop movement
	var movement = ecs_manager.get_component(entity_id, "Movement")
	if movement != null:
		movement.is_moving = false
		movement.direction = Vector3.ZERO
	
	# Play death animation
	var animation = ecs_manager.get_component(entity_id, "Animation")
	if animation != null:
		animation.set_state(AnimationComponent.AnimationState.DEATH)
		animation.set_loop(false)


## Apply damage to an entity
func apply_damage(entity_id: int, amount: float, damage_type: String = "normal", source_id: int = -1, hit_location: String = "body") -> float:
	if ecs_manager == null:
		return 0.0
	
	var health = ecs_manager.get_component(entity_id, "Health")
	
	if health == null:
		return 0.0
	
	# Check if source and target are on the same team
	var source_team = get_team(source_id)
	var target_team = get_team(entity_id)
	
	if source_team != null and target_team != null and source_team == target_team:
		return 0.0  # Friendly fire prevention
	
	return health.take_damage(amount, damage_type, source_id, hit_location)


## Heal an entity
func heal_entity(entity_id: int, amount: float, source_id: int = -1) -> float:
	if ecs_manager == null:
		return 0.0
	
	var health = ecs_manager.get_component(entity_id, "Health")
	
	if health == null:
		return 0.0
	
	return health.heal(amount, source_id)


## Get team of an entity
func get_team(entity_id: int) -> String:
	if ecs_manager == null:
		return null
	
	var team = ecs_manager.get_component(entity_id, "Team")
	if team != null:
		return team.team_name
	
	return null


## Kill an entity
func kill_entity(entity_id: int, killer_id: int = -1) -> void:
	if ecs_manager == null:
		return
	
	var health = ecs_manager.get_component(entity_id, "Health")
	
	if health != null:
		health.die(killer_id)
