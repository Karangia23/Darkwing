extends CharacterBody2D

# x movement variables
@export var maxVelocity: float = 600
@export var accelration: float = 1000
@export var deccelration: float = 1500
@export var fromStandMul: float = 0.3

var x_input_axis: float

# y movement variables
@export var jump_height: float = 100
@export var gravity: float = 981

# jump variables
var hold_counter : float = 0.0
var hold_time : float = 0.25

# drawing variables
@export var arrow_radius: int = 2
var circle_scene = preload("res://scenes/circle.tscn")

@onready var characterSprite = $Sprite2D

# flags
var can_shoot_hook: bool = true;
var can_coyote_jump: bool = true;

# state machine
enum States {IDLE, RUNNING, JUMPING, FALLING, HOOK}
var state: States = States.IDLE

var orginalScale = self.scale

# specific for this game

#hook var
var hook_velocity: Vector2 = Vector2.ZERO
const CHAIN_PULL = 50.0

func _ready() -> void:
	var circle_isntance = circle_scene.instantiate()
	add_child(circle_isntance)
	orginalScale = characterSprite.scale.y

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("hookShoot") and not $grapple.returning:
		print("turjca")
		$shootCooldown.start()
		can_shoot_hook = false
		var hook_vector: Vector2 = (get_global_mouse_position()-self.global_position)
		
		$grapple.shoot_hook(hook_vector)
	
	elif Input.is_action_just_released("hookShoot"):
		can_shoot_hook = true
		$grapple.release()
	
	if hold_counter >= hold_time:
		hold_counter = min(hold_counter, 0.55)
	if Input.is_action_pressed("MoveUp") and not is_on_floor():
		hold_counter += delta
	else:
		hold_counter = 0.0
		
	change_state(state)
	get_input_x()
	
	if(velocity.x > 0):
		characterSprite.flip_h = false
	elif(velocity.x < 0):
		characterSprite.flip_h = true
		
	characterSprite.skew = deg_to_rad((40/maxVelocity)*velocity.x)
	
	characterSprite.scale.y = orginalScale + (abs(velocity.y))*0.01
	
	#print_variables()
	
func _physics_process(delta: float) -> void:
	
	#x movment
	if state == States.HOOK:
		hook_velocity = to_local($grapple.tip).normalized() * CHAIN_PULL
		
		if velocity.y > 0:
			hook_velocity.y *= 0.55
		else:
			hook_velocity.y *= 1.35
			
		velocity += hook_velocity
	elif state == States.RUNNING:
		var velocity_dynamic = delta * (accelration if x_input_axis else deccelration)
		if(velocity.x != 0):
			velocity.x = move_toward(velocity.x,x_input_axis*maxVelocity,velocity_dynamic)
		elif(velocity.x == 0):
			velocity.x = x_input_axis*maxVelocity*fromStandMul
	elif state == States.FALLING or state == States.JUMPING:
		var velocity_dynamic = 0.5 * delta * (accelration if x_input_axis else deccelration * 0.1)
		if(velocity.x != 0):
			velocity.x = move_toward(velocity.x,x_input_axis*maxVelocity*0.5,velocity_dynamic)
		elif(velocity.x == 0):
			velocity.x = x_input_axis*maxVelocity*fromStandMul*0.5
	
	#y movement
	if(state == States.JUMPING):
		velocity.y = -sqrt(2 * gravity * jump_height)
	elif(state == States.FALLING):
		velocity.y += gravity * delta * (1 - hold_counter)
	
	move_and_slide()
	
func get_input_x() -> float:
	x_input_axis = Input.get_axis("MoveLeft","MoveRight")
	return x_input_axis

func change_state(char_state: int) -> void:
	var previous_state := state
	
	if $grapple.hooked:
		char_state = States.HOOK
		
	elif Input.is_action_just_pressed("MoveUp") and (is_on_floor() or previous_state == States.FALLING and can_coyote_jump):
		char_state = States.JUMPING
		can_coyote_jump = false
		
	elif is_on_floor() and (x_input_axis != 0 or velocity.x != 0) and previous_state != States.JUMPING:
		char_state = States.RUNNING
		can_coyote_jump = true
		
	elif is_on_floor() and (velocity.x == 0 or get_input_x() == 0) and previous_state != States.JUMPING:
		char_state = States.IDLE
		can_coyote_jump = true
		
	elif is_on_floor() == false:
		char_state = States.FALLING
		$coyoteTimer.start()
		
	if previous_state == States.FALLING or States.JUMPING and char_state == States.IDLE or States.RUNNING:
		pass
	
	state = char_state
	
func print_variables() -> void:
	print("Play X input:", x_input_axis)
	print("Actual player state:", state)
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		print("Mouse Position:")
		print(get_viewport().get_mouse_position())
		
func raycastHook(shootDirection: Vector2) -> void:
	can_shoot_hook = false
	var space_state = get_world_2d().direct_space_state
	var ray_length = 100
	
	# use global coordinates, not local to node
	var query = PhysicsRayQueryParameters2D.create(position, shootDirection * ray_length)
	var result = space_state.intersect_ray(query)
	if result:
		pass
		#print("Hit at point: ", result.position)


func _on_shoot_cooldown_timeout() -> void:
	can_shoot_hook = true
	
func convertSpeedToSkew(curSpeed, maxSpeed, maxSkew) -> float:
	return (maxSkew/maxSpeed)*curSpeed


func _on_coyote_timer_timeout() -> void:
	can_coyote_jump = false;
	pass # Replace with function body.
