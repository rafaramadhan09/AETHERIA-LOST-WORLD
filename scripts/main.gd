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
var selected_class := "SWORD"
var game_started := false
var title_layer: CanvasLayer
var _class_buttons: Dictionary = {}

func _ready() -> void:
	_setup_environment()
	_build_world()
	_build_quest_npc()
	_spawn_enemies()
	_build_hud()
	player.player_died.connect(_on_player_died)
	player.stats_changed.connect(_on_player_stats_changed)
	UpdateChecker.update_available.connect(_on_update_available)
	var saved := SaveSystem.load_game(player)
	selected_class = str(saved.get("player_class", "SWORD"))
	if saved.get("found", false):
		quest_started = saved.get("quest_started", false)
		quest_completed = saved.get("quest_completed", false)
		enemy_kills = saved.get("kills", 0)
	world_root.visible = false
	actors_root.visible = false
	hud_layer.visible = false
	actors_root.process_mode = Node.PROCESS_MODE_DISABLED
	_update_quest_text()
	_create_character_select()

func _create_character_select() -> void:
	title_layer = CanvasLayer.new()
	title_layer.layer = 20
	add_child(title_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_layer.add_child(root)
	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color("#07111f")
	root.add_child(backdrop)
	var upper_glow := ColorRect.new()
	upper_glow.size = Vector2(1280, 8)
	upper_glow.color = Color("#54d9ed")
	root.add_child(upper_glow)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -500
	panel.offset_top = -300
	panel.offset_right = 500
	panel.offset_bottom = 300
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#101f32")
	panel_style.border_color = Color("#315675")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(22)
	panel_style.shadow_color = Color(0, 0, 0, 0.38)
	panel_style.shadow_size = 18
	panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(content)
	var eyebrow := Label.new()
	eyebrow.text = "AN OFFLINE ACTION RPG  •  CHAPTER 01"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 13)
	eyebrow.add_theme_color_override("font_color", Color("#69d9ec"))
	content.add_child(eyebrow)
	var title := Label.new()
	title.text = "AETHERIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("#f2f6ff"))
	content.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "LOST WORLD  /  AWAKEN YOUR PATH"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 17)
	subtitle.add_theme_color_override("font_color", Color("#b6c9da"))
	content.add_child(subtitle)
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(620, 2)
	divider.color = Color("#34536b")
	content.add_child(divider)
	var prompt := Label.new()
	prompt.text = "AREN VEYR  —  PILIH KARAKTER DAN GAYA BERTARUNGMU"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 20)
	prompt.add_theme_color_override("font_color", Color("#f0d69c"))
	content.add_child(prompt)

	var cards := HBoxContainer.new()
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	cards.add_theme_constant_override("separation", 22)
	content.add_child(cards)
	var sword_button := Button.new()
	sword_button.custom_minimum_size = Vector2(390, 180)
	sword_button.text = "01  /  SWORDMASTER\nPEDANG AETHER\n\nPetarung garis depan. Tebasan cepat,\njarak dekat, dan pertahanan seimbang."
	sword_button.add_theme_font_size_override("font_size", 19)
	sword_button.pressed.connect(_select_class.bind("SWORD"))
	cards.add_child(sword_button)
	_class_buttons["SWORD"] = sword_button
	var mage_button := Button.new()
	mage_button.custom_minimum_size = Vector2(390, 180)
	mage_button.text = "02  /  ARCANIST\nPENYIHIR AETHER\n\nPengendali energi. Serangan jarak jauh\ndan ledakan sihir area."
	mage_button.add_theme_font_size_override("font_size", 19)
	mage_button.pressed.connect(_select_class.bind("MAGE"))
	cards.add_child(mage_button)
	_class_buttons["MAGE"] = mage_button
	_refresh_class_cards()

	var start_button := Button.new()
	start_button.text = "MASUK KE DUNIA LUMERIA"
	start_button.custom_minimum_size = Vector2(420, 58)
	start_button.add_theme_font_size_override("font_size", 20)
	var start_style := StyleBoxFlat.new()
	start_style.bg_color = Color("#1d7991")
	start_style.border_color = Color("#8beaff")
	start_style.set_border_width_all(2)
	start_style.set_corner_radius_all(13)
	start_button.add_theme_stylebox_override("normal", start_style)
	var start_hover := start_style.duplicate()
	start_hover.bg_color = Color("#279db8")
	start_button.add_theme_stylebox_override("hover", start_hover)
	start_button.pressed.connect(_start_adventure)
	var start_row := CenterContainer.new()
	start_row.add_child(start_button)
	content.add_child(start_row)

	var note := Label.new()
	note.text = "Kamu bisa mengganti kelas Pedang dan Penyihir kapan saja saat bermain."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 14)
	note.add_theme_color_override("font_color", Color("#9eb3c6"))
	content.add_child(note)
	var footer := Label.new()
	footer.text = "AETHERIA: LOST WORLD     •     VERSION 0.3.0"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", Color("#5e8099"))
	content.add_child(footer)

