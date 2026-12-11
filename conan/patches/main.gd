extends Node2D

const Actor = preload("res://scripts/actor.gd")
const Data = preload("res://scripts/case_data.gd")
const Sound = preload("res://scripts/sound.gd")
const View = preload("res://scripts/evidence_view.gd")
const SAVE_PATH := "user://conan47_save_v5.json"
const MAP_SIZE := Vector2(1536,1024)
var world: Node2D
var actors: Node2D
var player: DetectiveActor
var camera: Camera2D
var sound: CaseSound
var team: Array[DetectiveActor] = []
var crowd: Array[Dictionary] = []
var cast: Dictionary = {}
var ui: CanvasLayer
var hud: Control
var overlay: ColorRect
var modal_panel: PanelContainer
var modal_scroller: ScrollContainer
var modal_body: VBoxContainer
var toast_label: Label
var objective_label: Label
var instruction_label: Label
var prompt: Button
var sound_button: Button
var chapter_label: Label
var modal := true
var active_modal := "title"
var phase: int = 0
var evidence: Array[String] = []
var quiz_first: Dictionary = {}
var completed_quizzes: Dictionary = {}
var nearby: String = ""
var trail: Array[Vector2] = []
var clock: float = 0.0
var petals: Array[Vector3] = []
var camera_tween: Tween
var cut_tween: Tween
var intro_running := false
var intro_time: float = 0.0
var intro_event: int = 0
var cut_caption: Label
var camera_target := Vector2.ZERO
var intro_letterbox: Control
var screen_flash: ColorRect
var flash_tween: Tween
var night: CanvasModulate
var move_vec := Vector2.ZERO
var joy_id: int = -1
var joy_origin := Vector2.ZERO
var joy_position := Vector2.ZERO
var toast_time: float = 0.0
var weather_layer: Node2D
var quiet_particles := false
var step_timer := 0.0
var solved := false
var ending_running := false
var ending_time := 0.0
var ending_shot := -1
var ending_outcome := ""
var last_mistake := ""
var question_locked := false
var scene_ready := false
var inspected_cabinets: Array[int] = []
var tests_mode := false
var route_grid: AStarGrid2D
var guide_path := PackedVector2Array()
var guide_cell := Vector2i(-1,-1)
var guide_goal := Vector2i(-1,-1)
var guide_refresh := -1.0
var guide_solids: Array[Rect2] = []
var guide_index := 1
var guide_angle := 0.0
var guide_visible := false

func _ready() -> void:
	tests_mode = "--test" in OS.get_cmdline_user_args()
	Engine.max_fps = 60
	_setup_input()
	_build_world()
	_build_ui()
	sound = Sound.new()
	add_child(sound)
	for i in range(40):
		petals.append(Vector3(randf()*1280,randf()*720,randf_range(.4,1.0)))
	scene_ready = true
	_update_hud()
	_title()

func _setup_input() -> void:
	var bindings := {"go_left":[KEY_A,KEY_LEFT],"go_right":[KEY_D,KEY_RIGHT],"go_up":[KEY_W,KEY_UP],"go_down":[KEY_S,KEY_DOWN],"interact":[KEY_E,KEY_SPACE],"journal":[KEY_J],"hint":[KEY_H]}
	for action in bindings:
		if not InputMap.has_action(action): InputMap.add_action(action)
		for key in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action,event)

func _build_world() -> void:
	world = Node2D.new()
	add_child(world)
	var bg := Sprite2D.new()
	bg.texture = load("res://assets/tokyo.png")
	bg.centered = false
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.add_child(bg)
	var solids := [Rect2(12,0,620,265),Rect2(900,0,590,265),Rect2(22,405,612,235),Rect2(900,409,470,230),Rect2(1494,405,42,235),Rect2(15,780,620,198),Rect2(901,782,584,198),Rect2(-20,-20,1576,25),Rect2(-20,1020,1576,30),Rect2(-20,0,25,1024),Rect2(1530,0,30,1024)]
	for r in solids:
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 2
		var cs := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		cs.shape = sh
		cs.position = r.get_center()
		body.add_child(cs)
		world.add_child(body)
	_build_route_grid(solids)
	actors = Node2D.new()
	actors.y_sort_enabled = true
	world.add_child(actors)
	player = _actor("conan","heroes",0,"Edogawa Conan",Vector2(738,449),49)
	cast.conan = player
	team.append(_actor("haibara","companions",1,"Haibara Ai",Vector2(735,505),47))
	team.append(_actor("mitsuhiko","companions",2,"Tsuburaya Mitsuhiko",Vector2(735,558),47))
	team.append(_actor("genta","companions",3,"Kojima Genta",Vector2(735,610),49))
	team.append(_actor("ayumi","ayumi",0,"Yoshida Ayumi",Vector2(735,650),47))
	cast.mori = _actor("mori","companions",4,"Mori Kogoro",Vector2(480,288),61)
	cast.yusaku = _actor("yusaku","yusaku",0,"Kudo Yusaku",Vector2(867,664),61)
	cast.takeda = _actor("takeda","npcs",6,"Takeda Naoki",Vector2(1300,290),59)
	cast.sasaki = _actor("sasaki","npcs",4,"Sasaki Yuta",Vector2(280,657),56)
	cast.aoki = _actor("aoki","npcs",5,"Aoki Misaki",Vector2(1247,288),56)
	cast.mizuno = _actor("mizuno","npcs",6,"Mizuno Ren",Vector2(922,658),59)
	cast.shadow = _actor("shadow","companions",6,"Bóng đen",Vector2(1120,285),60)
	cast.gin = _actor("gin","heroes",6,"Gin",Vector2(1460,540),62)
	cast.gin.visible = false
	cast.shadow.visible = false
	cast.takeda.visible = false
	cast.witness = _actor("witness","npcs",2,"Người dân",Vector2(1438,670),55)
	cast.witness.visible = false
	cast.police = _actor("police","npcs",7,"Cảnh sát",Vector2(1403,648),60)
	var routes := [
		[Vector2(60,288),Vector2(650,288),Vector2(650,655),Vector2(60,655)],
		[Vector2(870,288),Vector2(1470,288),Vector2(1470,655),Vector2(870,655)],
		[Vector2(40,762),Vector2(665,762),Vector2(665,995),Vector2(40,995)],
		[Vector2(870,762),Vector2(1509,762),Vector2(1509,995),Vector2(870,995)]]
	for i in range(14):
		var route: Array = routes[i%4]
		var roles := ["Bà cụ","Người giao hàng","Sinh viên","Nhân viên văn phòng","Ông cụ","Đầu bếp","Học sinh","Người đi chợ","Nhân viên vệ sinh","Người bán hoa","Bác sĩ","Học sinh tiểu học","Nữ sinh","Công nhân"]
		var start: Vector2 = route[i%4].lerp(route[(i+1)%4],float(i/4)*0.22)
		var who := _actor("npc"+str(i),"town",i,roles[i],start,randf_range(49,57))
		crowd.append({"actor":who,"route":route,"index":(i+1)%4,"pause":float(i)*.2,"speed":randf_range(25,43)})
	camera = Camera2D.new()
	camera.position = player.position
	camera.zoom = Vector2(1.55,1.55)
	camera.position_smoothing_enabled = false
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1536
	camera.limit_bottom = 1024
	world.add_child(camera)
	night = CanvasModulate.new()
	night.color = Color.WHITE
	world.add_child(night)
	# Point lights come alive in the night intro and the old neighborhood.
	var grad := Gradient.new()
	grad.set_color(0,Color(1,.82,.49,.9))
	grad.set_color(1,Color(1,.65,.32,0))
	var light_tex := GradientTexture2D.new()
	light_tex.gradient = grad
	light_tex.fill = GradientTexture2D.FILL_RADIAL
	light_tex.fill_from = Vector2(.5,.5)
	light_tex.fill_to = Vector2(1,.5)
	light_tex.width = 128
	light_tex.height = 128
	for p in [Vector2(1438,490),Vector2(1438,600),Vector2(850,655),Vector2(1380,970),Vector2(650,287),Vector2(1497,288)]:
		var lamp := PointLight2D.new()
		lamp.texture = light_tex
		lamp.texture_scale = 1.4
		lamp.position = p
		lamp.energy = .45
		lamp.color = Color("f2bc7e")
		world.add_child(lamp)
	weather_layer = Node2D.new()
	weather_layer.z_index = 50
	add_child(weather_layer)
	weather_layer.draw.connect(_draw_effects)

func _actor(id: String, pack: String, col: int, title_text: String, pos: Vector2, height: float) -> DetectiveActor:
	var a := Actor.new()
	a.configure(id,pack,col,title_text,height)
	a.position = pos
	actors.add_child(a)
	return a

