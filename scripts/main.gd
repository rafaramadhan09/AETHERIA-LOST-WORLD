extends Node3D

const HUD_SCRIPT := preload("res://scripts/hud.gd")

@onready var world_root: Node3D = $World
@onready var actors_root: Node3D = $Actors
@onready var player: AetheriaPlayer = $Actors/Player
@onready var hud_layer: CanvasLayer = $HUD

var hud: AetheriaHUD
var quest_started := false
var quest_completed := false
var enemy_kills := 0
var enemies_required := 3
var quest_npc_position := Vector3(0, 0, 1)
var message_timer := 0.0

func _ready() -> void:
	_setup_environment()
	_build_world()
	_build_quest_npc()
	_spawn_enemies()
	_build_hud()
	player.player_died.connect(_on_player_died)
	player.stats_changed.connect(_on_player_stats_changed)
	var saved := SaveSystem.load_game(player)
	if saved.get("found", false):
		quest_started = saved.get("quest_started", false)
		quest_completed = saved.get("quest_completed", false)
		enemy_kills = saved.get("kills", 0)
	_update_quest_text()
	if hud:
		hud.show_message("Selamat datang di Lumeria!")
	UpdateChecker.update_available.connect(_on_update_available)
	UpdateChecker.check_for_updates()

func _process(delta: float) -> void:
	message_timer = maxf(0.0, message_timer - delta)
	if Input.is_action_just_pressed("ui_cancel"):
		_save_progress()
		if hud:
			hud.show_message("Progress disimpan.")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if is_node_ready() and is_instance_valid(player):
			_save_progress()

func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#3974a7")
	sky_material.sky_horizon_color = Color("#b8d9df")
	sky_material.ground_bottom_color = Color("#425c59")
	sky_material.ground_horizon_color = Color("#9ab9b0")
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	$WorldEnvironment.environment = environment

func _build_world() -> void:
	_add_static_box(world_root, "Ground", Vector3(0, -0.55, -8), Vector3(112, 1, 112), Color("#6e9b70"))
	_add_static_box(world_root, "VillagePath", Vector3(0, 0.015, -1), Vector3(5.0, 0.04, 25.0), Color("#b9a47c"))
	_add_static_box(world_root, "NorthPath", Vector3(0, 0.02, -20), Vector3(3.0, 0.05, 24.0), Color("#aa9875"))
	_add_static_box(world_root, "WestPath", Vector3(-7, 0.02, -18), Vector3(13.0, 0.05, 2.4), Color("#aa9875"))
	_add_house(Vector3(-7.2, 0, 0.5), Color("#e5d5b2"), Color("#8d6471"))
	_add_house(Vector3(7.2, 0, -1.5), Color("#d9e3d5"), Color("#617f94"))
	_add_house(Vector3(-7.0, 0, 8.0), Color("#e8d7c6"), Color("#9e8060"))
	_add_house(Vector3(7.0, 0, 8.0), Color("#d4dfdf"), Color("#6b8b83"))
	_add_well(Vector3(0, 0, -3.5))
	_add_sign(Vector3(0, 0, -11))

	for i in range(18):
		var x := -22.0 + float((i * 17) % 45)
		var z := -18.0 - float((i * 11) % 34)
		if absf(x) < 5.5 and z > -22.0:
			continue
		_add_tree(Vector3(x, 0, z), 0.85 + float(i % 4) * 0.12)

	for i in range(9):
		var x := -48.0 + float(i) * 12.0
		_add_mountain(Vector3(x, 0, -48.0 - float(i % 3) * 3.0), 8.0 + float(i % 3) * 2.0)

	for i in range(12):
		var rock_x := -18.0 + float((i * 13) % 37)
		var rock_z := -14.0 - float((i * 7) % 30)
		_add_rock(Vector3(rock_x, 0, rock_z), 0.55 + float(i % 3) * 0.25)