func _select_class(class_id: String) -> void:
	selected_class = "MAGE" if class_id == "MAGE" else "SWORD"
	_refresh_class_cards()

func _refresh_class_cards() -> void:
	for class_id in _class_buttons:
		var button: Button = _class_buttons[class_id]
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#173d59") if class_id == selected_class else Color("#17283b")
		style.border_color = Color("#70e6f3") if class_id == selected_class else Color("#344a60")
		style.set_border_width_all(3 if class_id == selected_class else 1)
		style.set_corner_radius_all(16)
		style.content_margin_left = 18
		style.content_margin_right = 18
		style.content_margin_top = 16
		style.content_margin_bottom = 16
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_stylebox_override("hover", style)
		var pressed := style.duplicate()
		pressed.bg_color = Color("#22516d")
		button.add_theme_stylebox_override("pressed", pressed)
		button.add_theme_color_override("font_color", Color("#f4fbff"))
		button.add_theme_color_override("font_hover_color", Color("#ffffff"))

func _start_adventure() -> void:
	if game_started:
		return
	game_started = true
	player.set_class_mode(selected_class)
	world_root.visible = true
	actors_root.visible = true
	hud_layer.visible = true
	actors_root.process_mode = Node.PROCESS_MODE_INHERIT
	if is_instance_valid(title_layer):
		title_layer.queue_free()
	hud.show_message("Selamat datang di Lumeria. Petualangan dimulai!")
	UpdateChecker.check_for_updates()

func _process(delta: float) -> void:
	message_timer = maxf(0.0, message_timer - delta)
	if game_started and Input.is_action_just_pressed("ui_cancel"):
		_save_progress()
		if hud:
			hud.show_message("Progress disimpan.")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if game_started and is_node_ready() and is_instance_valid(player):
			_save_progress()

func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.fog_enabled = true
	environment.fog_light_color = Color("#a9c6d1")
	environment.fog_density = 0.0035
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.04
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 1.14
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#3974a7")
	sky_material.sky_horizon_color = Color("#b8d9df")
	sky_material.ground_bottom_color = Color("#425c59")
	sky_material.ground_horizon_color = Color("#9ab9b0")
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.9
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	$WorldEnvironment.environment = environment

