extends CanvasLayer

func _ready():
	$ColorRect.color.a = 0

func change_scene(scene: PackedScene):
	$AnimationPlayer.play("fade")
	await $AnimationPlayer.animation_finished

	get_tree().change_scene_to_packed(scene)
	await get_tree().scene_changed

	$AnimationPlayer.play_backwards("fade")
