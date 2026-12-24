extends Control
class_name AetheriaVirtualJoystick

signal value_changed(value: Vector2)

@export var radius := 68.0
var value := Vector2.ZERO
var _active_index := -1
var _mouse_active := false
var _center := Vector2.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(164, 164)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_center = size * 0.5
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_center = size * 0.5
		queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _active_index == -1:
			_active_index = event.index
			_update_value(event.position)
		elif not event.pressed and event.index == _active_index:
			_active_index = -1
			_set_value(Vector2.ZERO)
	elif event is InputEventScreenDrag and event.index == _active_index:
		_update_value(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_mouse_active = event.pressed
		if _mouse_active:
			_update_value(event.position)
		else:
			_set_value(Vector2.ZERO)
	elif event is InputEventMouseMotion and _mouse_active:
		_update_value(event.position)

func _update_value(pointer: Vector2) -> void:
	var offset := (pointer - _center).limit_length(radius)
	_set_value(Vector2(offset.x / radius, offset.y / radius))

func _set_value(next_value: Vector2) -> void:
	value = next_value.limit_length(1.0)
	value_changed.emit(value)
	queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	draw_circle(c, radius + 10.0, Color(0.03, 0.06, 0.12, 0.42))
	draw_arc(c, radius + 5.0, 0.0, TAU, 48, Color(0.54, 0.82, 0.96, 0.65), 3.0, true)
	draw_circle(c + value * radius, 32.0, Color(0.30, 0.73, 0.92, 0.78))
	draw_arc(c + value * radius, 32.0, 0.0, TAU, 32, Color(0.88, 0.97, 1.0, 0.9), 2.0, true)