func _build_world() -> void:
	# A much larger walkable continent: Lumeria at the south, with four distant regions.
	_add_static_box(world_root, "WorldGround", Vector3(0, -0.55, -285), Vector3(600, 1, 680), Color("#718f70"))
	_add_static_box(world_root, "VillagePath", Vector3(0, 0.015, -1), Vector3(5.0, 0.04, 25.0), Color("#c1aa80"))
	_add_static_box(world_root, "NorthPath", Vector3(0, 0.02, -20), Vector3(3.0, 0.05, 24.0), Color("#b6a17e"))
	_add_static_box(world_root, "WestPath", Vector3(-7, 0.02, -18), Vector3(13.0, 0.05, 2.4), Color("#b6a17e"))
	_add_house(Vector3(-7.2, 0, 0.5), Color("#e5d5b2"), Color("#8d6471"))
	_add_house(Vector3(7.2, 0, -1.5), Color("#d9e3d5"), Color("#617f94"))
	_add_house(Vector3(-7.0, 0, 8.0), Color("#e8d7c6"), Color("#9e8060"))
	_add_house(Vector3(7.0, 0, 8.0), Color("#d4dfdf"), Color("#6b8b83"))
	_add_well(Vector3(0, 0, -3.5))
	_add_sign(Vector3(0, 0, -11))

	# A continuous road guides the player from the village into the continent.
	_add_box_visual(world_root, "RoadForest", Vector3(0, -0.015, -92), Vector3(4.2, 0.025, 145), Color("#b9a17b"))
	_add_box_visual(world_root, "RoadMoonlake", Vector3(52, -0.012, -170), Vector3(118, 0.025, 3.5), Color("#b9a17b"))
	_add_box_visual(world_root, "RoadFrostfall", Vector3(-55, -0.012, -335), Vector3(120, 0.025, 3.5), Color("#b9a17b"))
	_add_box_visual(world_root, "RoadEmberfall", Vector3(75, -0.012, -470), Vector3(125, 0.025, 3.5), Color("#b9a17b"))

	for i in range(42):
		var x := -40.0 + float((i * 19) % 81)
		var z := -22.0 - float((i * 13) % 58)
		if absf(x) < 9.0 and z > -27.0:
			continue
		_add_tree(Vector3(x, 0, z), 0.82 + float(i % 4) * 0.12)

	for i in range(12):
		var x := -48.0 + float(i) * 12.0
		_add_mountain(Vector3(x, 0, -55.0 - float(i % 3) * 5.0), 10.0 + float(i % 3) * 2.0)

	for i in range(16):
		var rock_x := -25.0 + float((i * 13) % 51)
		var rock_z := -14.0 - float((i * 7) % 40)
		_add_rock(Vector3(rock_x, 0, rock_z), 0.55 + float(i % 3) * 0.25)

	_build_ancient_ruins()
	_build_aether_grove()
	_build_expanded_regions()

