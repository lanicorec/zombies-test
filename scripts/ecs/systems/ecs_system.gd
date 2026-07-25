class_name ECSSystem
extends RefCounted

## Base class for all ECS systems
## Systems process entities with specific components

# Reference to the ECS manager
var ecs_manager: ECSManager = null

# Whether this system is enabled
var enabled: bool = true

# Priority of this system (lower = earlier)
var priority: int = 0


## Set the ECS manager reference
func set_ecs_manager(manager: ECSManager) -> void:
	ecs_manager = manager


## Update the system (called every frame)
func update(delta: float) -> void:
	pass


## Virtual function to get entities this system should process
## Override this in derived systems
func get_entities() -> Array:
	return []


## Virtual function to process a single entity
## Override this in derived systems
func process_entity(entity_id: int, delta: float) -> void:
	pass
