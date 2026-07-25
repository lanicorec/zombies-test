class_name AISystem
extends ECSSystem

## AI System - Manages AI behavior for zombies and NPCs

# Navigation server
var navigation_server: NavigationServer3D = null

# Path query ID
var path_query_id: int = -1


func _init() -> void:
	priority = 20  # Lower priority than combat
	navigation_server = NavigationServer3D


## Update AI system
func update(delta: float) -> void:
	if ecs_manager == null:
		return
	
	# Update GOAP agents
	update_goap_agents(delta)
	
	# Update StateTree agents
	update_state_tree_agents(delta)
	
	# Update zombie AI
	update_zombie_ai(delta)
	
	# Update survivor AI
	update_survivor_ai(delta)


## Update GOAP agents (zombies)
func update_goap_agents(delta: float) -> void:
	var goap_entities = ecs_manager.get_entities_with_component("GOAPAgent")
	
	for entity_id in goap_entities:
		var goap_agent = ecs_manager.get_component(entity_id, "GOAPAgent")
		if goap_agent != null:
			goap_agent.update(delta)


## Update StateTree agents (survivors)
func update_state_tree_agents(delta: float) -> void:
	var state_tree_entities = ecs_manager.get_entities_with_component("StateTree")
	
	for entity_id in state_tree_entities:
		var state_tree = ecs_manager.get_component(entity_id, "StateTree")
		if state_tree != null:
			state_tree.update(delta)


## Update zombie AI
func update_zombie_ai(delta: float) -> void:
	var zombie_entities = ecs_manager.get_entities_with_components(["AIController", "Movement", "Transform"])
	
	for entity_id in zombie_entities:
		var ai = ecs_manager.get_component(entity_id, "AIController")
		var movement = ecs_manager.get_component(entity_id, "Movement")
		var transform = ecs_manager.get_component(entity_id, "Transform")
		var team = ecs_manager.get_component(entity_id, "Team")
		
		if ai == null or movement == null or transform == null or team == null:
			continue
		
		# Skip if not a zombie
		if team.team_name != "zombies" and team.team_name != "dogs" and team.team_name != "boss":
			continue
		
		# Get target
		var target_id = ai.target_entity_id
		if target_id == -1:
			# Find a target
			target_id = find_target(entity_id, ai.perception_range)
			if target_id != -1:
				ai.target_entity_id = target_id
			else:
				# Wander if no target
				wander(entity_id, movement, transform)
				continue
		
		# Get target position
		var target_transform = ecs_manager.get_component(target_id, "Transform")
		if target_transform == null:
			# Target died, find new one
			ai.target_entity_id = -1
			continue
		
		var target_pos = target_transform.position
		var distance = transform.position.distance_to(target_pos)
		
		# Check if target is in attack range
		var attack_range = 2.0
		if team.team_name == "dogs":
			attack_range = 1.5
		elif team.team_name == "boss":
			attack_range = 3.0
		
		if distance <= attack_range:
			# Attack target
			attack_target(entity_id, target_id)
			movement.set_direction(Vector3.ZERO)
		else:
			# Move towards target
			var direction = (target_pos - transform.position).normalized()
			movement.set_direction(direction)
			
			# Sprint if far away
			if distance > 10.0:
				movement.set_sprinting(true)
			else:
				movement.set_sprinting(false)


## Update survivor AI
func update_survivor_ai(delta: float) -> void:
	var survivor_entities = ecs_manager.get_entities_with_components(["AIController", "Movement", "Transform", "StateTree"])
	
	for entity_id in survivor_entities:
		var ai = ecs_manager.get_component(entity_id, "AIController")
		var movement = ecs_manager.get_component(entity_id, "Movement")
		var transform = ecs_manager.get_component(entity_id, "Transform")
		var team = ecs_manager.get_component(entity_id, "Team")
		var state_tree = ecs_manager.get_component(entity_id, "StateTree")
		
		if ai == null or movement == null or transform == null or team == null or state_tree == null:
			continue
		
		# Skip if not a survivor
		if team.team_name != "survivors":
			continue
		
		# Update StateTree
		state_tree.update(delta)


