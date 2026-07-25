class_name TransformComponent
extends ECSComponent

## Transform component - stores position, rotation, scale

@export var position: Vector3 = Vector3.ZERO
@export var rotation: Vector3 = Vector3.ZERO
@export var scale: Vector3 = Vector3.ONE

# For 2D games
@export var position_2d: Vector2 = Vector2.ZERO
@export var rotation_2d: float = 0.0
@export var scale_2d: Vector2 = Vector2.ONE

# Velocity for physics
@export var velocity: Vector3 = Vector3.ZERO
@export var angular_velocity: Vector3 = Vector3.ZERO

# Parent entity ID (for hierarchy)
@export var parent_id: int = -1

# Dirty flag for transform changes
var dirty: bool = false


func _init(pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> void:
	position = pos
	rotation = rot
	scale = scl


func serialize() -> Dictionary:
	return {
		"position": position,
		"rotation": rotation,
		"scale": scale,
		"velocity": velocity,
		"angular_velocity": angular_velocity,
		"parent_id": parent_id
	}


func deserialize(data: Dictionary) -> void:
	if data.has("position"):
		position = data["position"]
	if data.has("rotation"):
		rotation = data["rotation"]
	if data.has("scale"):
		scale = data["scale"]
	if data.has("velocity"):
		velocity = data["velocity"]
	if data.has("angular_velocity"):
		angular_velocity = data["angular_velocity"]
	if data.has("parent_id"):
		parent_id = data["parent_id"]
