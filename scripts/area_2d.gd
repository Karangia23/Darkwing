extends Area2D

var parentNode : Node2D

func _on_body_entered(body: Node2D) -> void:
	
	parentNode.isOnGround = true
	pass # Replace with function body.

func _ready() -> void:
	parentNode = get_parent()
	


func _on_body_exited(body: Node2D) -> void:
	parentNode.isOnGround = false
	pass # Replace with function body.
