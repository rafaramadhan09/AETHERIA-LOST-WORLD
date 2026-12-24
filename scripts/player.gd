extends CharacterBody3D
class_name AetheriaPlayer

signal stats_changed
signal player_died
signal weapon_changed(weapon_name: String)
signal action_message(message: String)

const WALK_SPEED := 4.2
const RUN_SPEED := 6.0
const JUMP_VELOCITY := 5.0
const MELEE_DAMAGE := 24.0
const GUN_DAMAGE := 15.0
const SKILL_DAMAGE := 36.0

var max_hp := 100.0
var hp := 100.0
var level := 1
var experience := 0
var gold := 0
var current_weapon := "SWORD"
var current_class := "SWORD"
var is_dead := false

var _virtual_move := Vector2.ZERO
var _camera_pivot: Node3D
var _visual_root: Node3D
var _sword_visual: Node3D
var _gun_visual: Node3D
var _staff_visual: Node3D
var _attack_cooldown := 0.0
var _skill_cooldown := 0.0
var _dodge_time := 0.0
var _dodge_cooldown := 0.0
var _dash_velocity := Vector3.ZERO
var _visual_time := 0.0
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D

@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

func _ready() -> void:
	_add_keyboard_actions()
	_camera_pivot = $CameraPivot
	_build_character_visual()
	_update_weapon_visuals()
	add_to_group("player")

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_skill_cooldown = maxf(0.0, _skill_cooldown - delta)
	_dodge_cooldown = maxf(0.0, _dodge_cooldown - delta)
	_visual_time += delta

	var keyboard_move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_input := _virtual_move
	if keyboard_move.length() > move_input.length():
		move_input = keyboard_move
	move_input = move_input.limit_length(1.0)

	var forward := -_camera_pivot.global_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := _camera_pivot.global_basis.x
	right.y = 0.0
	right = right.normalized()
	var move_direction := (right * move_input.x) + (forward * -move_input.y)
	move_direction = move_direction.normalized()

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY

	if _dodge_time > 0.0:
		_dodge_time -= delta
		velocity.x = _dash_velocity.x
		velocity.z = _dash_velocity.z
	else:
		var speed := RUN_SPEED if Input.is_action_pressed("sprint") else WALK_SPEED
		velocity.x = move_direction.x * speed
		velocity.z = move_direction.z * speed

	if move_direction.length() > 0.08:
		rotation.y = lerp_angle(rotation.y, atan2(-move_direction.x, -move_direction.z), minf(1.0, delta * 12.0))

	move_and_slide()
	_animate_visual(delta, move_input.length() > 0.12)

func _add_keyboard_actions() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("sprint", KEY_SHIFT)

