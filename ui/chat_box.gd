@tool
extends Node2D

## Position this node at the tip of the bubble's tail.
@export_multiline var dialogue_text := "Hello!" :
	set(value):
		dialogue_text = value
		page_start = 0
		_layout()

@export_range(100, 800, 2) var bubble_width := 240:
	set(value):
		bubble_width = clampi(value, 100, 800)
		_layout()

## Put the tail on the right and extend the bubble to the left of the speaker.
@export var flip_horizontal := false:
	set(value):
		if flip_horizontal == value:
			return
		flip_horizontal = value
		if is_node_ready():
			_position_page()

## Additional dialogue after the opening line. Long entries continue across pages.
@export var next_lines: PackedStringArray = []
@export_range(1, 120) var characters_per_second := 32
const MAX_ROWS := 3
var line_index := 0
var page_start := 0
var next_page_start := 0
var reveal_count := 0.0

func _ready() -> void:
	_layout()

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var label: Label = $Dialogue
	reveal_count += delta * characters_per_second
	label.visible_characters = mini(int(reveal_count), label.get_total_character_count())
	if label.visible_characters == label.get_total_character_count():
		set_process(false)

func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not is_visible_in_tree() or not event.is_action_pressed("advance_dialogue"):
		return
	get_viewport().set_input_as_handled()
	var label: Label = $Dialogue
	if label.visible_characters >= 0 and label.visible_characters < label.get_total_character_count():
		label.visible_characters = -1
		set_process(false)
		return
	if next_page_start > page_start:
		page_start = next_page_start
	elif line_index >= next_lines.size():
		hide()
		line_index = 0
		page_start = 0
	else:
		line_index += 1
		page_start = 0
	_layout()

func _layout() -> void:
	if not is_node_ready():
		return
	var bubble: NinePatchRect = $Bubble
	var label: Label = $Dialogue
	label.custom_minimum_size.x = bubble_width - 28
	label.size = Vector2(label.custom_minimum_size.x, 0)
	var entry := next_lines[line_index - 1] if line_index > 0 and line_index <= next_lines.size() else dialogue_text
	var remaining := entry.substr(page_start)
	label.visible_characters = -1
	label.text = remaining
	next_page_start = 0
	if label.get_line_count() > MAX_ROWS:
		var low := 1
		var high := remaining.length()
		while low < high:
			var mid := ceili((low + high) * 0.5)
			label.text = remaining.left(mid)
			if label.get_line_count() <= MAX_ROWS:
				low = mid
			else:
				high = mid - 1
		var cut := low
		if remaining[cut] != " " and remaining[cut] != "\n":
			var boundary := maxi(remaining.left(cut).rfind(" "), remaining.left(cut).rfind("\n"))
			if boundary > 0:
				cut = boundary + 1
		label.text = remaining.left(cut).rstrip(" \n")
		next_page_start = page_start + cut
		while next_page_start < entry.length() and entry[next_page_start] == " ":
			next_page_start += 1
	label.size.y = label.get_minimum_size().y
	var height := ceilf((label.size.y + 32.0) / 2.0) * 2.0
	# Draw each source pixel at 2x; stretch only the nine-patch center.
	bubble.size = Vector2(bubble_width, height) / 2.0
	_position_page()
	reveal_count = 0.0
	set_process(not Engine.is_editor_hint())
	if not Engine.is_editor_hint():
		label.visible_characters = 0

func _position_page() -> void:
	var bubble: NinePatchRect = $Bubble
	var label: Label = $Dialogue
	var height := bubble.size.y * 2.0
	bubble.scale = Vector2(-2 if flip_horizontal else 2, 2)
	bubble.position = Vector2(8 if flip_horizontal else -8, -height)
	var left := bubble.position.x - bubble_width if flip_horizontal else bubble.position.x
	label.position = Vector2(left + 14, -height + 10)
