class_name MovementSystem
extends ECSSystem

## Movement System - Handles entity movement logic

# Reference to input map for player movement
var input_map: InputMap = null


func _init() -> void:
	priority = -50  # Medium-high priority


func set_ecs_manager(manager: ECSManager) -> void:
	super(manager)
	if get_tree() != null:
		input_map = get_tree().root.get_node_or_null("InputMap")


## Update all entities with Movement components (optimized)
func update(delta: float) -> void:
	if ecs_manager == null:
		return
	
	var entities = ecs_manager.get_entities_with_component("Movement")
	
	if entities.is_empty():
		return
	
	for entity_id in entities:
		var movement = ecs_manager.get_component(entity_id, "Movement")
		var transform = ecs_manager.get_component(entity_id, "Transform")
		
		if movement == null or transform == null:
			continue
		
		# Update stamina
		movement.update_stamina(delta)
		
		# Cache frequently accessed values
		var current_speed = movement.current_speed
		var direction = movement.direction
		var is_moving = movement.is_moving
		
		# Apply movement based on direction
		if is_moving:
			var target_velocity = direction * current_speed
			
			# Smooth acceleration using inline lerp for performance
			var current_vel = transform.velocity
			var accel_factor = movement.acceleration * delta
			
			current_vel.x = current_vel.x + (target_velocity.x - current_vel.x) * accel_factor
			current_vel.z = current_vel.z + (target_velocity.z - current_vel.z) * accel_factor
			
			# Preserve y velocity (for jumping/falling)
			var collision = ecs_manager.get_component(entity_id, "Collision")
			if collision != null and not collision.is_grounded:
				current_vel.y = transform.velocity.y
			else:
				current_vel.y = 0.0
			
			transform.velocity = current_vel
			
			# Rotate towards movement direction if enabled
			if movement.rotate_towards_movement:
				var look_dir = Vector3(direction.x, 0, direction.z)
				if look_dir.length_squared() > 0.01:
					var target_rotation_y = atan2(look_dir.x, look_dir.z)
					transform.rotation.y = lerp_angle(transform.rotation.y, target_rotation_y, movement.rotation_speed * delta)
			
			# Handle jumping
			if movement.is_jumping:
				transform.velocity.y = movement.jump_force
				movement.is_jumping = false
			
			# Ground check
			if collision != null:
				# Simple ground check - would use physics in actual implementation
				if transform.velocity.y <= 0 and (collision.is_colliding or transform.position.y <= 0):
					movement.land()
					transform.velocity.y = 0
					transform.position.y = max(transform.position.y, 0)
		else:
			# Decelerate when not moving
			var current_vel = transform.velocity
			var decel_factor = movement.deceleration * delta
			
			current_vel.x = current_vel.x * (1.0 - decel_factor)
			current_vel.z = current_vel.z * (1.0 - decel_factor)
			
			# Preserve y velocity
			var collision = ecs_manager.get_component(entity_id, "Collision")
			if collision != null and not collision.is_grounded:
				current_vel.y = transform.velocity.y
			else:
				current_vel.y = 0.0
			
			transform.velocity = current_vel