## Find a target for an entity
func find_target(entity_id: int, range: float) -> int:
	if ecs_manager == null:
		return -1
	
	var my_transform = ecs_manager.get_component(entity_id, "Transform")
	var my_team = ecs_manager.get_component(entity_id, "Team")
	
	if my_transform == null or my_team == null:
		return -1
	
	# Get all entities with Team components
	var entities = ecs_manager.get_entities_with_component("Team")
	
	var closest_distance = INF
	var closest_entity = -1
	
	for target_id in entities:
		if target_id == entity_id:
			continue
		
		var target_transform = ecs_manager.get_component(target_id, "Transform")
		var target_team = ecs_manager.get_component(target_id, "Team")
		
		if target_transform == null or target_team == null:
			continue
		
		# Check if enemy
		if not my_team.is_enemy(target_team.team_name):
			continue
		
		# Check distance
		var distance = my_transform.position.distance_to(target_transform.position)
		if distance > range:
			continue
		
		# Check line of sight
		if not has_line_of_sight(entity_id, target_id):
			continue
		
		# This is the closest valid target
		if distance < closest_distance:
			closest_distance = distance
			closest_entity = target_id
	
	return closest_entity


## Check line of sight between two entities
func has_line_of_sight(entity_id: int, target_id: int) -> bool:
	if ecs_manager == null or physics_server == null:
		return true
	
	var my_transform = ecs_manager.get_component(entity_id, "Transform")
	var target_transform = ecs_manager.get_component(target_id, "Transform")
	
	if my_transform == null or target_transform == null:
		return true
	
	# Create ray from entity to target
	var from = my_transform.position + Vector3(0, 1.5, 0)  # Head height
	var to = target_transform.position + Vector3(0, 1.5, 0)
	
	# Perform raycast
	var space_state = physics_server.direct_space_state
	var query = PhysicsRayQueryParameters3D.new()
	query.from = from
	query.to = to
	query.collision_mask = 1  # World layer
	
	var result = space_state.intersect_ray(query)
	
	# If hit something, check if it's the target
	if result.size() > 0:
		var hit_position = result["position"]
		var hit_distance = from.distance_to(hit_position)
		var total_distance = from.distance_to(to)
		
		# If hit something before the target, no line of sight
		if hit_distance < total_distance * 0.95:
			return false
	
	return true


## Wander behavior for AI
func wander(entity_id: int, movement: MovementComponent, transform: TransformComponent) -> void:
	# Simple random wander
	if randf() < 0.01:  # 1% chance per frame to change direction
		var random_direction = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
		movement.set_direction(random_direction)


## Attack target
func attack_target(attacker_id: int, target_id: int) -> void:
	if ecs_manager == null:
		return
	
	var weapon = ecs_manager.get_component(attacker_id, "Weapon")
	var damage = ecs_manager.get_component(attacker_id, "Damage")
	var team = ecs_manager.get_component(attacker_id, "Team")
	
	if weapon != null:
		# Use weapon to attack
		weapon.fire()
	elif damage != null:
		# Direct damage if no weapon
		damage.deal_damage(target_id, "body")
	
	# Play attack animation
	var animation = ecs_manager.get_component(attacker_id, "Animation")
	if animation != null:
		if team.team_name == "zombies" or team.team_name == "dogs":
			animation.set_state(AnimationComponent.AnimationState.ATTACK_MELEE)
		else:
			animation.set_state(AnimationComponent.AnimationState.ATTACK_RANGED)


## Find path to target
func find_path(entity_id: int, target_position: Vector3) -> Array:
	if navigation_server == null:
		return []
	
	var transform = ecs_manager.get_component(entity_id, "Transform")
	if transform == null:
		return []
	
	# Create path query
	var start_pos = transform.position
	var end_pos = target_position
	
	# Simple straight line path for now
	# In a real implementation, this would use NavigationServer3D
	var path: Array = [start_pos, end_pos]
	
	return path


## Get the next waypoint from path
func get_next_waypoint(entity_id: int, path: Array) -> Vector3:
	if path.size() < 2:
		return Vector3.ZERO
	
	var transform = ecs_manager.get_component(entity_id, "Transform")
	if transform == null:
		return Vector3.ZERO
	
	# Find the closest waypoint ahead
	for i in range(1, path.size()):
		var waypoint = path[i]
		var prev_waypoint = path[i - 1]
		
		# Check if we've passed this segment
		var dir = (waypoint - prev_waypoint).normalized()
		var to_waypoint = (waypoint - transform.position)
		
		if dir.dot(to_waypoint.normalized()) < 0:
			continue
		
		return waypoint
	
	return path[-1]
