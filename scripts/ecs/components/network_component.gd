class_name NetworkComponent
extends ECSComponent

## Network Component - Manages network synchronization for entities

# Player ID (for players)
@export var player_id: int = -1

# Whether this is the local player
@export var is_local: bool = false

# Network ownership
@export var owner_id: int = -1

# Sync settings
@export var sync_transform: bool = true
@export var sync_health: bool = true
@export var sync_movement: bool = true
@export var sync_animation: bool = true

# Sync frequency
@export var sync_interval: float = 0.1
var sync_timer: float = 0.0

# Dirty flags (what needs to be synced)
@export var dirty_transform: bool = false
@export var dirty_health: bool = false
@export var dirty_movement: bool = false
@export var dirty_animation: bool = false

# Last synced data
var last_transform: Dictionary = {}
var last_health: float = 0.0
var last_movement: Dictionary = {}
var last_animation: int = 0

# Network ID (unique across network)
@export var network_id: int = -1

# Signals
signal sync_requested()
signal data_received(data: Dictionary)


func _init(player_id_param: int = -1) -> void:
	player_id = player_id_param


## Update network component
func update(delta: float) -> void:
	if not is_local:
		return
	
	# Update sync timer
	sync_timer += delta
	
	# Check if need to sync
	if sync_timer >= sync_interval:
		sync_timer = 0.0
		
		# Check what needs syncing
		var needs_sync = false
		
		if sync_transform and dirty_transform:
			needs_sync = true
			
		if sync_health and dirty_health:
			needs_sync = true
			
		if sync_movement and dirty_movement:
			needs_sync = true
			
		if sync_animation and dirty_animation:
			needs_sync = true
		
		if needs_sync:
			sync_requested.emit()


## Mark transform as dirty
func set_transform_dirty() -> void:
	dirty_transform = true


## Mark health as dirty
func set_health_dirty() -> void:
	dirty_health = true


## Mark movement as dirty
func set_movement_dirty() -> void:
	dirty_movement = true


## Mark animation as dirty
func set_animation_dirty() -> void:
	dirty_animation = true


## Get sync data
func get_sync_data() -> Dictionary:
	var data: Dictionary = {}
	
	if sync_transform and dirty_transform:
		var transform = ecs_manager.get_component(_get_entity_id(), "Transform")
		if transform != null:
			data["transform"] = {
				"position": transform.position,
				"rotation": transform.rotation,
				"velocity": transform.velocity
			}
			dirty_transform = false
			last_transform = data["transform"].duplicate()
	
	if sync_health and dirty_health:
		var health = ecs_manager.get_component(_get_entity_id(), "Health")
		if health != null:
			data["health"] = {
				"current": health.current_health,
				"max": health.max_health,
				"is_dead": health.is_dead
			}
			dirty_health = false
			last_health = health.current_health
	
	if sync_movement and dirty_movement:
		var movement = ecs_manager.get_component(_get_entity_id(), "Movement")
		if movement != null:
			data["movement"] = {
				"direction": movement.direction,
				"is_moving": movement.is_moving,
				"is_sprinting": movement.is_sprinting,
				"is_crouching": movement.is_crouching,
				"is_grounded": movement.is_grounded
			}
			dirty_movement = false
			last_movement = data["movement"].duplicate()
	
	if sync_animation and dirty_animation:
		var animation = ecs_manager.get_component(_get_entity_id(), "Animation")
		if animation != null:
			data["animation"] = {
				"state": animation.current_state
			}
			dirty_animation = false
			last_animation = animation.current_state
	
	return data


## Apply sync data
func apply_sync_data(data: Dictionary) -> void:
	if data.has("transform"):
		var transform = ecs_manager.get_component(_get_entity_id(), "Transform")
		if transform != null:
			transform.position = data["transform"].get("position", transform.position)
			transform.rotation = data["transform"].get("rotation", transform.rotation)
			transform.velocity = data["transform"].get("velocity", transform.velocity)
	
	if data.has("health"):
		var health = ecs_manager.get_component(_get_entity_id(), "Health")
		if health != null:
			health.current_health = data["health"].get("current", health.current_health)
			health.max_health = data["health"].get("max", health.max_health)
			health.is_dead = data["health"].get("is_dead", health.is_dead)
	
	if data.has("movement"):
		var movement = ecs_manager.get_component(_get_entity_id(), "Movement")
		if movement != null:
			movement.direction = data["movement"].get("direction", movement.direction)
			movement.is_moving = data["movement"].get("is_moving", movement.is_moving)
			movement.is_sprinting = data["movement"].get("is_sprinting", movement.is_sprinting)
			movement.is_crouching = data["movement"].get("is_crouching", movement.is_crouching)
			movement.is_grounded = data["movement"].get("is_grounded", movement.is_grounded)
	
	if data.has("animation"):
		var animation = ecs_manager.get_component(_get_entity_id(), "Animation")
		if animation != null:
			animation.set_state(data["animation"].get("state", animation.current_state))


## Get the entity ID this component belongs to
func _get_entity_id() -> int:
	# This would be set by the ECS manager
	# For now, return -1
	return -1


func serialize() -> Dictionary:
	return {
		"player_id": player_id,
		"is_local": is_local,
		"owner_id": owner_id,
		"network_id": network_id,
		"sync_transform": sync_transform,
		"sync_health": sync_health,
		"sync_movement": sync_movement,
		"sync_animation": sync_animation
	}


func deserialize(data: Dictionary) -> void:
	if data.has("player_id"):
		player_id = data["player_id"]
	if data.has("is_local"):
		is_local = data["is_local"]
	if data.has("owner_id"):
		owner_id = data["owner_id"]
	if data.has("network_id"):
		network_id = data["network_id"]
	if data.has("sync_transform"):
		sync_transform = data["sync_transform"]
	if data.has("sync_health"):
		sync_health = data["sync_health"]
	if data.has("sync_movement"):
		sync_movement = data["sync_movement"]
	if data.has("sync_animation"):
		sync_animation = data["sync_animation"]