func _style(bg: Color, border: Color = Color("3a5964"), radius: int = 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 22
	s.content_margin_right = 22
	s.content_margin_top = 17
	s.content_margin_bottom = 17
	return s

func _button(text: String, callback: Callable, parent: Node, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0,44)
	b.add_theme_font_size_override("font_size",16)
	b.add_theme_stylebox_override("normal",_style(Color("e5b97a") if primary else Color("213f4d")))
	b.add_theme_stylebox_override("hover",_style(Color("f4d6a1") if primary else Color("335968")))
	b.add_theme_stylebox_override("pressed",_style(Color("be995f") if primary else Color("162f3b")))
	b.add_theme_color_override("font_color",Color("142c37") if primary else Color("edf1ed"))
	b.add_theme_color_override("font_hover_color",Color("142c37") if primary else Color.WHITE)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _label(text: String, size: int, parent: Node, color: Color = Color("e7eeea")) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hud)
	var theme := Theme.new()
	theme.default_font = load("res://assets/DejaVuSans.ttf")
	theme.default_font_size = 16
	hud.theme = theme
	var bar := PanelContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_top = 14
	bar.offset_bottom = 88
	bar.offset_left = 22
	bar.offset_right = -22
	bar.add_theme_stylebox_override("panel",_style(Color("102b38ec")))
	hud.add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	bar.add_child(row)
	var brand := _label("HỒ SƠ TOKYO  /  CONAN",18,row,Color("edc68c"))
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.custom_minimum_size.x = 275
	brand.autowrap_mode = TextServer.AUTOWRAP_OFF
	chapter_label = _label("VỤ ÁN 01 · 47 GIÂY",12,row,Color("c2d1d0"))
	chapter_label.custom_minimum_size.x = 185
	chapter_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	sound_button = _button("Âm thanh: Bật",func(): sound.toggle();sound_button.text = "Âm thanh: " + ("Bật" if sound.enabled else "Tắt"),row)
	_button("Sổ [J]",_journal,row)
	_button("Trợ giúp [H]",_hint_menu,row)
	_button("Lưu",func(): _save_game();_toast("Đã lưu tiến độ trên thiết bị."),row)
	var task := PanelContainer.new()
	task.position = Vector2(22,108)
	task.size = Vector2(290,120)
	task.add_theme_stylebox_override("panel",_style(Color("102b38e8")))
	hud.add_child(task)
	var taskbox := VBoxContainer.new()
	taskbox.custom_minimum_size.x = 244
	task.add_child(taskbox)
	_label("NHIỆM VỤ HIỆN TẠI",11,taskbox,Color("edc68c"))
	objective_label = _label("",19,taskbox)
	instruction_label = _label("",13,taskbox,Color("bdd0d4"))
	var location_label := Label.new()
	location_label.text = "SAKURACHO · TOKYO\nMùa xuân / Vụ án hư cấu"
	location_label.position = Vector2(25,655)
	location_label.add_theme_font_size_override("font_size",13)
	location_label.add_theme_color_override("font_shadow_color",Color("102b38"))
	location_label.add_theme_constant_override("shadow_outline_size",4)
	hud.add_child(location_label)
	prompt = _button("Kiểm tra [E]",_interact,hud,true)
	prompt.position = Vector2(494,630)
	prompt.size = Vector2(290,48)
	prompt.visible = false
	var mobile := HBoxContainer.new()
	mobile.position = Vector2(996,633)
	mobile.add_theme_constant_override("separation",6)
	hud.add_child(mobile)
	_button("Nhóm bạn",_friend_hint,mobile)
	_button("Menu",_pause_menu,mobile)
	toast_label = _label("",15,hud)
	toast_label.position = Vector2(350,94)
	toast_label.size = Vector2(580,65)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_color_override("font_shadow_color",Color("102733"))
	toast_label.add_theme_constant_override("shadow_outline_size",6)
	toast_label.visible = false
	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.015,.045,.065,.80)
	overlay.theme = theme
	ui.add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	modal_panel = panel
	panel.custom_minimum_size = Vector2(900,0)
	panel.add_theme_stylebox_override("panel",_style(Color("122e3c"),Color("526e77"),18))
	center.add_child(panel)
	var scroller := ScrollContainer.new()
	modal_scroller = scroller
	scroller.custom_minimum_size = Vector2(900,550)
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroller)
	modal_body = VBoxContainer.new()
	modal_body.custom_minimum_size = Vector2(846,0)
	modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_body.add_theme_constant_override("separation",13)
	scroller.add_child(modal_body)
	intro_letterbox = Control.new()
	intro_letterbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_letterbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(intro_letterbox)
	var top := ColorRect.new()
	top.color = Color.BLACK
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 62
	intro_letterbox.add_child(top)
	var bottom := ColorRect.new()
	bottom.color = Color.BLACK
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -150
	intro_letterbox.add_child(bottom)
	cut_caption = Label.new()
	cut_caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	cut_caption.offset_left = 110
	cut_caption.offset_right = -110
	cut_caption.offset_top = -125
	cut_caption.offset_bottom = -50
	cut_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cut_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cut_caption.add_theme_font_size_override("font_size",21)
	cut_caption.add_theme_font_override("font",theme.default_font)
	intro_letterbox.add_child(cut_caption)
	var skip := _button("Bỏ qua phim",func():
		if ending_running: _finish_ending()
		else: _end_intro()
	,intro_letterbox)
	skip.position = Vector2(1080,14)
	intro_letterbox.visible = false
	screen_flash = ColorRect.new()
	screen_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_flash.color = Color(0,0,0,0)
	screen_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(screen_flash)

func _clear_modal(title_text: String, eyebrow: String = "HỒ SƠ ĐIỀU TRA") -> void:
	if sound: sound.stop_narration()
	modal_panel.custom_minimum_size = Vector2(900,0)
	modal_scroller.custom_minimum_size = Vector2(900,550)
	modal_body.custom_minimum_size = Vector2(846,0)
	modal_scroller.scroll_vertical = 0
	for child in modal_body.get_children():
		modal_body.remove_child(child)
		child.queue_free()
	modal = true
	overlay.visible = true
	move_vec = Vector2.ZERO
	joy_id = -1
	_label(eyebrow,12,modal_body,Color("e5b97a"))
	_label(title_text,29,modal_body,Color("f0e3ce"))

func _close_modal() -> void:
	if sound: sound.stop_narration()
	overlay.visible = false
	modal = false
	active_modal = ""
	_update_hud()

func _play_evidence_audio(id: String) -> void:
	if not sound.enabled:
		sound.toggle()
		sound_button.text = "Âm thanh: Bật"
	sound.narrate(id)

func _evidence_audio(id: String) -> void:
	var controls := _row()
	_button("Nghe lại",func(): _play_evidence_audio(id),controls)
	_button("Dừng đọc",func(): sound.stop_narration(),controls)
	# Opened from a player interaction, so speech starts without another tap.
	sound.narrate(id)

func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	modal_body.add_child(row)
	return row

func _text(text: String) -> void:
	_label(text,17,modal_body,Color("c7d8d9"))

func _portrait(id: String, text: String) -> void:
	var row := _row()
	var image := TextureRect.new()
	var who: DetectiveActor = cast.get(id,player)
	image.texture = who.portrait_texture()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = Vector2(105,125)
	row.add_child(image)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(box)
	_label(who.display_name,14,box,Color("e5b97a"))
	_label(text,18,box)

func _title() -> void:
	active_modal = "title"
	_clear_modal("47 GIÂY\nBỊ ĐÁNH CẮP", "CONAN · TIN GIẢ / TIN THẬT")
	_portrait("conan","Một người đã bị kết tội trên mạng. Một đoạn phim bị cắt mất ngữ cảnh. Cùng nhóm thám tử nhí đi tìm sự thật giữa phố Tokyo.")
	_text("Khám phá hiện trường · Kiểm tra bản gốc · Đối chiếu vật chứng · Vạch trần hung thủ")
	_text("Mỗi nhân chứng có 4 câu suy luận, tổng 12 câu. Mỗi câu chỉ chọn một lần. Đúng ít nhất 8/12 câu để bắt hung thủ.")
	var row := _row()
	_button("Bắt đầu vụ án",_case_briefing,row,true)
	var resume := _button("Tiếp tục đã lưu",_load_game,row)
	resume.disabled = not FileAccess.file_exists(SAVE_PATH)
	_button("Cách chơi",_instructions,row)
	_label("1 người chơi · Pixel 2D · Bản chơi thử Godot\nCó cảnh ám chỉ án mạng, không máu me. Nhân vật vụ án là hư cấu.",13,modal_body,Color("91abb4"))

func _case_briefing() -> void:
	_clear_modal("Làm quen với vụ án", "NHÓM THÁM TỬ NHÍ")
	active_modal = "case_briefing"
	_evidence_audio("case_intro")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",14)
	grid.add_theme_constant_override("v_separation",12)
	modal_body.add_child(grid)
	var people := [
		["takeda","Nạn nhân","Người mang chiếc túi nâu tới cuộc hẹn."],
		["aoki","Nhân chứng · Chủ tiệm ảnh","Giữ bản camera gốc gần nơi xảy ra vụ án."],
		["sasaki","Nhân chứng · Người giao hàng","Xuất hiện trong đoạn video đang được chia sẻ."],
		["mizuno","Nhân chứng · Cộng tác viên","Người có cuộc hẹn với Takeda trước vụ án."]]
	for person in people:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_style := _style(Color("1a3c49"),Color("355764"),8)
		card_style.content_margin_top = 8
		card_style.content_margin_bottom = 8
		card_style.content_margin_left = 10
		card_style.content_margin_right = 10
		card.add_theme_stylebox_override("panel",card_style)
		grid.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",12)
		card.add_child(row)
		var portrait := TextureRect.new()
		portrait.texture = cast[person[0]].portrait_texture()
		portrait.custom_minimum_size = Vector2(64,72)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(portrait)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(copy)
		_label(cast[person[0]].display_name,17,copy,Color("e5b97a"))
		_label(person[1],14,copy,Color("9cd2d3"))
		_label(person[2],15,copy)
	_text("Mỗi nhân chứng có 4 câu hỏi. Hãy kiểm tra bằng chứng trước khi kết luận.")
	var actions := _row()
	_button("Bắt đầu điều tra",_begin_intro,actions,true)
	_button("Quay lại",_title,actions)

