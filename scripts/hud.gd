extends Control
class_name AetheriaHUD

const GLYPH_SCRIPT := preload("res://scripts/action_glyph.gd")

var player: Node
var quest_text := "Temui penjaga desa untuk memulai petualangan."
var defeated_count := 0
var total_enemies := 3
var _hp_bar: ProgressBar
var _hp_label: Label
var _quest_label: Label
var _level_label: Label
var _gold_label: Label
var _weapon_label: Label
var _message_label: Label
var _joystick: AetheriaVirtualJoystick
var _touch_index := -1
var _look_tracking := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_hud()

func bind_player(target: Node) -> void:
	player = target
	if player:
		player.stats_changed.connect(refresh_stats)
		player.weapon_changed.connect(_on_weapon_changed)
		player.action_message.connect(show_message)
		refresh_stats()

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.075, 0.13, 0.88)
	style.border_color = Color("#6e9db5")
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	return style

func _build_hud() -> void:
	var top_panel := PanelContainer.new()
	top_panel.position = Vector2(18, 16)
	top_panel.size = Vector2(330, 132)
	top_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(top_panel)
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 3)
	top_panel.add_child(top_box)

	var title := Label.new()
	title.text = "AETHERIA  /  LOST WORLD"
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color("#dff7ff"))
	top_box.add_child(title)

	_hp_label = Label.new()
	_hp_label.text = "HP 100 / 100"
	_hp_label.add_theme_font_size_override("font_size", 13)
	top_box.add_child(_hp_label)

	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(295, 13)
	_hp_bar.max_value = 100
	_hp_bar.value = 100
	_hp_bar.show_percentage = false
	top_box.add_child(_hp_bar)

	_level_label = Label.new()
	_level_label.text = "LEVEL 1  |  EXP 0 / 100"
	_level_label.add_theme_font_size_override("font_size", 12)
	top_box.add_child(_level_label)
	_gold_label = Label.new()
	_gold_label.text = "GOLD 0"
	_gold_label.add_theme_font_size_override("font_size", 12)
	_gold_label.add_theme_color_override("font_color", Color("#f2d99b"))
	top_box.add_child(_gold_label)

	var quest_panel := PanelContainer.new()
	quest_panel.anchor_left = 1.0
	quest_panel.anchor_right = 1.0
	quest_panel.offset_left = -326
	quest_panel.offset_right = -18
	quest_panel.offset_top = 16
	quest_panel.offset_bottom = 116
	quest_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(quest_panel)
	var quest_box := VBoxContainer.new()
	quest_box.add_theme_constant_override("separation", 3)
	quest_panel.add_child(quest_box)
	var quest_title := Label.new()
	quest_title.text = "✦  MISI AKTIF"
	quest_title.add_theme_color_override("font_color", Color("#8de8ff"))
	quest_title.add_theme_font_size_override("font_size", 14)
	quest_box.add_child(quest_title)
	_quest_label = Label.new()
	_quest_label.text = quest_text
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_label.custom_minimum_size = Vector2(280, 57)
	_quest_label.add_theme_font_size_override("font_size", 12)
	quest_box.add_child(_quest_label)

	_joystick = AetheriaVirtualJoystick.new()
	_joystick.anchor_left = 0.0
	_joystick.anchor_top = 1.0
	_joystick.anchor_right = 0.0
	_joystick.anchor_bottom = 1.0
	_joystick.offset_left = 20
	_joystick.offset_top = -186
	_joystick.offset_right = 184
	_joystick.offset_bottom = -22
	add_child(_joystick)
	_joystick.value_changed.connect(_on_joystick_changed)

	var action_box := GridContainer.new()
	action_box.columns = 2
	action_box.anchor_left = 1.0
	action_box.anchor_top = 1.0
	action_box.anchor_right = 1.0
	action_box.anchor_bottom = 1.0
	action_box.offset_left = -202
	action_box.offset_top = -270
	action_box.offset_right = -16
	action_box.offset_bottom = -16
	action_box.add_theme_constant_override("h_separation", 7)
	action_box.add_theme_constant_override("v_separation", 7)
	add_child(action_box)
	_add_action_button(action_box, "SERANG", "attack", Callable(self, "_on_attack"), Color("#a94f59"))
	_add_action_button(action_box, "TUKAR", "switch", Callable(self, "_on_switch"), Color("#4e7899"))
	_add_action_button(action_box, "SKILL", "skill", Callable(self, "_on_skill"), Color("#4b83b5"))
	_add_action_button(action_box, "DODGE", "dodge", Callable(self, "_on_dodge"), Color("#438a7d"))
	_add_action_button(action_box, "LOMPAT", "jump", Callable(self, "_on_jump"), Color("#76649b"))
	_add_action_button(action_box, "AKSI", "interact", Callable(self, "_on_interact"), Color("#987b4d"))

	var weapon_panel := PanelContainer.new()
	weapon_panel.anchor_left = 0.5
	weapon_panel.anchor_right = 0.5
	weapon_panel.anchor_top = 1.0
	weapon_panel.anchor_bottom = 1.0
	weapon_panel.offset_left = -90
	weapon_panel.offset_right = 90
	weapon_panel.offset_top = -48
	weapon_panel.offset_bottom = -12
	weapon_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(weapon_panel)
	_weapon_label = Label.new()
	_weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_weapon_label.text = "KELAS: PEDANG"
	_weapon_label.add_theme_font_size_override("font_size", 13)
	weapon_panel.add_child(_weapon_label)

	_message_label = Label.new()
	_message_label.anchor_left = 0.5
	_message_label.anchor_right = 0.5
	_message_label.anchor_top = 0.5
	_message_label.anchor_bottom = 0.5
	_message_label.offset_left = -260
	_message_label.offset_right = 260
	_message_label.offset_top = 95
	_message_label.offset_bottom = 145
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.add_theme_font_size_override("font_size", 18)
	_message_label.add_theme_color_override("font_color", Color("#fff0b0"))
	add_child(_message_label)

