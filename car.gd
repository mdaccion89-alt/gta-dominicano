extends VehicleBody3D

const MAX_STEER = 0.6
const ENGINE_POWER = 500

@onready var camera = $Camera3D
var player = null
var is_driving = false

func _ready():
	camera.current = false

func _physics_process(delta):
	if is_driving:
		var steer_target = Input.get_axis("move_right", "move_left") * MAX_STEER
		steering = move_toward(steering, steer_target, delta * 2.0)
		
		var throttle = Input.get_axis("move_back", "move_forward")
		engine_force = throttle * ENGINE_POWER
		
		if Input.is_action_pressed("brake"):
			brake = 50.0
		else:
			brake = 0.0
			
	if Input.is_action_just_pressed("interact"):
		if is_driving:
			exit_vehicle()
		else:
			var bodies = $InteractionArea.get_overlapping_bodies()
			for body in bodies:
				if body.has_method("enter_car"):
					enter_vehicle(body)
					break

func enter_vehicle(p):
	player = p
	is_driving = true
	player.enter_car()
	camera.current = true

func exit_vehicle():
	is_driving = false
	camera.current = false
	player.exit_car(global_position)
	engine_force = 0
	steering = 0
	brake = 100 # Parked
