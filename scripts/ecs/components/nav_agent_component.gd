class_name NavAgentComponent
extends ECSComponent

## Navigation Agent Component - Handles pathfinding and navigation

# Navigation server
var navigation_server: NavigationServer3D = null

# Path
@export var path: Array = []
@export var current_waypoint_index: int = 0

# Pathfinding settings
@export var path_update_interval: float = 0.5
@export var path_lookup_radius: float = 1.0
@export var avoid_obstacles: bool = true

# Movement settings
@export var move_speed: float = 5.0
@export var rotation_speed: float = 10.0
@export var stop_distance: float = 0.5

# Path query ID
var path_query_id: int = -1

# Pathfinding state
@export var is_navigating: bool = false
@export var path_valid: bool = false

# Avoidance
@export var avoidance_radius: float = 1.0
@export var avoidance_force: float = 5.0

# Signals
signal path_found(path: Array)
signal path_failed()
signal waypoint_reached(waypoint_index: int)
signal destination_reached()


func _init() -> void:
	navigation_server = NavigationServer3D


## Update navigation agent
func update(delta: float) -> void:
	if not is_navigating:
		return
	
	# Update path following
	follow_path(delta)


## Set destination
func set_destination(destination: Vector3) -> void:
	# Clear current path
	path.clear()
	current_waypoint_index = 0
	
	# Request new path
	request_path(destination)


## Request path to destination
func request_path(destination: Vector3) -> void:
	if navigation_server == null:
		return
	
	var my_transform = ecs_manager.get_component(_get_entity_id(), "Transform")
	if my_transform == null:
		return
	
	# Create path query
	var start_pos = my_transform.position
	var end_pos = destination
	
	# Simple straight line path for now
	# In a real implementation, this would use NavigationServer3D
	path = [start_pos, end_pos]
	current_waypoint_index = 0
	path_valid = true
	is_navigating = true
	
	path_found.emit(path)


## Follow the current path
func follow_path(delta: float) -> void:
	if path.size() == 0:
		is_navigating = false
		return
	
	if current_waypoint_index >= path.size():
		# Reached destination
		is_navigating = false
		destination_reached.emit()
		return
	
	var my_transform = ecs_manager.get_component(_get_entity_id(), "Transform")
	var movement = ecs_manager.get_component(_get_entity_id(), "Movement")
	
	if my_transform == null or movement == null:
		return
	
	var current_waypoint = path[current_waypoint_index]
	var distance_to_waypoint = my_transform.position.distance_to(current_waypoint)
	
	# Check if reached waypoint
	if distance_to_waypoint <= stop_distance:
		waypoint_reached.emit(current_waypoint_index)
		current_waypoint_index += 1
		
		if current_waypoint_index >= path.size():
			is_navigating = false
			destination_reached.emit()
			return
		
		# Get next waypoint
		current_waypoint = path[current_waypoint_index]
		
	# Move towards waypoint
	var direction = (current_waypoint - my_transform.position).normalized()
	movement.set_direction(direction)


## Get current waypoint
func get_current_waypoint() -> Vector3:
	if path.size() == 0 or current_waypoint_index >= path.size():
		return Vector3.ZERO
	
	return path[current_waypoint_index]


## Get next waypoint
func get_next_waypoint() -> Vector3:
	if path.size() == 0:
		return Vector3.ZERO
	
	var next_index = min(current_waypoint_index + 1, path.size() - 1)
	return path[next_index]


## Stop navigation
func stop() -> void:
	is_navigating = false
	path.clear()
	current_waypoint_index = 0


## Avoid obstacles
func avoid_obstacles(delta: float) -> Vector3:
	# This would implement obstacle avoidance
	# For now, return zero vector
	return Vector3.ZERO


## Get the entity ID this component belongs to
func _get_entity_id() -> int:
	# This would be set by the ECS manager
	# For now, return -1
	return -1


func serialize() -> Dictionary:
	return {
		"path": path,
		"current_waypoint_index": current_waypoint_index,
		"is_navigating": is_navigating,
		"path_valid": path_valid
	}


func deserialize(data: Dictionary) -> void:
	if data.has("path"):
		path = data["path"]
	if data.has("current_waypoint_index"):
		current_waypoint_index = data["current_waypoint_index"]
	if data.has("is_navigating"):
		is_navigating = data["is_navigating"]
	if data.has("path_valid"):
		path_valid = data["path_valid"]
