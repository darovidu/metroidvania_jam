extends Area2D



var speed:int = 10


func _physics_process(delta: float) -> void:
	move_local_x(speed)

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	queue_free()
