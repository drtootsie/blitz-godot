extends Node3D
class_name PlayerRig

var _built: bool = false
var _anim_phase: float = 0.0
var _facing_yaw: float = 0.0

var _body_pivot: Node3D
var _helmet: MeshInstance3D
var _facemask: MeshInstance3D
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _fire_aura: MeshInstance3D
var _fire_tongues: Array[MeshInstance3D] = []
var _jersey_front_label: Label3D
var _jersey_back_label: Label3D
var _jersey_number: int = 0
var _ring: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _indicator_arrow: MeshInstance3D
var _indicator_mat: StandardMaterial3D
var _jersey_mat: StandardMaterial3D
var _pad_mat: StandardMaterial3D
var _base_team_col: Color = Color8(56, 189, 248)
var _flash_timer: float = 0.0
var _switch_pulse_timer: float = 0.0
var _was_stunned: bool = false
var _was_diving: bool = false
var _was_celebrating: bool = false
var _tumble_angle: float = 0.0

func _ready() -> void:
	_ensure_built()

func _make_mat(col: Color, unshaded: bool = false, emission: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if emission:
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 1.6
	return mat

func _add_part(parent: Node3D, size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _ensure_built() -> void:
	if _built:
		return
	_built = true

	_jersey_mat = _make_mat(_base_team_col)
	var pants_mat := _make_mat(Color8(235, 240, 248))
	_pad_mat = _make_mat(Color8(245, 248, 255))
	var skin_mat := _make_mat(Color8(198, 148, 112))
	var mask_mat := _make_mat(Color8(148, 163, 184))
	var cleat_mat := _make_mat(Color8(24, 24, 28))

	_body_pivot = Node3D.new()
	_body_pivot.position = Vector3(0.0, 0.95, 0.0)
	add_child(_body_pivot)

	# Chunky Blitz-style torso + exaggerated shoulder pads
	_add_part(_body_pivot, Vector3(0.95, 0.95, 0.62), Vector3(0.0, 0.42, 0.0), _jersey_mat)
	_add_part(_body_pivot, Vector3(1.38, 0.34, 0.72), Vector3(0.0, 0.78, 0.0), _pad_mat)
	_add_part(_body_pivot, Vector3(1.32, 0.28, 0.68), Vector3(0.0, 0.80, 0.0), _jersey_mat)

	# Procedural Jersey Number Labels (Front & Back)
	_jersey_front_label = _make_jersey_label(Vector3(0.0, 0.44, -0.32), Vector3(0.0, 180.0, 0.0))
	_jersey_back_label = _make_jersey_label(Vector3(0.0, 0.44, 0.32), Vector3.ZERO)
	_body_pivot.add_child(_jersey_front_label)
	_body_pivot.add_child(_jersey_back_label)

	# Helmet + facemask (-Z is forward)
	_helmet = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.36
	sm.height = 0.70
	_helmet.mesh = sm
	_helmet.material_override = _jersey_mat
	_helmet.position = Vector3(0.0, 1.24, 0.0)
	_body_pivot.add_child(_helmet)

	_facemask = _add_part(_body_pivot, Vector3(0.44, 0.20, 0.16), Vector3(0.0, 1.18, -0.34), mask_mat)

	# Left & Right Arms
	_left_arm = Node3D.new()
	_left_arm.position = Vector3(-0.76, 0.74, 0.0)
	_body_pivot.add_child(_left_arm)
	_add_part(_left_arm, Vector3(0.28, 0.56, 0.28), Vector3(0.0, -0.26, 0.0), _jersey_mat)
	_add_part(_left_arm, Vector3(0.24, 0.24, 0.24), Vector3(0.0, -0.60, 0.0), skin_mat)

	_right_arm = Node3D.new()
	_right_arm.position = Vector3(0.76, 0.74, 0.0)
	_body_pivot.add_child(_right_arm)
	_add_part(_right_arm, Vector3(0.28, 0.56, 0.28), Vector3(0.0, -0.26, 0.0), _jersey_mat)
	_add_part(_right_arm, Vector3(0.24, 0.24, 0.24), Vector3(0.0, -0.60, 0.0), skin_mat)

	# Left & Right Legs
	_left_leg = Node3D.new()
	_left_leg.position = Vector3(-0.27, -0.02, 0.0)
	_body_pivot.add_child(_left_leg)
	_add_part(_left_leg, Vector3(0.36, 0.68, 0.36), Vector3(0.0, -0.36, 0.0), pants_mat)
	_add_part(_left_leg, Vector3(0.38, 0.20, 0.48), Vector3(0.0, -0.78, -0.06), cleat_mat)

	_right_leg = Node3D.new()
	_right_leg.position = Vector3(0.27, -0.02, 0.0)
	_body_pivot.add_child(_right_leg)
	_add_part(_right_leg, Vector3(0.36, 0.68, 0.36), Vector3(0.0, -0.36, 0.0), pants_mat)
	_add_part(_right_leg, Vector3(0.38, 0.20, 0.48), Vector3(0.0, -0.78, -0.06), cleat_mat)

	# On-Fire Aura + Procedural Flame Tongues
	_fire_aura = MeshInstance3D.new()
	var fm := SphereMesh.new()
	fm.radius = 0.92
	fm.height = 1.9
	_fire_aura.mesh = fm
	var fmat := _make_mat(Color(1.0, 0.45, 0.05, 0.32), true, true)
	fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fire_aura.material_override = fmat
	_fire_aura.position = Vector3(0.0, 0.45, 0.0)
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
	_indicator_arrow.position = Vector3(0.0, 3.05, 0.0)
	_indicator_arrow.rotation_degrees = Vector3(180.0, 0.0, 0.0)
	_indicator_arrow.visible = false
	add_child(_indicator_arrow)

func _make_jersey_label(pos: Vector3, rot_deg: Vector3) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = "0"
	lbl.font_size = 64
	lbl.pixel_size = 0.0085
	lbl.outline_size = 10
	lbl.modulate = Color.WHITE
	lbl.outline_modulate = Color(0.05, 0.05, 0.08, 0.95)
	lbl.shaded = false
	lbl.position = pos
	lbl.rotation_degrees = rot_deg
	return lbl

func set_jersey_number(num: int) -> void:
	_ensure_built()
	_jersey_number = clampi(num, 0, 99)
	var txt := str(_jersey_number)
	_jersey_front_label.text = txt
	_jersey_back_label.text = txt

func get_jersey_number() -> int:
	return _jersey_number

func set_team_color(col: Color) -> void:
	_ensure_built()
	_base_team_col = col
	_jersey_mat.albedo_color = col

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

func update_anim(delta: float, vel: Vector3, stunned: bool, diving: bool, spinning: bool, on_fire: bool, celebrating: bool = false, winded: bool = false) -> void:
	_ensure_built()
	if _switch_pulse_timer > 0.0:
		_switch_pulse_timer = maxf(0.0, _switch_pulse_timer - delta)
		if _switch_pulse_timer <= 0.0:
			_ring_mat.emission_energy_multiplier = 1.8
			_indicator_mat.emission_energy_multiplier = 2.0

	if _ring.visible:
		var t_ms := Time.get_ticks_msec()
		var pulse_boost := 1.0 + (clampf(_switch_pulse_timer / 0.30, 0.0, 1.0) * 0.45)
		var r_pulse := (1.0 + 0.14 * sin(t_ms * 0.014)) * pulse_boost
		_ring.scale = Vector3(r_pulse, 1.0, r_pulse)
		_indicator_arrow.position.y = 3.05 + 0.22 * sin(t_ms * 0.012)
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
		_body_pivot.position.y = lerpf(0.95, 0.36, _tumble_angle / 1.42)
		_body_pivot.rotation = Vector3(_tumble_angle * 0.45, _facing_yaw + _tumble_angle * 0.6, _tumble_angle)
		_left_leg.rotation.x = 0.35
		_right_leg.rotation.x = -0.45
		_left_arm.rotation.x = -0.9
		_right_arm.rotation.x = 0.9
		return
	_was_stunned = false

	if diving:
		if not _was_diving:
			_was_diving = true
			_body_pivot.scale = Vector3(0.84, 1.24, 0.84)
		_body_pivot.position.y = 0.85
		_body_pivot.rotation = Vector3(-1.18, _facing_yaw, 0.0)
		_left_arm.rotation.x = -2.4
		_right_arm.rotation.x = -2.4
		_left_leg.rotation.x = 0.45
		_right_leg.rotation.x = 0.45
		return
	_was_diving = false

	if celebrating:
		if not _was_celebrating:
			_was_celebrating = true
			_body_pivot.scale = Vector3(0.88, 1.20, 0.88)
		_body_pivot.position.y = 0.95 + absf(sin(Time.get_ticks_msec() * 0.016)) * 0.45
		_body_pivot.rotation = Vector3(0.0, _facing_yaw, 0.0)
		_left_arm.rotation.x = -2.85
		_right_arm.rotation.x = -2.85
		_left_leg.rotation.x = 0.0
		_right_leg.rotation.x = 0.0
		return
	_was_celebrating = false

	if spinning:
		_facing_yaw += delta * 22.0

	var winded_breath: float = sin(Time.get_ticks_msec() * 0.009 + position.x) if winded else 0.0
	var bob := (winded_breath * 0.09 - 0.06 if winded else sin(Time.get_ticks_msec() * 0.012 + position.x) * 0.04) if spd <= 1.2 else absf(sin(_anim_phase)) * (0.11 if winded else 0.08)
	_body_pivot.position.y = 0.95 + bob
	var forward_lean := clampf(spd / 30.0, 0.0, 1.0) * 0.26 + (0.20 if winded else 0.0)
	_body_pivot.rotation = Vector3(-forward_lean, _facing_yaw, 0.0)
	if winded and spd <= 1.2:
		_body_pivot.scale = Vector3(1.0 + winded_breath * 0.04, 1.0 - winded_breath * 0.04, 1.0 + winded_breath * 0.04)

	if spd > 1.2:
		_anim_phase += delta * clampf(spd * 0.72, 6.0, 20.0)
		var swing := sin(_anim_phase) * 0.92
		_left_leg.rotation.x = swing
		_right_leg.rotation.x = -swing
		_left_arm.rotation.x = -swing * 0.95
		_right_arm.rotation.x = swing * 0.95
	else:
		_left_leg.rotation.x = lerpf(_left_leg.rotation.x, 0.0, minf(1.0, delta * 12.0))
		_right_leg.rotation.x = lerpf(_right_leg.rotation.x, 0.0, minf(1.0, delta * 12.0))
		_left_arm.rotation.x = lerpf(_left_arm.rotation.x, -0.35, minf(1.0, delta * 12.0))
		_right_arm.rotation.x = lerpf(_right_arm.rotation.x, -0.35, minf(1.0, delta * 12.0))