func _instructions() -> void:
	_clear_modal("Cách chơi", "ĐIỀU TRA BẰNG CHỨNG CỨ")
	_text("WASD hoặc phím mũi tên: di chuyển. E hoặc Space: kiểm tra vật / trò chuyện gần bạn. J: sổ chứng cứ. H: gợi ý. Esc: menu.")
	_text("Điện thoại: kéo ở góc trái dưới để di chuyển; chạm nút Kiểm tra. Chơi màn hình ngang để có tầm nhìn rộng.")
	_text("Chấm đỏ trên minimap là nơi cần đến. Mỗi nhân chứng có 4 câu suy luận về Học viện, chính trị, bình đẳng giới và mạng xã hội; tổng 12 câu, mỗi câu có ba phương án. Các tình huống là giả định. Mỗi câu chỉ chọn một lần. Bằng chứng có giọng đọc tự động; dùng Nghe lại hoặc Dừng đọc khi cần. Đúng ít nhất 8/12 câu để bắt hung thủ; kết quả được tính sau khi hoàn thành điều tra.")
	_text("Haibara, Mitsuhiko và Genta đưa mẹo ngắn. Mori và Yusaku gợi ý cách suy luận sâu hơn. Tiến độ tự lưu sau mỗi manh mối.")
	_button("Đã hiểu",_title if active_modal == "title" else _close_modal,_row(),true)

func _begin_intro() -> void:
	guide_path.clear()
	guide_visible = false
	guide_goal = Vector2i(-1,-1)
	sound.stop_police()
	_close_modal()
	modal = true
	intro_running = true
	ending_running = false
	ending_outcome = ""
	last_mistake = ""
	question_locked = false
	intro_time = 0
	intro_event = -1
	active_modal = "intro"
	hud.visible = false
	intro_letterbox.visible = true
	cut_caption.text = "TOKYO · 21:02\nTakeda rời tòa soạn sau một ngày làm việc."
	night.color = Color("4c6087")
	player.visible = false
	for a in team: a.visible = false
	cast.mori.visible = false
	cast.yusaku.visible = false
	cast.aoki.visible = false
	cast.sasaki.visible = false
	cast.mizuno.visible = false
	cast.police.visible = false
	for p in crowd: p.actor.visible = false
	cast.takeda.visible = true
	cast.takeda.rotation = 0
	cast.takeda.position = Vector2(1300,288)
	cast.shadow.visible = true
	cast.shadow.position = Vector2(1160,288)
	cast.witness.position = Vector2(1438,670)
	cast.witness.visible = false
	camera.position = Vector2(1280,290)
	camera.zoom = Vector2(1.6,1.6)
	sound.start()
	cut_tween = create_tween()
	cut_tween.tween_property(cast.takeda,"position",Vector2(1436,288),4.0)
	cut_tween.tween_property(cast.takeda,"position",Vector2(1436,562),7.0)
	cut_tween.tween_interval(5)
	cut_tween.tween_property(cast.takeda,"rotation",-PI/2,0.3)
	var shadow_tween := create_tween()
	shadow_tween.tween_interval(3)
	shadow_tween.tween_property(cast.shadow,"position",Vector2(1436,288),5)
	shadow_tween.tween_property(cast.shadow,"position",Vector2(1436,523),5.0)
	shadow_tween.tween_interval(2.5)
	shadow_tween.tween_property(cast.shadow,"position",Vector2(1436,553),.25)
	shadow_tween.tween_interval(1)
	shadow_tween.tween_property(cast.shadow,"position",Vector2(1440,673),1.6)
	shadow_tween.tween_callback(func(): cast.shadow.visible = false)
	cast.shadow.set_meta("intro_tween",shadow_tween)

func _intro_update(delta: float) -> void:
	intro_time += delta
	camera.position = camera.position.lerp(cast.takeda.position + Vector2(-80,-40),delta*.9)
	var now_event := 0
	if intro_time >= 4: now_event = 1
	if intro_time >= 10: now_event = 2
	if intro_time >= 13: now_event = 3
	if intro_time >= 15.5: now_event = 4
	if intro_time >= 18.5: now_event = 5
	if intro_time >= 21: now_event = 6
	if intro_time >= 24: now_event = 7
	if intro_time >= 28: now_event = 8
	if now_event != intro_event:
		intro_event = now_event
		match intro_event:
			0: pass
			1:
				cut_caption.text = "Takeda: ‘Tôi mang bản gốc rồi. Gặp nhau ở lối sau nhà ga nhé.’"
			2:
				cut_caption.text = "Tiếng bước chân theo sau. Một đoàn tàu đang đến gần…"
				sound.play("train",-7)
			3:
				cut_caption.text = "Takeda quay lại: ‘Anh đến rồi à?’"
			4:
				cut_caption.text = "Tiếng tàu át đi một tiếng động. Chiếc điện thoại rơi xuống."
				sound.play("impact",-6)
				flash_tween = create_tween()
				flash_tween.tween_property(screen_flash,"color:a",.94,.1)
				flash_tween.tween_property(screen_flash,"color:a",0,.65)
			5:
				cut_caption.text = "Bóng đen biến mất cùng chiếc túi nâu…"
				cast.witness.visible = true
				var witness_tween := create_tween()
				witness_tween.tween_property(cast.witness,"position",Vector2(1438,605),2.2)
			6:
				cut_caption.text = "Một tiếng thét phá tan sự im lặng…"
				sound.play("scream",-9)
			7:
				cut_caption.text = "Cửa nhà bật mở. Tiếng người gọi nhau vang lên giữa con phố."
				sound.police_arrival(3.8,-10.0)
				cast.police.visible = true
				var police_tween := create_tween()
				police_tween.tween_property(cast.police,"position",Vector2(1420,615),2)
			8:
				_end_intro()

func _end_intro() -> void:
	if not intro_running and active_modal != "intro": return
	sound.stop_police()
	intro_running = false
	if flash_tween and flash_tween.is_valid(): flash_tween.kill()
	screen_flash.color.a = 0
	if cut_tween and cut_tween.is_valid(): cut_tween.kill()
	if cast.shadow.has_meta("intro_tween"):
		var tw: Tween = cast.shadow.get_meta("intro_tween")
		if tw.is_valid(): tw.kill()
	intro_letterbox.visible = false
	hud.visible = true
	night.color = Color.WHITE
	cast.takeda.visible = false
	cast.shadow.visible = false
	cast.witness.visible = false
	cast.police.visible = true
	cast.police.position = Vector2(1403,648)
	for id in ["mori","yusaku","aoki","sasaki","mizuno"]: cast[id].visible = true
	for p in crowd: p.actor.visible = true
	player.visible = true
	for a in team: a.visible = true
	player.position = Vector2(738,449)
	camera.position = player.position
	camera.zoom = Vector2(1.55,1.55)
	trail.clear()
	phase = 0
	evidence.clear()
	quiz_first.clear()
	completed_quizzes.clear()
	solved = false
	_clear_modal("Sáng hôm sau", "SAKURACHO · TOKYO")
	_portrait("conan","Trên mạng đang lan truyền một đoạn clip buộc tội người giao hàng. Nhưng clip chỉ cho thấy một cuộc tranh luận…")
	_text("Gặp Mori trước quán cà phê. Tìm điều đã xảy ra sau đoạn phim đó.")
	_button("Bắt đầu điều tra",_close_modal,_row(),true)
	_save_game()

func _physics_process(delta: float) -> void:
	if not scene_ready: return
	if ending_running:
		_ending_update(delta)
		return
	if intro_running:
		_intro_update(delta)
	var motion := Vector2.ZERO
	if not modal:
		motion = Input.get_vector("go_left","go_right","go_up","go_down") + move_vec
		motion = motion.limit_length(1.0)
	player.velocity = player.velocity.move_toward(motion*140.0,delta*1000)
	if modal: player.velocity = Vector2.ZERO
	player.move_and_slide()
	player.animate(delta,player.velocity)
	if player.velocity.length() > 25 and not modal:
		step_timer -= delta
		if step_timer <= 0:
			sound.play("step",-28)
			step_timer = .31
	if player.velocity.length() > 4:
		if trail.is_empty() or player.position.distance_to(trail[0]) > 7:
			trail.push_front(player.position)
			if trail.size() > 80: trail.pop_back()
	for i in range(team.size()):
		var buddy := team[i]
		var target: Vector2 = trail[mini((i+1)*7,trail.size()-1)] if not trail.is_empty() else player.position+Vector2(0,(i+1)*38)
		var dir := buddy.position.direction_to(target)
		var dist := buddy.position.distance_to(target)
		buddy.velocity = dir*minf(dist*6,155) if dist > 4 and not modal else Vector2.ZERO
		buddy.move_and_slide()
		buddy.animate(delta,buddy.velocity)
	for p in crowd:
		var a: DetectiveActor = p.actor
		var route: Array = p.route
		if not modal and not intro_running:
			p.pause = maxf(0,p.pause-delta)
			var target: Vector2 = route[p.index]
			if a.position.distance_to(target) < 8:
				p.index = (p.index+1)%route.size()
				p.pause = randf_range(.3,1.6)
			a.velocity = a.position.direction_to(target)*p.speed if p.pause <= 0 else Vector2.ZERO
			a.move_and_slide()
		else: a.velocity = Vector2.ZERO
		a.animate(delta,a.velocity)
	for id in ["mori","yusaku","aoki","sasaki","mizuno","police","witness","shadow","takeda"]:
		var a: DetectiveActor = cast[id]
		var old: Vector2 = a.get_meta("last_pos",a.position)
		a.animate(delta,(a.position-old)/maxf(delta,.001))
		a.set_meta("last_pos",a.position)
	if not intro_running:
		camera.position = camera.position.lerp(player.position+Vector2(0,-20),1-exp(-delta*7))
		var night_target := Color("687a9f") if phase >= 6 and player.position.x > 1350 and player.position.y > 740 else Color.WHITE
		night.color = night.color.lerp(night_target,delta*2)
	if not modal:
		_nearby_object()
		if Input.is_action_just_pressed("interact"): _interact()
		if Input.is_action_just_pressed("journal"): _journal()
		if Input.is_action_just_pressed("hint"): _hint_menu()

