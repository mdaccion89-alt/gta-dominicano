extends CharacterBody3D

const SPEED = 5.0
const SPRINT_SPEED = 10.0
const JUMP_VELOCITY = 5.0
const ANIM_BLEND = 0.15
const ANIMATION_SOURCES = {
	"Idle": "res://models/Idle.fbx",
	"Walking": "res://models/Walking.fbx",
	"Running": "res://models/Running.fbx",
}

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var spring_arm = $SpringArm3D
@onready var anim_player: AnimationPlayer = $Model/AnimationPlayer

var mouse_sensitivity = 0.002
var is_in_car = false
var current_anim := ""

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_setup_animations()
	play_animation("Idle")

func _setup_animations():
	var library = anim_player.get_animation_library("")
	for anim_name in ANIMATION_SOURCES:
		var source = load(ANIMATION_SOURCES[anim_name]).instantiate()
		var anim: Animation = source.get_node("AnimationPlayer").get_animation("mixamo_com").duplicate()
		source.free()
		anim.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(anim_name, anim)
	if library.has_animation("mixamo_com"):
		library.remove_animation("mixamo_com")

func play_animation(anim_name: String):
	if current_anim == anim_name or not anim_player.has_animation(anim_name):
		return
	current_anim = anim_name
	anim_player.play(anim_name, ANIM_BLEND)

func _unhandled_input(event):
	if event is InputEventMouseMotion and not is_in_car:
		spring_arm.rotation.x -= event.relative.y * mouse_sensitivity
		spring_arm.rotation.x = clamp(spring_arm.rotation.x, -deg_to_rad(60), deg_to_rad(60))
		rotation.y -= event.relative.x * mouse_sensitivity

func _physics_process(delta):
	if is_in_car:
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	var current_speed = SPRINT_SPEED if Input.is_action_pressed("run") else SPEED

	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()
	_update_animation(current_speed)

func _update_animation(current_speed: float):
	if not is_on_floor():
		return
	var horizontal_speed = Vector2(velocity.x, velocity.z).length()
	if horizontal_speed < 0.5:
		play_animation("Idle")
	elif current_speed >= SPRINT_SPEED:
		play_animation("Running")
	else:
		play_animation("Walking")

func enter_car():
	is_in_car = true
	hide()
	set_physics_process(false)
	$CollisionShape3D.disabled = true

func exit_car(pos: Vector3):
	is_in_car = false
	show()
	set_physics_process(true)
	$CollisionShape3D.disabled = false
	global_position = pos + Vector3(2, 1, 0) # Exit to the side
