extends Node3D

const ARENA_HALF_W: float = 25.0
const ARENA_HALF_H: float = 15.0
const TEAM_CYAN := "cyan"
const TEAM_AMBER := "amber"

const BURN_COST: float = 8.0
const REPULSOR_COST: float = 6.0
const BARRIER_COST: float = 10.0
const RICOCHET_REBATE: float = 4.0
const FREEZE_IN_RELAY_REBATE: float = 4.0

const MOD_LIST := [
	{"id": "none", "name": "Standby", "cost": 0},
	{"id": "shroud", "name": "Sensor Shroud", "cost": 12},
	{"id": "accel", "name": "Velocity: Accelerate", "cost": 10},
	{"id": "dampen", "name": "Velocity: Dampen", "cost": 10},
	{"id": "amp", "name": "Harmonic Amplifier", "cost": 14},
	{"id": "suppress", "name": "Harmonic Suppressor", "cost": 14},
	{"id": "overclock", "name": "Conduit Overclock", "cost": 16},
	{"id": "siphon", "name": "Flux Siphon", "cost": 8}
]

var _field_shader: Shader
var _ring_shader: Shader
var _hull_shader: Shader
var _beam_shader: Shader
var _shield_shader: Shader

var _cam: Camera3D
var _cam_pivot: Node3D
var _target_yaw: float = 0.0
var _hud_label: Label
var _unit_hint_label: Label
var _node_panel: PanelContainer
var _node_title: Label
var _mod_container: VBoxContainer
var _win_label: Label
var _overload_beams: Dictionary = {}

var _anchors: Array[Dictionary] = []
var _relays: Array[RelayNode3D] = []
var _beams: Array[Dictionary] = []
var _gates: Dictionary = {}
var _units: Array[VectorUnit3D] = []
var _projectiles: Array[Dictionary] = []
var _barriers: Array[Dictionary] = []

var _flux := {"cyan": 44.0, "amber": 44.0}
var _paused: bool = false
var _winner: String = ""
var _ai_timer: float = 1.0
var _drag_unit: VectorUnit3D = null
var _active_unit: VectorUnit3D = null
var _selected_relay: RelayNode3D = null
var _aim_line_1: MeshInstance3D
var _aim_line_2: MeshInstance3D
var _aim_mat: StandardMaterial3D

func _ready() -> void:
	_field_shader = load("res://shaders/relay_field.gdshader")
	_ring_shader = load("res://shaders/relay_ring.gdshader")
	_hull_shader = load("res://shaders/hull_holo.gdshader")
	_beam_shader = load("res://shaders/conduit_beam.gdshader")
	_shield_shader = load("res://shaders/gate_shield.gdshader")

	_setup_environment()
	_setup_camera()
	_build_arena()
	_build_hud()
	_spawn_match()

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.043, 0.059, 0.09)
	env.glow_enabled = true
	env.glow_intensity = 0.85
	env.glow_bloom = 0.25
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, 28, 0)
	sun.light_energy = 1.4
	add_child(sun)

func _setup_camera() -> void:
	_cam_pivot = Node3D.new()
	add_child(_cam_pivot)
	_cam = Camera3D.new()
	_cam.position = Vector3(0, 34, 22)
	_cam.look_at(Vector3.ZERO, Vector3.UP)
	_cam.fov = 46.0
	_cam_pivot.add_child(_cam)

func _build_arena() -> void:
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(ARENA_HALF_W * 2.0, ARENA_HALF_H * 2.0)
	floor_mesh.mesh = plane
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.055, 0.085, 0.135)
	fmat.roughness = 0.82
	floor_mesh.material_override = fmat
	floor_mesh.position.y = -0.8
	add_child(floor_mesh)

	_aim_mat = StandardMaterial3D.new()
	_aim_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_aim_mat.albedo_color = Color(0.22, 0.74, 0.97)

	_aim_line_1 = _make_aim_bar()
	_aim_line_2 = _make_aim_bar()

func _make_aim_bar() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.14, 0.08, 1.0)
	m.mesh = box
	m.material_override = _aim_mat
	m.visible = false
	add_child(m)
	return m

