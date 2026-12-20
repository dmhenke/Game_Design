class_name RelayNode3D
extends Node3D

@export var node_id: String = "R1"
@export var display_name: String = "ALPHA RELAY"
@export var base_radius: float = 4.6
@export var core_radius: float = 1.05
@export var linked_ids: Array[String] = []

var owner_team: String = ""      # "", "cyan", "amber"
var capture: float = 0.0         # -100 (amber) to +100 (cyan)
var contested: bool = false
var active_mod: String = "none"
var overclock_target_id: String = "" # Single chosen linked neighbor for Overclock
var cooldown: float = 0.0
var is_overclocked: bool = false # Capped at 1 incoming boost per Relay

var _core_mesh: MeshInstance3D
var _field_mesh: MeshInstance3D
var _ring_mesh: MeshInstance3D
var _field_mat: ShaderMaterial
var _ring_mat: ShaderMaterial
var _core_mat: StandardMaterial3D
var _label: Label3D

const MOD_COLORS := {
	"none": Color(0.39, 0.45, 0.55, 0.24),
	"shroud": Color(0.16, 0.24, 0.38, 0.78),
	"accel": Color(0.22, 0.74, 0.97, 0.55),
	"dampen": Color(0.65, 0.55, 0.98, 0.55),
	"amp": Color(0.97, 0.44, 0.44, 0.55),
	"suppress": Color(0.20, 0.83, 0.60, 0.55),
	"overclock": Color(0.98, 0.75, 0.14, 0.62),
	"siphon": Color(0.38, 0.88, 0.76, 0.50)
}

func setup(field_shader: Shader, ring_shader: Shader) -> void:
	# Core monolith
	_core_mesh = MeshInstance3D.new()
	var core_geo := CylinderMesh.new()
	core_geo.top_radius = core_radius * 0.82
	core_geo.bottom_radius = core_radius
	core_geo.height = 1.4
	core_geo.radial_segments = 8
	_core_mesh.mesh = core_geo
	_core_mat = StandardMaterial3D.new()
	_core_mat.albedo_color = Color(0.08, 0.12, 0.20)
	_core_mat.metallic = 0.72
	_core_mat.roughness = 0.24
	_core_mat.emission_enabled = true
	_core_mat.emission = Color(0.39, 0.45, 0.55)
	_core_mat.emission_energy_multiplier = 0.6
	_core_mesh.material_override = _core_mat
	add_child(_core_mesh)

	# Diegetic radial capture-progress floor ring
	_ring_mesh = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = base_radius * 0.68
	torus.outer_radius = base_radius * 0.74
	torus.rings = 48
	_ring_mesh.mesh = torus
	_ring_mat = ShaderMaterial.new()
	_ring_mat.shader = ring_shader
	_ring_mesh.material_override = _ring_mat
	_ring_mesh.position.y = -0.35
	add_child(_ring_mesh)

	# Volumetric holographic field dome
	_field_mesh = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = base_radius
	sphere.height = base_radius * 2.0
	sphere.radial_segments = 32
	sphere.rings = 16
	_field_mesh.mesh = sphere
	_field_mat = ShaderMaterial.new()
	_field_mat.shader = field_shader
	_field_mesh.material_override = _field_mat
	_field_mesh.scale = Vector3(1.0, 0.40, 1.0)
	add_child(_field_mesh)

	# World-space label
	_label = Label3D.new()
	_label.text = node_id
	_label.font_size = 36
	_label.position = Vector3(0, 1.65, 0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(_label)

	refresh_visuals()

func get_effective_radius() -> float:
	return base_radius * (1.4 if is_overclocked else 1.0)

func refresh_visuals() -> void:
	var team_col := Color(0.39, 0.45, 0.55)
	if owner_team == "cyan":
		team_col = Color(0.22, 0.74, 0.97)
	elif owner_team == "amber":
		team_col = Color(0.98, 0.57, 0.24)

	if _core_mat:
		_core_mat.emission = team_col
		_core_mat.emission_energy_multiplier = 1.5 if is_overclocked else 0.85

	if _ring_mat:
		_ring_mat.set_shader_parameter("capture_progress", clampf(capture / 100.0, -1.0, 1.0))
		_ring_mat.set_shader_parameter("contested", 1.0 if contested else 0.0)

	if _field_mesh and _field_mat:
		var scale_xy := 1.4 if is_overclocked else 1.0
		_field_mesh.scale = Vector3(scale_xy, 0.40 * scale_xy, scale_xy)
		var mcol: Color = MOD_COLORS.get(active_mod, MOD_COLORS["none"])
		if active_mod == "none" and owner_team != "":
			mcol = Color(team_col.r, team_col.g, team_col.b, 0.28)
		_field_mat.set_shader_parameter("field_color", mcol)
		_field_mat.set_shader_parameter("field_intensity", 1.2 if is_overclocked else 0.82)
		_field_mat.set_shader_parameter("shroud_mode", 1.0 if active_mod == "shroud" else 0.0)
		_field_mat.set_shader_parameter("pulse_speed", 3.4 if active_mod == "accel" else (0.7 if active_mod == "dampen" else 1.6))

	if _label:
		var tag := node_id
		if active_mod != "none":
			tag += "\n" + active_mod.to_upper()
			if active_mod == "overclock" and overclock_target_id != "":
				tag += " → " + overclock_target_id
		if is_overclocked:
			tag += " ★"
		if cooldown > 0.0:
			tag += "\n(%.0fs)" % ceilf(cooldown)
		_label.text = tag
		_label.modulate = team_col
