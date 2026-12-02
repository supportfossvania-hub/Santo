extends Area2D

@export var speakers: Array[DialogueBox]
@export var lines: PackedStringArray

var started := false

func _ready():
	body_entered.connect(talk)

func talk(body):
	if started or not body.is_in_group("player"):
		return

	if speakers.size() != lines.size():
		return

	started = true

	for i in range(lines.size()):
		speakers[i].speak(lines[i])
		await speakers[i].dialogue_finished