func _spawn_match() -> void:
	_winner = ""
	_flux = {"cyan": 44.0, "amber": 44.0}
	_active_unit = null
	_drag_unit = null
	_selected_relay = null
	if _node_panel:
		_node_panel.visible = false
	if _win_label:
		_win_label.visible = false

	for u in _units: u.queue_free()
	_units.clear()
	for r in _relays: r.queue_free()
	_relays.clear()
	for b in _beams: b["node"].queue_free()
	_beams.clear()
	for a in _anchors: a["node"].queue_free()
	_anchors.clear()
	for p in _projectiles: p["node"].queue_free()
	_projectiles.clear()
	for br in _barriers: br["node"].queue_free()
	_barriers.clear()
	for g in _gates.values(): g["node"].queue_free()
	_gates.clear()
	for ob in _overload_beams.values(): ob["node"].queue_free()
	_overload_beams.clear()

	# 6 Anchor monoliths (collidable + free launch points)
	var anchor_coords := [
		Vector3(-15.8, 0, -7.8), Vector3(-15.8, 0, 7.8),
		Vector3(15.8, 0, -7.8), Vector3(15.8, 0, 7.8),
		Vector3(-7.0, 0, -11.4), Vector3(7.0, 0, 11.4)
	]
	for pos in anchor_coords:
		var m := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.85
		cyl.bottom_radius = 1.08
		cyl.height = 1.9
		cyl.radial_segments = 6
		m.mesh = cyl
		var amat := StandardMaterial3D.new()
		amat.albedo_color = Color(0.14, 0.20, 0.30)
		amat.metallic = 0.65
		amat.roughness = 0.35
		m.material_override = amat
		m.position = pos
		add_child(m)
		_anchors.append({"pos": pos, "r": 1.08, "node": m})

	# 5-Node Diamond Lattice (replaces single-corridor stalemate)
	var relay_specs := [
		{"id": "R1", "name": "WEST GATEWAY", "pos": Vector3(-9.5, 0, 0.0), "links": ["R2", "R3", "R4"]},
		{"id": "R2", "name": "NORTH FLANK",  "pos": Vector3(0.0, 0, -7.0), "links": ["R1", "R4", "R5"]},
		{"id": "R3", "name": "SOUTH FLANK",  "pos": Vector3(0.0, 0, 7.0),  "links": ["R1", "R4", "R5"]},
		{"id": "R4", "name": "CENTRAL NEXUS","pos": Vector3(0.0, 0, 0.0),  "links": ["R1", "R2", "R3", "R5"]},
		{"id": "R5", "name": "EAST GATEWAY", "pos": Vector3(9.5, 0, 0.0),  "links": ["R2", "R3", "R4"]}
	]
	var by_id := {}
	for spec in relay_specs:
		var r := RelayNode3D.new()
		r.node_id = spec["id"]
		r.display_name = spec["name"]
		r.linked_ids.assign(spec["links"])
		r.position = spec["pos"]
		add_child(r)
		r.setup(_field_shader, _ring_shader)
		_relays.append(r)
		by_id[r.node_id] = r

	# Create unique Conduit Beams between linked nodes
	var pairs := [["R1","R2"],["R1","R3"],["R1","R4"],["R2","R4"],["R3","R4"],["R2","R5"],["R3","R5"],["R4","R5"]]
	for pair in pairs:
		_create_beam(by_id[pair[0]], by_id[pair[1]])

	# Vector Gates + Overload beams
	_spawn_gate(TEAM_CYAN, Vector3(-22.0, 0, 0))
	_spawn_gate(TEAM_AMBER, Vector3(22.0, 0, 0))
	_create_overload_beam(TEAM_CYAN, by_id["R5"].position, _gates[TEAM_AMBER]["pos"])
	_create_overload_beam(TEAM_AMBER, by_id["R1"].position, _gates[TEAM_CYAN]["pos"])

	# Squads (Cyan starts docked at West Anchors)
	_spawn_unit("C1", TEAM_CYAN, "Dart",   Vector3(-15.8, 0, -7.8), 10.2, 0.72, 82.0, 10.5, 0.75, 22.0)
	_spawn_unit("C2", TEAM_CYAN, "Aegis",  Vector3(-17.4, 0, -2.5), 7.0,  0.94, 130.0, 9.5, 0.92, 20.0)
	_spawn_unit("C3", TEAM_CYAN, "Vector", Vector3(-17.4, 0, 2.5),  8.0,  0.80, 96.0, 14.2, 1.02, 28.0)
	_spawn_unit("C4", TEAM_CYAN, "Dart",   Vector3(-15.8, 0, 7.8),  10.2, 0.72, 82.0, 10.5, 0.75, 22.0)

	_spawn_unit("M1", TEAM_AMBER, "Dart",   Vector3(15.8, 0, -7.8), 10.2, 0.72, 82.0, 10.5, 0.75, 22.0)
	_spawn_unit("M2", TEAM_AMBER, "Aegis",  Vector3(17.4, 0, -2.5), 7.0,  0.94, 130.0, 9.5, 0.92, 20.0)
	_spawn_unit("M3", TEAM_AMBER, "Vector", Vector3(17.4, 0, 2.5),  8.0,  0.80, 96.0, 14.2, 1.02, 28.0)
	_spawn_unit("M4", TEAM_AMBER, "Dart",   Vector3(15.8, 0, 7.8),  10.2, 0.72, 82.0, 10.5, 0.75, 22.0)

	_active_unit = _units[0]
	_update_dock_states()

func _create_beam(a: RelayNode3D, b: RelayNode3D) -> void:
	var bm := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.20
	cyl.bottom_radius = 0.20
	var diff := b.position - a.position
	cyl.height = diff.length()
	bm.mesh = cyl
	var mat := ShaderMaterial.new()
	mat.shader = _beam_shader
	bm.material_override = mat
	bm.position = (a.position + b.position) * 0.5
	# Align cylinder Y-axis from a to b
	var dir := diff.normalized()
	var up := Vector3.UP
	var axis := up.cross(dir)
	if axis.length() > 0.001:
		bm.basis = Basis(axis.normalized(), acos(clampf(up.dot(dir), -1.0, 1.0)))
	add_child(bm)
	_beams.append({"a": a, "b": b, "node": bm, "mat": mat})

