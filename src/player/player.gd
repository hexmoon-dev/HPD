extends CharacterBody3D

const JUMP_VELOCITY = 5.0
const MAX_SPEED = 5.0
const ACCEL = 0.2
const FRICTION = 0.2
@onready var camera = get_viewport().get_camera_3d()
@export var mouse_sensitivity : float = 0.002
@onready var animtree = $LayaP/AnimationTree

enum cam_states{FPS,TPS, TPSF}
var cam = cam_states.FPS
@onready var cam_fps = $CameraFPS
@onready var cam_tps = $CameraTPS
@onready var cam_tpsf = $CameraTPSF

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("close"):
		get_tree().quit()
	gravity(delta)
	movement(delta)
	cams()
	move_and_slide()

func gravity(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

func movement(delta):
	var root_motion = animtree.get_root_motion_position()
	var cur_rot = get_quaternion()

	var input_dir := Input.get_vector("walk_left", "walk_right", "walk_forwards", "walk_backwards")
	animtree.set("parameters/lower/blend_position", Vector2(-input_dir.x, input_dir.y))
	animtree.set("parameters/upper/blend_position", Vector2(-input_dir.x, input_dir.y))
	animtree.set("parameters/jiggle/blend_position", Vector2(-input_dir.x, input_dir.y))
	velocity = (cur_rot.normalized() * root_motion) / delta

func _input(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -deg_to_rad(70), deg_to_rad(70))
		
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event.is_action_pressed("primary_fire"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func cams():
	if Input.is_action_just_pressed("camera_toggle"):
		match cam:
			cam_states.FPS:
				camera = cam_tps
				camera.current = true
				cam = cam_states.TPS
			cam_states.TPS:
				camera = cam_tpsf
				camera.current = true
				cam = cam_states.TPSF
			cam_states.TPSF:
				camera = cam_fps
				camera.current = true
				cam = cam_states.FPS
