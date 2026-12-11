extends SceneTree
var game: Node
var failures: Array[String] = []
var screenshots := "--screenshots" in OS.get_cmdline_user_args()
func check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)
		push_error(message)
func find_button(root: Node, text: String) -> Button:
	for c in root.get_children():
		if c is Button and c.text == text: return c
		var result := find_button(c,text)
		if result: return result
	return null
func find_choice(root: Node, index: int) -> Button:
	for child in root.get_children():
		if child is Button and child.get_meta("choice",-1) == index: return child
		var result := find_choice(child,index)
		if result: return result
	return null
func choose(index: int) -> void:
	var button := find_choice(game.modal_body,index)
	check(button != null,"Choice exists: %d" % index)
	if button:
		check(not button.disabled,"Choice available")
		button.pressed.emit()
func press(text: String) -> void:
	var b := find_button(game.modal_body,text)
	check(b != null,"Button missing: "+text)
	if b:
		check(not b.disabled,"Button disabled: "+text)
		b.pressed.emit()
func snap(name: String) -> void:
	if not screenshots: return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png("/workspace/scratch/0d071c1750fd/"+name+".png")
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	check(game.scene_ready,"Main scene ready")
	check(game.cast.yusaku.kind == "yusaku" and game.cast.yusaku.frames.size() == 4,"Yusaku uses repaired dedicated sprite")
	check(game.player.frames.size() == 6,"Conan direction frames")
	check(game.team.size() == 4,"Four companions including Ayumi")
	check(game.crowd.size() == 14,"Fourteen city NPCs")
	var appearances := {}
	for person in game.crowd:
		appearances[str(person.actor.column)] = true
		check(not person.actor.frames.is_empty(),"NPC sprite loads")
	check(appearances.size() == 14,"All crowd NPCs have distinct appearances")
	check(game.team[3].skin_id == "ayumi" and game.team[3].frames.size() == 4,"Ayumi has her own four-frame sprite")
	await snap("Conan_Godot_Trang_Dau")
	press("Bắt đầu vụ án")
	check(game.active_modal == "case_briefing","New game opens character briefing first")
	for frame in range(8): await process_frame
	check(game.modal_body.find_children("*","TextureRect",true,false).size() == 4,"Briefing shows victim and three witnesses")
	var intro_text := ""
	for label in game.modal_body.find_children("*","Label",true,false): intro_text += label.text+" "
	for name in ["Takeda Naoki","Aoki Misaki","Sasaki Yuta","Mizuno Ren","Nạn nhân"]:
		check(intro_text.contains(name),"Briefing identifies "+name)
	check(not intro_text.contains("Mizuno là hung thủ"),"Briefing does not reveal culprit")
	check(game.sound.narration_id == "case_intro","Character briefing has Vietnamese narration")
	check(find_button(game.modal_body,"Bắt đầu điều tra") != null,"Briefing has a clear start button")
	press("Bắt đầu điều tra")
	check(not game.sound.narration.playing,"Starting cinematic stops briefing narration")
	for i in range(15):
		game._intro_update(1.0)
		await process_frame
	check(game.intro_running,"Intro is active before its end")
	check(absf(game.sound.police.stream.get_length()-8.0) < 0.05,"Approved recorded police siren loaded")
	game.intro_time = 24.1
	game._intro_update(0.0)
	check(game._police_car_position().is_finite(),"Police car arrives during the intro siren")
	check(game.sound.police_remaining > 0.0,"Police siren starts on arrival")
	game.sound._process(0.4)
	var distant_volume: float = game.sound.police.volume_db
	game.sound._process(0.4)
	check(game.sound.police.volume_db > distant_volume,"Approaching car grows louder")
	game.sound.toggle()
	check(game.sound.police_remaining == 0.0 and not game.sound.police.playing,"Muting stops siren")
	game.sound.toggle()
	check(not game.sound.police.playing,"Unmuting does not restart an old siren")

	game._end_intro()
	check(game.sound.police_remaining == 0.0,"Skipping intro stops police audio")
	game._close_modal()
	# All clue summaries and scene instructions have packaged Vietnamese voice tracks.
	for id in ["case_intro","briefing","appointment","original","alibis","screenshot","route_intro","route","exit","garage_intro","bag","deduction"]:
		var path: String = "res://assets/narration/"+str(id)+".mp3"
		check(FileAccess.file_exists(path),"Voice file exists: "+id)
		var voice := AudioStreamMP3.load_from_buffer(FileAccess.get_file_as_bytes(path))
		check(voice != null and voice.get_length() > 5.0,"Voice track decodes: "+id)
	game._phone_scene()
	check(game.sound.narration_id == "appointment" and game.sound.narration.playing,"Evidence starts narration automatically")
	check(game.sound.music.volume_db < -22.0,"Background music lowers during narration")
	press("Dừng đọc")
	check(not game.sound.narration.playing and game.sound.music.volume_db == -22.0,"Stop restores background music")
	press("Nghe lại")
	check(game.sound.narration_id == "appointment","Replay selects the current evidence")
	game._alibi_scene()
	check(game.sound.narration_id == "alibis","Opening another evidence replaces the narration")
	game._quiz("camera_gap",func(): game._close_modal(),"aoki")
	check(not game.sound.narration.playing,"Questions stop evidence narration")
	game._phone_scene()
	game._close_modal()
	check(not game.sound.narration.playing,"Closing evidence stops speech")
	game.sound.toggle()
	game._phone_scene()
	check(not game.sound.narration.playing,"Muted scenes do not auto-play narration")
	press("Nghe lại")
	check(game.sound.enabled and game.sound.narration.playing,"Explicit replay enables speech after muting")
	game.sound.toggle()
	check(not game.sound.narration.playing,"Muting also stops narration")
	game.sound.toggle()
	check(not game.sound.narration.playing,"Unmuting does not restart an old narration")
	game._close_modal()
	var first_guide: Vector2 = game._navigation_waypoint()
	check(game.guide_path.size() > 1,"Guidance finds a street route to Mori")
	check(game._guide_segment_clear(game.player.position,first_guide),"Guidance follows a clear street corridor")
	# Follow guidance through turns for every investigation objective.
	var guide_start: Vector2 = game.player.position
	for stage in range(10):
		game.phase = stage
		game.guide_path.clear()
		var reached := false
		for step in range(1200):
			var goal: Vector2 = game._objective_position()
			if game.player.position.distance_to(goal) <= 65:
				reached = true
				break
			var next: Vector2 = game._navigation_waypoint()
			check(game._guide_segment_clear(game.player.position,next),"Arrow segment avoids walls")
			game.player.position = game.player.position.move_toward(next,6.0)
			game.clock += 1.0/30.0
		if not reached: print("STUCK ",stage," pos=",game.player.position," next=",game._navigation_waypoint()," index=",game.guide_index," size=",game.guide_path.size())
		check(reached,"Guidance reaches objective %d without getting stuck" % stage)
	game.phase = 0
	game.player.position = Vector2(1100,276)
	game.guide_path.clear()
	check(game._navigation_waypoint() != game.player.position,"Guidance leads away from a wall's safety margin")
	game.player.position = guide_start
	game.guide_path.clear()
	game._navigation_waypoint()
	game._update_navigation_arrow(1.0/60.0)
	var stable_angle: float = game.guide_angle
	var stable_route: float = game.guide_refresh
	for frame in range(120):
		game.clock += 1.0/60.0
		game._update_navigation_arrow(1.0/60.0)
	check(is_equal_approx(stable_angle,game.guide_angle),"Standing still does not shake the arrow")
	check(stable_route == game.guide_refresh,"Standing still retains the chosen route")
	game.modal = true
	game._update_navigation_arrow(1.0/60.0)
	check(not game.guide_visible,"Dialog hides navigation arrow")
	game.modal = false
	var first_goal: Vector2i = game.guide_goal
	game.nearby = "mori"
	game._interact()
	press("Đến hiện trường")
	check(game.phase == 1,"Mori unlocks scene")
	check(game._objective_position() == Vector2(1432,584),"Minimap advances to phone")
	game._navigation_waypoint()
	check(game.guide_goal != first_goal,"Guidance changes when the objective advances")
	game._phone_scene()
	press("Ghi cuộc hẹn vào sổ")
	check(game.evidence.has("appointment"),"Appointment recorded")
	await snap("Conan_Godot_Pho_Tokyo")
	# Each witness has four distinct reasoning questions and three custom choices.
	var question_ids := {}
	for witness in game.Data.WITNESS_QUIZZES:
		check(game.Data.WITNESS_QUIZZES[witness].size() == 4,"Four questions for "+witness)
		for id in game.Data.WITNESS_QUIZZES[witness]:
			check(not question_ids.has(id),"Questions do not repeat across witnesses")
			check(game.Data.QUIZZES[id].options.size() == 3,"Three reasoning alternatives")
			check(game.Data.QUIZZES[id].question.split(" ",false).size() <= 35,"Question is short and easy to read")
			for option in game.Data.QUIZZES[id].options:
				check(str(option).split(" ",false).size() <= 17,"Answer is brief")
			question_ids[id] = true
	check(question_ids.size() == 12,"Twelve unique questions")
	# Let layout settle: text choices must stay compact even after many frames.
	for id in game.Data.QUIZZES:
		game._quiz(id,func(): game._close_modal(),"aoki")
		for frame in range(8): await process_frame
		check(game.modal_panel.size.x <= 820,"Question dialog stays compact")
		check(game.modal_panel.size.y <= 540,"Question dialog leaves the city visible")
		for choice in range(3):
			var option := find_choice(game.modal_body,choice)
			check(option.size.y >= 44 and option.size.y <= 110,"Answer height follows its text")
			var label: Label = option.get_child(0)
			check(label.get_minimum_size().y+16 <= option.size.y+1,"Answer text fits without clipping")
		check(game.modal_scroller.scroll_vertical == 0,"New question opens at top")
	game._witness_quiz("aoki",func(): game._advance("original",3);game._close_modal())
	check(not find_button(game.modal_body,"Tiếp tục").visible,"Cannot proceed before answering")
	choose(0)
	check(not game.quiz_first.camera_gap,"Wrong first try preserved")
	var locked_answer := find_choice(game.modal_body,1)
	check(locked_answer.disabled,"Second answer is disabled")
	locked_answer.pressed.emit()
	check(not game.quiz_first.camera_gap,"Second answer cannot change recorded result")
	press("Tiếp tục")
	for id in game.Data.WITNESS_QUIZZES.aoki.slice(1):
		check(game.phase == 2 and not game.evidence.has("original"),"Clue locked until fourth answer")
		choose(game.Data.QUIZZES[id].answer)
		press("Tiếp tục")
	check(game.phase == 3 and game.evidence.has("original"),"Four answers complete Aoki interview")
	game._alibi_scene()
	press("Ghi ngoại phạm đã kiểm chứng")
	choose(game.Data.QUIZZES.causal_claim.answer)
	press("Tiếp tục")
	check(game.phase == 3 and not game.evidence.has("alibis"),"Sasaki clue waits for all four answers")
	game._witness_quiz("sasaki",func(): game._advance("alibis",4);game._close_modal())
	for id in game.Data.WITNESS_QUIZZES.sasaki.slice(1):
		choose(game.Data.QUIZZES[id].answer)
		press("Tiếp tục")
	check(game.phase == 4 and game.evidence.has("alibis"),"Sasaki resumes and completes four questions")
	game._screenshot_scene()
	press("Đánh giá bằng chứng này")
	for id in game.Data.WITNESS_QUIZZES.mizuno:
		check(game.phase == 4,"Mizuno clue waits for fourth answer")
		choose(game.Data.QUIZZES[id].answer)
		press("Tiếp tục")
	check(game.phase == 5 and game.completed_quizzes.size() == 12,"All twelve witness questions complete")
	game._route_scene()
	press("Cùng chiếc xe vệ sinh đi qua")
	press("Kiểm tra phía sau nhà xe")
	game._exit_scene()
	press("Ghi kết quả kiểm tra lối ra")
	game._garage_scene()
	game._open_cabinet(0)
	check(not game.evidence.has("bag"),"Empty cabinet grants no evidence")
	game._open_cabinet(2)
	press("Mang kết quả về bảng suy luận")
	check(game.evidence.size() == 7,"All seven evidence entries")
	game._deduction(0)
	press("Kết luận vụ án")
	press("Đuổi theo Mizuno")
	check(game.chase_active,"Eleven correct answers unlock final chase")
	check(game._objective_position() == game.cast.mizuno.position,"Minimap tracks moving suspect")
	game._caught()
	check(game.ending_outcome == "good" and game.ending_running,"Eleven out of twelve gives good cinematic")
	game._ending_update(13.0)
	check(game.solved and not game.ending_running,"Good cinematic ends in results")
	check(game._correct_answers() == 11,"All twelve first-attempt answers counted")
	await snap("Conan_Godot_Ket_Qua")
	# Complete all interviews even with wrong answers; score is evaluated at deduction.
	for correct_count in range(13):
		game._begin_intro()
		game._end_intro()
		var answered := 0
		for witness in game.Data.WITNESS_QUIZZES:
			game._witness_quiz(witness,func(): game._close_modal())
			for id in game.Data.WITNESS_QUIZZES[witness]:
				var answer: int = game.Data.QUIZZES[id].answer
				if answered >= correct_count: answer = (answer+1)%3
				choose(answer)
				check(not game.ending_running,"Interview continues until all four questions are answered")
				press("Tiếp tục")
				answered += 1
		game.evidence.assign(game.Data.CLUES.keys())
		game._deduction(0)
		press("Kết luận vụ án")
		if correct_count < game.Data.REQUIRED_CORRECT:
			check(game.ending_outcome == "bad" and game.ending_running,"Score %d/12 gives bad ending" % correct_count)
			game._ending_update(7.0)
			check(game.ending_shot == 2,"Bad cinematic reaches new-crimes shot")
			game._ending_update(7.0)
		else:
			check(find_button(game.modal_body,"Đuổi theo Mizuno") != null,"Score %d/12 unlocks good ending chase" % correct_count)
	# Even a passing score cannot finish the investigation with unanswered questions.
	game._begin_intro()
	game._end_intro()
	game.evidence.assign(game.Data.CLUES.keys())
	var partial := 0
	for id in game.Data.QUIZZES:
		if partial >= 8: break
		game.quiz_first[id] = true
		game.completed_quizzes[id] = true
		partial += 1
	game._deduction(0)
	press("Kết luận vụ án")
	check(not game.ending_running and game.ending_outcome == "","Eight correct answers still require completing all twelve")
	check(find_button(game.modal_body,"Đuổi theo Mizuno") == null,"Incomplete interviews cannot unlock chase")
	# Restart removes the terminal state and previous answer records.
	game._begin_intro()
	game._end_intro()
	check(game.ending_outcome == "" and game.quiz_first.is_empty(),"Restart resets ending and answers")
	var scream: AudioStream = load("res://assets/scream.wav")
	check(absf(scream.get_length()-2.469) < 0.08,"Approved scream sample replaced synthesized audio")
	game._close_modal()
	# Physical collisions: from a clear sidewalk, walking north cannot enter shop geometry.
	game.player.position = Vector2(1100,288)
	for i in range(80):
		game.player.velocity = Vector2(0,-200)
		game.player.move_and_slide()
		await physics_frame
	check(game.player.position.y > 264,"House collisions prevent walking through buildings")
	print("GODOT_SMOKE_RESULT ","PASS" if failures.is_empty() else "FAIL", " | ",failures)
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures.is_empty() else 1)