func _add_key_action(action_name: String, key_code: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = key_code
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey and existing.physical_keycode == key_code:
			return
	InputMap.action_add_event(action_name, event)

func set_move_input(value: Vector2) -> void:
	_virtual_move = value.limit_length(1.0)

func add_camera_look(delta_pixels: Vector2) -> void:
	_camera_pivot.rotation.y -= delta_pixels.x * 0.004
	_camera_pivot.rotation.x = clampf(_camera_pivot.rotation.x - delta_pixels.y * 0.003, -0.42, 0.32)

func jump() -> void:
	if is_on_floor() and not is_dead:
		velocity.y = JUMP_VELOCITY

func attack() -> void:
	if is_dead or _attack_cooldown > 0.0:
		return
	if current_class == "SWORD":
		_melee_attack()
	else:
		_mage_attack()

func _melee_attack() -> void:
	_attack_cooldown = 0.48
	var best_target: Node3D = null
	var best_distance := 3.0
	var facing := -global_basis.z
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("take_damage"):
			continue
		var offset: Vector3 = enemy.global_position - global_position
		var distance := offset.length()
		if distance < best_distance and distance > 0.01 and facing.dot(offset.normalized()) > 0.05:
			best_distance = distance
			best_target = enemy
	if best_target:
		best_target.take_damage(MELEE_DAMAGE)
		action_message.emit("Pedang mengenai sasaran!")
	else:
		action_message.emit("Tidak ada musuh dalam jangkauan.")

func _mage_attack() -> void:
	_attack_cooldown = 0.72
	var best_target: Node3D = null
	var best_distance := 18.0
	var facing := -camera.global_basis.z
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("take_damage"):
			continue
		var offset: Vector3 = enemy.global_position + Vector3.UP * 0.7 - camera.global_position
		var distance := offset.length()
		if distance < best_distance and distance > 0.01 and facing.dot(offset.normalized()) > 0.58:
			best_distance = distance
			best_target = enemy
	var endpoint := camera.global_position + facing * 18.0
	if best_target:
		endpoint = best_target.global_position + Vector3.UP * 0.8
		best_target.take_damage(22.0)
		action_message.emit("Aether bolt mengenai sasaran!")
	else:
		action_message.emit("Aether bolt dilepaskan.")
	_spawn_arcane_bolt(endpoint)

func _spawn_arcane_bolt(endpoint: Vector3) -> void:
	var bolt := MeshInstance3D.new()
	var orb := SphereMesh.new()
	orb.radius = 0.16
	orb.height = 0.32
	orb.radial_segments = 16
	orb.rings = 8
	bolt.mesh = orb
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("#8af2ff")
	glow.emission_enabled = true
	glow.emission = Color("#3bd8ff") * 2.2
	glow.roughness = 0.12
	bolt.material_override = glow
	get_tree().current_scene.add_child(bolt)
	bolt.global_position = camera.global_position + (-camera.global_basis.z * 0.8)
	var tween := create_tween()
	tween.tween_property(bolt, "global_position", endpoint, 0.22)
	tween.tween_callback(Callable(bolt, "queue_free"))

func _shoot() -> void:
	_attack_cooldown = 0.32
	var origin := camera.global_position
	var direction := -camera.global_basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 38.0)
	query.exclude = [get_rid()]
	query.collision_mask = 1
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if not result.is_empty():
		var collider = result.get("collider")
		if collider and collider.is_in_group("enemies") and collider.has_method("take_damage"):
			collider.take_damage(GUN_DAMAGE)
			action_message.emit("Tembakan mengenai sasaran!")
		else:
			action_message.emit("Tembakan dilepaskan.")
	else:
		action_message.emit("Tembakan dilepaskan.")

func cast_skill() -> void:
	if is_dead or _skill_cooldown > 0.0:
		action_message.emit("Aether Burst sedang cooldown.")
		return
	var radius := 5.5
	var damage := SKILL_DAMAGE
	if current_class == "MAGE":
		_skill_cooldown = 6.5
		radius = 7.5
		damage = 48.0
	else:
		_skill_cooldown = 5.5
	var hits := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and enemy is Node3D and global_position.distance_to(enemy.global_position) <= radius:
			enemy.take_damage(damage)
			hits += 1
	action_message.emit(("Arcane Nova" if current_class == "MAGE" else "Aether Burst") + "! Musuh terkena: %d" % hits)

func dodge() -> void:
	if is_dead or _dodge_cooldown > 0.0:
		return
	var move_input := _virtual_move
	var keyboard_move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if keyboard_move.length() > move_input.length():
		move_input = keyboard_move
	var direction := Vector3.ZERO
	if move_input.length() >= 0.1:
		var camera_forward := -_camera_pivot.global_basis.z
		camera_forward.y = 0.0
		camera_forward = camera_forward.normalized()
		var camera_right := _camera_pivot.global_basis.x
		camera_right.y = 0.0
		camera_right = camera_right.normalized()
		direction = (camera_right * move_input.x) + (camera_forward * -move_input.y)
	else:
		direction = -global_basis.z
	direction.y = 0.0
	direction = direction.normalized()
	_dash_velocity = direction * 11.5
	_dodge_time = 0.18
	_dodge_cooldown = 1.0