func _create_overload_beam(team: String, from_pos: Vector3, to_pos: Vector3) -> void:
	var bm := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.32
	cyl.bottom_radius = 0.32
	var diff := to_pos - from_pos
	cyl.height = diff.length()
	bm.mesh = cyl
	var mat := ShaderMaterial.new()
	mat.shader = _beam_shader
	mat.set_shader_parameter("beam_color", Color(0.22, 0.74, 0.97) if team == TEAM_CYAN else Color(0.98, 0.57, 0.24))
	mat.set_shader_parameter("overclocked", 1.0)
	bm.material_override = mat
	bm.position = (from_pos + to_pos) * 0.5
	bm.rotation_degrees = Vector3(0, 0, 90)
	bm.visible = false
	add_child(bm)
	_overload_beams[team] = {"node": bm, "mat": mat}

func _spawn_gate(team: String, pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)

	var shield_mesh := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(7.6, 3.8)
	shield_mesh.mesh = quad
	var smat := ShaderMaterial.new()
	smat.shader = _shield_shader
	smat.set_shader_parameter("shield_color", Color(0.22, 0.74, 0.97) if team == TEAM_CYAN else Color(0.98, 0.57, 0.24))
	shield_mesh.material_override = smat
	shield_mesh.rotation_degrees = Vector3(0, 90, 0)
	shield_mesh.position = Vector3(1.8 if team == TEAM_CYAN else -1.8, 0.5, 0)
	root.add_child(shield_mesh)

	var lbl := Label3D.new()
	lbl.text = "GATE"
	lbl.font_size = 38
	lbl.position = Vector3(0, 2.2, 0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.modulate = Color(0.22, 0.74, 0.97) if team == TEAM_CYAN else Color(0.98, 0.57, 0.24)
	root.add_child(lbl)

	_gates[team] = {"team": team, "pos": pos, "r": 3.0, "shield": 100.0, "hold": 0.0, "node": root, "mat": smat, "label": lbl}

func _spawn_unit(id: String, team: String, role: String, pos: Vector3, spd: float, r: float, hp: float, rng: float, fcd: float, pwr: float) -> void:
	var u := VectorUnit3D.new()
	u.unit_id = id
	u.team = team
	u.role = role
	u.base_speed = spd
	u.radius = r
	u.max_integrity = hp
	u.weapon_range = rng
	u.fire_interval = fcd
	u.weapon_power = pwr
	u.position = pos
	add_child(u)
	u.setup(_hull_shader)
	_units.append(u)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_hud_label = Label.new()
	_hud_label.position = Vector2(18, 12)
	_hud_label.add_theme_font_size_override("font_size", 15)
	layer.add_child(_hud_label)

	var btn_rot := Button.new()
	btn_rot.text = "ROTATE FRAME (90°)"
	btn_rot.position = Vector2(18, 44)
	btn_rot.pressed.connect(func(): _target_yaw += PI * 0.5)
	layer.add_child(btn_rot)

	var btn_pause := Button.new()
	btn_pause.text = "PAUSE [SPACE]"
	btn_pause.position = Vector2(186, 44)
	btn_pause.pressed.connect(func(): _paused = not _paused)
	layer.add_child(btn_pause)

	var btn_rep := Button.new()
	btn_rep.text = "REPULSOR [Q] (6 FX)"
	btn_rep.position = Vector2(318, 44)
	btn_rep.pressed.connect(func(): _trigger_repulsor(_active_unit))
	layer.add_child(btn_rep)

	var btn_bar := Button.new()
	btn_bar.text = "BARRIER [E] (10 FX)"
	btn_bar.position = Vector2(484, 44)
	btn_bar.pressed.connect(func(): _trigger_barrier(_active_unit))
	layer.add_child(btn_bar)

	var btn_reset := Button.new()
	btn_reset.text = "RESET"
	btn_reset.position = Vector2(648, 44)
	btn_reset.pressed.connect(_spawn_match)
	layer.add_child(btn_reset)

	_unit_hint_label = Label.new()
	_unit_hint_label.position = Vector2(18, 718)
	_unit_hint_label.add_theme_font_size_override("font_size", 12)
	_unit_hint_label.modulate = Color(0.7, 0.78, 0.88)
	_unit_hint_label.text = "Drag unit = Launch (Bullet-Time Aim + Bounce Preview; Free at Anchors) · Click Relay = Modulators · Q = Repulsor · E = Hardlight Barrier"
	layer.add_child(_unit_hint_label)

	_node_panel = PanelContainer.new()
	_node_panel.position = Vector2(990, 18)
	_node_panel.custom_minimum_size = Vector2(270, 260)
	_node_panel.visible = false
	layer.add_child(_node_panel)

	var vbox := VBoxContainer.new()
	_node_panel.add_child(vbox)
	_node_title = Label.new()
	vbox.add_child(_node_title)
	_mod_container = VBoxContainer.new()
	vbox.add_child(_mod_container)

	_win_label = Label.new()
	_win_label.position = Vector2(360, 320)
	_win_label.add_theme_font_size_override("font_size", 28)
	_win_label.visible = false
	layer.add_child(_win_label)

func _physics_process(delta: float) -> void:
	_cam_pivot.rotation.y = lerp_angle(_cam_pivot.rotation.y, _target_yaw, delta * 5.0)
	if _paused or _winner != "":
		return

	# Bullet-Time Aiming: slow simulation while dragging a unit trajectory
	var sim_dt := delta * (0.22 if _drag_unit != null else 1.0)

	_flux[TEAM_CYAN] = minf(120.0, _flux[TEAM_CYAN] + sim_dt * 2.0)
	_flux[TEAM_AMBER] = minf(120.0, _flux[TEAM_AMBER] + sim_dt * 2.0)

	_update_barriers(sim_dt)
	_update_relays(sim_dt)
	_update_units(sim_dt)
	_update_projectiles(sim_dt)
	_check_victory(sim_dt)

	_ai_timer -= sim_dt
	if _ai_timer <= 0.0:
		_ai_timer = randf_range(1.2, 2.0)
		_run_utility_ai()

	_update_hud()

func _trigger_repulsor(u: VectorUnit3D) -> void:
	if u == null or u.status != "nominal" or u.repulsor_cd > 0.0 or _winner != "":
		return
	if _flux[u.team] < REPULSOR_COST:
		return
	_flux[u.team] -= REPULSOR_COST
	u.repulsor_cd = 4.5
	for other in _units:
		if other == u or other.status == "shattered":
			continue
		var diff := other.position - u.position
		var d := diff.length()
		if d < 6.8 and d > 0.05:
			var force := (1.0 - d / 6.8) * 18.0 * other.get_knockback_mult()
			other.velocity += diff.normalized() * force

func _trigger_barrier(u: VectorUnit3D) -> void:
	if u == null or u.status != "nominal" or u.barrier_cd > 0.0 or _winner != "":
		return
	if _flux[u.team] < BARRIER_COST:
		return
	_flux[u.team] -= BARRIER_COST
	u.barrier_cd = 6.5

	var forward := u.velocity.normalized() if u.velocity.length() > 0.4 else (Vector3.RIGHT if u.team == TEAM_CYAN else Vector3.LEFT)
	var bpos := u.position + forward * 2.1
	var wall := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.28, 1.5, 4.4)
	wall.mesh = box
	var wmat := StandardMaterial3D.new()
	wmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wmat.albedo_color = Color(0.22, 0.74, 0.97, 0.65) if u.team == TEAM_CYAN else Color(0.98, 0.57, 0.24, 0.65)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wall.material_override = wmat
	wall.position = bpos
	wall.look_at(bpos + forward, Vector3.UP)
	add_child(wall)
	_barriers.append({"node": wall, "pos": bpos, "normal": forward, "half_len": 2.2, "life": 10.0})

