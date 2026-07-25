class_name WeaponComponent
extends ECSComponent

## Weapon component - Manages weapon properties and firing

# Weapon type
@export enum WeaponType { PISTOL, RIFLE, SHOTGUN, SNIPER, MELEE, GRENADE_LAUNCHER, FLAME_THROWER }
@export var weapon_type: WeaponType = WeaponType.PISTOL

# Weapon name
@export var weapon_name: String = "Pistol"

# Ammo
@export var max_ammo: int = 12
@export var current_ammo: int = 12
@export var max_reserve: int = 100
@export var current_reserve: int = 100
@export var ammo_per_shot: int = 1

# Firing
@export var fire_rate: float = 0.5  # Shots per second
@export var can_fire: bool = true
@export var is_firing: bool = false
@export var is_reloading: bool = false
var fire_timer: float = 0.0

# Reload
@export var reload_time: float = 1.5
var reload_timer: float = 0.0

# Accuracy
@export var accuracy: float = 0.95  # 0-1, higher is more accurate
@export var spread: float = 0.05  # Spread angle in radians
@export var recoil: float = 0.1  # Recoil per shot
@export var current_recoil: float = 0.0

# Range
@export var max_range: float = 100.0
@export var effective_range: float = 50.0

# Damage
@export var base_damage: float = 20.0
@export var damage_falloff: float = 0.5  # Damage reduction at max range

# Projectile
@export var projectile_speed: float = 50.0
@export var projectile_gravity: float = 0.0
@export var num_projectiles: int = 1

# Melee
@export var melee_range: float = 2.0
@export var melee_damage: float = 30.0
@export var melee_cooldown: float = 0.5
var melee_timer: float = 0.0

# Weapon state
@export var is_equipped: bool = false
@export var is_zoomed: bool = false

# Attachments
@export var has_silencer: bool = false
@export var has_scope: bool = false
@export var has_extended_mag: bool = false

# Signals
signal fired()
signal reloaded()
signal ammo_changed(new_ammo: int, new_reserve: int)
signal weapon_switched(new_weapon: WeaponComponent)
signal out_of_ammo()
signal reload_started()
signal reload_finished()
signal zoom_changed(is_zoomed: bool)


func _init(weapon_type_param: WeaponType = WeaponType.PISTOL) -> void:
	weapon_type = weapon_type_param
	
	# Set default values based on weapon type
	match weapon_type:
		WeaponType.PISTOL:
			weapon_name = "Pistol"
			max_ammo = 12
			current_ammo = 12
			max_reserve = 100
			current_reserve = 100
			fire_rate = 3.0
			reload_time = 1.5
			accuracy = 0.9
			spread = 0.05
			recoil = 0.15
			max_range = 50.0
			effective_range = 30.0
			base_damage = 20.0
			projectile_speed = 50.0
			
		WeaponType.RIFLE:
			weapon_name = "Assault Rifle"
			max_ammo = 30
			current_ammo = 30
			max_reserve = 200
			current_reserve = 200
			fire_rate = 10.0
			reload_time = 2.0
			accuracy = 0.85
			spread = 0.08
			recoil = 0.2
			max_range = 100.0
			effective_range = 60.0
			base_damage = 25.0
			projectile_speed = 60.0
			
		WeaponType.SHOTGUN:
			weapon_name = "Shotgun"
			max_ammo = 8
			current_ammo = 8
			max_reserve = 50
			current_reserve = 50
			fire_rate = 1.0
			reload_time = 2.5
			accuracy = 0.7
			spread = 0.2
			recoil = 0.3
			max_range = 30.0
			effective_range = 20.0
			base_damage = 10.0
			projectile_speed = 40.0
			num_projectiles = 8
			
		WeaponType.SNIPER:
			weapon_name = "Sniper Rifle"
			max_ammo = 5
			current_ammo = 5
			max_reserve = 20
			current_reserve = 20
			fire_rate = 0.5
			reload_time = 3.0
			accuracy = 0.99
			spread = 0.01
			recoil = 0.05
			max_range = 200.0
			effective_range = 150.0
			base_damage = 100.0
			projectile_speed = 80.0
			
		WeaponType.MELEE:
			weapon_name = "Knife"
			max_ammo = 0
			current_ammo = 0
			max_reserve = 0
			current_reserve = 0
			fire_rate = 2.0
			reload_time = 0.0
			melee_range = 2.0
			melee_damage = 30.0
			melee_cooldown = 0.3
			
		WeaponType.GRENADE_LAUNCHER:
			weapon_name = "Grenade Launcher"
			max_ammo = 1
			current_ammo = 1
			max_reserve = 10
			current_reserve = 10
			fire_rate = 0.5
			reload_time = 2.0
			accuracy = 0.8
			spread = 0.1
			recoil = 0.4
			max_range = 100.0
			effective_range = 50.0
			base_damage = 50.0
			projectile_speed = 30.0
			projectile_gravity = 9.8
			
		WeaponType.FLAME_THROWER:
			weapon_name = "Flame Thrower"
			max_ammo = 100
			current_ammo = 100
			max_reserve = 200
			current_reserve = 200
			fire_rate = 20.0
			reload_time = 1.0
			accuracy = 0.7
			spread = 0.15
			recoil = 0.05
			max_range = 20.0
			effective_range = 15.0
			base_damage = 5.0
			projectile_speed = 20.0


