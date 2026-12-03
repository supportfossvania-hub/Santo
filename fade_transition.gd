extends CanvasLayer

var transitioning := false

func _ready():
	$ColorRect.color.a = 0

func change_scene(scene: PackedScene, spawn_point := ""):
	if transitioning or scene == null:
		return

	transitioning = true

	$AnimationPlayer.play("fade")
	await $AnimationPlayer.animation_finished

	if get_tree().change_scene_to_packed(scene) == OK:
		await get_tree().scene_changed

		if spawn_point != "":
			var player = get_tree().get_first_node_in_group("player") as Node2D
			var marker = get_tree().current_scene.get_node_or_null(NodePath(spawn_point)) as Marker2D

			if player and marker:
				player.global_position = marker.global_position

	$AnimationPlayer.play_backwards("fade")
	await $AnimationPlayer.animation_finished

	transitioning = false
