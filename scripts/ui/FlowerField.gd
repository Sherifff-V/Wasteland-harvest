extends Control
## Чёрный фон с разбросанными цветками-логотипами.
## Перераскладывается сам при изменении размера окна.

@export var flower_texture: Texture2D = preload("res://sprites/logo.png")
@export var flower_count: int = 55
@export var min_size: int = 20 # размер цветка в пикселях экрана
@export var max_size: int = 56
@export var rng_seed: int = 2026 # одинаковая раскладка при каждом запуске
@export var background_color: Color = Color.BLACK

# заранее уменьшенные копии лого: 640px -> 20..56px без лесенки
const SIZE_STEPS := 4
var _textures: Array[Texture2D] = []
var _flowers: Array = [] # [центр, индекс размера, альфа, отражён ли]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_textures()
	resized.connect(_generate)
	_generate()

func _build_textures() -> void:
	_textures.clear()
	if flower_texture == null:
		return
	var src: Image = flower_texture.get_image()
	if src.is_compressed():
		src.decompress()
	for i in SIZE_STEPS:
		var s := _step_size(i)
		var img := src.duplicate() as Image
		img.resize(s, s, Image.INTERPOLATE_LANCZOS)
		_textures.append(ImageTexture.create_from_image(img))

func _step_size(i: int) -> int:
	return int(lerp(float(min_size), float(max_size), float(i) / (SIZE_STEPS - 1)))

func _generate() -> void:
	_flowers.clear()
	if _textures.is_empty() or size.x <= 0.0 or size.y <= 0.0:
		queue_redraw()
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var placed := 0
	var tries := 0
	while placed < flower_count and tries < flower_count * 30:
		tries += 1
		var idx := rng.randi_range(0, SIZE_STEPS - 1)
		var r := _step_size(idx) * 0.5
		var pos := Vector2(rng.randf() * size.x, rng.randf() * size.y).floor()
		if _overlaps(pos, r):
			continue
		# мелкие цветы бледнее, чтобы была глубина
		var alpha := remap(idx, 0, SIZE_STEPS - 1, 0.35, 0.9)
		_flowers.append([pos, idx, alpha, rng.randf() < 0.5])
		placed += 1
	queue_redraw()

func _overlaps(pos: Vector2, r: float) -> bool:
	for f in _flowers:
		var other_r := _step_size(f[1]) * 0.5
		if pos.distance_to(f[0]) < (r + other_r) * 1.15:
			return true
	return false

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), background_color)
	for f in _flowers:
		var tex: Texture2D = _textures[f[1]]
		var half := tex.get_size() * 0.5
		draw_set_transform(f[0], 0.0, Vector2(-1 if f[3] else 1, 1))
		draw_texture(tex, -half, Color(1, 1, 1, f[2]))
	draw_set_transform(Vector2.ZERO)