func set_class_mode(mode: String) -> void:
	current_class = "MAGE" if mode == "MAGE" else "SWORD"
	current_weapon = current_class
	_update_weapon_visuals()
	weapon_changed.emit("PENYIHIR" if current_class == "MAGE" else "PEDANG")

func switch_weapon() -> void:
	set_class_mode("MAGE" if current_class == "SWORD" else "SWORD")
	action_message.emit("Kelas berganti: " + ("Penyihir" if current_class == "MAGE" else "Pedang"))

func _update_weapon_visuals() -> void:
	if _sword_visual:
		_sword_visual.visible = current_class == "SWORD"
	if _gun_visual:
		_gun_visual.visible = false
	if _staff_visual:
		_staff_visual.visible = current_class == "MAGE"

func receive_damage(amount: float) -> void:
	if is_dead:
		return
	hp = maxf(0.0, hp - amount)
	stats_changed.emit()
	if hp <= 0.0:
		is_dead = true
		player_died.emit()

func heal(amount: float) -> void:
	hp = minf(max_hp, hp + amount)
	stats_changed.emit()

func gain_experience(amount: int) -> void:
	experience += amount
	var needed := level * 100
	while experience >= needed:
		experience -= needed
		level += 1
		max_hp += 10.0
		hp = max_hp
		needed = level * 100
		action_message.emit("Level naik! Sekarang level %d." % level)
	stats_changed.emit()

func add_gold(amount: int) -> void:
	gold += amount
	stats_changed.emit()

func revive() -> void:
	is_dead = false
	hp = max_hp
	global_position = Vector3(0, 0.1, 7)
	velocity = Vector3.ZERO
	stats_changed.emit()