func _process(delta: float) -> void:
	clock += delta
	if chase_active:
		chase_time += delta
		if chase_time > 1 and player.position.distance_to(cast.mizuno.position) < 48: _caught()
	if not scene_ready: return
	_update_navigation_arrow(delta)
	if toast_time > 0:
		toast_time -= delta
		if toast_time <= 0: toast_label.visible = false
	if not quiet_particles:
		for i in range(petals.size()):
			var p: Vector3 = petals[i]
			p.x = fmod(p.x+delta*(12+p.z*15)+sin(clock+i)*delta*9,1300)
			p.y = fmod(p.y+delta*(14+p.z*20),740)
			petals[i] = p
	weather_layer.queue_redraw()

func _draw_effects() -> void:
	if not scene_ready: return
	# Draw diegetic evidence glints and soft objective marker in world coordinates.
	if not intro_running:
		for obj in Data.OBJECTS:
			if not chase_active and obj.id == Data.GOALS[mini(phase,9)][2]:
				var p: Vector2 = obj.pos + Vector2(0,-20)
				var pulse: float = .65+sin(clock*3)*.2
				weather_layer.draw_circle(p,18,Color(.95,.78,.48,.12*pulse))
				weather_layer.draw_line(p-Vector2(7,0),p+Vector2(7,0),Color(1,.86,.60,pulse),2)
				weather_layer.draw_line(p-Vector2(0,7),p+Vector2(0,7),Color(1,.86,.60,pulse),2)
				if phase == 1:
					weather_layer.draw_rect(Rect2(obj.pos-Vector2(4,11),Vector2(8,13)),Color("354959"))
					weather_layer.draw_rect(Rect2(obj.pos-Vector2(3,10),Vector2(6,9)),Color("a2c6c0"))
	if intro_running and intro_time > 16 and intro_time < 18.8:
		weather_layer.draw_rect(Rect2(cast.shadow.position+Vector2(10,-20),Vector2(10,14)),Color("8d6b50"))
	_draw_police_car()
	# Screen-space particles and compact map drawn by undoing camera transform.
	var inv: Transform2D = get_canvas_transform().affine_inverse()
	weather_layer.draw_set_transform_matrix(inv)
	if not quiet_particles:
		for p in petals:
			var c := Color(1,.76,.81,.4+p.z*.3)
			if intro_running: c = Color(.66,.71,.87,.3)
			weather_layer.draw_set_transform_matrix(inv*Transform2D(clock*.3+p.x,Vector2(p.x,p.y)))
			weather_layer.draw_rect(Rect2(-2,-1,4*p.z+1,2*p.z+1),c)
	weather_layer.draw_set_transform_matrix(inv)
	if not modal and not intro_running and ending_outcome == "":
		_draw_navigation_arrow(inv)
		weather_layer.draw_style_box(_style(Color("102b38e8")),Rect2(1100,98,158,128))
		weather_layer.draw_texture_rect(load("res://assets/tokyo.png"),Rect2(1110,108,138,92),false,Color(.85,.92,.90))
		var pos := Vector2(1110,108)+player.position/MAP_SIZE*Vector2(138,92)
		weather_layer.draw_circle(pos,3,Color.WHITE)
		if not solved:
			var target := Vector2(1110,108)+_objective_position()/MAP_SIZE*Vector2(138,92)
			var pulse := (sin(clock*4.0)+1.0)*0.5
			weather_layer.draw_circle(target,6.0+pulse*2.0,Color(1.0,0.15,0.2,0.20+pulse*0.15))
			weather_layer.draw_circle(target,4.5,Color("081c27"))
			weather_layer.draw_circle(target,3.5,Color("ff3045"))
		if DisplayServer.is_touchscreen_available() or joy_id >= 0:
			var base := joy_origin if joy_id >= 0 else Vector2(115,590)
			weather_layer.draw_circle(base,55,Color(.1,.2,.25,.45))
			weather_layer.draw_arc(base,55,0,TAU,40,Color(.9,.9,.8,.5),2)
			weather_layer.draw_circle(base+move_vec*40,22,Color(.9,.8,.65,.65))
	weather_layer.draw_set_transform_matrix(Transform2D.IDENTITY)

func _build_route_grid(solids: Array) -> void:
	guide_solids.clear()
	for solid: Rect2 in solids:
		guide_solids.append(solid.grow(12))
	route_grid = AStarGrid2D.new()
	route_grid.region = Rect2i(0,0,96,64)
	route_grid.cell_size = Vector2(16,16)
	route_grid.offset = Vector2(8,8)
	route_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	route_grid.update()
	for y in range(64):
		for x in range(96):
			var cell := Vector2i(x,y)
			var point := route_grid.get_point_position(cell)
			for solid: Rect2 in solids:
				if solid.grow(12).has_point(point):
					route_grid.set_point_solid(cell,true)
					break

func _walkable_cell(point: Vector2) -> Vector2i:
	var cell := Vector2i(clampi(int(point.x/16),0,95),clampi(int(point.y/16),0,63))
	if not route_grid.is_point_solid(cell): return cell
	var best := cell
	var distance := INF
	for y in range(maxi(0,cell.y-4),mini(64,cell.y+5)):
		for x in range(maxi(0,cell.x-4),mini(96,cell.x+5)):
			var candidate := Vector2i(x,y)
			if route_grid.is_point_solid(candidate): continue
			var d := point.distance_squared_to(route_grid.get_point_position(candidate))
			if d < distance:
				distance = d
				best = candidate
	return best

func _guide_segment_clear(start: Vector2, finish: Vector2) -> bool:
	# Check the whole corridor, including clearance for the player's body.
	var steps := maxi(1,ceili(start.distance_to(finish)/4.0))
	for i in range(steps+1):
		var point := start.lerp(finish,float(i)/steps)
		for solid in guide_solids:
			# A player touching a wall can start inside the safety margin.
			# Let guidance lead out of that convex margin, never deeper into it.
			if solid.has_point(start) and not solid.has_point(finish): continue
			if solid.has_point(point): return false
	return true

func _navigation_waypoint() -> Vector2:
	var goal := _objective_position()
	var current := _walkable_cell(player.position)
	var destination := _walkable_cell(goal)
	var off_route := not guide_path.is_empty()
	var closest_distance := INF
	var progress_index := guide_index
	for i in range(maxi(0,guide_index-1),guide_path.size()-1):
		var nearest := Geometry2D.get_closest_point_to_segment(player.position,guide_path[i],guide_path[i+1])
		var distance := player.position.distance_to(nearest)
		if distance < closest_distance:
			closest_distance = distance
			progress_index = i+1
		if distance <= 40: off_route = false
	if not off_route: guide_index = progress_index
	# Keep a route until the goal changes or the player leaves its corridor.
	if guide_path.is_empty() or destination != guide_goal or off_route:
		guide_cell = current
		guide_goal = destination
		guide_refresh = clock
		guide_path = route_grid.get_point_path(current,destination)
		guide_index = 1
	if _guide_segment_clear(player.position,goal): return goal
	if guide_path.size() < 2: return player.position
	var waypoint := player.position
	# Look ahead across visible street segments instead of aiming at each tile.
	for i in range(guide_index,guide_path.size()):
		var point := guide_path[i]
		if not _guide_segment_clear(player.position,point): break
		waypoint = point
		if player.position.distance_to(point) >= 112: break
	return waypoint

func _update_navigation_arrow(delta: float) -> void:
	if solved or modal or intro_running or ending_outcome != "" or player.position.distance_to(_objective_position()) <= 65:
		guide_visible = false
		return
	var direction := player.position.direction_to(_navigation_waypoint())
	if direction.is_zero_approx():
		guide_visible = false
		return
	var target_angle := direction.angle()
	if not guide_visible:
		guide_angle = target_angle
	else:
		guide_angle = lerp_angle(guide_angle,target_angle,1.0-exp(-delta*10.0))
	guide_visible = true

func _draw_navigation_arrow(inv: Transform2D) -> void:
	if not guide_visible: return
	var center := get_canvas_transform()*player.position+Vector2(0,32)
	weather_layer.draw_set_transform_matrix(inv*Transform2D(guide_angle,center))
	var shape := PackedVector2Array([Vector2(18,0),Vector2(-2,-10),Vector2(-2,-5),Vector2(-14,-5),Vector2(-14,5),Vector2(-2,5),Vector2(-2,10)])
	weather_layer.draw_colored_polygon(shape,Color("ffcf52"))
	shape.append(shape[0])
	weather_layer.draw_polyline(shape,Color("102536"),3.0,true)
	weather_layer.draw_set_transform_matrix(inv)

