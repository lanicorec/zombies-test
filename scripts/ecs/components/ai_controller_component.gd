class_name AIControllerComponent
extends ECSComponent

## AI Controller Component - Manages AI behavior

# AI type
@export enum AIType { ZOMBIE, DOG, BOSS, SURVIVOR, TURRET }
@export var ai_type: AIType = AIType.ZOMBIE

# Target entity
@export var target_entity_id: int = -1

# Behavior
@export enum AIBehavior { PASSIVE, AGGRESSIVE, DEFENSIVE, COWARDLY, HUNTING }
@export var behavior: AIBehavior = AIBehavior.AGGRESSIVE

# Perception
@export var perception_range: float = 20.0
@export var field_of_view: float = 90.0  # Degrees
@export var hearing_range: float = 30.0

# Memory
@export var memory_duration: float = 10.0  # How long to remember last seen target
var last_seen_position: Vector3 = Vector3.ZERO
var last_seen_time: float = 0.0

# Combat
@export var attack_range: float = 2.0
@export var attack_cooldown: float = 1.0
var attack_timer: float = 0.0

# Movement
@export var move_speed_multiplier: float = 1.0
@export var can_sprint: bool = true
@export var can_crouch: bool = false

# State
@export var is_alert: bool = false
@export var is_engaged: bool = false
@export var is_searching: bool = false

# Pathfinding
@export var use_pathfinding: bool = true
@export var path_update_interval: float = 0.5
var path: Array = []
var path_index: int = 0
var path_timer: float = 0.0

# Signals
signal target_acquired(target_id: int)
signal target_lost()
signal state_changed(new_state: String)


func _init(ai_type_param: AIType = AIType.ZOMBIE) -> void:
	ai_type = ai_type_param
	
	# Set defaults based on AI type
	match ai_type:
		AIType.ZOMBIE:
			behavior = AIBehavior.AGGRESSIVE
			perception_range = 20.0
			attack_range = 2.0
			move_speed_multiplier = 1.0
			
		AIType.DOG:
			behavior = AIBehavior.AGGRESSIVE
			perception_range = 30.0
			attack_range = 1.5
			move_speed_multiplier = 1.5
			
		AIType.BOSS:
			behavior = AIBehavior.AGGRESSIVE
			perception_range = 40.0
			attack_range = 3.0
			move_speed_multiplier = 0.8
			
		AIType.SURVIVOR:
			behavior = AIBehavior.DEFENSIVE
			perception_range = 25.0
			attack_range = 15.0
			move_speed_multiplier = 1.0
			
		AIType.TURRET:
			behavior = AIBehavior.AGGRESSIVE
			perception_range = 50.0
			attack_range = 30.0
			move_speed_multiplier = 0.0


## Update AI controller
func update(delta: float) -> void:
	# Update timers
	attack_timer = max(0, attack_timer - delta)
	path_timer += delta
	
	# Update target memory
	if last_seen_time > 0:
		last_seen_time -= delta
		if last_seen_time <= 0:
			target_entity_id = -1
			last_seen_time = 0
			target_lost.emit()
			is_engaged = false
			is_alert = false
	
	# Update pathfinding
	if use_pathfinding and path_timer >= path_update_interval:
		path_timer = 0.0
		update_path()


## Find a target
func find_target() -> int:
	if ecs_manager == null:
		return -1
	
	var my_transform = ecs_manager.get_component(_get_entity_id(), "Transform")
	var my_team = ecs_manager.get_component(_get_entity_id(), "Team")
	
	if my_transform == null or my_team == null:
		return -1
	
	# Get all potential targets
	var entities = ecs_manager.get_entities_with_component("Team")
	
	var closest_distance = INF
	var closest_entity = -1
	
	for entity_id in entities:
		if entity_id == _get_entity_id():
			continue
		
		var target_transform = ecs_manager.get_component(entity_id, "Transform")
		var target_team = ecs_manager.get_component(entity_id, "Team")
		
		if target_transform == null or target_team == null:
			continue
		
		# Check if enemy
		if not my_team.is_enemy(target_team.team_name):
			continue
		
		# Check distance
		var distance = my_transform.position.distance_to(target_transform.position)
		if distance > perception_range:
			continue
		
		# Check field of view
		if not is_in_field_of_view(target_transform.position):
			continue
		
		# Check line of sight
		if not has_line_of_sight(entity_id):
			continue
		
		# This is the closest valid target
		if distance < closest_distance:
			closest_distance = distance
			closest_entity = entity_id
	
	return closest_entity


