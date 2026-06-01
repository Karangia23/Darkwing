extends Node2D

var circle_position = Vector2(0, 0)
@export var circle_radius = 40.0
@export var circle_color = Color.BLACK

func _draw():
	draw_arc(circle_position, circle_radius, 0, 360, 50, circle_color, 2)

func _process(_delta):
	queue_redraw()