func _police_car_position() -> Vector2:
	if intro_running and intro_time >= 24.0:
		return Vector2(1446,lerpf(805.0,650.0,clampf((intro_time-24.0)/3.0,0.0,1.0)))
	if chase_active:
		return Vector2(lerpf(1260.0,1430.0,clampf(chase_time/5.0,0.0,1.0)),987)
	if ending_running and ending_outcome == "good" and ending_time < 6.5:
		return Vector2(lerpf(1290.0,1440.0,clampf(ending_time/2.6,0.0,1.0)),987)
	if ending_running and ending_outcome == "bad" and ending_shot == 2:
		return Vector2(lerpf(950.0,1435.0,clampf((ending_time-6.5)/3.0,0.0,1.0)),738)
	return Vector2.INF

func _draw_police_car() -> void:
	var position := _police_car_position()
	if not position.is_finite(): return
	var angle := 0.0 if intro_running else PI/2.0
	weather_layer.draw_set_transform(position,angle)
	weather_layer.draw_rect(Rect2(-17,-20,34,44),Color(0,0,0,0.3))
	weather_layer.draw_rect(Rect2(-15,-16,5,10),Color("080e17"))
	weather_layer.draw_rect(Rect2(10,-16,5,10),Color("080e17"))
	weather_layer.draw_rect(Rect2(-15,10,5,10),Color("080e17"))
	weather_layer.draw_rect(Rect2(10,10,5,10),Color("080e17"))
	weather_layer.draw_rect(Rect2(-12,-25,24,50),Color("e7edf0"))
	weather_layer.draw_rect(Rect2(-12,-4,24,17),Color("172632"))
	weather_layer.draw_rect(Rect2(-9,-17,18,10),Color("76bbd3"))
	weather_layer.draw_rect(Rect2(-9,13,18,7),Color("76bbd3"))
	weather_layer.draw_rect(Rect2(-8,-3,16,13),Color("f3f5f5"))
	var flash := sin(clock*18.0) > 0.0
	weather_layer.draw_rect(Rect2(-9,-1,9,5),Color("ff344f") if flash else Color("722534"))
	weather_layer.draw_rect(Rect2(0,-1,9,5),Color("256081") if flash else Color("36baff"))
	weather_layer.draw_rect(Rect2(-10,-25,6,3),Color("fff7b7"))
	weather_layer.draw_rect(Rect2(4,-25,6,3),Color("fff7b7"))
	weather_layer.draw_set_transform(Vector2.ZERO)

func _objective_position() -> Vector2:
	if chase_active:
		return cast.mizuno.position
	var target_id: String = Data.GOALS[clampi(phase,0,Data.GOALS.size()-1)][2]
	for obj in Data.OBJECTS:
		if obj.id == target_id:
			return obj.pos
	return player.position

func _nearby_object() -> void:
	nearby = ""
	if chase_active:
		prompt.visible = false
		return
	var shortest := 75.0
	for obj in Data.OBJECTS:
		var d: float = player.position.distance_to(obj.pos)
		if d < shortest:
			nearby = obj.id
			shortest = d
	prompt.visible = nearby != ""
	if nearby != "":
		for obj in Data.OBJECTS:
			if obj.id == nearby:
				prompt.text = obj.title + " [E]"
				prompt.add_theme_font_size_override("font_size",13)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if intro_running or ending_running or question_locked or ending_outcome != "": return
		if modal:
			if active_modal == "title": return
			if active_modal == "case_briefing":
				_title()
				return
			_close_modal()
		else: _pause_menu()
	if event is InputEventScreenTouch:
		if event.pressed and not modal and event.position.x < 330 and event.position.y > 380:
			joy_id = event.index
			joy_origin = event.position
			joy_position = event.position
		elif event.index == joy_id:
			joy_id = -1
			move_vec = Vector2.ZERO
	if event is InputEventScreenDrag and event.index == joy_id:
		move_vec = ((event.position-joy_origin)/40).limit_length(1)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		move_vec = Vector2.ZERO
		joy_id = -1
		if scene_ready and not intro_running and not ending_running and phase > 0: _save_game()

func _update_hud() -> void:
	if not scene_ready: return
	var g: Array = Data.GOALS[mini(phase,9)]
	objective_label.text = g[0]
	instruction_label.text = g[1]
	chapter_label.text = "HỒI " + str(1+int(phase>=5)) + " · " + str(evidence.size()) + "/7 MANH MỐI"

func _toast(text: String) -> void:
	toast_label.text = text
	toast_label.visible = true
	toast_time = 4.5

func _advance(clue_id: String, next_phase: int) -> void:
	if clue_id != "" and clue_id not in evidence:
		evidence.append(clue_id)
		sound.play("clue",-13)
		_toast("Manh mối mới: " + Data.CLUES[clue_id][0])
	phase = maxi(phase,next_phase)
	_update_hud()
	_save_game()

func _interact() -> void:
	if modal or nearby == "" or chase_active: return
	var expected: String = Data.GOALS[mini(phase,9)][2]
	if nearby != expected and phase < 9:
		if nearby == "mori":
			_detective_hint("mori")
		else:
			_toast("Hãy hoàn thành bước đang ghi trong bảng nhiệm vụ trước.")
		return
	match nearby:
		"mori":
			_clear_modal("Một người đã bị kết tội trên mạng")
			_evidence_audio("briefing")
			_portrait("mori","Clip 18 giây cho thấy Sasaki tranh luận với Takeda. Nhưng nó chưa cho biết chuyện gì xảy ra sau đó. Cháu hãy kiểm tra vị trí điện thoại rơi ở ngõ sau nhà ga.")
			_text("Cảnh sát đã phong tỏa hiện trường. Mori sẽ cung cấp bản sao vật chứng đã được kiểm tra; nhóm không làm xáo trộn đồ gốc.")
			_button("Đến hiện trường",func(): _advance("",1);_close_modal(),_row(),true)
		"phone": _phone_scene()
		"camera": _video_scene()
		"store": _alibi_scene()
		"mizuno": _screenshot_scene()
		"route": _route_scene()
		"exit": _exit_scene()
		"garage": _garage_scene()
		"board":
			if solved: _correction_scene()
			else: _deduction(0)

func _phone_scene() -> void:
	_clear_modal("Tiếng rung cạnh bồn cây", "HIỆN TRƯỜNG · VẬT CHỨNG 01")
	_evidence_audio("appointment")
	_portrait("conan","Có vết trượt trên nền ướt. Chiếc điện thoại đã rơi ở đây, nhưng chiếc túi nâu của Takeda thì không còn.")
	_text("Mori cho nhóm xem ảnh điện thoại gốc đã thu giữ. Tin nhắn cuối cùng, lúc 21:02:")
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",_style(Color("1d4652")))
	modal_body.add_child(card)
	_label("TAKEDA  →  MIZUNO\n‘Tôi đến lối sau nhà ga rồi. Tôi mang túi nâu.’\n\nMIZUNO  →  TAKEDA\n‘Đợi tôi một chút.’",19,card)
	_text("Takeda đang chờ một người quen. Cuộc hẹn chưa chứng minh ai là hung thủ.")
	_button("Ghi cuộc hẹn vào sổ",func(): _advance("appointment",2);_close_modal();_toast("Haibara: ‘Phải kiểm tra người có cuộc hẹn, không chỉ người xuất hiện trong clip.’"),_row(),true)

func _video_scene() -> void:
	_clear_modal("Chuyện gì xảy ra sau giây 18?", "TIỆM ẢNH AOKI · BẢN GỐC CÒN LƯU")
	_evidence_audio("original")
	_portrait("aoki","Tôi gửi đoạn phim cho nhóm cư dân để tìm nhân chứng. Clip đang lan truyền đã bị cắt ngắn. Bản gốc vẫn còn trên máy ghi.")
	var view := View.new()
	view.mode = "video"
	view.tex = [cast.takeda.portrait_texture(),cast.sasaki.portrait_texture(),cast.shadow.portrait_texture()]
	modal_body.add_child(view)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 65
	slider.step = 1
	slider.custom_minimum_size = Vector2(0,28)
	modal_body.add_child(slider)
	_label("Kéo thanh đến cuối: vạch đỏ là điểm clip lan truyền bị cắt. Khung cuối thể hiện bản ghi kế tiếp lúc 21:04.",13,modal_body,Color("a9c4cc"))
	var row := _row()
	var next := _button("Đã xem hết · Kiểm chứng",func(): _witness_quiz("aoki",func(): _advance("original",3);_close_modal()),row,true)
	next.disabled = true
	slider.value_changed.connect(func(value:float): view.scrub = value;view.queue_redraw();next.disabled = value < 65)
	_button("Xem gợi ý",func(): _toast("Kéo tiếp sau vạch đỏ. Sasaki làm gì trước khi rời đi?"),row)

func _witness_quiz(witness_id: String, after: Callable, index: int = 0) -> void:
	var questions: Array = Data.WITNESS_QUIZZES[witness_id]
	while index < questions.size() and completed_quizzes.get(questions[index],false):
		index += 1
	if index >= questions.size():
		after.call()
		return
	var next_index := index+1
	_quiz(questions[index],func(): _witness_quiz(witness_id,after,next_index),witness_id,index+1)