## Check if target is in field of view
func is_in_field_of_view(target_position: Vector3) -> bool:
	if ecs_manager == null:
		return true
	
	var my_transform = ecs_manager.get_component(_get_entity_id(), "Transform")
	if my_transform == null:
		return true
	
	var to_target = (target_position - my_transform.position).normalized()
	var forward = -my_transform.rotation.to_vector()  # Assuming rotation is facing direction
	
	# Calculate angle between forward and target
	var angle = forward.angle_to(to_target)
	
	return angle <= deg_to_rad(field_of_view / 2)


## Check line of sight to target
func has_line_of_sight(target_id: int) -> bool:
	if ecs_manager == null:
		return true
	
	var my_transform = ecs_manager.get_component(_get_entity_id(), "Transform")
	var target_transform = ecs_manager.get_component(target_id, "Transform")
	
	if my_transform == null or target_transform == null:
		return true
	
	# Simple line of sight check
	# In a real implementation, this would use physics raycasting
	return true


## Set target
func set_target(entity_id: int) -> void:
	target_entity_id = entity_id
	last_seen_position = get_target_position()
	last_seen_time = memory_duration
	is_engaged = true
	is_alert = true
	target_acquired.emit(entity_id)


## Get target position
func get_target_position() -> Vector3:
	if target_entity_id == -1:
		return Vector3.ZERO
	
	if ecs_manager == null:
		return Vector3.ZERO
	
	var target_transform = ecs_manager.get_component(target_entity_id, "Transform")
	if target_transform != null:
		return target_transform.position
	
	return Vector3.ZERO


## Attack target
func attack() -> bool:
	if attack_timer > 0:
		return false
	
	if target_entity_id == -1:
		return false
	
	# Check if target is in range
	var distance = get_distance_to_target()
	if distance > attack_range:
		return false
	
	# Perform attack
	attack_timer = attack_cooldown
	
	# Get weapon or damage component
	var weapon = ecs_manager.get_component(_get_entity_id(), "Weapon")
	var damage = ecs_manager.get_component(_get_entity_id(), "Damage")
	
	if weapon != null:
		return weapon.fire()
	elif damage != null:
		damage.deal_damage(target_entity_id, "body")
		return true
	
	return false


## Get distance to target
func get_distance_to_target() -> float:
	if target_entity_id == -1:
		return INF
	
	if ecs_manager == null:
		return INF
	
	var my_transform = ecs_manager.get_component(_get_entity_id(), "Transform")
	var target_transform = ecs_manager.get_component(target_entity_id, "Transform")
	
	if my_transform == null or target_transform == null:
		return INF
	
	return my_transform.position.distance_to(target_transform.position)


## Update path to target
func update_path() -> void:
	if target_entity_id == -1:
		path.clear()
		return
	
	var target_pos = get_target_position()
	
	# Simple path: direct line to target
	var my_transform = ecs_manager.get_component(_get_entity_id(), "Transform")
	if my_transform == null:
		return
	
	path = [my_transform.position, target_pos]
	path_index = 0


## Get next path waypoint
func get_next_waypoint() -> Vector3:
	if path.size() == 0:
		return Vector3.ZERO
	
	if path_index >= path.size():
		path_index = path.size() - 1
	
	return path[path_index]


## Move to next waypoint
func move_to_next_waypoint() -> void:
	if path.size() == 0:
		return
	
	path_index = min(path_index + 1, path.size() - 1)


## Get the entity ID this component belongs to
func _get_entity_id() -> int:
	# This would be set by the ECS manager
	# For now, return -1
	return -1


func serialize() -> Dictionary:
	return {
		"ai_type": ai_type,
		"target_entity_id": target_entity_id,
		"behavior": behavior,
		"perception_range": perception_range,
		"field_of_view": field_of_view,
		"attack_range": attack_range,
		"is_alert": is_alert,
		"is_engaged": is_engaged
	}


func deserialize(data: Dictionary) -> void:
	if data.has("ai_type"):
		ai_type = data["ai_type"]
	if data.has("target_entity_id"):
		target_entity_id = data["target_entity_id"]
	if data.has("behavior"):
		behavior = data["behavior"]
	if data.has("perception_range"):
		perception_range = data["perception_range"]
	if data.has("field_of_view"):
		field_of_view = data["field_of_view"]
	if data.has("attack_range"):
		attack_range = data["attack_range"]
	if data.has("is_alert"):
		is_alert = data["is_alert"]
	if data.has("is_engaged"):
		is_engaged = data["is_engaged"]