func _update_barriers(delta: float) -> void:
	for i in range(_barriers.size() - 1, -1, -1):
		_barriers[i]["life"] -= delta
		if _barriers[i]["life"] <= 0.0:
			_barriers[i]["node"].queue_free()
			_barriers.remove_at(i)

func _has_connected_chain(team: String, start_id: String, end_id: String) -> bool:
	var visited := {}
	var queue: Array[String] = [start_id]
	while not queue.is_empty():
		var cur: String = queue.pop_front()
		if cur in visited:
			continue
		visited[cur] = true
		var node := _find_relay(cur)
		if node == null or node.owner_team != team:
			continue
		if cur == end_id:
			return true
		for nb in node.linked_ids:
			if not (nb in visited):
				queue.append(nb)
	return false

func _find_relay(id: String) -> RelayNode3D:
	for r in _relays:
		if r.node_id == id:
			return r
	return null

func _update_relays(delta: float) -> void:
	for r in _relays:
		if r.cooldown > 0.0:
			r.cooldown = maxf(0.0, r.cooldown - delta)
		var cp := 0.0
		var ap := 0.0
		for u in _units:
			if u.status != "nominal":
				continue
			if u.position.distance_to(r.position) <= r.base_radius * 0.72:
				if u.team == TEAM_CYAN:
					cp += u.get_capture_weight()
				else:
					ap += u.get_capture_weight()
		r.contested = (cp > 0.0 and ap > 0.0)
		if cp != ap:
			r.capture = clampf(r.capture + (cp - ap) * delta * 30.0, -100.0, 100.0)
		var prev := r.owner_team
		if r.capture >= 100.0:
			r.owner_team = TEAM_CYAN
		elif r.capture <= -100.0:
			r.owner_team = TEAM_AMBER
		elif r.owner_team == TEAM_CYAN and r.capture < 25.0:
			r.owner_team = ""
		elif r.owner_team == TEAM_AMBER and r.capture > -25.0:
			r.owner_team = ""
		if r.owner_team != prev:
			r.active_mod = "none"
			r.overclock_target_id = ""
			r.cooldown = 0.0

	# Single-target Conduit Overclock cap (at most 1 incoming boost per Relay)
	for r in _relays:
		r.is_overclocked = false
	for r in _relays:
		if r.owner_team != "" and r.active_mod == "overclock" and r.overclock_target_id != "":
			var tgt := _find_relay(r.overclock_target_id)
			if tgt and tgt.owner_team == r.owner_team and r.node_id in tgt.linked_ids:
				tgt.is_overclocked = true

	for r in _relays:
		if r.owner_team != "" and r.active_mod == "siphon":
			_flux[r.owner_team] = minf(120.0, _flux[r.owner_team] + delta * (3.4 if r.is_overclocked else 2.2))
		r.refresh_visuals()

	# Update directional Conduit Beam shaders
	for b in _beams:
		var ra: RelayNode3D = b["a"]
		var rb: RelayNode3D = b["b"]
		var a_to_b := (ra.owner_team != "" and ra.owner_team == rb.owner_team and ra.active_mod == "overclock" and ra.overclock_target_id == rb.node_id)
		var b_to_a := (rb.owner_team != "" and rb.owner_team == ra.owner_team and rb.active_mod == "overclock" and rb.overclock_target_id == ra.node_id)
		var active := a_to_b or b_to_a
		var bcol := Color(0.58, 0.64, 0.72)
		if active:
			bcol = Color(0.22, 0.74, 0.97) if ra.owner_team == TEAM_CYAN else Color(0.98, 0.57, 0.24)
		b["mat"].set_shader_parameter("beam_color", bcol)
		b["mat"].set_shader_parameter("overclocked", 1.0 if active else 0.0)
		b["mat"].set_shader_parameter("flow_dir", -1.0 if b_to_a else 1.0)

	# Unbroken Chain Overload Beam drains opposing Gate polarity shield
	var cyan_chain := _has_connected_chain(TEAM_CYAN, "R1", "R5")
	var amber_chain := _has_connected_chain(TEAM_AMBER, "R5", "R1")
	_overload_beams[TEAM_CYAN]["node"].visible = cyan_chain
	_overload_beams[TEAM_AMBER]["node"].visible = amber_chain
	if cyan_chain:
		_gates[TEAM_AMBER]["shield"] = maxf(0.0, _gates[TEAM_AMBER]["shield"] - delta * 8.5)
	if amber_chain:
		_gates[TEAM_CYAN]["shield"] = maxf(0.0, _gates[TEAM_CYAN]["shield"] - delta * 8.5)
	_gates[TEAM_CYAN]["mat"].set_shader_parameter("shield_ratio", _gates[TEAM_CYAN]["shield"] / 100.0)
	_gates[TEAM_AMBER]["mat"].set_shader_parameter("shield_ratio", _gates[TEAM_AMBER]["shield"] / 100.0)

