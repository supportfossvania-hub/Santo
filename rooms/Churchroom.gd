extends Area2D

@export var destination_scene: PackedScene

func _input(event):
	if event.is_action_pressed("EnterDoor"):
		for body in get_overlapping_bodies():
			if body.is_in_group("player"):
				FadeTransition.change_scene(destination_scene)
				return
