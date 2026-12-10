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
	game._begin_intro()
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
	var first_guide: Vector2 = game._navigation_waypoint()
	check(game.guide_path.size() > 1,"Guidance finds a street route to Mori")
	check(first_guide.distance_to(game.player.position) < 40.0,"Guidance points to the next street segment instead of through buildings")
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
	# Wrong answers must not unlock the next stage or award first-try correctness.
	game._quiz("video",func(): game._advance("original",3);game._close_modal())
	press("TIN THẬT")
	check(not game.quiz_first.video,"Wrong first try preserved")
	check(not game.evidence.has("original"),"Wrong answer does not grant clue")
	var locked_answer := find_button(game.modal_body,"TIN GIẢ")
	check(locked_answer.disabled,"Second answer is disabled")
	locked_answer.pressed.emit()
	check(not game.quiz_first.video,"Second answer cannot change recorded result")
	press("Tiếp tục")
	check(game.phase == 3,"One wrong answer allows investigation to continue")
	game._alibi_scene()
	press("Ghi ngoại phạm đã kiểm chứng")
	game._screenshot_scene()
	press("Đánh giá bằng chứng này")
	press("TIN GIẢ")
	press("Tiếp tục")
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
	press("Câu hỏi cuối")
	press("TIN THẬT")
	press("Tiếp tục")
	press("Đuổi theo Mizuno")
	check(game.chase_active,"Final chase started after two correct answers")
	check(game._objective_position() == game.cast.mizuno.position,"Minimap tracks moving suspect")
	game._caught()
	check(game.ending_outcome == "good" and game.ending_running,"Two out of three gives good cinematic")
	game._ending_update(13.0)
	check(game.solved and not game.ending_running,"Good cinematic ends in results")
	check(game._correct_answers() == 2,"Exactly two correct answers recorded")
	await snap("Conan_Godot_Ket_Qua")
	# Two incorrect answers end the game; the third question cannot rescue it.
	game._begin_intro()
	game._end_intro()
	game._quiz("video",func(): game._close_modal())
	press("TIN THẬT")
	press("Tiếp tục")
	game._quiz("screen",func(): game._close_modal())
	press("TIN THẬT")
	check(game.ending_outcome == "bad" and game.ending_running,"Two wrong answers start bad cinematic")
	check(not game.solved,"Bad ending does not mark suspect caught")
	game._ending_update(7.0)
	check(game.ending_shot == 2,"Bad cinematic reaches new-crimes shot")
	game._ending_update(7.0)
	check(not game.ending_running,"Bad cinematic ends in results")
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
