extends Node2D

@export var speed = 400
@export var gravity = 9.81
@export var acceleration: float = 0.5

var isOnGround = false
var isJump = false
var result
var linja: Line2D = Line2D.new()

func _ready() -> void:
	add_child(linja)
	linja.width = 15

func _physics_process(delta: float) -> void:
	var movement = Vector2.ZERO
	
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(position, position + Vector2(0, 100))
	result = space_state.intersect_ray(query)
	
	if not isOnGround and not isJump:
		movement.y += 0.2
	
	if Input.is_action_pressed("MoveRight") and not isJump:
		movement.x += 1
	if Input.is_action_pressed("MoveLeft") and not isJump:
		movement.x -= 1
	if Input.is_action_pressed("MoveUp") and isOnGround:
		movement.y -= 10
		isJump = true
		$jumpTimer.start()
		
	if movement.length() > 0:
		movement = movement.normalized()
		
		
	if Input.is_action_just_pressed("hookShoot")
		print("Mouse Position:")
		print(get_viewport().get_mouse_position())
		
	position += movement * delta * speed * acceleration
	
	linja.add_point(position+Vector2(0,100))
	linja.show()
	

func _on_jump_timer_timeout() -> void:
	isJump = false
	pass 
	
func _input(event):
	# Mouse in viewport coordinates.
	if event is InputEventMouseButton:
		print("Mouse Click/Unclick at: ", event.position)