func _get_modifiers(pos: Vector3, team: String) -> Dictionary:
	var spd := 1.0
	var dout := 1.0
	var din := 1.0
	var shrouded := false
	for r in _relays:
		if r.owner_team == "" or r.active_mod == "none":
			continue
		if pos.distance_to(r.position) <= r.get_effective_radius():
			var boost := 1.35 if r.is_overclocked else 1.0
			match r.active_mod:
				"accel": spd *= (1.0 + 0.35 * boost)
				"dampen": spd *= maxf(0.45, 1.0 - 0.35 * boost)
				"amp": dout *= (1.0 + 0.25 * boost)
				"suppress": din *= maxf(0.5, 1.0 - 0.25 * boost)
				"shroud":
					if r.owner_team != team:
						shrouded = true
	return {"spd": spd, "dout": dout, "din": din, "shrouded": shrouded}

func _is_point_in_relay(pos: Vector3) -> bool:
	for r in _relays:
		if pos.distance_to(r.position) <= r.base_radius * 0.85:
			return true
	return false

func _update_dock_states() -> void:
	for u in _units:
		u.is_docked = false
		if u.status != "nominal" or u.velocity.length() > 1.2:
			continue
		for a in _anchors:
			if u.position.distance_to(a["pos"]) <= a["r"] + u.radius + 0.85:
				u.is_docked = true
				break

