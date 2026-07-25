class_name RenderComponent
extends ECSComponent

## Render component - handles visual representation of entities

# Mesh or sprite to render
@export var mesh: Mesh = null
@export var texture: Texture2D = null
@export var material: Material = null

# Render type
@export enum RenderType { MESH_3D, SPRITE_2D, INSTANCED_MESH }
@export var render_type: RenderType = RenderType.MESH_3D

# Visibility
@export var visible: bool = true
@export var cast_shadow: bool = true
@export var receive_shadow: bool = true

# Color and transparency
@export var color: Color = Color.WHITE
@export var opacity: float = 1.0

# Render layers
@export var render_layers: int = -1  # -1 = all layers

# Culling
@export var cull_frustum: bool = true
@export var cull_occlusion: bool = false

# LOD (Level of Detail)
@export var lod_distance: float = 50.0
@export var lod_mesh: Mesh = null

# Animation
@export var animated: bool = false
@export var animation_player: AnimationPlayer = null

# Particle effects
@export var particle_effects: Array = []

# Outline/highlight
@export var outline_enabled: bool = false
@export var outline_color: Color = Color.RED
@export var outline_width: float = 0.02

# Team color (for multiplayer)
@export var team_color: Color = Color.WHITE

# Signals
signal visibility_changed(visible: bool)


func _init(mesh_path: String = "") -> void:
	if mesh_path != "":
		mesh = load(mesh_path)


## Set visibility
func set_visible(visible_flag: bool) -> void:
	visible = visible_flag
	visibility_changed.emit(visible)


## Set mesh
func set_mesh(mesh_path: String) -> void:
	mesh = load(mesh_path)


## Set texture
func set_texture(texture_path: String) -> void:
	texture = load(texture_path)


## Set material
func set_material(material_path: String) -> void:
	material = load(material_path)


## Enable/disable outline
func set_outline(enabled: bool, color: Color = Color.RED, width: float = 0.02) -> void:
	outline_enabled = enabled
	outline_color = color
	outline_width = width


## Add a particle effect
func add_particle_effect(effect_path: String) -> void:
	var effect = load(effect_path)
	if effect != null:
		particle_effects.append(effect)


## Remove a particle effect
func remove_particle_effect(index: int) -> void:
	if index >= 0 and index < particle_effects.size():
		particle_effects.remove_at(index)


func serialize() -> Dictionary:
	return {
		"render_type": render_type,
		"visible": visible,
		"cast_shadow": cast_shadow,
		"receive_shadow": receive_shadow,
		"color": color,
		"opacity": opacity,
		"outline_enabled": outline_enabled,
		"outline_color": outline_color,
		"outline_width": outline_width
	}


func deserialize(data: Dictionary) -> void:
	if data.has("render_type"):
		render_type = data["render_type"]
	if data.has("visible"):
		visible = data["visible"]
	if data.has("cast_shadow"):
		cast_shadow = data["cast_shadow"]
	if data.has("receive_shadow"):
		receive_shadow = data["receive_shadow"]
	if data.has("color"):
		color = data["color"]
	if data.has("opacity"):
		opacity = data["opacity"]
	if data.has("outline_enabled"):
		outline_enabled = data["outline_enabled"]
	if data.has("outline_color"):
		outline_color = data["outline_color"]
	if data.has("outline_width"):
		outline_width = data["outline_width"]