func _quiz(id: String, after: Callable, witness_id: String = "", number: int = 1) -> void:
	var q: Dictionary = Data.QUIZZES[id]
	var witness_name: String = cast[witness_id].display_name if cast.has(witness_id) else "Kiểm chứng thông tin"
	_clear_modal(witness_name, "CÂU " + str(number) + "/4 · TÌNH HUỐNG GIẢ ĐỊNH")
	modal_panel.custom_minimum_size = Vector2(760,0)
	modal_scroller.custom_minimum_size = Vector2(760,450)
	modal_body.custom_minimum_size = Vector2(706,0)
	question_locked = true
	_portrait(witness_id if cast.has(witness_id) else "conan","“" + q.question + "”")
	var feedback := _label("",17,modal_body,Color("c7d8d9"))
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	modal_body.add_child(row)
	var continuation := {"used":false}
	var next := _button("Tiếp tục",func():
		if continuation.used: return
		continuation.used = true
		question_locked = false
		completed_quizzes[id] = true
		_save_game()
		after.call()
	,modal_body,true)
	next.visible = quiz_first.has(id)
	if quiz_first.has(id):
		feedback.text = ("CHÍNH XÁC" if quiz_first[id] else "CHƯA CHÍNH XÁC") + "\n" + q.explain
		_text("Câu này đã được ghi nhận, không thể chọn lại.")
		return
	var state := {"answered": false}
	var respond := func(value: int):
		if state.answered: return
		state.answered = true
		var correct: bool = value == q.answer
		quiz_first[id] = correct
		for child in row.get_children(): child.disabled = true
		feedback.text = ("CHÍNH XÁC" if correct else "CHƯA CHÍNH XÁC") + "\n" + q.explain
		if not correct: last_mistake = q.explain
		sound.play("clue" if correct else "wrong",-15)
		_update_hud()
		_save_game()
		next.visible = true
	for i in range(q.options.size()):
		var choice := i
		var option := _button("",func(): respond.call(choice),row)
		option.set_meta("choice",i)
		var label := Label.new()
		label.text = ["A. ","B. ","C. "][i]+str(q.options[i])
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size",16)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		option.add_child(label)
		option.resized.connect(func(): _size_quiz_option(option,label))
		label.minimum_size_changed.connect(func(): _size_quiz_option.call_deferred(option,label))
		_size_quiz_option.call_deferred(option,label)

func _size_quiz_option(option: Button, label: Label) -> void:
	if not is_instance_valid(option) or not is_instance_valid(label): return
	# Measure at the actual button width; do not feed a container's height back
	# into its parent's minimum size during the first layout at zero width.
	var width := maxf(80.0,option.size.x-28.0)
	label.size.x = width
	var height := label.get_minimum_size().y
	option.custom_minimum_size.y = maxf(44.0,height+16.0)
	label.position = Vector2(14,8)
	label.size.y = height

func _wrong_answers() -> int:
	var wrong := 0
	for id in Data.QUIZZES:
		if quiz_first.has(id) and not quiz_first[id]: wrong += 1
	return wrong

func _correct_answers() -> int:
	var correct := 0
	for id in Data.QUIZZES:
		if quiz_first.get(id,false): correct += 1
	return correct

func _alibi_scene() -> void:
	_clear_modal("Không kết tội từ một cuộc tranh luận", "NGUỒN ĐỘC LẬP · ĐỐI CHIẾU THỜI GIAN")
	_evidence_audio("alibis")
	_portrait("sasaki","Tôi giao nhầm địa chỉ. Takeda chỉ lại cho tôi rồi tôi quay về cửa hàng nhận đơn tiếp theo.")
	_text("Cảnh sát đã đối chiếu thời gian của các máy ghi. Hai bản lưu liên tục cho thấy:")
	_clue_card("SASAKI · CỬA HÀNG TIỆN LỢI","21:03–21:09: xuất hiện liên tục tại quầy xử lý đơn lỗi. Không rời khỏi khung hình.")
	_clue_card("AOKI · QUẦY TIỆM ẢNH","Cùng khoảng thời gian: phục vụ khách tại quầy. Chỉ chạy ra sau khi nghe tiếng kêu cứu.")
	_clue_card("LỐI SAU NHÀ GA","21:04: bóng đen đi vào sau Takeda. 21:07: bóng đen chạy ra cùng vật màu nâu.")
	_button("Ghi ngoại phạm đã kiểm chứng",func(): _witness_quiz("sasaki",func(): _advance("alibis",4);_close_modal()),_row(),true)

func _screenshot_scene() -> void:
	_clear_modal("Một ảnh chụp có đủ không?", "MIZUNO REN · NGƯỜI CÓ CUỘC HẸN")
	_evidence_audio("screenshot")
	_portrait("mizuno","Tôi đã đổi ý không đến. Tôi nhắn hủy rồi, nhưng chắc Takeda chưa đọc. Đây là ảnh chụp tin nhắn.")
	_clue_card("ẢNH MIZUNO ĐƯA RA","21:01 · ‘Tôi bận, không đến được.’ Không có dữ liệu gốc đi kèm ảnh.")
	_clue_card("CUỘC TRÒ CHUYỆN TRÊN MÁY TAKEDA","Tin nhắn hẹn lúc 21:02 vẫn còn. Không tìm thấy tin nhắn hủy như ảnh chụp.")
	_text("Một mâu thuẫn là đầu mối cần kiểm tra, chưa phải lý do để lập tức kết tội.")
	_button("Đánh giá bằng chứng này",func(): _witness_quiz("mizuno",func(): _advance("screenshot",5);_close_modal()),_row(),true)

func _route_scene() -> void:
	_clear_modal("Nối hai góc camera", "NGÕ PHÍA ĐÔNG · SỰ KIỆN CHUNG")
	_evidence_audio("route_intro")
	_text("Camera A và B không chạy cùng giờ. Cùng chiếc xe vệ sinh xuất hiện ở cả hai khung hình giúp nối đúng đoạn ghi.")
	var view := View.new()
	view.mode = "route"
	view.scrub = 12
	modal_body.add_child(view)
	var feedback := _label("",16,modal_body,Color("edc68c"))
	var row := _row()
	_button("Cùng chiếc xe vệ sinh đi qua",func():
		_clear_modal("Đường chạy dẫn tới nhà xe")
		_evidence_audio("route")
		_portrait("conan","Ở khung đầu Takeda có túi nâu. Khi chạy ra, người áo đen ôm một vật màu nâu. Hai camera nối được bằng cùng chiếc xe vệ sinh, không chỉ bằng giờ hiển thị.")
		_clue_card("ĐOẠN GHI LIÊN TỤC","Người áo đen mang túi vào nhà xe. Mizuno bước ra sau đó, không còn áo khoác và túi. Không có người khác đi qua cửa.")
		_text("Yusaku: ‘Kiểm tra cả những gì camera không thấy. Nhà xe có lối thoát nào khác không?’")
		_button("Kiểm tra phía sau nhà xe",func(): _advance("route",6);_close_modal(),_row(),true)
	,row,true)

func _exit_scene() -> void:
	_clear_modal("Một lối vào, một người bước ra", "NHÀ XE · KIỂM TRA GIẢ THUYẾT")
	_evidence_audio("exit")
	_text("Phía sau nhà xe, cánh cửa phụ được niêm phong từ đợt sửa chữa trước. Cảnh sát kiểm tra trực tiếp: dấu niêm phong cũ còn nguyên, cửa không sử dụng được. Cửa sổ có song cố định.")
	_clue_card("ĐỐI CHIẾU BẢN GHI ĐẦY ĐỦ","Camera bao quát cửa chính. Bản ghi trước đó xác nhận nhà xe không có người. Từ khi bóng đen vào đến lúc Mizuno ra, không ai khác đi qua cửa.")
	_portrait("conan","Nếu có người thứ hai trong đó, người ấy phải vào hoặc ra bằng đâu? Lối sau không sử dụng được. Bây giờ phải tìm chiếc túi.")
	_button("Ghi kết quả kiểm tra lối ra",func(): _advance("exit",7);_close_modal(),_row(),true)

func _garage_scene() -> void:
	_clear_modal("Bên trong nhà xe", "KHÁM XÉT CÙNG CẢNH SÁT")
	_evidence_audio("garage_intro")
	_text("Mùi ẩm và ánh đèn yếu. Có ba dãy tủ ở cuối phòng. Vệt nước mới kéo từ cửa về phía chân tủ bên phải; bụi trên tay nắm tủ đó vừa bị lau mất.")
	var row := _row()
	for i in range(3):
		var index := i
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(box)
		var illustration := PanelContainer.new()
		illustration.custom_minimum_size = Vector2(220,130)
		illustration.add_theme_stylebox_override("panel",_style(Color("344450"),Color("72817f"),3))
		box.add_child(illustration)
		_label(["TỦ TRÁI\nBụi bám đều","TỦ GIỮA\nỔ khóa gỉ cũ","TỦ PHẢI\nTay nắm vừa được chạm"][i],16,illustration)
		_button("Kiểm tra",func(): _open_cabinet(index),box)
	_text("Quan sát dấu vết trước khi chọn. Không có giới hạn số lần kiểm tra.")

