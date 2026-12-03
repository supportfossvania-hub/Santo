extends Area2D

@export var destination_scene: PackedScene
@export var spawn_point: String = ""

func _input(event):
	if event.is_action_pressed("EnterDoor"):
		for body in get_overlapping_bodies():
			if body.is_in_group("player"):
				FadeTransition.change_scene(destination_scene, spawn_point)
				return