## Update weapon
func update(delta: float) -> void:
	# Update fire timer
	if fire_timer > 0:
		fire_timer -= delta
		if fire_timer <= 0:
			can_fire = true
	
	# Update reload timer
	if is_reloading:
		reload_timer += delta
		if reload_timer >= reload_time:
			finish_reload()
	
	# Update melee timer
	if melee_timer > 0:
		melee_timer -= delta
	
	# Update recoil
	if current_recoil > 0:
		current_recoil = max(0, current_recoil - delta * 2.0)


## Fire the weapon
func fire() -> bool:
	if not can_fire or is_reloading:
		return false
	
	# Check ammo
	if current_ammo <= 0:
		out_of_ammo.emit()
		return false
	
	# Consume ammo
	current_ammo -= ammo_per_shot
	ammo_changed.emit(current_ammo, current_reserve)
	
	# Set firing state
	is_firing = true
	can_fire = false
	fire_timer = 1.0 / fire_rate
	
	# Apply recoil
	current_recoil = min(1.0, current_recoil + recoil)
	
	# Fire projectiles
	for i in range(num_projectiles):
		fire_projectile()
	
	# Emit signal
	fired.emit()
	
	return true


## Fire a single projectile
func fire_projectile() -> void:
	if ecs_manager == null:
		return
	
	# Get owner entity
	var owner_id = _get_entity_id()
	var owner_transform = ecs_manager.get_component(owner_id, "Transform")
	var owner_team = ecs_manager.get_component(owner_id, "Team")
	
	if owner_transform == null:
		return
	
	# Calculate fire direction with spread and recoil
	var fire_direction = get_fire_direction()
	
	# Apply spread
	fire_direction = apply_spread(fire_direction)
	
	# Apply recoil
	fire_direction = apply_recoil(fire_direction)
	
	# Create projectile entity
	var projectile_id = create_projectile(owner_transform.position, fire_direction, owner_id, owner_team)
	
	# For melee weapons, apply damage directly
	if weapon_type == WeaponType.MELEE:
		melee_attack(fire_direction)


## Get fire direction (from camera or entity forward)
func get_fire_direction() -> Vector3:
	# This would get the direction from the camera or entity
	# For now, return forward direction
	return Vector3.FORWARD


## Apply spread to direction
func apply_spread(direction: Vector3) -> Vector3:
	if spread <= 0:
		return direction
	
	# Apply random spread
	var spread_angle = randf() * spread * 2 - spread
	var spread_dir = direction.rotated(Vector3.UP, spread_angle)
	
	# Also apply vertical spread
	spread_angle = randf() * spread * 2 - spread
	spread_dir = spread_dir.rotated(Vector3.RIGHT, spread_angle)
	
	return spread_dir.normalized()


## Apply recoil to direction
func apply_recoil(direction: Vector3) -> Vector3:
	if current_recoil <= 0:
		return direction
	
	# Apply vertical recoil
	var recoil_angle = current_recoil * 0.1
	return direction.rotated(Vector3.RIGHT, recoil_angle)


## Melee attack
func melee_attack(direction: Vector3) -> void:
	if melee_timer > 0:
		return
	
	melee_timer = melee_cooldown
	
	# Get owner entity
	var owner_id = _get_entity_id()
	var owner_transform = ecs_manager.get_component(owner_id, "Transform")
	
	if owner_transform == null:
		return
	
	# Check for hits in melee range
	var hit_entities = check_melee_hit(owner_transform.position, direction)
	
	# Apply damage to hit entities
	for entity_id in hit_entities:
		var damage_component = ecs_manager.get_component(owner_id, "Damage")
		if damage_component != null:
			damage_component.deal_damage(entity_id, "body")
		else:
			# Direct damage if no damage component
			var health_system = get_node_or_null("/root/HealthSystem")
			if health_system != null:
				health_system.apply_damage(entity_id, melee_damage, "melee", owner_id)


