class_name VectorUnit3D
extends Node3D

@export var unit_id: String = "U1"
@export var team: String = "cyan"
@export var role: String = "Dart"
@export var base_speed: float = 9.0
@export var radius: float = 0.72
@export var max_integrity: float = 100.0
@export var weapon_range: float = 10.5
@export var fire_interval: float = 0.85
@export var weapon_power: float = 22.0

var velocity: Vector3 = Vector3.ZERO
var integrity: float = 100.0
var freeze_level: float = 0.0
var status: String = "nominal" # nominal | frozen | shattered
var fire_cd: float = 0.25
var thaw_timer: float = 0.0
const THAW_DURATION: float = 8.0

var is_docked: bool = false
var is_shrouded_view: bool = false
var repulsor_cd: float = 0.0
var barrier_cd: float = 0.0
var _bob_phase: float = 0.0

var _hull_mesh: MeshInstance3D
var _thaw_ring: MeshInstance3D
var _dock_ring: MeshInstance3D
var _shader_mat: ShaderMaterial
var _label: Label3D

func setup(hull_shader: Shader) -> void:
	integrity = max_integrity
	_bob_phase = randf() * TAU

	_hull_mesh = MeshInstance3D.new()
	var mesh: Mesh
	match role:
		"Aegis":
			var box := BoxMesh.new()
			box.size = Vector3(1.25, 0.72, 1.25)
			mesh = box
		"Vector":
			var prism := PrismMesh.new()
			prism.size = Vector3(1.22, 0.65, 1.55)
			mesh = prism
		_:
			var cone := CylinderMesh.new()
			cone.top_radius = 0.12
			cone.bottom_radius = 0.65
			cone.height = 1.28
			cone.radial_segments = 6
			mesh = cone
	_hull_mesh.mesh = mesh

	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = hull_shader
	var tcol := Color(0.22, 0.74, 0.97) if team == "cyan" else Color(0.98, 0.57, 0.24)
	_shader_mat.set_shader_parameter("team_color", tcol)
	_hull_mesh.material_override = _shader_mat
	add_child(_hull_mesh)

	# Diegetic thaw countdown ring (visible when frozen)
	_thaw_ring = MeshInstance3D.new()
	var tmesh := TorusMesh.new()
	tmesh.inner_radius = radius + 0.16
	tmesh.outer_radius = radius + 0.28
	_thaw_ring.mesh = tmesh
	var tmat := StandardMaterial3D.new()
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.albedo_color = Color(0.65, 0.95, 1.0, 0.9)
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_thaw_ring.material_override = tmat
	_thaw_ring.visible = false
	add_child(_thaw_ring)

	# Subtle green ring indicating free docked Anchor launch
	_dock_ring = MeshInstance3D.new()
	var dmesh := TorusMesh.new()
	dmesh.inner_radius = radius + 0.28
	dmesh.outer_radius = radius + 0.36
	_dock_ring.mesh = dmesh
	var dmat := StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.albedo_color = Color(0.20, 0.83, 0.60, 0.75)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_dock_ring.material_override = dmat
	_dock_ring.visible = false
	add_child(_dock_ring)

	_label = Label3D.new()
	_label.text = role[0]
	_label.font_size = 30
	_label.position = Vector3(0, 1.2, 0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(_label)

	update_shader_state()

func get_knockback_mult() -> float:
	# Aegis signature: resists Repulsor & elastic knockback to anchor Relay rings
	return 0.4 if role == "Aegis" else 1.0

func get_capture_weight() -> float:
	return 1.5 if role == "Aegis" else (1.15 if role == "Dart" else 1.0)

func get_bounce_conservation() -> float:
	# Dart signature: near-lossless ricochets around monoliths
	return 0.99 if role == "Dart" else 0.90

func ignores_shroud() -> bool:
	# Vector signature: Cryo-Lance locks cleanly through Sensor Shroud
	return role == "Vector"

func apply_visual_tick(delta: float, shroud_hidden: bool) -> void:
	is_shrouded_view = shroud_hidden
	_bob_phase += delta * (1.2 if status == "frozen" else 2.6)
	if _hull_mesh:
		_hull_mesh.position.y = sin(_bob_phase) * 0.14
		if velocity.length() > 0.25 and status == "nominal":
			var dir := velocity.normalized()
			_hull_mesh.look_at(global_position + dir, Vector3.UP)
	if _thaw_ring:
		_thaw_ring.visible = (status == "frozen")
		if status == "frozen":
			var rem := clampf(1.0 - thaw_timer / THAW_DURATION, 0.15, 1.0)
			_thaw_ring.scale = Vector3(rem, 1.0, rem)
	if _dock_ring:
		_dock_ring.visible = (is_docked and status == "nominal" and team == "cyan")
	update_shader_state()

func update_shader_state() -> void:
	if not _shader_mat:
		return
	var freeze_frac := 1.0 if status == "frozen" else clampf(freeze_level / 100.0, 0.0, 0.85)
	var thaw_frac := clampf(thaw_timer / THAW_DURATION, 0.0, 1.0) if status == "frozen" else 0.0
	_shader_mat.set_shader_parameter("freeze_amount", freeze_frac)
	_shader_mat.set_shader_parameter("thaw_progress", thaw_frac)
	_shader_mat.set_shader_parameter("integrity_ratio", clampf(integrity / max_integrity, 0.0, 1.0))
	_shader_mat.set_shader_parameter("shroud_fade", 1.0 if is_shrouded_view else 0.0)
	if _label:
		if is_shrouded_view:
			_label.text = "?"
			_label.modulate = Color(0.6, 0.68, 0.78, 0.55)
		elif status == "frozen":
			_label.text = "❄ %.1fs" % maxf(0.0, THAW_DURATION - thaw_timer)
			_label.modulate = Color(0.65, 0.95, 1.0)
		else:
			_label.text = role[0] + (" ●" if is_docked and team == "cyan" else "")
			_label.modulate = Color.WHITE
