extends Node3D
class_name PlayerRig

var _built: bool = false
var _anim_phase: float = 0.0
var _facing_yaw: float = 0.0

var _body_pivot: Node3D
var _torso_pivot: Node3D
var _helmet: MeshInstance3D
var _helmet_stripe: MeshInstance3D
var _chinstrap: MeshInstance3D
var _facemask: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _left_forearm: Node3D
var _right_forearm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _left_shin: Node3D
var _right_shin: Node3D
var _shadow: MeshInstance3D
var _front_number_label: Label3D
var _back_number_label: Label3D
var _fire_aura: MeshInstance3D
var _fire_tongues: Array[MeshInstance3D] = []
var _ring: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _indicator_arrow: MeshInstance3D
var _indicator_mat: StandardMaterial3D
var _jersey_mat: StandardMaterial3D
var _pad_mat: StandardMaterial3D
var _helmet_mat: StandardMaterial3D
var _stripe_mat: StandardMaterial3D
var _base_team_col: Color = Color8(56, 189, 248)
var _jersey_number: int = 88
var _flash_timer: float = 0.0
var _switch_pulse_timer: float = 0.0
var _stiff_arm_timer: float = 0.0
var _was_stunned: bool = false
var _was_diving: bool = false
var _was_celebrating: bool = false
var _tumble_angle: float = 0.0

func _ready() -> void:
	_ensure_built()

func _make_mat(col: Color, unshaded: bool = false, emission: bool = false, metallic: float = 0.0, roughness: float = 0.68) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.metallic = metallic
	mat.roughness = roughness
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if emission:
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 1.6
	return mat

func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: StandardMaterial3D, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi

func _make_capsule(radius: float, height: float) -> CapsuleMesh:
	var cm := CapsuleMesh.new()
	cm.radius = radius
	cm.height = height
	cm.radial_segments = 10
	cm.rings = 4
	return cm

func _make_cylinder(top_r: float, bot_r: float, height: float) -> CylinderMesh:
	var cy := CylinderMesh.new()
	cy.top_radius = top_r
	cy.bottom_radius = bot_r
	cy.height = height
	cy.radial_segments = 12
	return cy