func _build_character_visual() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "CharacterVisual"
	add_child(_visual_root)

	# Layered navy travel coat and fitted inner suit.
	_add_capsule(_visual_root, "Coat", Vector3(0, 0.98, 0), 0.32, 0.72, Color("#203858"))
	_add_box(_visual_root, "InnerChest", Vector3(0, 1.14, -0.055), Vector3(0.36, 0.42, 0.12), Color("#d7e4ef"))
	_add_box(_visual_root, "CoatPanelL", Vector3(-0.19, 0.77, -0.045), Vector3(0.17, 0.65, 0.10), Color("#315b83"))
	_add_box(_visual_root, "CoatPanelR", Vector3(0.19, 0.77, -0.045), Vector3(0.17, 0.65, 0.10), Color("#315b83"))
	_add_box(_visual_root, "Cape", Vector3(0, 1.06, 0.20), Vector3(0.58, 0.95, 0.12), Color("#172942"))
	_add_box(_visual_root, "CapeTrim", Vector3(0, 0.62, 0.125), Vector3(0.56, 0.055, 0.035), Color("#d7bd78"))

	# Face, larger anime-readable eyes and layered fringe.
	_add_sphere(_visual_root, "Neck", Vector3(0, 1.39, 0), Vector3(0.13, 0.12, 0.13), Color("#f0c8ad"))
	_add_sphere(_visual_root, "Face", Vector3(0, 1.58, 0), Vector3(0.235, 0.27, 0.22), Color("#f4cfb5"))
	_add_sphere(_visual_root, "HairBase", Vector3(0, 1.77, 0.035), Vector3(0.265, 0.17, 0.25), Color("#121f36"))
	for i in range(7):
		var fringe := _make_mesh_instance("HairFringe_%d" % i, _cone_mesh(0.082, 0.30 + float(i % 3) * 0.05), Color("#172c4b"))
		fringe.position = Vector3(-0.21 + float(i) * 0.07, 1.68 + (0.035 if i % 2 == 0 else -0.005), -0.16)
		fringe.rotation = Vector3(0.18, 0, -0.15 + float(i) * 0.05)
		_visual_root.add_child(fringe)
	for i in range(3):
		var side_lock := _make_mesh_instance("SideHair_%d" % i, _cone_mesh(0.075, 0.38), Color("#1c3455"))
		side_lock.position = Vector3(-0.22 if i % 2 == 0 else 0.22, 1.52 - float(i % 2) * 0.08, 0.035)
		side_lock.rotation.z = -0.12 if i % 2 == 0 else 0.12
		_visual_root.add_child(side_lock)

	_add_sphere(_visual_root, "EyeWhiteL", Vector3(-0.085, 1.59, -0.197), Vector3(0.061, 0.052, 0.025), Color("#f7fbff"))
	_add_sphere(_visual_root, "EyeWhiteR", Vector3(0.085, 1.59, -0.197), Vector3(0.061, 0.052, 0.025), Color("#f7fbff"))
	_add_sphere(_visual_root, "EyeL", Vector3(-0.085, 1.59, -0.222), Vector3(0.030, 0.039, 0.018), Color("#37cbe8"))
	_add_sphere(_visual_root, "EyeR", Vector3(0.085, 1.59, -0.222), Vector3(0.030, 0.039, 0.018), Color("#37cbe8"))
	_add_sphere(_visual_root, "EyeSparkL", Vector3(-0.095, 1.608, -0.238), Vector3(0.010, 0.012, 0.008), Color("#ffffff"))
	_add_sphere(_visual_root, "EyeSparkR", Vector3(0.075, 1.608, -0.238), Vector3(0.010, 0.012, 0.008), Color("#ffffff"))

	# Scarf, gold fasteners, shoulder guards and fitted gloves.
	_add_box(_visual_root, "Scarf", Vector3(0, 1.35, -0.03), Vector3(0.42, 0.12, 0.29), Color("#59b9d2"))
	_add_sphere(_visual_root, "ScarfClasp", Vector3(0, 1.34, -0.19), Vector3(0.055, 0.055, 0.03), Color("#e8ca82"))
	_left_arm = _add_capsule(_visual_root, "ArmL", Vector3(-0.37, 1.02, 0), 0.095, 0.52, Color("#e5edf4"))
	_right_arm = _add_capsule(_visual_root, "ArmR", Vector3(0.37, 1.02, 0), 0.095, 0.52, Color("#e5edf4"))
	_add_sphere(_visual_root, "ShoulderL", Vector3(-0.37, 1.25, 0), Vector3(0.16, 0.12, 0.16), Color("#b4cbd8"))
	_add_sphere(_visual_root, "ShoulderR", Vector3(0.37, 1.25, 0), Vector3(0.16, 0.12, 0.16), Color("#b4cbd8"))
	_add_sphere(_visual_root, "GloveL", Vector3(-0.39, 0.76, -0.01), Vector3(0.09, 0.10, 0.09), Color("#293f5b"))
	_add_sphere(_visual_root, "GloveR", Vector3(0.39, 0.76, -0.01), Vector3(0.09, 0.10, 0.09), Color("#293f5b"))
	_add_box(_visual_root, "Belt", Vector3(0, 0.72, -0.015), Vector3(0.49, 0.10, 0.40), Color("#d6b66d"))
	_add_sphere(_visual_root, "BeltGem", Vector3(0, 0.73, -0.225), Vector3(0.065, 0.07, 0.025), Color("#62d8e8"))

	# Tall boots and gold-edged greaves.
	_left_leg = _add_capsule(_visual_root, "LegL", Vector3(-0.14, 0.42, 0), 0.105, 0.62, Color("#1b2c47"))
	_right_leg = _add_capsule(_visual_root, "LegR", Vector3(0.14, 0.42, 0), 0.105, 0.62, Color("#1b2c47"))
	_add_box(_visual_root, "BootL", Vector3(-0.14, 0.13, -0.035), Vector3(0.22, 0.20, 0.32), Color("#293d57"))
	_add_box(_visual_root, "BootR", Vector3(0.14, 0.13, -0.035), Vector3(0.22, 0.20, 0.32), Color("#293d57"))

	_sword_visual = Node3D.new()
	_sword_visual.name = "Sword"
	_visual_root.add_child(_sword_visual)
	_add_box(_sword_visual, "Blade", Vector3(0.49, 0.9, -0.08), Vector3(0.09, 0.88, 0.055), Color("#a9f2ff"))
	_add_box(_sword_visual, "BladeCore", Vector3(0.49, 0.9, -0.113), Vector3(0.025, 0.72, 0.018), Color("#e8fcff"))
	_add_box(_sword_visual, "Guard", Vector3(0.49, 0.48, -0.08), Vector3(0.29, 0.075, 0.10), Color("#f1d28a"))
	_add_box(_sword_visual, "Grip", Vector3(0.49, 0.35, -0.08), Vector3(0.075, 0.23, 0.075), Color("#26354c"))

	_gun_visual = Node3D.new()
	_gun_visual.name = "EnergyPistol"
	_visual_root.add_child(_gun_visual)
	_add_box(_gun_visual, "GunBody", Vector3(0.43, 1.0, -0.1), Vector3(0.14, 0.16, 0.34), Color("#273a5b"))
	_add_box(_gun_visual, "GunGlow", Vector3(0.43, 1.08, -0.18), Vector3(0.08, 0.045, 0.2), Color("#5fe4ff"))

	_staff_visual = Node3D.new()
	_staff_visual.name = "AetherStaff"
	_visual_root.add_child(_staff_visual)
	_add_box(_staff_visual, "StaffWood", Vector3(-0.48, 1.0, 0.0), Vector3(0.075, 1.22, 0.075), Color("#6b4b3b"))
	_add_box(_staff_visual, "StaffTrim", Vector3(-0.48, 1.56, 0.0), Vector3(0.16, 0.13, 0.16), Color("#e8d08d"))
	var staff_orb := _add_sphere(_staff_visual, "AetherOrb", Vector3(-0.48, 1.72, 0.0), Vector3(0.13, 0.16, 0.13), Color("#73e8ff"))
	var orb_material := StandardMaterial3D.new()
	orb_material.albedo_color = Color("#73e8ff")
	orb_material.emission_enabled = true
	orb_material.emission = Color("#37c9ee") * 1.9
	orb_material.roughness = 0.12
	staff_orb.material_override = orb_material

