extends CharacterBody3D

@export var walk_speed := 5.0
@export var sprint_speed := 8.0
@export var jump_velocity := 5.0
@export var mouse_sensitivity := 0.002

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var viewmodel_camera: Camera3D = $SubViewportContainer/SubViewport/ViewmodelCamera

@onready var hands: Node3D = $Head/Camera3D/WeaponHolder
var sway_amount := 0.001
var sway_smooth := 18.0
var default_hands_pos: Vector3

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	default_hands_pos = hands.position

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.screen_relative.x * mouse_sensitivity)
		head.rotate_x(-event.screen_relative.y * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89.0), deg_to_rad(89.0))
		
		hands.position.x -= event.screen_relative.x * sway_amount
		hands.position.y += event.screen_relative.y * sway_amount
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)
	
	hands.position = hands.position.lerp(default_hands_pos, sway_smooth * delta)
	move_and_slide()

func _process(delta: float) -> void:
	# Keep the viewmodel camera locked to the main camera's exact position and rotation
	viewmodel_camera.global_transform = camera.global_transform
	
	# Optional: Keep FOV synced if you zoom or sprint
	viewmodel_camera.fov = camera.fov