func _ensure_built() -> void:
	if _built:
		return
	_built = true

	_jersey_mat = _make_mat(_base_team_col, false, false, 0.05, 0.55)
	var pants_mat := _make_mat(Color8(236, 242, 250), false, false, 0.04, 0.52)
	_pad_mat = _make_mat(Color8(245, 248, 255), false, false, 0.12, 0.36)
	_helmet_mat = _make_mat(_base_team_col, false, false, 0.25, 0.22)
	_stripe_mat = _make_mat(Color8(250, 250, 252), false, false, 0.15, 0.28)
	var skin_mat := _make_mat(Color8(198, 148, 112), false, false, 0.0, 0.72)
	var mask_mat := _make_mat(Color8(186, 198, 214), false, false, 0.45, 0.26)
	var cleat_mat := _make_mat(Color8(22, 24, 30), false, false, 0.08, 0.48)
	var earhole_mat := _make_mat(Color8(18, 22, 30), false, false, 0.1, 0.4)

	# Ground Contact Shadow (anchored on turf)
	_shadow = _add_mesh(
		self,
		_make_cylinder(0.72, 0.76, 0.03),
		Vector3(0.0, 0.02, 0.0),
		_make_mat(Color(0.0, 0.0, 0.0, 0.46), true)
	)
	(_shadow.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	_body_pivot = Node3D.new()
	_body_pivot.position = Vector3(0.0, 0.96, 0.0)
	add_child(_body_pivot)

	_torso_pivot = Node3D.new()
	_body_pivot.add_child(_torso_pivot)

	# V-tapered Blitz torso: broad chest -> tapered waist -> athletic hips
	_add_mesh(_torso_pivot, _make_cylinder(0.46, 0.34, 0.56), Vector3(0.0, 0.50, 0.0), _jersey_mat)
	_add_mesh(_torso_pivot, _make_cylinder(0.35, 0.36, 0.28), Vector3(0.0, 0.12, 0.0), pants_mat)
	_add_mesh(_torso_pivot, _make_capsule(0.34, 0.72), Vector3(0.0, 0.38, 0.0), _jersey_mat, Vector3(0.0, 0.0, 90.0))

	# Oversized angled NFL Blitz 2000 shoulder pads + collar + jersey stripes
	_add_mesh(_torso_pivot, _make_capsule(0.24, 1.24), Vector3(0.0, 0.78, 0.0), _pad_mat, Vector3(0.0, 0.0, 90.0))
	_add_mesh(_torso_pivot, _make_cylinder(0.28, 0.34, 0.24), Vector3(-0.46, 0.78, 0.0), _jersey_mat, Vector3(0.0, 0.0, 18.0))
	_add_mesh(_torso_pivot, _make_cylinder(0.28, 0.34, 0.24), Vector3(0.46, 0.78, 0.0), _jersey_mat, Vector3(0.0, 0.0, -18.0))
	# Shoulder stripes
	_add_mesh(_torso_pivot, _make_cylinder(0.295, 0.31, 0.08), Vector3(-0.52, 0.76, 0.0), _stripe_mat, Vector3(0.0, 0.0, 18.0))
	_add_mesh(_torso_pivot, _make_cylinder(0.295, 0.31, 0.08), Vector3(0.52, 0.76, 0.0), _stripe_mat, Vector3(0.0, 0.0, -18.0))
	# Neck roll / collar
	_add_mesh(_torso_pivot, _make_cylinder(0.20, 0.26, 0.16), Vector3(0.0, 0.94, 0.0), _pad_mat)

	# Front & Back Jersey Numbers
	_front_number_label = _make_number_label(Vector3(0.0, 0.46, -0.39), Vector3(0.0, 180.0, 0.0))
	_back_number_label = _make_number_label(Vector3(0.0, 0.48, 0.39), Vector3.ZERO)
	_torso_pivot.add_child(_front_number_label)
	_torso_pivot.add_child(_back_number_label)
	set_jersey_number(_jersey_number)

	# Glossy Helmet + Center Stripe + Earholes + Chinstrap + 3-Bar Facemask (-Z is forward)
	var sm := SphereMesh.new()
	sm.radius = 0.37
	sm.height = 0.72
	sm.radial_segments = 16
	sm.rings = 10
	_helmet = _add_mesh(_torso_pivot, sm, Vector3(0.0, 1.26, 0.0), _helmet_mat)

	var stripe_box := BoxMesh.new()
	stripe_box.size = Vector3(0.11, 0.56, 0.72)
	_helmet_stripe = _add_mesh(_helmet, stripe_box, Vector3(0.0, 0.10, 0.02), _stripe_mat)

	# Earholes
	_add_mesh(_helmet, _make_cylinder(0.06, 0.06, 0.04), Vector3(-0.35, -0.04, 0.02), earhole_mat, Vector3(0.0, 0.0, 90.0))
	_add_mesh(_helmet, _make_cylinder(0.06, 0.06, 0.04), Vector3(0.35, -0.04, 0.02), earhole_mat, Vector3(0.0, 0.0, 90.0))

	# Chinstrap
	var chin_box := BoxMesh.new()
	chin_box.size = Vector3(0.36, 0.08, 0.12)
	_chinstrap = _add_mesh(_helmet, chin_box, Vector3(0.0, -0.26, -0.20), _stripe_mat)

	# 3-Bar Cage Facemask
	_facemask = Node3D.new()
	_facemask.position = Vector3(0.0, 1.20, -0.34)
	_torso_pivot.add_child(_facemask)
	for bar_y in [0.08, -0.01, -0.10]:
		_add_mesh(_facemask, _make_cylinder(0.022, 0.022, 0.44), Vector3(0.0, bar_y, -0.03), mask_mat, Vector3(0.0, 0.0, 90.0))
	for bar_x in [-0.17, 0.0, 0.17]:
		_add_mesh(_facemask, _make_cylinder(0.020, 0.020, 0.22), Vector3(bar_x, -0.01, -0.03), mask_mat)

	# Sculpted Left & Right Arms (bicep + forearm + team-colored glove)
	_left_arm = Node3D.new()
	_left_arm.position = Vector3(-0.74, 0.74, 0.0)
	_torso_pivot.add_child(_left_arm)
	_add_mesh(_left_arm, _make_capsule(0.13, 0.34), Vector3(0.0, -0.16, 0.0), _jersey_mat)
	_left_forearm = Node3D.new()
	_left_forearm.position = Vector3(0.0, -0.34, 0.0)
	_left_arm.add_child(_left_forearm)
	_add_mesh(_left_forearm, _make_capsule(0.105, 0.30), Vector3(0.0, -0.14, 0.0), skin_mat)
	_add_mesh(_left_forearm, _make_capsule(0.115, 0.20), Vector3(0.0, -0.32, 0.0), _jersey_mat)

	_right_arm = Node3D.new()
	_right_arm.position = Vector3(0.74, 0.74, 0.0)
	_torso_pivot.add_child(_right_arm)
	_add_mesh(_right_arm, _make_capsule(0.13, 0.34), Vector3(0.0, -0.16, 0.0), _jersey_mat)
	_right_forearm = Node3D.new()
	_right_forearm.position = Vector3(0.0, -0.34, 0.0)
	_right_arm.add_child(_right_forearm)
	_add_mesh(_right_forearm, _make_capsule(0.105, 0.30), Vector3(0.0, -0.14, 0.0), skin_mat)
	_add_mesh(_right_forearm, _make_capsule(0.115, 0.20), Vector3(0.0, -0.32, 0.0), _jersey_mat)

	# Sculpted Left & Right Legs (muscular thigh + calf + cleat)
	_left_leg = Node3D.new()
	_left_leg.position = Vector3(-0.26, -0.02, 0.0)
	_body_pivot.add_child(_left_leg)
	_add_mesh(_left_leg, _make_capsule(0.175, 0.44), Vector3(0.0, -0.22, 0.0), pants_mat)
	_left_shin = Node3D.new()
	_left_shin.position = Vector3(0.0, -0.44, 0.0)
	_left_leg.add_child(_left_shin)
	_add_mesh(_left_shin, _make_capsule(0.135, 0.38), Vector3(0.0, -0.19, 0.0), _pad_mat)
	_add_mesh(_left_shin, _make_capsule(0.14, 0.38), Vector3(0.0, -0.42, -0.07), cleat_mat, Vector3(90.0, 0.0, 0.0))

	_right_leg = Node3D.new()
	_right_leg.position = Vector3(0.26, -0.02, 0.0)
	_body_pivot.add_child(_right_leg)
	_add_mesh(_right_leg, _make_capsule(0.175, 0.44), Vector3(0.0, -0.22, 0.0), pants_mat)
	_right_shin = Node3D.new()
	_right_shin.position = Vector3(0.0, -0.44, 0.0)
	_right_leg.add_child(_right_shin)
	_add_mesh(_right_shin, _make_capsule(0.135, 0.38), Vector3(0.0, -0.19, 0.0), _pad_mat)
	_add_mesh(_right_shin, _make_capsule(0.14, 0.38), Vector3(0.0, -0.42, -0.07), cleat_mat, Vector3(90.0, 0.0, 0.0))

	# On-Fire Aura + Procedural Flame Tongues
	_fire_aura = MeshInstance3D.new()
	var fm := SphereMesh.new()
	fm.radius = 0.96
	fm.height = 1.98
	_fire_aura.mesh = fm
	var fmat := _make_mat(Color(1.0, 0.45, 0.05, 0.32), true, true)
	fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fire_aura.material_override = fmat
	_fire_aura.position = Vector3(0.0, 0.48, 0.0)
	_fire_aura.visible = false
	_body_pivot.add_child(_fire_aura)

	var flame_mat := _make_mat(Color(1.0, 0.72, 0.12, 0.62), true, true)
	flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for fi in range(4):
		var tongue := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.22
		cm.height = 0.95
		tongue.mesh = cm
		tongue.material_override = flame_mat
		var ang: float = float(fi) * (TAU / 4.0)
		tongue.position = Vector3(cos(ang) * 0.56, 0.65, sin(ang) * 0.56)
		_fire_aura.add_child(tongue)
		_fire_tongues.append(tongue)

	# Ground Selection Ring + Overhead Active Player Beacon
	_ring = MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.88
	rm.outer_radius = 1.38
	_ring.mesh = rm
	_ring_mat = _make_mat(Color8(250, 204, 21), true, true)
	_ring_mat.emission_energy_multiplier = 1.8
	_ring.material_override = _ring_mat
	_ring.position = Vector3(0.0, 0.06, 0.0)
	_ring.visible = false
	add_child(_ring)

	_indicator_arrow = MeshInstance3D.new()
	var am := PrismMesh.new()
	am.size = Vector3(0.68, 0.72, 0.68)
	_indicator_arrow.mesh = am
	_indicator_mat = _make_mat(Color8(250, 204, 21), true, true)
	_indicator_mat.emission_energy_multiplier = 2.0
	_indicator_arrow.material_override = _indicator_mat
	_indicator_arrow.position = Vector3(0.0, 3.15, 0.0)
	_indicator_arrow.rotation_degrees = Vector3(180.0, 0.0, 0.0)
	_indicator_arrow.visible = false
	add_child(_indicator_arrow)

func _make_number_label(pos: Vector3, rot_deg: Vector3) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = "%d" % _jersey_number
	lbl.font_size = 64
	lbl.pixel_size = 0.0082
	lbl.modulate = Color8(248, 250, 252)
	lbl.outline_size = 10
	lbl.outline_modulate = Color(0.0, 0.0, 0.0, 0.92)
	lbl.position = pos
	lbl.rotation_degrees = rot_deg
	return lbl

func set_jersey_number(num: int) -> void:
	_ensure_built()
	_jersey_number = clampi(num, 0, 99)
	var txt := "%d" % _jersey_number
	if _front_number_label != null:
		_front_number_label.text = txt
	if _back_number_label != null:
		_back_number_label.text = txt

func get_jersey_number() -> int:
	return _jersey_number

func set_team_color(col: Color) -> void:
	_ensure_built()
	_base_team_col = col
	_jersey_mat.albedo_color = col
	if _helmet_mat != null:
		_helmet_mat.albedo_color = col

func set_ring_visible(vis: bool) -> void:
	_ensure_built()
	_ring.visible = vis
	_indicator_arrow.visible = vis

func set_ring_color(col: Color) -> void:
	_ensure_built()
	_ring_mat.albedo_color = col
	_ring_mat.emission = col
	_indicator_mat.albedo_color = col
	_indicator_mat.emission = col

func set_helmet_visible(vis: bool) -> void:
	_ensure_built()
	_helmet.visible = vis
	_facemask.visible = vis

func trigger_squash(s: Vector3) -> void:
	_ensure_built()
	_body_pivot.scale = s

func trigger_stiff_arm() -> void:
	_ensure_built()
	_stiff_arm_timer = 0.30

func trigger_switch_pulse() -> void:
	_ensure_built()
	_switch_pulse_timer = 0.30
	_ring_mat.emission_energy_multiplier = 3.2
	_indicator_mat.emission_energy_multiplier = 3.4

func trigger_hit_flash() -> void:
	_ensure_built()
	_flash_timer = 0.20
	_body_pivot.scale = Vector3(1.22, 0.80, 1.22)
	_jersey_mat.emission_enabled = true
	_jersey_mat.emission = Color(1.0, 0.92, 0.65)
	_jersey_mat.emission_energy_multiplier = 2.4
	_pad_mat.emission_enabled = true
	_pad_mat.emission = Color(1.0, 0.92, 0.65)
	_pad_mat.emission_energy_multiplier = 2.4

func update_anim(
	delta: float,
	vel: Vector3,
	stunned: bool,
	diving: bool,
	spinning: bool,
	on_fire: bool,
	celebrating: bool = false,
	hurdling: bool = false,
	stiff_arming: bool = false,
	winded: bool = false
) -> void:
	_ensure_built()
	if _switch_pulse_timer > 0.0:
		_switch_pulse_timer = maxf(0.0, _switch_pulse_timer - delta)
		if _switch_pulse_timer <= 0.0:
			_ring_mat.emission_energy_multiplier = 1.8
			_indicator_mat.emission_energy_multiplier = 2.0
	if _stiff_arm_timer > 0.0:
		_stiff_arm_timer = maxf(0.0, _stiff_arm_timer - delta)

	# Keep ground contact shadow pinned to turf even during hurdle jumps
	if _shadow != null:
		_shadow.position.y = 0.02 - position.y
		var air_shrink := clampf(1.0 - position.y * 0.14, 0.55, 1.0)
		_shadow.scale = Vector3(air_shrink, 1.0, air_shrink)

	if _ring.visible:
		var t_ms := Time.get_ticks_msec()
		var pulse_boost := 1.0 + (clampf(_switch_pulse_timer / 0.30, 0.0, 1.0) * 0.45)
		var r_pulse := (1.0 + 0.14 * sin(t_ms * 0.014)) * pulse_boost
		_ring.scale = Vector3(r_pulse, 1.0, r_pulse)
		_indicator_arrow.position.y = 3.15 + 0.22 * sin(t_ms * 0.012)
		var arrow_scale := 1.0 + (clampf(_switch_pulse_timer / 0.30, 0.0, 1.0) * 0.55)
		_indicator_arrow.scale = Vector3(arrow_scale, arrow_scale, arrow_scale)
		_indicator_arrow.rotation.y += delta * 3.5

	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
		if _flash_timer <= 0.0:
			_jersey_mat.emission_enabled = false
			_pad_mat.emission_enabled = false

	if delta > 0.0:
		var scale_t := 1.0 - exp(-14.0 * delta)
		_body_pivot.scale = _body_pivot.scale.lerp(Vector3.ONE, scale_t)

	var flat_vel := Vector3(vel.x, 0.0, vel.z)
	var spd := flat_vel.length()

	if spd > 1.0 and not stunned:
		var target_yaw := atan2(-flat_vel.x, -flat_vel.z)
		_facing_yaw = lerp_angle(_facing_yaw, target_yaw, minf(1.0, delta * 14.0))

	_fire_aura.visible = on_fire
	if on_fire:
		var t_fire: float = Time.get_ticks_msec() * 0.018
		var pulse := 1.0 + 0.14 * sin(t_fire)
		_fire_aura.scale = Vector3(pulse, pulse * (1.0 + 0.08 * cos(t_fire * 1.3)), pulse)
		_fire_aura.rotation.y += delta * 4.5
		for fi in range(_fire_tongues.size()):
			var tongue := _fire_tongues[fi]
			var f_osc: float = 0.85 + 0.35 * sin(t_fire * 1.4 + float(fi) * 1.57)
			tongue.scale = Vector3(1.0, f_osc, 1.0)

	if stunned:
		if not _was_stunned:
			_was_stunned = true
			_tumble_angle = 0.0
		_tumble_angle = minf(1.42, _tumble_angle + delta * 11.0)
		_body_pivot.position.y = lerpf(0.96, 0.34, _tumble_angle / 1.42)
		_body_pivot.rotation = Vector3(_tumble_angle * 0.45, _facing_yaw + _tumble_angle * 0.6, _tumble_angle)
		_torso_pivot.rotation = Vector3.ZERO
		_left_leg.rotation.x = 0.38
		_right_leg.rotation.x = -0.48
		_left_shin.rotation.x = 0.45
		_right_shin.rotation.x = 0.25
		_left_arm.rotation.x = -0.95
		_right_arm.rotation.x = 0.95
		_left_forearm.rotation.x = -0.4
		_right_forearm.rotation.x = -0.4
		return
	_was_stunned = false

	if diving:
		if not _was_diving:
			_was_diving = true
			_body_pivot.scale = Vector3(0.84, 1.24, 0.84)
		_body_pivot.position.y = 0.82
		_body_pivot.rotation = Vector3(-1.24, _facing_yaw, 0.0)
		_torso_pivot.rotation = Vector3.ZERO
		_left_arm.rotation.x = -2.55
		_right_arm.rotation.x = -2.55
		_left_forearm.rotation.x = -0.2
		_right_forearm.rotation.x = -0.2
		_left_leg.rotation.x = 0.48
		_right_leg.rotation.x = 0.48
		_left_shin.rotation.x = 0.15
		_right_shin.rotation.x = 0.15
		return
	_was_diving = false

	if celebrating:
		if not _was_celebrating:
			_was_celebrating = true
			_body_pivot.scale = Vector3(0.88, 1.20, 0.88)
		_body_pivot.position.y = 0.96 + absf(sin(Time.get_ticks_msec() * 0.016)) * 0.48
		_body_pivot.rotation = Vector3(0.0, _facing_yaw, 0.0)
		_torso_pivot.rotation = Vector3.ZERO
		_left_arm.rotation.x = -2.85
		_right_arm.rotation.x = -2.85
		_left_forearm.rotation.x = -0.35
		_right_forearm.rotation.x = -0.35
		_left_leg.rotation.x = 0.0
		_right_leg.rotation.x = 0.0
		_left_shin.rotation.x = 0.0
		_right_shin.rotation.x = 0.0
		return
	_was_celebrating = false

	if spinning:
		_facing_yaw += delta * 22.0

	var winded_breath: float = sin(Time.get_ticks_msec() * 0.009 + position.x) if winded else 0.0
	var bob := (winded_breath * 0.09 - 0.06 if winded else sin(Time.get_ticks_msec() * 0.012 + position.x) * 0.04) if spd <= 1.2 else absf(sin(_anim_phase)) * (0.11 if winded else 0.10)
	_body_pivot.position.y = 0.96 + bob
	var forward_lean := clampf(spd / 28.0, 0.0, 1.0) * 0.34 + (0.20 if winded else 0.0)
	_body_pivot.rotation = Vector3(-forward_lean, _facing_yaw, 0.0)
	if winded and spd <= 1.2:
		_body_pivot.scale = Vector3(1.0 + winded_breath * 0.04, 1.0 - winded_breath * 0.04, 1.0 + winded_breath * 0.04)

	if hurdling:
		_torso_pivot.rotation = Vector3(-0.18, 0.0, 0.0)
		_left_leg.rotation.x = -1.25
		_left_shin.rotation.x = 1.45
		_right_leg.rotation.x = -0.65
		_right_shin.rotation.x = 1.15
		_left_arm.rotation.x = -1.45
		_right_arm.rotation.x = -1.10
		_left_forearm.rotation.x = -0.65
		_right_forearm.rotation.x = -0.65
		return

	if spd > 1.2:
		_anim_phase += delta * clampf(spd * 0.78, 7.0, 22.0)
		var swing := sin(_anim_phase) * 1.12
		_left_leg.rotation.x = swing
		_right_leg.rotation.x = -swing
		_left_shin.rotation.x = maxf(0.0, -swing) * 0.95 + 0.22
		_right_shin.rotation.x = maxf(0.0, swing) * 0.95 + 0.22
		_left_arm.rotation.x = -swing * 1.05
		_right_arm.rotation.x = swing * 1.05
		_left_forearm.rotation.x = -0.95
		_right_forearm.rotation.x = -0.95
	else:
		var idle_t := minf(1.0, delta * 12.0)
		_left_leg.rotation.x = lerpf(_left_leg.rotation.x, 0.0, idle_t)
		_right_leg.rotation.x = lerpf(_right_leg.rotation.x, 0.0, idle_t)
		_left_shin.rotation.x = lerpf(_left_shin.rotation.x, 0.10, idle_t)
		_right_shin.rotation.x = lerpf(_right_shin.rotation.x, 0.10, idle_t)
		_left_arm.rotation.x = lerpf(_left_arm.rotation.x, -0.42, idle_t)
		_right_arm.rotation.x = lerpf(_right_arm.rotation.x, -0.42, idle_t)
		_left_forearm.rotation.x = lerpf(_left_forearm.rotation.x, -0.75, idle_t)
		_right_forearm.rotation.x = lerpf(_right_forearm.rotation.x, -0.75, idle_t)

	if stiff_arming or _stiff_arm_timer > 0.0:
		_torso_pivot.rotation = Vector3(-0.10, 0.28, 0.0)
		_right_arm.rotation.x = -1.60
		_right_forearm.rotation.x = -0.08
	else:
		_torso_pivot.rotation = _torso_pivot.rotation.lerp(Vector3.ZERO, minf(1.0, delta * 14.0))