func _update_units(delta: float) -> void:
	for u in _units:
		if u.status == "shattered":
			continue
		u.repulsor_cd = maxf(0.0, u.repulsor_cd - delta)
		u.barrier_cd = maxf(0.0, u.barrier_cd - delta)

		var mods := _get_modifiers(u.position, u.team)
		u.position += u.velocity * delta * mods["spd"]
		u.position.y = 0.0

		# Arena wall ricochet
		var b_mult := u.get_bounce_conservation()
		if absf(u.position.x) > ARENA_HALF_W - u.radius:
			u.position.x = signf(u.position.x) * (ARENA_HALF_W - u.radius)
			u.velocity.x *= -b_mult
		if absf(u.position.z) > ARENA_HALF_H - u.radius:
			u.position.z = signf(u.position.z) * (ARENA_HALF_H - u.radius)
			u.velocity.z *= -b_mult

		# Anchor monolith collisions, docking, and Momentum Flux Rebate
		for a in _anchors:
			var diff := u.position - a["pos"]
			var d := diff.length()
			var min_d: float = u.radius + a["r"]
			if d < min_d and d > 0.001:
				var n := diff / d
				u.position = a["pos"] + n * min_d
				var vn := u.velocity.dot(n)
				if vn < 0.0:
					u.velocity -= (1.0 + b_mult) * vn * n
					if u.status == "nominal" and u.velocity.length() < 3.4:
						u.velocity = Vector3.ZERO
						u.is_docked = true
					elif u.status == "nominal":
						_flux[u.team] = minf(120.0, _flux[u.team] + RICOCHET_REBATE)

		# Hardlight Barrier reflection
		for br in _barriers:
			var rel: Vector3 = u.position - br["pos"]
			var n: Vector3 = br["normal"]
			var dist_plane := rel.dot(n)
			var tangent := Vector3(-n.z, 0, n.x)
			if absf(dist_plane) < u.radius + 0.22 and absf(rel.dot(tangent)) <= br["half_len"]:
				var side := 1.0 if dist_plane >= 0.0 else -1.0
				u.position = br["pos"] + n * side * (u.radius + 0.24) + tangent * rel.dot(tangent)
				var vn := u.velocity.dot(n)
				if vn * side < 0.0:
					u.velocity -= 1.92 * vn * n

		# Freeze & thaw loop
		if u.status == "frozen":
			u.velocity *= pow(0.92, delta * 5.0)
			u.thaw_timer += delta
			if u.thaw_timer >= u.THAW_DURATION:
				u.status = "nominal"
				u.freeze_level = 25.0
				u.thaw_timer = 0.0
		else:
			u.freeze_level = maxf(0.0, u.freeze_level - delta * 6.0)
			u.fire_cd -= delta
			if u.fire_cd <= 0.0:
				var tgt := _find_target(u)
				if tgt:
					u.fire_cd = u.fire_interval
					var dir := (tgt.position - u.position).normalized()
					_spawn_projectile(u.position + dir * 1.1, dir * 19.0, u.team, u.weapon_power * mods["dout"])
				else:
					u.fire_cd = 0.18

		var hidden_from_cyan := (u.team == TEAM_AMBER and mods["shrouded"])
		u.apply_visual_tick(delta, hidden_from_cyan)

	# Elastic hull-to-hull collisions (pushing frozen hulls as dynamic shields)
	for i in _units.size():
		for j in range(i + 1, _units.size()):
			var a := _units[i]
			var b := _units[j]
			if a.status == "shattered" or b.status == "shattered":
				continue
			var diff := b.position - a.position
			var d := diff.length()
			var min_d := a.radius + b.radius
			if d < min_d and d > 0.001:
				var n := diff / d
				var overlap := (min_d - d) * 0.5
				a.position -= n * overlap
				b.position += n * overlap
				var vn := (b.velocity - a.velocity).dot(n)
				if vn < 0.0:
					var imp := -0.92 * vn
					a.velocity -= imp * n * a.get_knockback_mult()
					b.velocity += imp * n * b.get_knockback_mult()

	_update_dock_states()

func _find_target(u: VectorUnit3D) -> VectorUnit3D:
	var best: VectorUnit3D = null
	var best_d := u.weapon_range
	for e in _units:
		if e.team == u.team or e.status == "shattered":
			continue
		var d := u.position.distance_to(e.position)
		if d <= best_d:
			var m := _get_modifiers(e.position, e.team)
			if m["shrouded"] and not u.ignores_shroud() and d > 5.5:
				continue
			best_d = d
			best = e
	return best

func _spawn_projectile(pos: Vector3, vel: Vector3, team: String, pwr: float) -> void:
	var m := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.16
	m.mesh = sph
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.albedo_color = Color(0.22, 0.74, 0.97) if team == TEAM_CYAN else Color(0.98, 0.57, 0.24)
	m.material_override = pmat
	m.position = pos
	add_child(m)
	_projectiles.append({"node": m, "vel": vel, "team": team, "pwr": pwr, "life": 1.35})

func _update_projectiles(delta: float) -> void:
	for i in range(_projectiles.size() - 1, -1, -1):
		var p := _projectiles[i]
		p["node"].position += p["vel"] * delta
		p["life"] -= delta
		var dead: bool = p["life"] <= 0.0

		if not dead:
			for a in _anchors:
				if p["node"].position.distance_to(a["pos"]) <= a["r"]:
					dead = true
					break
		if not dead:
			for br in _barriers:
				var rel: Vector3 = p["node"].position - br["pos"]
				var tangent := Vector3(-br["normal"].z, 0, br["normal"].x)
				if absf(rel.dot(br["normal"])) < 0.28 and absf(rel.dot(tangent)) <= br["half_len"]:
					dead = true
					break
		if not dead:
			for u in _units:
				if u.status == "shattered" or u.team == p["team"]:
					continue
				if p["node"].position.distance_to(u.position) <= u.radius + 0.26:
					var m := _get_modifiers(u.position, u.team)
					var dmg: float = p["pwr"] * m["din"]
					if u.status == "nominal":
						u.freeze_level += dmg * 1.45
						u.integrity -= dmg * 0.25
						if u.freeze_level >= 100.0:
							u.status = "frozen"
							u.thaw_timer = 0.0
							if _is_point_in_relay(u.position):
								_flux[p["team"]] = minf(120.0, _flux[p["team"]] + FREEZE_IN_RELAY_REBATE)
					else:
						u.integrity -= dmg * 1.25
						u.thaw_timer = 0.0
					if u.integrity <= 0.0:
						u.status = "shattered"
						u.visible = false
					dead = true
					break
		if dead:
			p["node"].queue_free()
			_projectiles.remove_at(i)

