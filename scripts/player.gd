extends CharacterBody3D
class_name ColonyPlayer

@export var move_speed: float = 6.0
@export var acceleration: float = 18.0
@export var look_sensitivity: float = 0.003

var camera: Camera3D
var pitch := -0.18
var _touching := false
var _last_touch := Vector2.ZERO

func _ready() -> void:
	_ensure_input_actions()
	_build_body()
	_build_mobile_controls()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _ensure_input_actions() -> void:
	var bindings := {
		"move_forward": KEY_W,
		"move_back": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D
	}
	for action_name in bindings:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		var key_event := InputEventKey.new()
		key_event.physical_keycode = bindings[action_name]
		InputMap.action_add_event(action_name, key_event)

func _build_mobile_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileControls"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	_add_hold_button(root, "▲", "move_forward", 24, -214, 94, -144)
	_add_hold_button(root, "▼", "move_back", 94, -144, 164, -74)
	_add_hold_button(root, "◀", "move_left", 24, -144, 94, -74)
	_add_hold_button(root, "▶", "move_right", 164, -144, 234, -74)
	var use_button := Button.new()
	use_button.text = "USE"
	use_button.custom_minimum_size = Vector2(84, 72)
	use_button.anchor_left = 1.0
	use_button.anchor_top = 1.0
	use_button.anchor_right = 1.0
	use_button.anchor_bottom = 1.0
	use_button.offset_left = -112
	use_button.offset_top = -124
	use_button.offset_right = -28
	use_button.offset_bottom = -52
	root.add_child(use_button)
	use_button.pressed.connect(_try_interact)

func _add_hold_button(root: Control, caption: String, action_name: String, left: float, top: float, right: float, bottom: float) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(70, 70)
	button.anchor_left = 0.0
	button.anchor_top = 1.0
	button.anchor_right = 0.0
	button.anchor_bottom = 1.0
	button.offset_left = left
	button.offset_top = top
	button.offset_right = right
	button.offset_bottom = bottom
	root.add_child(button)
	button.button_down.connect(func() -> void: Input.action_press(action_name))
	button.button_up.connect(func() -> void: Input.action_release(action_name))

func _build_body() -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	var visual := MeshInstance3D.new()
	visual.mesh = capsule
	visual.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.32, 0.48)
	mat.roughness = 0.8
	visual.material_override = mat
	add_child(visual)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position = Vector3(0, 1.55, 0)
	add_child(pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0.45, 5.2)
	camera.rotation.x = pitch
	camera.current = true
	pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * look_sensitivity)
		pitch = clamp(pitch - event.relative.y * look_sensitivity, -1.05, 0.35)
		camera.rotation.x = pitch
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventScreenTouch:
		_touching = event.pressed
		_last_touch = event.position
	elif event is InputEventScreenDrag and _touching:
		var delta := event.position - _last_touch
		_last_touch = event.position
		rotate_y(-delta.x * 0.004)
		pitch = clamp(pitch - delta.y * 0.004, -1.05, 0.35)
		camera.rotation.x = pitch
	elif event is InputEventKey and event.pressed and event.keycode == KEY_E:
		_try_interact()

func _physics_process(delta: float) -> void:
	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
	if not is_on_floor():
		velocity.y -= 22.0 * delta
	else:
		velocity.y = -0.1
	move_and_slide()

func _try_interact() -> void:
	var from := camera.global_position
	var to := from + (-camera.global_transform.basis.z * 3.0)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var target: Object = hit.get("collider")
	if target != null and target.has_method("interact"):
		target.call("interact")
