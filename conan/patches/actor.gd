class_name DetectiveActor
extends CharacterBody2D

static var texture_cache: Dictionary = {}
var skin_id: String = "conan"
var facing: int = 0
var walking: bool = false
var anim_time: float = 0.0
var actor_sprite: Sprite2D
var display_name: String = ""
var frames: Array[Texture2D] = []
var kind: String = "heroes"
var column: int = 0
var frame_height: float = 56.0

func configure(id: String, pack: String, col: int, title: String, height: float = 56.0) -> void:
	skin_id = id
	kind = pack
	column = col
	display_name = title
	frame_height = height

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8.0
	shape.shape = circle
	shape.position = Vector2(0, -4)
	add_child(shape)
	actor_sprite = Sprite2D.new()
	actor_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(actor_sprite)
	_load_frames()
	_apply_frame(0)

func _load_frames() -> void:
	var cache_key := kind + str(column) + str(frame_height)
	if texture_cache.has(cache_key):
		frames.assign(texture_cache[cache_key])
		return
	if kind == "town":
		var atlas := Image.load_from_file("res://assets/town.webp")
		var cell_width: int = atlas.get_width()/4
		var cell_height: int = atlas.get_height()/4
		var tile := atlas.get_region(Rect2i((column%4)*cell_width,int(column/4)*cell_height,cell_width,cell_height))
		var used := tile.get_used_rect()
		if used.has_area(): tile = tile.get_region(used)
		frames.append(ImageTexture.create_from_image(tile))
		texture_cache[cache_key] = frames.duplicate()
		return
	var image: Image
	if kind in ["ayumi","yusaku"]: image = Image.load_from_file("res://assets/"+kind+".webp")
	else: image = load("res://assets/" + kind + ".png").get_image()
	var cols: int = 4 if kind in ["companions","ayumi","yusaku"] else 8
	var rows: int = 1 if kind in ["ayumi","yusaku"] else (7 if kind == "companions" else 6)
	var cw: int = image.get_width() / cols
	var ch: int = image.get_height() / rows
	var count: int = 4 if kind in ["companions","ayumi","yusaku"] else 6
	var shared_bounds := Rect2i()
	if kind in ["ayumi","yusaku"]:
		for cell_index in range(count):
			var used := image.get_region(Rect2i(cell_index*cw,0,cw,ch)).get_used_rect()
			if used.has_area(): shared_bounds = shared_bounds.merge(used) if shared_bounds.has_area() else used
	for i in range(count):
		var cell: Image
		if kind in ["companions","ayumi","yusaku"]:
			cell = image.get_region(Rect2i(i * cw, column * ch, cw, ch))
		else:
			cell = image.get_region(Rect2i(column * cw, i * ch, cw, ch))
		var bounds: Rect2i = shared_bounds if shared_bounds.has_area() else cell.get_used_rect()
		if bounds.size.x > 0 and bounds.size.y > 0:
			cell = cell.get_region(bounds)
		frames.append(ImageTexture.create_from_image(cell))
	texture_cache[cache_key] = frames.duplicate()

func _apply_frame(index: int) -> void:
	if frames.is_empty():
		return
	actor_sprite.texture = frames[index % frames.size()]
	var height := float(actor_sprite.texture.get_height())
	actor_sprite.scale = Vector2.ONE * (frame_height / height)
	actor_sprite.position = Vector2(0, -frame_height * 0.5)

func animate(delta: float, motion: Vector2) -> void:
	walking = motion.length() > 5
	if walking:
		anim_time += delta * 7.0
		if abs(motion.x) > abs(motion.y):
			facing = 3 if motion.x > 0 else 2
		else:
			facing = 1 if motion.y < 0 else 0
	var index := 0
	actor_sprite.flip_h = false
	if kind in ["companions","ayumi","yusaku"]:
		index = [0, 1, 0, 3][int(anim_time) % 4] if walking else 0
		actor_sprite.flip_h = facing == 2
	else:
		match facing:
			0: index = [0, 1, 0, 2][int(anim_time) % 4] if walking else 0
			1: index = 3
			2: index = 4
			3: index = 5
		# Back/side rows are direction poses, gently animate the body at the foot anchor.
	_apply_frame(index)
	if kind == "town":
		actor_sprite.flip_h = facing == 2
		if walking: actor_sprite.position.y -= absf(sin(anim_time*PI))*1.1
	if walking and facing != 0:
		actor_sprite.position.y -= abs(sin(anim_time * PI)) * 1.1
	queue_redraw()

func portrait_texture() -> Texture2D:
	return frames[0] if not frames.is_empty() else null

func _draw() -> void:
	draw_set_transform(Vector2(0, -2), 0.0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, 13, Color(0.05, 0.12, 0.18, 0.22))
	draw_set_transform(Vector2.ZERO)