func _check_victory(delta: float) -> void:
	var c_ok := _units.filter(func(u): return u.team == TEAM_CYAN and u.status == "nominal")
	var a_ok := _units.filter(func(u): return u.team == TEAM_AMBER and u.status == "nominal")
	if a_ok.is_empty():
		_finish_game("CYAN VICTORY — ELIMINATION")
		return
	if c_ok.is_empty():
		_finish_game("AMBER VICTORY — ELIMINATION")
		return

	# Gate Breach Victory (2 unfrozen units inside opposing Gate)
	var c_in_a := c_ok.filter(func(u): return u.position.distance_to(_gates[TEAM_AMBER]["pos"]) <= _gates[TEAM_AMBER]["r"] + u.radius).size()
	var a_in_c := a_ok.filter(func(u): return u.position.distance_to(_gates[TEAM_CYAN]["pos"]) <= _gates[TEAM_CYAN]["r"] + u.radius).size()

	if c_in_a >= 2:
		_gates[TEAM_AMBER]["hold"] += delta * (70.0 if _gates[TEAM_AMBER]["shield"] <= 0.0 else 36.0)
		if _gates[TEAM_AMBER]["hold"] >= 100.0:
			_finish_game("CYAN VICTORY — GATE BREACH")
	else:
		_gates[TEAM_AMBER]["hold"] = maxf(0.0, _gates[TEAM_AMBER]["hold"] - delta * 22.0)

	if a_in_c >= 2:
		_gates[TEAM_CYAN]["hold"] += delta * (70.0 if _gates[TEAM_CYAN]["shield"] <= 0.0 else 36.0)
		if _gates[TEAM_CYAN]["hold"] >= 100.0:
			_finish_game("AMBER VICTORY — GATE BREACH")
	else:
		_gates[TEAM_CYAN]["hold"] = maxf(0.0, _gates[TEAM_CYAN]["hold"] - delta * 22.0)

	_gates[TEAM_CYAN]["label"].text = "GATE %d%%" % int(_gates[TEAM_CYAN]["shield"])
	_gates[TEAM_AMBER]["label"].text = "GATE %d%%" % int(_gates[TEAM_AMBER]["shield"])

func _finish_game(msg: String) -> void:
	_winner = msg
	_win_label.text = msg
	_win_label.visible = true

func _run_utility_ai() -> void:
	var ai := _units.filter(func(u): return u.team == TEAM_AMBER and u.status == "nominal")
	if ai.is_empty():
		return

	# Check threat near Amber Gate
	var cyan_near_gate := _units.any(func(u): return u.team == TEAM_CYAN and u.status == "nominal" and u.position.distance_to(_gates[TEAM_AMBER]["pos"]) < 13.0)

	for r in _relays:
		if r.owner_team != TEAM_AMBER or r.cooldown > 0.0 or _flux[TEAM_AMBER] < 16.0:
			continue
		if r.active_mod == "none":
			var desired := "suppress"
			if cyan_near_gate and r.node_id == "R5":
				desired = "dampen"
			elif r.node_id in ["R2", "R3"]:
				desired = "shroud"
			else:
				var ally_nb := _find_owned_modded_neighbor(r)
				if ally_nb != null:
					desired = "overclock"
					r.overclock_target_id = ally_nb.node_id
				else:
					desired = "amp"
			r.active_mod = desired
			r.cooldown = 6.0
			_flux[TEAM_AMBER] -= 14.0

	var u: VectorUnit3D = ai[randi() % ai.size()]
	var enemy_close := _units.any(func(c): return c.team == TEAM_CYAN and c.status != "shattered" and c.position.distance_to(u.position) < 4.5)
	if enemy_close and u.repulsor_cd <= 0.0 and _flux[TEAM_AMBER] >= REPULSOR_COST:
		_trigger_repulsor(u)

	var owned_count := _relays.filter(func(r): return r.owner_team == TEAM_AMBER).size()
	var target := _gates[TEAM_CYAN]["pos"] if owned_count >= 3 else _pick_best_ai_relay(u)
	if u.is_docked or _flux[TEAM_AMBER] >= BURN_COST + 4.0:
		var cost := 0.0 if u.is_docked else BURN_COST
		u.velocity = (target - u.position).normalized() * u.base_speed
		u.is_docked = false
		_flux[TEAM_AMBER] -= cost

func _find_owned_modded_neighbor(r: RelayNode3D) -> RelayNode3D:
	for nb in _relays:
		if nb.node_id in r.linked_ids and nb.owner_team == r.owner_team and nb.active_mod != "none" and nb.active_mod != "overclock":
			return nb
	return null

func _pick_best_ai_relay(u: VectorUnit3D) -> Vector3:
	var best_pos := Vector3.ZERO
	var best_score := -9999.0
	for r in _relays:
		var score := 10.0 - u.position.distance_to(r.position) * 0.25
		if r.owner_team == TEAM_AMBER:
			score -= 8.0
		if r.owner_team == TEAM_CYAN:
			score += 3.5
		if score > best_score:
			best_score = score
			best_pos = r.position
	return best_pos

func _screen_to_plane(screen_pos: Vector2) -> Vector3:
	var from := _cam.project_ray_origin(screen_pos)
	var dir := _cam.project_ray_normal(screen_pos)
	if absf(dir.y) < 0.001:
		return Vector3.ZERO
	var t := -from.y / dir.y
	return from + dir * t