func _animate_visual(delta: float, moving: bool) -> void:
	if not _visual_root:
		return
	var amount := 1.0 if moving else 0.15
	_visual_root.position.y = sin(_visual_time * (10.0 if moving else 2.0)) * 0.025 * amount
	if _left_arm:
		_left_arm.rotation.x = sin(_visual_time * 9.0) * 0.22 * amount
	if _right_arm:
		_right_arm.rotation.x = -sin(_visual_time * 9.0) * 0.22 * amount

func _make_mesh_instance(node_name: String, mesh: Mesh, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = _material(color)
	return instance

func _add_sphere(parent: Node3D, node_name: String, pos: Vector3, scale_value: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 20
	mesh.rings = 12
	var instance := _make_mesh_instance(node_name, mesh, color)
	instance.position = pos
	instance.scale = scale_value * 2.0
	parent.add_child(instance)
	return instance

func _add_capsule(parent: Node3D, node_name: String, pos: Vector3, radius_value: float, height_value: float, color: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = pos
	parent.add_child(pivot)
	var mesh := CapsuleMesh.new()
	mesh.radius = radius_value
	mesh.height = height_value
	mesh.radial_segments = 14
	var instance := _make_mesh_instance("Mesh", mesh, color)
	pivot.add_child(instance)
	return pivot

func _add_box(parent: Node3D, node_name: String, pos: Vector3, size_value: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size_value
	var instance := _make_mesh_instance(node_name, mesh, color)
	instance.position = pos
	parent.add_child(instance)
	return instance

func _cone_mesh(radius_value: float, height_value: float) -> Mesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius_value
	mesh.height = height_value
	mesh.radial_segments = 6
	return mesh

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.58
	mat.metallic = 0.08
	return mat
