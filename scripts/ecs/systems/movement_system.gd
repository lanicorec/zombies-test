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


## Update all entities with Movement components
func update(delta: float) -> void:
	if ecs_manager == null:
		return
	
	var entities = ecs_manager.get_entities_with_component("Movement")
	
	for entity_id in entities:
		var movement = ecs_manager.get_component(entity_id, "Movement")
		var transform = ecs_manager.get_component(entity_id, "Transform")
		var collision = ecs_manager.get_component(entity_id, "Collision")
		
		if movement == null or transform == null:
			continue
		
		# Update stamina
		movement.update_stamina(delta)
		
		# Apply movement based on direction
		if movement.is_moving:
			var target_velocity = movement.direction * movement.current_speed
			
			# Smooth acceleration
			var current_vel = transform.velocity
			current_vel.x = lerp(current_vel.x, target_velocity.x, movement.acceleration * delta)
			current_vel.z = lerp(current_vel.z, target_velocity.z, movement.acceleration * delta)
			
			# Preserve y velocity (for jumping/falling)
			if collision != null and not collision.is_grounded:
				current_vel.y = transform.velocity.y
			else:
				current_vel.y = 0.0
			
			transform.velocity = current_vel
			
			# Rotate towards movement direction if enabled
			if movement.rotate_towards_movement:
				var look_dir = Vector3(movement.direction.x, 0, movement.direction.z)
				if look_dir.length_squared() > 0.01:
					var target_rotation = Vector3.ZERO
					target_rotation.y = atan2(look_dir.x, look_dir.z)
					transform.rotation.y = lerp_angle(transform.rotation.y, target_rotation.y, movement.rotation_speed * delta)
			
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
			current_vel.x = lerp(current_vel.x, 0.0, movement.deceleration * delta)
			current_vel.z = lerp(current_vel.z, 0.0, movement.deceleration * delta)
			
			# Preserve y velocity
			if collision != null and not collision.is_grounded:
				current_vel.y = transform.velocity.y
			else:
				current_vel.y = 0.0
			
			transform.velocity = current_vel
