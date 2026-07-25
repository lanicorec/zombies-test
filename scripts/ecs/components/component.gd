class_name ECSComponent
extends RefCounted

## Base class for all ECS components
## Components are pure data containers with no logic

## Serialize component data for saving
func serialize() -> Dictionary:
	return {}


## Deserialize component data from saved state
func deserialize(data: Dictionary) -> void:
	pass
