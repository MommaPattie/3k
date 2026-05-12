extends CharacterBody3D

@export_category("Player Movement")
@export var SPEED : float = 12.0
@export var BASE_JUMP : float = 10.0
@export var PLAYER_GRAV : float = 20.0

@export_category("Object Interaction")
@export var THROW_FORCE = 15
@export var FOLLOW_SPEED = 5.0
@export var FOLLOW_DISTANCE = 2.5
@export var MAX_DISTANCE_FROM_CAMERA = 5.0

var held_object : PhysicsBody3D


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
	handle_holding_object()
	
	var input_direction_2D = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var input_direction_3D = Vector3(input_direction_2D.x, 0.0, input_direction_2D.y).normalized()
	var direction = transform.basis * input_direction_3D #! Critical for movement, otherwise WASD dir stays static regardless of player orientation 
															#(Recall basis * vector brings vector into basis co-ordinate space)  
	
	velocity.x  = direction.x * SPEED
	velocity.z  = direction.z * SPEED
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = BASE_JUMP
	elif Input.is_action_just_released("jump") and velocity.y > 0.0:
		velocity.y = lerpf(velocity.y, 0.0, 0.75)
	
	if not is_on_floor():
		velocity.y -= PLAYER_GRAV * delta
	
	move_and_slide()

func set_held_object(object: PhysicsBody3D) -> void:
	if object is CharacterBody3D or RigidBody3D:
		held_object = object

func drop_held_object() -> void:
	held_object = null

func throw_held_object() -> void:
	var obj : PhysicsBody3D = held_object
	drop_held_object()
	obj.apply_central_impulse(-%Camera3D.global_transform.basis.z * THROW_FORCE)

func handle_holding_object() -> void:
	if Input.is_action_just_pressed("throw"):
		if held_object != null: throw_held_object()
	
	if Input.is_action_just_pressed("interact"):
		if held_object != null: drop_held_object()
		elif %InteractRaycast.is_colliding(): set_held_object(%InteractRaycast.get_collider())
	
	if held_object != null:
		var target_pos = %Camera3D.global_transform.origin + (%Camera3D.global_basis * Vector3(0, 0, -FOLLOW_DISTANCE))
		var object_pos = held_object.global_transform.origin
		held_object.linear_velocity = (target_pos - object_pos) * FOLLOW_SPEED
		
		if held_object.global_position.distance_to(%Camera3D.global_position) > MAX_DISTANCE_FROM_CAMERA:
			drop_held_object()
