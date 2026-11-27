extends Area3D
class_name SwingPanel

@export var open_angle_degrees: float = 95.0
@export var panel_size: Vector3 = Vector3(1.0, 2.1, 0.12)
@export var panel_color: Color = Color(0.28, 0.16, 0.09)
@export var label: String = "Door"

var is_open := false
var _panel: MeshInstance3D
var _busy := false

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 2
	collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(panel_size.x, panel_size.y, 0.35)
	shape.shape = box
	shape.position = Vector3(panel_size.x * 0.5, panel_size.y * 0.5, 0.0)
	add_child(shape)

	_panel = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = panel_size
	_panel.mesh = mesh
	_panel.position = Vector3(panel_size.x * 0.5, panel_size.y * 0.5, 0.0)
	var material := StandardMaterial3D.new()
	material.albedo_color = panel_color
	material.roughness = 0.72
	_panel.material_override = material
	add_child(_panel)

func interact() -> void:
	if _busy:
		return
	_busy = true
	is_open = not is_open
	var target := deg_to_rad(open_angle_degrees if is_open else 0.0)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "rotation:y", target, 0.55)
	tween.finished.connect(func() -> void: _busy = false)
