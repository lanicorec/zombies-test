class_name CollisionComponent
extends ECSComponent

## Collision component - handles collision detection and physics

# Collision shape type
@export enum CollisionShapeType { BOX, SPHERE, CAPSULE, MESH, AREA }
@export var shape_type: CollisionShapeType = CollisionShapeType.CAPSULE

# Collision shape parameters
@export var size: Vector3 = Vector3(1.0, 2.0, 1.0)  # For box: extents, for sphere: radius, for capsule: radius/height
@export var radius: float = 0.5
@export var height: float = 2.0

# Physics properties
@export var mass: float = 1.0
@export var friction: float = 0.4
@export var bounce: float = 0.0
@export var gravity_factor: float = 1.0

# Collision layers and masks
@export var collision_layer: int = 1
@export var collision_mask: int = 1

# Collision groups
@export var collision_groups: Array = []

# Whether this entity can collide
@export var can_collide: bool = true

# Whether this entity is a trigger
@export var is_trigger: bool = false

# Current collision state
@export var is_colliding: bool = false
@export var colliding_entities: Array = []

# Ground detection
@export var ground_normal: Vector3 = Vector3.UP

# Signals
signal collision_entered(other_entity_id: int, collision_normal: Vector3)
signal collision_exited(other_entity_id: int)
signal collision_stay(other_entity_id: int)


func _init(shape: CollisionShapeType = CollisionShapeType.CAPSULE) -> void:
	shape_type = shape


## Check if colliding with a specific entity
func is_colliding_with(entity_id: int) -> bool:
	return colliding_entities.has(entity_id)


## Add a colliding entity
func add_collision(entity_id: int, normal: Vector3 = Vector3.ZERO) -> void:
	if not colliding_entities.has(entity_id):
		colliding_entities.append(entity_id)
		is_colliding = true
		collision_entered.emit(entity_id, normal)


## Remove a colliding entity
func remove_collision(entity_id: int) -> void:
	if colliding_entities.has(entity_id):
		colliding_entities.erase(entity_id)
		collision_exited.emit(entity_id)
		if colliding_entities.size() == 0:
			is_colliding = false


## Clear all collisions
func clear_collisions() -> void:
	for entity_id in colliding_entities:
		collision_exited.emit(entity_id)
	colliding_entities.clear()
	is_colliding = false


func serialize() -> Dictionary:
	return {
		"shape_type": shape_type,
		"size": size,
		"radius": radius,
		"height": height,
		"mass": mass,
		"friction": friction,
		"bounce": bounce,
		"collision_layer": collision_layer,
		"collision_mask": collision_mask,
		"can_collide": can_collide,
		"is_trigger": is_trigger
	}


func deserialize(data: Dictionary) -> void:
	if data.has("shape_type"):
		shape_type = data["shape_type"]
	if data.has("size"):
		size = data["size"]
	if data.has("radius"):
		radius = data["radius"]
	if data.has("height"):
		height = data["height"]
	if data.has("mass"):
		mass = data["mass"]
	if data.has("friction"):
		friction = data["friction"]
	if data.has("bounce"):
		bounce = data["bounce"]
	if data.has("collision_layer"):
		collision_layer = data["collision_layer"]
	if data.has("collision_mask"):
		collision_mask = data["collision_mask"]
	if data.has("can_collide"):
		can_collide = data["can_collide"]
	if data.has("is_trigger"):
		is_trigger = data["is_trigger"]