func _build_expanded_regions() -> void:
	# Region floor palettes create broad scenic transitions across the continent.
	_add_box_visual(world_root, "WhisperingForestGround", Vector3(-5, -0.025, -145), Vector3(174, 0.035, 210), Color("#638a65"))
	_add_box_visual(world_root, "MoonlitShoreGround", Vector3(125, -0.023, -218), Vector3(155, 0.035, 172), Color("#668d83"))
	_add_box_visual(world_root, "FrostfallGround", Vector3(-150, -0.021, -405), Vector3(175, 0.04, 156), Color("#a3b8ba"))
	_add_box_visual(world_root, "EmberfallGround", Vector3(155, -0.019, -520), Vector3(170, 0.04, 128), Color("#887b6e"))

	# Forest canopy and woodland clearings.
	for i in range(118):
		var x := -91.0 + float((i * 47) % 183)
		var z := -72.0 - float((i * 61) % 190)
		if absf(x) < 8.0 and z > -130.0:
			continue
		_add_tree(Vector3(x, 0, z), 0.72 + float(i % 5) * 0.12)

	# Moonlit lake, shoreline stones and Aether crystals.
	var lake := MeshInstance3D.new()
	lake.name = "MoonlitLake"
	var lake_mesh := PlaneMesh.new()
	lake_mesh.size = Vector2(65, 43)
	lake.mesh = lake_mesh
	lake.position = Vector3(128, 0.025, -220)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.12, 0.39, 0.52, 0.86)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.metallic = 0.32
	water.roughness = 0.14
	water.emission_enabled = true
	water.emission = Color("#164f67") * 0.28
	lake.material_override = water
	world_root.add_child(lake)
	for i in range(22):
		var angle := TAU * float(i) / 22.0
		var shore := Vector3(128 + cos(angle) * 37.0, 0, -220 + sin(angle) * 25.0)
		_add_rock(shore, 0.7 + float(i % 3) * 0.22)
	for i in range(9):
		var crystal_pos := Vector3(88.0 + float(i % 3) * 31.0, 0, -180.0 - float(i / 3) * 28.0)
		_add_crystal(world_root, crystal_pos, Color("#76e7f6") if i % 2 == 0 else Color("#b79aff"), 1.0 + float(i % 3) * 0.35)

	# Frostfall Ridge is a snowy highland framed by distant peaks.
	for i in range(11):
		var px := -235.0 + float(i) * 17.0
		var pz := -455.0 - float(i % 3) * 17.0
		_add_mountain(Vector3(px, 0, pz), 18.0 + float(i % 4) * 4.0)
	for i in range(28):
		var x := -224.0 + float((i * 31) % 150)
		var z := -365.0 - float((i * 23) % 95)
		_add_rock(Vector3(x, 0, z), 0.55 + float(i % 4) * 0.28)
	for i in range(10):
		var x := -198.0 + float(i) * 12.0
		_add_crystal(world_root, Vector3(x, 0, -408.0 - float(i % 2) * 18.0), Color("#9de8f3"), 1.2 + float(i % 3) * 0.25)

	# Emberfall is a warm volcanic ruin district.
	for i in range(8):
		var x := 95.0 + float(i) * 17.0
		_add_mountain(Vector3(x, 0, -555.0 - float(i % 2) * 10.0), 15.0 + float(i % 3) * 3.0)
	for i in range(12):
		var x := 92.0 + float((i * 29) % 134)
		var z := -492.0 - float((i * 17) % 72)
		_add_crystal(world_root, Vector3(x, 0, z), Color("#ff986c") if i % 2 == 0 else Color("#f5c17a"), 1.0 + float(i % 3) * 0.35)
	_add_box_visual(world_root, "EmberAltar", Vector3(155, 0.42, -520), Vector3(11, 0.8, 9), Color("#554a4c"))
	_add_crystal(world_root, Vector3(155, 0.85, -520), Color("#ff9468"), 2.2)

	_add_region_gate(Vector3(0, 0, -66), "WHISPERING FOREST", Color("#9ce7c1"))
	_add_region_gate(Vector3(78, 0, -167), "MOONLIT LAKE", Color("#8deaff"))
	_add_region_gate(Vector3(-82, 0, -348), "FROSTFALL RIDGE", Color("#d7f2ff"))
	_add_region_gate(Vector3(82, 0, -466), "EMBERFALL RUINS", Color("#ffc28a"))

func _add_region_gate(pos: Vector3, title_text: String, tint: Color) -> void:
	var gate := Node3D.new()
	gate.position = pos
	world_root.add_child(gate)
	_add_box_visual(gate, "GateLeft", Vector3(-5.0, 3.1, 0), Vector3(0.75, 6.2, 0.75), Color("#536b73"))
	_add_box_visual(gate, "GateRight", Vector3(5.0, 3.1, 0), Vector3(0.75, 6.2, 0.75), Color("#536b73"))
	_add_box_visual(gate, "GateHeader", Vector3(0, 6.2, 0), Vector3(10.8, 0.65, 0.9), Color("#7d9493"))
	_add_box_visual(gate, "GateGlow", Vector3(0, 5.75, -0.48), Vector3(3.5, 0.08, 0.08), tint)
	var label := Label3D.new()
	label.text = title_text
	label.position = Vector3(0, 7.3, -0.1)
	label.font_size = 42
	label.pixel_size = 0.004
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = tint
	gate.add_child(label)