func _update_aim_preview(start: Vector3, wp: Vector3) -> void:
	var diff := wp - start
	if diff.length() < 0.5:
		_aim_line_1.visible = false
		_aim_line_2.visible = false
		return

	var dir := diff.normalized()
	_aim_mat.albedo_color = Color(0.20, 0.83, 0.60) if (_drag_unit and _drag_unit.is_docked) else Color(0.22, 0.74, 0.97)

	# Trace simple 1-bounce ray against arena walls
	var max_len := 18.0
	var tx := ((ARENA_HALF_W - 0.75) * signf(dir.x) - start.x) / dir.x if absf(dir.x) > 0.001 else 999.0
	var tz := ((ARENA_HALF_H - 0.75) * signf(dir.z) - start.z) / dir.z if absf(dir.z) > 0.001 else 999.0
	var t_hit := minf(tx, tz)

	if t_hit > 0.2 and t_hit < max_len:
		var hit_pt := start + dir * t_hit
		_place_bar(_aim_line_1, start, hit_pt)
		var refl := dir
		if tx < tz:
			refl.x = -refl.x
		else:
			refl.z = -refl.z
		_place_bar(_aim_line_2, hit_pt, hit_pt + refl * (max_len - t_hit))
	else:
		_place_bar(_aim_line_1, start, start + dir * minf(diff.length() * 1.6, max_len))
		_aim_line_2.visible = false

func _place_bar(bar: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d := a.distance_to(b)
	if d < 0.15:
		bar.visible = false
		return
	bar.visible = true
	bar.position = (a + b) * 0.5
	bar.scale = Vector3(1.0, 1.0, d)
	bar.look_at(b, Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_paused = not _paused
		elif event.keycode == KEY_Q:
			_trigger_repulsor(_active_unit)
		elif event.keycode == KEY_E:
			_trigger_barrier(_active_unit)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var wp := _screen_to_plane(event.position)
		if event.pressed:
			for u in _units:
				if u.team == TEAM_CYAN and u.status == "nominal" and u.position.distance_to(wp) <= u.radius + 1.0:
					_drag_unit = u
					_active_unit = u
					return
			for r in _relays:
				if r.position.distance_to(wp) <= r.core_radius + 1.0:
					_open_relay_panel(r)
					return
			_node_panel.visible = false
		elif _drag_unit:
			var diff := wp - _drag_unit.position
			var cost := 0.0 if _drag_unit.is_docked else BURN_COST
			if diff.length() > 0.6 and _flux[TEAM_CYAN] >= cost:
				_drag_unit.velocity = diff.normalized() * _drag_unit.base_speed
				_drag_unit.is_docked = false
				_flux[TEAM_CYAN] -= cost
			_drag_unit = null
			_aim_line_1.visible = false
			_aim_line_2.visible = false
	elif event is InputEventMouseMotion and _drag_unit:
		var wp := _screen_to_plane(event.position)
		_update_aim_preview(_drag_unit.position, wp)

func _open_relay_panel(r: RelayNode3D) -> void:
	_selected_relay = r
	_node_panel.visible = true
	_node_title.text = r.display_name + (" (" + r.owner_team.to_upper() + ")" if r.owner_team != "" else " (NEUTRAL)")
	for child in _mod_container.get_children():
		child.queue_free()

	for m in MOD_LIST:
		var b := Button.new()
		b.text = "%s (%d FX)" % [m["name"], m["cost"]]
		b.disabled = r.owner_team != TEAM_CYAN or r.cooldown > 0.0 or _flux[TEAM_CYAN] < m["cost"]
		var mod_id: String = m["id"]
		var cost: float = m["cost"]
		b.pressed.connect(func():
			if r.owner_team == TEAM_CYAN and _flux[TEAM_CYAN] >= cost:
				_flux[TEAM_CYAN] -= cost
				r.active_mod = mod_id
				if mod_id != "overclock":
					r.overclock_target_id = ""
				r.cooldown = 6.0
				r.refresh_visuals()
				_open_relay_panel(r)
		)
		_mod_container.add_child(b)

	# Directed single-target Overclock selector
	if r.owner_team == TEAM_CYAN and r.active_mod == "overclock":
		var lbl := Label.new()
		lbl.text = "Overclock Target (Max 1 Boost):"
		_mod_container.add_child(lbl)
		for lid in r.linked_ids:
			var tb := Button.new()
			tb.text = "Route Boost → %s%s" % [lid, " [ACTIVE]" if r.overclock_target_id == lid else ""]
			tb.pressed.connect(func():
				r.overclock_target_id = lid
				r.refresh_visuals()
				_open_relay_panel(r)
			)
			_mod_container.add_child(tb)

func _update_hud() -> void:
	var c_alive := _units.filter(func(u): return u.team == TEAM_CYAN and u.status != "shattered").size()
	var a_alive := _units.filter(func(u): return u.team == TEAM_AMBER and u.status != "shattered").size()
	var bt := "  [BULLET-TIME]" if _drag_unit != null else ""
	_hud_label.text = "FLUX: %d  |  CYAN %d/4 (GATE %d%%)  |  AMBER %d/4 (GATE %d%%)%s" % [
		int(_flux[TEAM_CYAN]), c_alive, int(_gates[TEAM_CYAN]["shield"]), a_alive, int(_gates[TEAM_AMBER]["shield"]), bt
	]
