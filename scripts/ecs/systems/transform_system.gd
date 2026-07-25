class_name TransformSystem
extends ECSSystem

## Transform System - Updates entity transforms

# Reference to the scene tree for 3D nodes
var scene_tree: SceneTree = null


func _init() -> void:
	priority = -100  # High priority - should run first


func set_ecs_manager(manager: ECSManager) -> void:
	super(manager)
	# Get scene tree reference
	if get_tree() != null:
		scene_tree = get_tree()


## Update all entities with Transform components
func update(delta: float) -> void:
	if ecs_manager == null:
		return
	
	var entities = ecs_manager.get_entities_with_component("Transform")
	
	for entity_id in entities:
		var transform = ecs_manager.get_component(entity_id, "Transform")
		if transform == null:
			continue
		
		# Update transform based on velocity
		if transform.velocity.length_squared() > 0.01:
			transform.position += transform.velocity * delta
			transform.dirty = true
		
		# Apply gravity if needed (simple gravity simulation)
		var movement = ecs_manager.get_component(entity_id, "Movement")
		if movement != null and not movement.is_grounded:
			transform.velocity.y -= movement.gravity * movement.gravity_scale * delta
		
		# Update rotation from angular velocity
		if transform.angular_velocity.length_squared() > 0.01:
			transform.rotation += transform.angular_velocity * delta
			transform.dirty = true
		
		# Sync with actual Godot nodes if they exist
		sync_to_node(entity_id, transform)


## Sync transform component to actual Godot node
func sync_to_node(entity_id: int, transform: TransformComponent) -> void:
	# This would be implemented to sync with actual nodes in the scene
	# For now, this is a placeholder
	pass
