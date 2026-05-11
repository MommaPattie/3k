extends CharacterBody3D
@export var SPEED : float = 12.0

func _ready(): 
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event: InputEvent) -> void:
	## Move camera around
	if event is InputEventMouseMotion:
		self.rotation_degrees.y -= event.relative.x * Settings.mouse_sensitivity
		%Camera3D.rotation_degrees.x -= event.relative.y * Settings.mouse_sensitivity
		%Camera3D.rotation_degrees.x = clamp(
			%Camera3D.rotation_degrees.x, -80.0, 80.0
		)

func _physics_process(delta: float) -> void:
	
	var input_direction_2D = Input.get_vector(
		"move_left", "move_right", "move_forward", "move_back"
	)
	var input_direction_3D = Vector3(
		input_direction_2D.x, 0.0, input_direction_2D.y
	)
	var direction = transform.basis * input_direction_3D #! Critical for movement, otherwise WASD dir stays static regardless of player orientation 
															#(Recall basis * vector brings vector into basis co-ordinate space (and SCALE be careful))  
	
	velocity.x  = direction.x * SPEED
	velocity.z  = direction.z * SPEED
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = 10.0
	elif Input.is_action_just_released("jump") and velocity.y > 0.0:
		velocity.y = lerpf(velocity.y, 0.0, 0.75)
	
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	
	move_and_slide()
	
	if Input.is_action_pressed("shoot") and %Timer.is_stopped():
		pass
