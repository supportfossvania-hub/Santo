@tool
extends StaticBody2D

## Width (x) and thickness (y) in pixels, centered on the platform.
@export var platform_size := Vector2(860, 24):
	set(value):
		platform_size = value.max(Vector2.ONE)
		if is_node_ready():
			_resize_platform()

## Optional artwork stretched across this platform's rectangle.
@export var platform_image: Texture2D:
	set(value):
		platform_image = value
		if is_node_ready():
			_update_image()

func _ready() -> void:
	_resize_platform()
	_update_image()

func _update_image() -> void:
	var visual: Polygon2D = $PlatformVisual
	visual.texture = platform_image
	if platform_image:
		var size := platform_image.get_size()
		visual.uv = PackedVector2Array([
			Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)
		])
		visual.color = Color.WHITE
	else:
		visual.uv = PackedVector2Array()
		visual.color = Color(0.816, 0.545, 0.329, 1)

func _resize_platform() -> void:
	var collider: CollisionShape2D = $CollisionShape2D
	if collider.shape.size != platform_size:
		# Godot can share the shape when a platform is duplicated in a room.
		var rectangle := RectangleShape2D.new()
		rectangle.size = platform_size
		collider.shape = rectangle
	var half := platform_size / 2.0
	$PlatformVisual.polygon = PackedVector2Array([
		-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)
	])