func _build_ancient_ruins() -> void:
	var ruins := Node3D.new()
	ruins.name = "AncientAetherRuins"
	ruins.position = Vector3(0, 0, -58)
	world_root.add_child(ruins)
	_add_box_visual(ruins, "RuinFoundation", Vector3(0, 0.18, 0), Vector3(15, 0.36, 11), Color("#64747a"))
	_add_box_visual(ruins, "InnerPlatform", Vector3(0, 0.42, 0), Vector3(9, 0.22, 7), Color("#87979a"))
	for i in range(4):
		var side := -1.0 if i % 2 == 0 else 1.0
		var front_back := -1.0 if i < 2 else 1.0
		var column_pos := Vector3(side * 5.1, 0, front_back * 3.4)
		_add_box_visual(ruins, "RuinPillar_%d" % i, column_pos + Vector3(0, 2.0, 0), Vector3(0.8, 4.0, 0.8), Color("#73878b"))
		_add_box_visual(ruins, "PillarCap_%d" % i, column_pos + Vector3(0, 4.1, 0), Vector3(1.25, 0.28, 1.25), Color("#9aaba9"))
	_add_box_visual(ruins, "BrokenLintel", Vector3(0, 4.45, -3.4), Vector3(9.8, 0.42, 0.7), Color("#7e9295"), Vector3(0, 0, -0.045))
	_add_box_visual(ruins, "Altar", Vector3(0, 1.05, 0), Vector3(2.4, 1.1, 2.0), Color("#455c70"))
	_add_crystal(ruins, Vector3(0, 2.25, 0), Color("#62e9f7"), 1.65)
	_add_box_visual(ruins, "BrokenStoneL", Vector3(-7.3, 0.85, -1.1), Vector3(1.0, 1.7, 2.1), Color("#687c80"), Vector3(0, 0, 0.22))
	_add_box_visual(ruins, "BrokenStoneR", Vector3(7.2, 0.65, 1.4), Vector3(1.0, 1.3, 2.1), Color("#687c80"), Vector3(0, 0, -0.16))

func _build_aether_grove() -> void:
	var grove_positions := [
		Vector3(-24, 0, -44), Vector3(-20, 0, -49), Vector3(22, 0, -46),
		Vector3(26, 0, -52), Vector3(-8, 0, -65), Vector3(9, 0, -68),
		Vector3(-34, 0, -60), Vector3(35, 0, -64)
	]
	for i in range(grove_positions.size()):
		var tint := Color("#67d9ee") if i % 2 == 0 else Color("#b28bff")
		_add_crystal(world_root, grove_positions[i], tint, 1.1 + float(i % 3) * 0.25)
	var lake := MeshInstance3D.new()
	lake.name = "MoonlitPool"
	var lake_mesh := PlaneMesh.new()
	lake_mesh.size = Vector2(18, 12)
	lake.mesh = lake_mesh
	lake.position = Vector3(31, 0.045, -54)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.12, 0.48, 0.62, 0.78)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.metallic = 0.28
	water.roughness = 0.16
	water.emission_enabled = true
	water.emission = Color("#164b62") * 0.22
	lake.material_override = water
	world_root.add_child(lake)
	_add_rock(Vector3(20, 0, -48), 1.6)
	_add_rock(Vector3(41, 0, -49), 1.8)
	_add_rock(Vector3(21, 0, -60), 1.4)
	_add_rock(Vector3(40, 0, -60), 1.5)