func _build_quest_npc() -> void:
	var npc := Node3D.new()
	npc.name = "VillageGuardian"
	npc.position = quest_npc_position
	actors_root.add_child(npc)
	_add_person_visual(npc, Color("#d8e5f0"), Color("#b47c54"), true)
	var marker := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.11
	ring.outer_radius = 0.16
	marker.mesh = ring
	marker.position = Vector3(0, 2.35, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#ffe38a")
	material.emission_enabled = true
	material.emission = Color("#d9a943")
	marker.material_override = material
	npc.add_child(marker)
	var label := Label3D.new()
	label.text = "PENJAGA  !"
	label.position = Vector3(0, 2.65, 0)
	label.font_size = 44
	label.pixel_size = 0.004
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("#fff2bf")
	npc.add_child(label)
	npc.add_to_group("quest_npc")

func _spawn_enemies() -> void:
	var positions := [Vector3(-13, 0.1, -23), Vector3(-18, 0.1, -30), Vector3(-5, 0.1, -34), Vector3(13, 0.1, -27), Vector3(19, 0.1, -37)]
	for i in range(positions.size()):
		var enemy := AetheriaEnemy.new()
		enemy.name = "ForestWisp_%02d" % (i + 1)
		enemy.position = positions[i]
		enemy.max_hp = 55.0 if i < 4 else 85.0
		enemy.move_speed = 2.1 if i < 4 else 2.7
		actors_root.add_child(enemy)
		enemy.set_target(player)
		enemy.defeated.connect(_on_enemy_defeated)
		_add_enemy_collision(enemy)

func _build_hud() -> void:
	var hud_control := Control.new()
	hud_control.set_script(HUD_SCRIPT)
	hud = hud_control as AetheriaHUD
	hud_layer.add_child(hud)
	hud.bind_player(player)

func _add_enemy_collision(enemy: CharacterBody3D) -> void:
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.3
	collision.shape = shape
	collision.position = Vector3(0, 0.65, 0)
	enemy.add_child(collision)

func interact() -> void:
	if player.is_dead:
		player.revive()
		hud.show_message("Aren kembali ke desa.")
		return
	if player.global_position.distance_to(quest_npc_position) > 4.0:
		hud.show_message("Dekati penjaga desa untuk berinteraksi.")
		return
	if quest_completed:
		hud.show_message("Penjaga: Terima kasih, pahlawan Lumeria!")
		return
	if not quest_started:
		quest_started = true
		enemy_kills = 0
		# Refresh the forest enemies so the quest can always be completed,
		# even if the player defeated some before accepting the quest.
		for old_enemy in get_tree().get_nodes_in_group("enemies"):
			old_enemy.queue_free()
		_spawn_enemies()
		hud.show_message("Misi dimulai: kalahkan 3 monster di hutan!")
	elif enemy_kills >= enemies_required:
		quest_completed = true
		player.gain_experience(120)
		player.add_gold(250)
		hud.show_message("Misi selesai! +120 EXP dan +250 Gold.")
		_save_progress()
	else:
		hud.show_message("Penjaga: Kalahkan monster di hutan (%d/%d)." % [enemy_kills, enemies_required])
	_update_quest_text()

func _on_enemy_defeated(_enemy: Node3D) -> void:
	if quest_started and not quest_completed:
		enemy_kills += 1
		player.gain_experience(35)
		player.add_gold(25)
		hud.set_enemy_count(enemy_kills, enemies_required)
		if enemy_kills >= enemies_required:
			hud.show_message("Target tercapai! Kembali ke penjaga desa.")
		_update_quest_text()
		_save_progress()
	else:
		# Optional combat before accepting the quest does not consume quest progress.
		player.gain_experience(15)
		player.add_gold(10)

func _update_quest_text() -> void:
	if quest_completed:
		hud.set_quest("Selesai: Ancaman Hutan. Jelajahi Lumeria!")
	elif quest_started:
		hud.set_quest("Kalahkan monster di hutan: %d / %d. Lalu kembali ke penjaga." % [mini(enemy_kills, enemies_required), enemies_required])
	else:
		hud.set_quest("Temui penjaga desa dan tekan INTERAKSI untuk menerima misi.")

func _on_player_died() -> void:
	hud.show_message("Aren tumbang. Tekan INTERAKSI untuk kembali ke desa.")

func _on_player_stats_changed() -> void:
	if player.is_dead and hud:
		hud.show_message("Aren tumbang. Tekan INTERAKSI untuk kembali ke desa.")

func _on_update_available(version: String, mandatory: bool, notes: String, release_url: String) -> void:
	if hud:
		hud.show_update_prompt(version, mandatory, notes, release_url)

func _save_progress() -> void:
	SaveSystem.save_game(player, quest_started, quest_completed, enemy_kills)

func _add_static_box(parent: Node3D, node_name: String, pos: Vector3, size_value: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	parent.add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size_value
	mesh.mesh = box
	mesh.material_override = _mat(color)
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size_value
	collision.shape = shape
	body.add_child(collision)

func _add_house(pos: Vector3, wall_color: Color, roof_color: Color) -> void:
	var house := Node3D.new()
	house.position = pos
	world_root.add_child(house)
	_add_box_visual(house, "Walls", Vector3(0, 1.1, 0), Vector3(4.2, 2.2, 3.4), wall_color)
	_add_box_visual(house, "RoofA", Vector3(-0.95, 2.45, 0), Vector3(2.35, 0.22, 3.9), roof_color, Vector3(0, 0, -0.38))
	_add_box_visual(house, "RoofB", Vector3(0.95, 2.45, 0), Vector3(2.35, 0.22, 3.9), roof_color, Vector3(0, 0, 0.38))
	_add_box_visual(house, "Door", Vector3(0, 0.82, -1.72), Vector3(0.8, 1.6, 0.08), Color("#5b4b46"))
	_add_static_box(house, "Foundation", Vector3(0, 0.15, 0), Vector3(4.4, 0.3, 3.6), Color("#857d70"))

func _add_tree(pos: Vector3, size_value: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * size_value
	world_root.add_child(tree)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.22
	trunk_mesh.bottom_radius = 0.32
	trunk_mesh.height = 2.6
	trunk.mesh = trunk_mesh
	trunk.position.y = 1.3
	trunk.material_override = _mat(Color("#70513e"))
	tree.add_child(trunk)
	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.28
	trunk_shape.height = 2.6
	trunk_collision.shape = trunk_shape
	trunk_collision.position.y = 1.3
	var tree_body := StaticBody3D.new()
	tree.add_child(tree_body)
	tree_body.add_child(trunk_collision)
	for i in 3:
		var crown := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 1.0
		sphere.height = 1.8
		sphere.radial_segments = 8
		crown.mesh = sphere
		crown.scale = Vector3(0.82 - float(i) * 0.1, 0.9, 0.82 - float(i) * 0.1)
		crown.position = Vector3(0, 2.5 + float(i) * 0.55, 0)
		crown.material_override = _mat(Color("#4d8664") if i % 2 == 0 else Color("#659b6e"))
		tree.add_child(crown)

func _add_mountain(pos: Vector3, height_value: float) -> void:
	var mount := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = height_value * 0.55
	cone.height = height_value
	cone.radial_segments = 7
	mount.mesh = cone
	mount.position = pos + Vector3(0, height_value * 0.5 - 1.0, 0)
	mount.material_override = _mat(Color("#718f93"))
	world_root.add_child(mount)

func _add_rock(pos: Vector3, size_value: float) -> void:
	var rock := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.6
	mesh.height = 1.0
	mesh.radial_segments = 7
	mesh.rings = 4
	rock.mesh = mesh
	rock.position = pos + Vector3(0, 0.22, 0)
	rock.scale = Vector3(size_value * 1.3, size_value * 0.65, size_value)
	rock.material_override = _mat(Color("#83908d"))
	world_root.add_child(rock)

func _add_well(pos: Vector3) -> void:
	var well := Node3D.new()
	well.position = pos
	world_root.add_child(well)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.6
	torus.outer_radius = 0.82
	ring.mesh = torus
	ring.position.y = 0.35
	ring.material_override = _mat(Color("#8b9ca1"))
	well.add_child(ring)
	_add_box_visual(well, "Water", Vector3(0, 0.3, 0), Vector3(1.1, 0.06, 1.1), Color("#4d9db5"))

func _add_sign(pos: Vector3) -> void:
	var sign := Node3D.new()
	sign.position = pos
	world_root.add_child(sign)
	_add_box_visual(sign, "Post", Vector3(0, 0.9, 0), Vector3(0.16, 1.8, 0.16), Color("#70513e"))
	_add_box_visual(sign, "Board", Vector3(0, 1.55, 0), Vector3(1.6, 0.6, 0.13), Color("#916b4b"))
	var label := Label3D.new()
	label.text = "HUTAN  →"
	label.position = Vector3(0, 1.55, -0.09)
	label.font_size = 40
	label.pixel_size = 0.004
	label.modulate = Color("#fff1d6")
	sign.add_child(label)

func _add_person_visual(parent: Node3D, clothes: Color, hair: Color, guardian: bool) -> void:
	_add_capsule_visual(parent, "Body", Vector3(0, 0.9, 0), 0.28, 0.78, clothes)
	_add_sphere_visual(parent, "Head", Vector3(0, 1.55, 0), Vector3(0.22, 0.25, 0.21), Color("#e7c3a9"))
	_add_sphere_visual(parent, "Hair", Vector3(0, 1.76, 0.03), Vector3(0.24, 0.13, 0.23), hair)
	_add_capsule_visual(parent, "ArmL", Vector3(-0.31, 0.98, 0), 0.08, 0.48, clothes.lightened(0.08))
	_add_capsule_visual(parent, "ArmR", Vector3(0.31, 0.98, 0), 0.08, 0.48, clothes.lightened(0.08))
	_add_capsule_visual(parent, "LegL", Vector3(-0.12, 0.35, 0), 0.09, 0.52, Color("#33445c"))
	_add_capsule_visual(parent, "LegR", Vector3(0.12, 0.35, 0), 0.09, 0.52, Color("#33445c"))

func _add_capsule_visual(parent: Node3D, node_name: String, pos: Vector3, radius_value: float, height_value: float, color: Color) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius_value
	mesh.height = height_value
	mesh.radial_segments = 8
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _mat(color)
	parent.add_child(instance)

func _add_sphere_visual(parent: Node3D, node_name: String, pos: Vector3, scale_value: Vector3, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 10
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	instance.scale = scale_value * 2.0
	instance.material_override = _mat(color)
	parent.add_child(instance)

func _add_box_visual(parent: Node3D, node_name: String, pos: Vector3, size_value: Vector3, color: Color, rot: Vector3 = Vector3.ZERO) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size_value
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	instance.rotation = rot
	instance.material_override = _mat(color)
	parent.add_child(instance)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material
