@tool
class_name DialogueBox
extends Node2D

signal dialogue_finished

@export_multiline var dialogue_text := "Hello!":
	set(value):
		dialogue_text = value
		line_index = 0
		_show_page(value)

@export var next_lines: PackedStringArray
@export_range(1, 120) var characters_per_second := 32

@export_range(100, 800, 2) var bubble_width := 240:
	set(value):
		bubble_width = value
		_show_page(page_text)

@export var flip_horizontal := false:
	set(value):
		flip_horizontal = value
		if is_node_ready():
			_align()

@onready var label: RichTextLabel = %Dialogue

var line_index := 0
var page_text := ""
var overflow := ""
var typed := 0.0

func _ready() -> void:
	_show_page(dialogue_text)
	if not Engine.is_editor_hint():
		hide()
		set_process(false)

func speak(text: String, lines: PackedStringArray = []) -> void:
	show()
	next_lines = lines
	dialogue_text = text

func _process(delta: float) -> void:
	if is_visible_in_tree():
		typed += delta * characters_per_second
		label.visible_characters = int(typed)
		set_process(label.visible_characters < label.get_total_character_count())

func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not is_visible_in_tree() or not event.is_action_pressed("advance_dialogue"):
		return

	get_viewport().set_input_as_handled()

	if is_processing():
		set_process(false)
		label.visible_ratio = 1.0
	elif not overflow.is_empty():
		_show_page(overflow)
	elif line_index < next_lines.size():
		line_index += 1
		_show_page(next_lines[line_index - 1])
	else:
		hide()
		set_process(false)
		dialogue_finished.emit()

func _show_page(text: String) -> void:
	if not is_node_ready():
		return
	page_text = text
	overflow = ""
	label.size.x = bubble_width / 2.0
	label.visible_ratio = 1.0
	label.text = text

	if label.get_line_count() > 3:
		var cut := label.get_line_range(3).x
		label.text = text.left(cut).trim_suffix("\n")
		overflow = text.substr(cut)

	label.size.y = 0
	_align()
	typed = 0.0
	set_process(not Engine.is_editor_hint() and not label.text.is_empty())

	if is_processing():
		label.visible_characters = 0

func _align() -> void:
	label.position = Vector2(4 - label.size.x if flip_horizontal else -4, -label.size.y)
	%Bubble.scale.x = -1 if flip_horizontal else 1