func _add_crystal(parent: Node3D, pos: Vector3, tint: Color, height_value: float) -> void:
	var crystal := Node3D.new()
	crystal.position = pos
	parent.add_child(crystal)
	var shard := MeshInstance3D.new()
	var shard_mesh := PrismMesh.new()
	shard_mesh.size = Vector3(0.55, height_value, 0.55)
	shard.mesh = shard_mesh
	shard.position.y = height_value * 0.5
	shard.rotation.y = 0.35
	var crystal_mat := StandardMaterial3D.new()
	crystal_mat.albedo_color = tint
	crystal_mat.emission_enabled = true
	crystal_mat.emission = tint * 0.42
	crystal_mat.metallic = 0.18
	crystal_mat.roughness = 0.22
	shard.material_override = crystal_mat
	crystal.add_child(shard)
	var light := OmniLight3D.new()
	light.position.y = height_value * 0.72
	light.light_color = tint
	light.light_energy = 0.55
	light.omni_range = 4.5
	crystal.add_child(light)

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
	if game_started:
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
	_add_box_visual(house, "WindowL", Vector3(-1.25, 1.25, -1.735), Vector3(0.58, 0.58, 0.055), Color("#72bfd2"))
	_add_box_visual(house, "WindowR", Vector3(1.25, 1.25, -1.735), Vector3(0.58, 0.58, 0.055), Color("#72bfd2"))
	_add_box_visual(house, "Eave", Vector3(0, 2.12, -1.88), Vector3(4.35, 0.18, 0.18), roof_color.darkened(0.12))
	_add_box_visual(house, "Chimney", Vector3(-1.35, 2.85, 0.7), Vector3(0.48, 1.1, 0.52), Color("#80695e"))
	_add_static_box(house, "Foundation", Vector3(0, 0.15, 0), Vector3(4.4, 0.3, 3.6), Color("#857d70"))

func _add_tree(pos: Vector3, size_value: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * size_value
	world_root.add_child(tree)

	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.15
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = 3.1
	trunk_mesh.radial_segments = 12
	trunk.mesh = trunk_mesh
	trunk.position.y = 1.55
	trunk.material_override = _mat(Color("#6b4b38"))
	tree.add_child(trunk)

	var trunk_body := StaticBody3D.new()
	tree.add_child(trunk_body)
	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.25
	trunk_shape.height = 3.0
	trunk_collision.shape = trunk_shape
	trunk_collision.position.y = 1.5
	trunk_body.add_child(trunk_collision)

	var leaf_colors := [Color("#315f55"), Color("#3f795f"), Color("#4d896b")]
	for tier in range(3):
		var foliage := MeshInstance3D.new()
		var foliage_mesh := CylinderMesh.new()
		foliage_mesh.top_radius = 0.0
		foliage_mesh.bottom_radius = 1.16 - float(tier) * 0.19
		foliage_mesh.height = 2.05 - float(tier) * 0.1
		foliage_mesh.radial_segments = 11
		foliage.mesh = foliage_mesh
		foliage.position = Vector3(0, 2.55 + float(tier) * 0.72, 0)
		foliage.material_override = _mat(leaf_colors[tier])
		tree.add_child(foliage)

	var aether_leaf := MeshInstance3D.new()
	var leaf_mesh := PrismMesh.new()
	leaf_mesh.size = Vector3(0.13, 0.55, 0.12)
	aether_leaf.mesh = leaf_mesh
	aether_leaf.position = Vector3(0.38, 4.1, 0.0)
	aether_leaf.material_override = _mat(Color("#77cbb3"))
	tree.add_child(aether_leaf)

func _add_mountain(pos: Vector3, height_value: float) -> void:
	var mount := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = height_value * 0.58
	cone.height = height_value
	cone.radial_segments = 12
	mount.mesh = cone
	mount.position = pos + Vector3(0, height_value * 0.5 - 1.0, 0)
	mount.material_override = _mat(Color("#718b91"))
	world_root.add_child(mount)

	var snow_cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.0
	cap_mesh.bottom_radius = height_value * 0.18
	cap_mesh.height = height_value * 0.22
	cap_mesh.radial_segments = 12
	snow_cap.mesh = cap_mesh
	snow_cap.position = pos + Vector3(0, height_value * 0.86 - 1.0, 0)
	snow_cap.material_override = _mat(Color("#d8e8e5"))
	world_root.add_child(snow_cap)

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