func _add_action_button(parent: Control, label_text: String, glyph_name: String, callback: Callable, tint: Color) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(89, 81)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 12)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(tint.r * 0.30, tint.g * 0.30, tint.b * 0.30, 0.94)
	normal.border_color = tint.lightened(0.28)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(15)
	normal.content_margin_left = 3
	normal.content_margin_right = 3
	normal.content_margin_top = 3
	normal.content_margin_bottom = 3
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = tint.darkened(0.12)
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate()
	pressed.bg_color = tint.lightened(0.1)
	button.add_theme_stylebox_override("pressed", pressed)

	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(overlay)

	var glyph := Control.new()
	glyph.set_script(GLYPH_SCRIPT)
	glyph.set("glyph_name", glyph_name)
	glyph.position = Vector2(25, 5)
	glyph.size = Vector2(39, 38)
	overlay.add_child(glyph)

	var label := Label.new()
	label.text = label_text
	label.anchor_left = 0.0
	label.anchor_right = 1.0
	label.anchor_top = 1.0
	label.anchor_bottom = 1.0
	label.offset_left = 2
	label.offset_right = -2
	label.offset_top = -29
	label.offset_bottom = -5
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color("#f6f8ff"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(label)

	parent.add_child(button)
	button.pressed.connect(callback)

func _on_joystick_changed(value: Vector2) -> void:
	if player and player.has_method("set_move_input"):
		player.set_move_input(value)

func _on_attack() -> void:
	if player: player.attack()

func _on_switch() -> void:
	if player: player.switch_weapon()

func _on_skill() -> void:
	if player: player.cast_skill()

func _on_dodge() -> void:
	if player: player.dodge()

func _on_jump() -> void:
	if player: player.jump()

func _on_interact() -> void:
	if get_parent() and get_parent().get_parent() and get_parent().get_parent().has_method("interact"):
		get_parent().get_parent().interact()

func set_quest(text: String) -> void:
	quest_text = text
	if _quest_label:
		_quest_label.text = text

func set_enemy_count(current: int, total: int) -> void:
	defeated_count = current
	total_enemies = total

func refresh_stats() -> void:
	if not player:
		return
	_hp_label.text = "HP %d / %d" % [roundi(player.hp), roundi(player.max_hp)]
	_hp_bar.max_value = player.max_hp
	_hp_bar.value = player.hp
	_level_label.text = "LEVEL %d  |  EXP %d / %d" % [player.level, player.experience, player.level * 100]
	_gold_label.text = "GOLD %d" % player.gold

func _on_weapon_changed(weapon_name: String) -> void:
	_weapon_label.text = "KELAS: " + weapon_name

func show_message(message: String) -> void:
	if not _message_label:
		return
	_message_label.text = message

func show_update_prompt(version: String, mandatory: bool, notes: String, release_url: String) -> void:
	if not release_url.begins_with("https://github.com/"):
		return
	var dialog := ConfirmationDialog.new()
	dialog.title = "UPDATE TERSEDIA"
	dialog.dialog_text = "AETHERIA versi %s sudah tersedia.\n\n%s\n\n%s" % [
		version,
		notes,
		"Update ini wajib dipasang." if mandatory else "Kamu bisa memperbarui sekarang atau nanti."
	]
	dialog.ok_button_text = "BUKA HALAMAN UPDATE"
	dialog.cancel_button_text = "NANTI"
	add_child(dialog)
	dialog.confirmed.connect(func() -> void:
		OS.shell_open(release_url)
		dialog.queue_free()
	)
	dialog.canceled.connect(func() -> void:
		dialog.queue_free()
	)
	dialog.popup_centered()

func _input(event: InputEvent) -> void:
	if not player:
		return
	if event is InputEventScreenTouch:
		# Keep the lower-right action cluster free for buttons.
		if event.pressed and event.position.x > get_viewport_rect().size.x * 0.54 and event.position.y < get_viewport_rect().size.y * 0.56:
			_touch_index = event.index
			_look_tracking = true
		elif not event.pressed and event.index == _touch_index:
			_look_tracking = false
			_touch_index = -1
	elif event is InputEventScreenDrag and _look_tracking and event.index == _touch_index:
		player.add_camera_look(event.relative)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		player.add_camera_look(event.relative)