func _open_cabinet(index: int) -> void:
	if index != 2:
		if index not in inspected_cabinets: inspected_cabinets.append(index)
		_toast("Chỉ có đồ cũ, không có dấu vết mới. Vệt nước dẫn về tủ bên phải.")
		return
	_clear_modal("Chiếc túi không biến mất", "VẬT CHỨNG QUYẾT ĐỊNH")
	_evidence_audio("bag")
	_portrait("conan","Túi nâu của Takeda. Chiếc áo khoác đen nằm ngay bên cạnh. Cảnh sát đã xác nhận đồ bên trong thuộc về nạn nhân.")
	_clue_card("TÀI LIỆU TRONG TÚI","Bài điều tra tài khoản từ thiện giả. Mizuno phụ trách nội dung cho tài khoản đó; Takeda nhờ chính người cộng tác này kiểm tra bài mà chưa biết sự liên quan của anh ta.")
	_text("Động cơ giải thích vì sao hung thủ lấy túi. Chuỗi camera và vật chứng mới là cơ sở nối người áo đen với Mizuno.")
	_button("Mang kết quả về bảng suy luận",func(): _advance("bag",8);_close_modal(),_row(),true)

func _ending_rule_text() -> String:
	return "Đúng %d–%d câu (sai tối đa %d): bắt được hung thủ. Đúng 0–%d câu (sai từ %d): hung thủ trốn thoát. Chỉ xét sau khi hoàn thành đủ %d câu." % [Data.REQUIRED_CORRECT,Data.TOTAL_QUESTIONS,Data.TOTAL_QUESTIONS-Data.REQUIRED_CORRECT,Data.REQUIRED_CORRECT-1,Data.TOTAL_QUESTIONS-Data.REQUIRED_CORRECT+1,Data.TOTAL_QUESTIONS]

func _all_questions_completed() -> bool:
	for id in Data.QUIZZES:
		if not quiz_first.has(id) or not completed_quizzes.get(id,false): return false
	return true

func _deduction(_index: int) -> void:
	if evidence.size() < 7:
		_toast("Còn thiếu chứng cứ. Kiểm tra nhiệm vụ hiện tại.")
		return
	_clear_modal("Ghép lại sự thật", "BẢNG SUY LUẬN")
	_evidence_audio("deduction")
	_portrait("conan","Bản camera gốc, ngoại phạm, đường chạy và vật chứng đều dẫn đến Mizuno. Nhóm đã trả lời bốn câu hỏi tại mỗi nhân chứng.")
	_text(_ending_rule_text())
	_button("Kết luận vụ án",func():
		if not _all_questions_completed():
			_toast("Hãy hoàn thành đủ 4 câu tại mỗi nhân chứng.")
			return
		if _correct_answers() >= Data.REQUIRED_CORRECT: _confrontation()
		else: _play_ending(false)
	,_row(),true)

var chase_active := false
var chase_time := 0.0
var chase_tween: Tween
func _confrontation() -> void:
	_clear_modal("‘Có người vào trước tôi thì sao?’", "ĐỐI CHẤT · MIZUNO REN")
	_portrait("mizuno","Anh chỉ thấy tôi bước ra khỏi nhà xe. Có người vào đó trước tôi thì sao? Chiếc túi cũng có thể chỉ giống nhau!")
	_portrait("conan","Bản ghi liên tục trước đó xác nhận nhà xe trống. Chỉ người áo đen đi vào và chỉ anh bước ra. Lối sau không sử dụng được. Cảnh sát đã xác nhận túi và tài liệu là của Takeda.")
	_text("Mori tiến lại. Mizuno bất ngờ đẩy ghế sang bên và chạy về phía cuối phố.")
	_button("Đuổi theo Mizuno",_start_chase,_row(),true)

func _start_chase() -> void:
	_close_modal()
	chase_active = true
	chase_time = 0
	cast.mizuno.position = Vector2(962,738)
	player.position = Vector2(868,738)
	trail.clear()
	objective_label.text = "Đuổi theo Mizuno"
	instruction_label.text = "Chạy theo đường phía đông. Cảnh sát đang chặn cuối ngõ."
	chase_tween = create_tween()
	chase_tween.tween_property(cast.mizuno,"position",Vector2(1508,738),4.6)
	chase_tween.tween_property(cast.mizuno,"position",Vector2(1508,988),2.1)
	chase_tween.tween_property(cast.mizuno,"position",Vector2(1448,988),.6)
	chase_tween.tween_callback(_caught)
	cast.police.position = Vector2(1387,990)
	sound.police_arrival(6.8,-14.0)

func _caught() -> void:
	if not chase_active: return
	chase_active = false
	if chase_tween and chase_tween.is_valid(): chase_tween.kill()
	_play_ending(true)

func _play_ending(good: bool) -> void:
	sound.stop_police()
	chase_active = false
	question_locked = false
	if chase_tween and chase_tween.is_valid(): chase_tween.kill()
	ending_outcome = "good" if good else "bad"
	solved = good
	ending_running = true
	ending_time = 0
	ending_shot = -1
	intro_running = false
	modal = true
	active_modal = "ending"
	overlay.visible = false
	hud.visible = false
	intro_letterbox.visible = true
	move_vec = Vector2.ZERO
	joy_id = -1
	player.velocity = Vector2.ZERO
	for actor in team: actor.velocity = Vector2.ZERO
	cast.takeda.visible = false
	cast.shadow.visible = not good
	cast.mizuno.visible = good
	cast.police.visible = good
	cast.shadow.position = Vector2(1436,700)
	cast.mizuno.position = Vector2(1448,988)
	cast.police.position = Vector2(1385,988)
	player.visible = true
	player.position = Vector2(1375,905)
	for i in range(team.size()):
		team[i].visible = true
		team[i].position = player.position+Vector2((i-1)*35,45)
	night.color = Color("809bb5") if good else Color("493951")
	_save_game()
	_ending_update(0)

func _ending_update(delta: float) -> void:
	ending_time += delta
	if ending_time >= 13:
		_finish_ending()
		return
	var shot := mini(int(ending_time/3.25),3)
	var good := ending_outcome == "good"
	if shot != ending_shot:
		ending_shot = shot
		if good:
			match shot:
				0:
					camera.position = Vector2(1420,950)
					camera.zoom = Vector2(2.4,2.4)
					cut_caption.text = "CUỐI CON HẺM\nCảnh sát đã chặn lối ra. Mizuno không còn đường thoát."
					sound.police_arrival(3.2,-12.0)
				1:
					cast.mizuno.visible = false
					camera.position = player.position
					camera.zoom = Vector2(3.2,3.2)
					cut_caption.text = "Conan: ‘Camera gốc và vật chứng đã vạch trần anh!’\nMizuno bị bắt. Sasaki được minh oan."
					sound.play("clue",-13)
				2:
					camera.position = Vector2(780,640)
					camera.zoom = Vector2(1.0,1.0)
					night.color = Color.WHITE
					cut_caption.text = "SÁNG HÔM SAU\nNhóm đính chính tin sai, bảo vệ riêng tư và ngăn những vụ án tiếp theo."
				3:
					camera.position = player.position
					camera.zoom = Vector2(1.8,1.8)
					cut_caption.text = "KẾT TỐT · SỰ THẬT ĐƯỢC BẢO VỆ\nĐúng "+str(_correct_answers())+"/12 câu. Nhóm thám tử nhí đã tìm ra hung thủ."
		else:
			match shot:
				0:
					camera.position = cast.shadow.position
					camera.zoom = Vector2(2.0,2.0)
					cut_caption.text = "CHẬM MỘT BƯỚC\nNhững quyết định sai khiến nhóm mất dấu. Hung thủ lẩn vào con hẻm tối."
				1:
					camera.zoom = Vector2(4.0,4.0)
					cut_caption.text = "SAU GÓC PHỐ\nBóng đen ngoái lại, nở nụ cười rồi biến mất trong đêm…"
					cast.shadow.modulate = Color("d38f9c")
				2:
					cast.shadow.visible = false
					cast.shadow.modulate = Color.WHITE
					camera.position = Vector2(780,620)
					camera.zoom = Vector2(0.95,0.95)
					cut_caption.text = "NHỮNG ĐÊM SAU\nNhiều vụ án mạng mới liên tiếp xảy ra. Hung thủ vẫn chưa bị bắt."
					sound.police_arrival(3.0,-23.0)
				3:
					camera.position = player.position
					camera.zoom = Vector2(2.0,2.0)
					cut_caption.text = "KẾT XẤU · SỰ THẬT BỊ BỎ LỠ\nNhóm đành khép hồ sơ dang dở. Hãy thử lại để thay đổi kết cục."
	if not good and shot < 2:
		var old: Vector2 = cast.shadow.position
		cast.shadow.position.y = minf(988,700+ending_time*34)
		cast.shadow.animate(delta,(cast.shadow.position-old)/maxf(delta,.001))
		camera.position = cast.shadow.position+Vector2(0,-16)
	if good and shot == 0:
		cast.police.position.x = minf(1420,1385+ending_time*10)

func _finish_ending() -> void:
	if not ending_running: return
	sound.stop_police()
	ending_running = false
	intro_letterbox.visible = false
	hud.visible = false
	cast.shadow.visible = false
	cast.shadow.modulate = Color.WHITE
	_ending_results()

