class_name CollisionSystem
extends ECSSystem

## Collision System - Handles collision detection between entities

# Physics server for 3D collision
var physics_server: PhysicsServer3D = null

# Space state for the current world
var space_state: RID = null


func _init() -> void:
	priority = 0  # Default priority


func set_ecs_manager(manager: ECSManager) -> void:
	super(manager)
	physics_server = PhysicsServer3D


## Update collision detection
func update(delta: float) -> void:
	if ecs_manager == null or physics_server == null:
		return
	
	# Get all entities with Collision components
	var collision_entities = ecs_manager.get_entities_with_component("Collision")
	
	# For each collision entity, check against others
	for entity_id in collision_entities:
		var collision = ecs_manager.get_component(entity_id, "Collision")
		var transform = ecs_manager.get_component(entity_id, "Transform")
		
		if collision == null or transform == null:
			continue
		
		if not collision.can_collide:
			continue
		
		# Clear previous collisions
		collision.clear_collisions()
		
		# Create collision shape for this entity
		var shape_rid = create_collision_shape(collision)
		if shape_rid == null:
			continue
		
		# Create transform for collision check
		var collision_transform = Transform3D(
			Basis.from_euler(transform.rotation) * Vector3(collision.scale.x, collision.scale.y, collision.scale.z),
			transform.position
		)
		
		# Check collision against all other entities
		for other_id in collision_entities:
			if other_id == entity_id:
				continue
			
			var other_collision = ecs_manager.get_component(other_id, "Collision")
			var other_transform = ecs_manager.get_component(other_id, "Transform")
			
			if other_collision == null or other_transform == null:
				continue
			
			if not other_collision.can_collide:
				continue
			
			# Check if collision masks match
			if (collision.collision_mask & other_collision.collision_layer) == 0:
				continue
			
			# Create other shape
			var other_shape_rid = create_collision_shape(other_collision)
			if other_shape_rid == null:
				continue
			
			var other_collision_transform = Transform3D(
				Basis.from_euler(other_transform.rotation) * Vector3(other_collision.scale.x, other_collision.scale.y, other_collision.scale.z),
				other_transform.position
			)
			
			# Perform collision check
			var result = physics_server.body_test_motion(
				shape_rid,
				collision_transform,
				Vector3.ZERO,
				0.0,
				0.0,
				other_shape_rid,
				other_collision_transform
			)
			
			if result.size() > 0:
				var collision_normal = result[0].get("normal", Vector3.UP)
				collision.add_collision(other_id, collision_normal)
				
				# Also add to other entity's collision list
				other_collision.add_collision(entity_id, -collision_normal)
			
			# Clean up shape RIDs
			physics_server.free_rid(shape_rid)
			physics_server.free_rid(other_shape_rid)


## Create a collision shape RID from component
func create_collision_shape(collision: CollisionComponent) -> RID:
	if physics_server == null:
		return null
	
	match collision.shape_type:
		CollisionComponent.CollisionShapeType.BOX:
			var box_shape = BoxShape3D.new()
			box_shape.size = collision.size
			return physics_server.box_shape_create(box_shape.size)
			
		CollisionComponent.CollisionShapeType.SPHERE:
			return physics_server.sphere_shape_create(collision.radius)
			
		CollisionComponent.CollisionShapeType.CAPSULE:
			return physics_server.capsule_shape_create(collision.radius, collision.height)
			
		_:
			return null


## Handle trigger collisions
func check_trigger_collisions() -> void:
	# Trigger collisions would be handled separately
	# This is a placeholder for trigger-based collision detection
	pass