## Check for melee hits
func check_melee_hit(position: Vector3, direction: Vector3) -> Array:
	var hits: Array = []
	
	if ecs_manager == null:
		return hits
	
	# Get all entities with Collision components
	var entities = ecs_manager.get_entities_with_component("Collision")
	
	for entity_id in entities:
		var collision = ecs_manager.get_component(entity_id, "Collision")
		var transform = ecs_manager.get_component(entity_id, "Transform")
		var team = ecs_manager.get_component(entity_id, "Team")
		
		if collision == null or transform == null or team == null:
			continue
		
		# Skip owner
		if entity_id == _get_entity_id():
			continue
		
		# Check if enemy
		var owner_team = ecs_manager.get_component(_get_entity_id(), "Team")
		if owner_team != null and not owner_team.is_enemy(team.team_name):
			continue
		
		# Check distance
		var dist = position.distance_to(transform.position)
		if dist <= melee_range:
			hits.append(entity_id)
	
	return hits


## Create a projectile entity
func create_projectile(position: Vector3, direction: Vector3, owner_id: int, owner_team: TeamComponent) -> int:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return -1
	
	# Create projectile entity
	var projectile_id = ecs.create_entity()
	
	# Add components
	ecs.add_component(projectile_id, "Transform", position)
	ecs.add_component(projectile_id, "Movement")
	ecs.add_component(projectile_id, "Collision")
	ecs.add_component(projectile_id, "Damage")
	ecs.add_component(projectile_id, "Team")
	
	# Configure components
	var transform = ecs.get_component(projectile_id, "Transform")
	if transform != null:
		transform.velocity = direction * projectile_speed
	
	var movement = ecs.get_component(projectile_id, "Movement")
	if movement != null:
		movement.gravity_scale = projectile_gravity / 9.8
	
	var collision = ecs.get_component(projectile_id, "Collision")
	if collision != null:
		collision.shape_type = CollisionComponent.CollisionShapeType.SPHERE
		collision.radius = 0.1
		collision.is_trigger = true
		collision.collision_layer = 4  # Projectile layer
		collision.collision_mask = 1 | 2  # Collide with player and zombies
	
	var damage = ecs.get_component(projectile_id, "Damage")
	if damage != null:
		damage.base_damage = base_damage
		damage.damage_type = DamageComponent.DamageType.NORMAL
		damage.can_headshot = weapon_type != WeaponType.SHOTGUN
		damage.knockback_force = 1.0
		damage.knockback_direction = direction
	
	var team = ecs.get_component(projectile_id, "Team")
	if team != null:
		team.team_name = owner_team.team_name
		team.friendly_teams = owner_team.friendly_teams
		team.enemy_teams = owner_team.enemy_teams
	
	return projectile_id


## Reload the weapon
func reload() -> bool:
	if is_reloading or current_ammo == max_ammo or current_reserve <= 0:
		return false
	
	is_reloading = true
	reload_timer = 0.0
	reload_started.emit()
	
	return true


## Finish reload
func finish_reload() -> void:
	is_reloading = false
	
	# Calculate how much ammo to add
	var ammo_needed = max_ammo - current_ammo
	var ammo_to_add = min(ammo_needed, current_reserve)
	
	current_ammo += ammo_to_add
	current_reserve -= ammo_to_add
	
	ammo_changed.emit(current_ammo, current_reserve)
	reload_finished.emit()
	reloaded.emit()


## Switch to this weapon
func equip() -> void:
	is_equipped = true


## Unequip this weapon
func unequip() -> void:
	is_equipped = false


## Toggle zoom
func toggle_zoom() -> void:
	if has_scope:
		is_zoomed = not is_zoomed
		zoom_changed.emit(is_zoomed)


## Get the entity ID this component belongs to
func _get_entity_id() -> int:
	# This would be set by the ECS manager
	# For now, return -1
	return -1


func serialize() -> Dictionary:
	return {
		"weapon_type": weapon_type,
		"weapon_name": weapon_name,
		"current_ammo": current_ammo,
		"current_reserve": current_reserve,
		"is_equipped": is_equipped,
		"has_silencer": has_silencer,
		"has_scope": has_scope,
		"has_extended_mag": has_extended_mag
	}


func deserialize(data: Dictionary) -> void:
	if data.has("weapon_type"):
		weapon_type = data["weapon_type"]
		# Re-initialize with new type
		_init(weapon_type)
	if data.has("weapon_name"):
		weapon_name = data["weapon_name"]
	if data.has("current_ammo"):
		current_ammo = data["current_ammo"]
	if data.has("current_reserve"):
		current_reserve = data["current_reserve"]
	if data.has("is_equipped"):
		is_equipped = data["is_equipped"]
	if data.has("has_silencer"):
		has_silencer = data["has_silencer"]
	if data.has("has_scope"):
		has_scope = data["has_scope"]
	if data.has("has_extended_mag"):
		has_extended_mag = data["has_extended_mag"]