func _ending_results() -> void:
	question_locked = false
	var good := ending_outcome == "good"
	_clear_modal("Sự thật được bảo vệ" if good else "Hung thủ đã trốn thoát", "KẾT TỐT" if good else "KẾT XẤU")
	active_modal = "ending_result"
	var correct := _correct_answers()
	var wrong := _wrong_answers()
	_label("Đúng %d/%d · Sai %d/%d" % [correct,Data.TOTAL_QUESTIONS,wrong,Data.TOTAL_QUESTIONS],30,modal_body,Color("e5b97a"))
	_text("Tỷ lệ đúng: %.1f%%" % (100.0*correct/Data.TOTAL_QUESTIONS))
	if good:
		_portrait("conan","Mizuno đã bị bắt nhờ chuỗi camera, lối ra và chiếc túi được xác minh. Sasaki được minh oan; nhóm kịp ngăn những vụ án tiếp theo.")
	else:
		_portrait("conan","Chúng ta đã tin quá vội và để lỡ thời cơ. Hung thủ trốn thoát, tiếp tục gây án. Lần sau phải kiểm tra thông tin trước khi quyết định.")
		if last_mistake != "": _clue_card("CÙNG RÚT KINH NGHIỆM",last_mistake)
	_clue_card("KỸ NĂNG CHO ĐỜI SỐNG VÀ HỌC TẬP","Đọc đủ ngữ cảnh • Kiểm tra nguồn độc lập • Phân biệt số lượng và tỷ lệ • Phản biện chính sách bằng chứng cứ • Bảo vệ dữ liệu cá nhân.")
	_text(_ending_rule_text()+" Mỗi câu chỉ được chọn một lần.")
	var row := _row()
	_button("Chơi lại vụ án",_case_briefing,row,true)
	_button("Xem lại đoạn kết",func(): _play_ending(good),row)
	_button("Về màn hình đầu",_title,row)
	_save_game()

func _correction_scene() -> void:
	_ending_results()

func _results() -> void:
	_ending_results()

func _clue_card(title_text: String, body: String, voice_id: String = "") -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",_style(Color("1a3c49"),Color("355764"),9))
	modal_body.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation",6)
	card.add_child(v)
	var heading := HBoxContainer.new()
	v.add_child(heading)
	var title_label := _label(title_text,14,heading,Color("e5b97a"))
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if voice_id != "": _button("Nghe",func(): _play_evidence_audio(voice_id),heading)
	_label(body,16,v,Color("cbdcdb"))

func _journal() -> void:
	if intro_running: return
	_clear_modal("Sổ điều tra · " + str(evidence.size()) + "/7", "EDOGAWA CONAN")
	if evidence.is_empty(): _text("Chưa có chứng cứ. Gặp Mori để nhận hồ sơ vụ án.")
	for clue_id in evidence:
		_clue_card(Data.CLUES[clue_id][0],Data.CLUES[clue_id][1],clue_id)
	_button("Đóng sổ",_close_modal,_row(),true)

func _friend_hint() -> void:
	if intro_running: return
	var hints := ["Gặp chú Mori ở quán cà phê trước nhé!","Ở ngõ phía đông, thử lắng nghe tiếng rung gần bồn cây.","Xem tiếp sau giây 18. Đừng dừng đúng chỗ clip lan truyền bị cắt.","Một camera khác có thể cho biết Sasaki ở đâu.","Ảnh tin nhắn và cuộc trò chuyện gốc có giống nhau không?","Tìm cùng chiếc xe đi qua hai góc quay.","Nếu nghi có người khác, phải tìm xem họ có thể ra bằng lối nào.","Vệt nước mới và bụi trên tay nắm tủ có gì khác nhau?","Mở sổ, ghép camera với vật chứng. Đừng chỉ đoán vì vẻ ngoài.","Đính chính cũng phải bảo vệ quyền riêng tư nhé."]
	_clear_modal("Nhóm thám tử nhí", "GỢI Ý ĐƠN GIẢN")
	var i: int = phase%team.size()
	var names := ["Haibara Ai","Tsuburaya Mitsuhiko","Kojima Genta","Yoshida Ayumi"]
	var pic := TextureRect.new()
	pic.texture = team[i].portrait_texture()
	pic.custom_minimum_size = Vector2(90,105)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	modal_body.add_child(pic)
	_text(names[i]+": “"+hints[mini(phase,9)]+"”")
	_button("Tiếp tục khám phá",_close_modal,_row(),true)

func _detective_hint(id: String) -> void:
	_clear_modal("Gợi ý điều tra", "THÁM TỬ ĐỒNG HÀNH")
	var hints := ["Tách sự kiện được ghi hình khỏi lời diễn giải của người đăng. Clip cãi nhau có thực sự quay được vụ án không?","Một cuộc hẹn là đầu mối. Kiểm tra ai được hẹn và liệu lời hẹn có đến từ cuộc trò chuyện gốc.","Không thể tạo ra phần camera chưa từng ghi. Tìm bản đầy đủ còn lưu tại nguồn; góc khuất vẫn là góc khuất.","Ngoại phạm cần nguồn độc lập và thời gian được đối chiếu. Đừng dùng bài đăng của chính người bị nghi để tự xác nhận.","Sự vắng mặt của tin nhắn là mâu thuẫn cần giải thích. Chưa thể tự kết luận ảnh bị sửa hay người đưa ảnh là hung thủ.","Dùng sự kiện chung để nối nguồn. Đồng hồ hai camera không nhất thiết khớp nhau.","Hãy thử phản bác giả thuyết của chính mình: có người ở sẵn, có cửa sau hay có người vào ngoài khung hình không?","Động cơ không thay thế bằng chứng. Phải nối chiếc túi trong hình với vật chứng gốc.","Kết luận phải giải thích được thời gian, đường chạy, lối ra và vị trí chiếc túi; không dựa riêng vào điều đáng ngờ.","Đính chính dựa trên kết quả xác minh. Đừng phát tán dữ liệu riêng tư chỉ để làm câu chuyện gây chú ý."]
	_portrait(id,hints[mini(phase,9)])
	_button("Đã hiểu",_close_modal,_row(),true)

func _hint_menu() -> void:
	if intro_running: return
	_clear_modal("Cần một góc nhìn khác?", "ĐỒNG ĐỘI & THÁM TỬ")
	_text("Nhóm bạn đưa gợi ý ngắn. Mori giúp kiểm tra chứng cứ, Yusaku giúp tìm lỗ hổng trong suy luận.")
	var row := _row()
	_button("Nhóm thám tử nhí",_friend_hint,row)
	_button("Mori Kogoro",func(): _detective_hint("mori"),row)
	_button("Kudo Yusaku",func(): _detective_hint("yusaku"),row)
	_button("Quay lại",_close_modal,_row(),true)

func _pause_menu() -> void:
	if intro_running: return
	_clear_modal("Tạm dừng điều tra", "CONAN · 47 GIÂY")
	var row := _row()
	_button("Tiếp tục",_close_modal,row,true)
	_button("Cách chơi",_instructions,row)
	_button("Lưu tiến độ",func(): _save_game();_toast("Đã lưu tiến độ."),row)
	_button("Hoa rơi: " + ("Bật" if not quiet_particles else "Tắt"),func(): quiet_particles = not quiet_particles;_pause_menu(),_row())
	_button("Về màn hình đầu",func(): _save_game();_title(),_row())

func _save_game() -> void:
	if tests_mode: return
	var data := {"version":5,"phase":phase,"evidence":evidence,"quiz_first":quiz_first,"completed_quizzes":completed_quizzes,"solved":solved,"ending_outcome":ending_outcome,"last_mistake":last_mistake,"position":[player.position.x,player.position.y]}
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(data))

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH): return
	var file := FileAccess.open(SAVE_PATH,FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	if not data is Dictionary or int(data.get("version",0)) != 5:
		_toast("Không đọc được bản lưu. Bạn có thể bắt đầu vụ án mới.")
		return
	phase = clampi(int(data.get("phase",0)),0,9)
	evidence.clear()
	for clue_id in data.get("evidence",[]):
		if Data.CLUES.has(clue_id) and clue_id not in evidence: evidence.append(clue_id)
	quiz_first = data.get("quiz_first",{})
	for old_id in quiz_first.keys():
		if not Data.QUIZZES.has(old_id): quiz_first.erase(old_id)
	completed_quizzes = data.get("completed_quizzes",{})
	solved = bool(data.get("solved",false))
	ending_outcome = str(data.get("ending_outcome","good" if solved else ""))
	last_mistake = str(data.get("last_mistake",""))
	question_locked = false
	if ending_outcome != "":
		_play_ending(ending_outcome == "good")
		return
	cast.mizuno.visible = not solved
	var p: Array = data.get("position",[738,449])
	player.position = Vector2(clampf(float(p[0]),20,1516),clampf(float(p[1]),20,1008))
	trail.clear()
	camera.position = player.position
	_close_modal()
	_toast("Đã khôi phục tiến độ điều tra.")

func _export_report() -> void:
	var path := "user://Bao_cao_Conan_47_giay.txt"
	var file := FileAccess.open(path,FileAccess.WRITE)
	if not file:
		_toast("Không ghi được báo cáo trên thiết bị.")
		return
	file.store_string("CONAN — ĐOẠN PHIM THIẾU 47 GIÂY\nBÁO CÁO LƯỢT CHƠI\n\n")
	var correct := 0
	for k in quiz_first:
		if quiz_first[k]: correct += 1
	file.store_string("Câu đúng ngay lần đầu: "+str(correct)+"/"+str(quiz_first.size())+"\n\n")
	for clue_id in evidence:
		file.store_string(Data.CLUES[clue_id][0]+"\n"+Data.CLUES[clue_id][1]+"\n\n")
	file.close()
	_toast("Đã xuất báo cáo vào thư mục dữ liệu của trò chơi.")
	OS.shell_show_in_file_manager(ProjectSettings.globalize_path(path))

func _exit_tree() -> void:
	DetectiveActor.texture_cache.clear()
