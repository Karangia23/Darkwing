extends Node2D

@onready var grappleTip = $grappleTip
@onready var grappleLink = $grappleLink

var direction: Vector2 = Vector2(0,0)
var tip: Vector2 = Vector2.ZERO

var flying = false
var hooked = false
var returning = false

var max_length = 150

const SHOOT_SPEED = 10
const RETURN_SPEED = 5

func shoot_hook(direction: Vector2) -> void:
	self.direction = direction.normalized()
	flying = true
	tip = self.global_position
	grappleTip.collision_mask = 1
	
	
func release() -> void:
	hooked = false
	returning = true

func _process(delta: float) -> void:
	self.visible = flying or hooked
	
	if not self.visible:
		return
		
	var tip_loc = to_local(tip)
	grappleTip.rotation = (self.position.angle_to_point(tip_loc) + PI/2)
	grappleLink.rotation = (self.position.angle_to_point(tip_loc) + PI/2)
	
	grappleLink.position = tip_loc
	grappleLink.region_rect.size.y = tip_loc.length()
	
	if tip_loc.length() > max_length:
		self.release()
		

func _physics_process(delta: float) -> void:
	grappleTip.global_position = tip
	if flying and not returning:
		if grappleTip.move_and_collide(self.direction * SHOOT_SPEED):
			hooked = true
			flying = false
	if returning:
		grappleTip.collision_mask = 2
		if grappleTip.move_and_collide((self.global_position - tip).normalized() * RETURN_SPEED):
			returning = false
			flying = false
	tip = grappleTip.global_position
