extends CharacterBody3D
class_name AetheriaEnemy

signal defeated(enemy: Node3D)

@export var max_hp := 55.0
@export var move_speed := 2.15
@export var contact_damage := 8.0

var hp := 55.0
var target: Node3D
var attack_timer := 0.0
var is_defeated := false
var visual: Node3D

func _ready() -> void:
	hp = max_hp
	add_to_group("enemies")
	_build_visual()

func set_target(player: Node3D) -> void:
	target = player

func _physics_process(delta: float) -> void:
	if is_defeated or not is_instance_valid(target):
		return
	attack_timer = maxf(0.0, attack_timer - delta)
	var offset := target.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance > 1.55 and distance < 24.0:
		var direction := offset.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		rotation.y = atan2(-direction.x, -direction.z)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 3.0)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 3.0)
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	else:
		velocity.y = -0.5
	move_and_slide()
	if distance <= 1.65 and attack_timer <= 0.0 and target.has_method("receive_damage"):
		attack_timer = 1.35
		target.receive_damage(contact_damage)

func take_damage(amount: float) -> void:
	if is_defeated:
		return
	hp = maxf(0.0, hp - amount)
	if hp <= 0.0:
		is_defeated = true
		defeated.emit(self)
		queue_free()

func _build_visual() -> void:
	visual = Node3D.new()
	add_child(visual)
	var body := CapsuleMesh.new()
	body.radius = 0.34
	body.height = 1.25
	body.radial_segments = 8
	_add_mesh("Body", body, Vector3(0, 0.65, 0), Color("#8d526d"))
	var core := SphereMesh.new()
	core.radius = 0.18
	core.height = 0.36
	core.radial_segments = 8
	_add_mesh("Core", core, Vector3(0, 0.82, -0.27), Color("#ffb052"))
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.045
	eye_mesh.height = 0.09
	_add_mesh("EyeL", eye_mesh, Vector3(-0.105, 1.0, -0.22), Color("#fff0b1"))
	_add_mesh("EyeR", eye_mesh, Vector3(0.105, 1.0, -0.22), Color("#fff0b1"))

func _add_mesh(node_name: String, mesh: Mesh, pos: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	instance.material_override = mat
	visual.add_child(instance)
