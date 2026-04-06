extends Node2D

var image1 = load("res://Images/UI/Mark1.png")
var image2 = load("res://Images/UI/Mark2.png")
var changes = 0
var need = 3
var shaking = 0
var news = []


func _physics_process(delta: float) -> void:
	if shaking > 0:
		$hud/HP/Face.pivot_offset = Vector2(0,0) + Vector2(shaking,shaking) * randf_range(-1,1)
	if Input.is_action_just_pressed("Interact") and $DeathScreen.visible == true:
		get_tree().paused = false
		get_tree().reload_current_scene()
	if Input.is_action_just_pressed("Radio"):
		$hud/Radio/Animation.play("Pick")


func _ready() -> void:
	change_face(%Player.HP, true)
	$Dialogue.visible = false
	$"Dialogue/1".position = Vector2(1920,0)
	$Dialogue.visible = false
	$DeathScreen.visible = false
	await get_tree().create_timer(2).timeout
	$hud/Radio/Animation.play("Pick_ready")
	$hud/News/Splash.text = get_random_news()

func get_random_news() -> String:
	var file_path = "res://Other/News.txt"
	
	if not FileAccess.file_exists(file_path):
		return ""
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return ""
	
	var content = file.get_as_text()
	file.close()
	
	# Превращаем PackedStringArray в обычный Array через [Array]
	var lines = Array(content.split("\n", false))
	
	if lines.size() > 0:
		return lines.pick_random().strip_edges()
	
	return ""



func dialogue(value: bool):
	var tws = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var twss = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if value == true:
		tws.tween_property($hud/HP, "position", Vector2(-264.0,0), 0.2)
		twss.tween_property($"Dialogue/1", "position", Vector2(0,0), 0.15)
		change_face(67, true)
	else:
		tws.tween_property($hud/HP, "position", Vector2(0,0), 0.2)
		twss.tween_property($"Dialogue/1", "position", Vector2(1920,0), 0.15)
		change_face(%Player.HP, true)

func _on_change_timeout() -> void:
	$"Dialogue/1/TextureRect2".texture = %Player.dialogue_icon_1
	await get_tree().create_timer(0.1).timeout
	$"Dialogue/1/TextureRect2".texture = %Player.dialogue_icon_2
	await get_tree().create_timer(0.1).timeout

func _on_change_TV_timeout() -> void:
	$hud/TV/HonestReaction.texture = image1
	await get_tree().create_timer($hud/TV/change.wait_time/2).timeout
	$hud/TV/HonestReaction.texture = image2
	await get_tree().create_timer($hud/TV/change.wait_time/2).timeout
	$hud/TV/change.wait_time = randf_range(0.8,2)
	changes += 1
	if changes >= need:
		var twm = create_tween().set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT).set_parallel(true)
		twm.tween_property($hud/TV/HonestReaction,"self_modulate",Color(1.0, 1.0, 1.0, 1.0),1).from(Color(18.892, 18.892, 18.892, 1.0))
		changes = 0
		$hud/TV/Click.play()
		need = randi_range(30,60)
		var rand = randi_range(1,3)
		match rand:
			1:
				image1 = load("res://Images/UI/Mark1.png")
				image2 = load("res://Images/UI/Mark2.png")
			2:
				image1 = load("res://Images/UI/Who.png")
				image2 = load("res://Images/UI/Who2.png")
			3:
				image1 = load("res://Images/UI/Yes.png")
				image2 = load("res://Images/UI/yes2.png")

func change_face(hp: int, value: bool):
	var ss = Color(18.892, 0.0, 0.0)
	if value == false:
		var twm = create_tween().set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT).set_parallel(true)
		var twm2 = create_tween().set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT).set_parallel(true)
		twm.tween_property($hud/HP/Face,"self_modulate",Color(1.0, 1.0, 1.0, 1.0),1).from(ss)
		twm.tween_property($hud/HP/Face,"scale",Vector2(0.65,0.65),0.5).from(Vector2(0.5,0.5))
		twm2.tween_property($hud/HP/Face,"scale",Vector2(0.5,0.5),0.5)
		twm.tween_property($hud/HP/Face,"rotation_degrees",rotation_degrees + randf_range(-35,35),0.5)
		twm2.tween_property($hud/HP/Face,"rotation_degrees",0,0.5)
	match hp:
		0:
			$hud/HP/Face.texture = load("res://Images/base_004.png")
			$DeathScreen.visible = true
			$DeathScreen/AnimationPlayer.play("Kill")
			get_tree().paused = true
			%Player.modulate = Color(18.892, 0.0, 0.0, 1.0)
			$hud/HP/HP1.visible = false
			$hud/HP/HP2.visible = false
			$hud/HP/HP3.visible = false
			$hud/HP/HP4.visible = false
			$hud/HP/HP5.visible = false
			shaking = 0
		1:
			$hud/HP/Face.texture = load("res://Images/base_003.png")
			$hud/HP/HP1.visible = true
			$hud/HP/HP2.visible = false
			$hud/HP/HP3.visible = false
			$hud/HP/HP4.visible = false
			$hud/HP/HP5.visible = false
			shaking = 6
			$Heartbeat.play()
			$Heartbeat.volume_db = 0
		2:
			$hud/HP/Face.texture = load("res://Images/base_002.png")
			$hud/HP/HP1.visible = true
			$hud/HP/HP2.visible = true
			$hud/HP/HP3.visible = false
			$hud/HP/HP4.visible = false
			$hud/HP/HP5.visible = false
			shaking = 2
			$Heartbeat.play()
			$Heartbeat.volume_db = -10
		3:
			$hud/HP/Face.texture = load("res://Images/base_001.png")
			$hud/HP/HP1.visible = true
			$hud/HP/HP2.visible = true
			$hud/HP/HP3.visible = true
			$hud/HP/HP4.visible = false
			$hud/HP/HP5.visible = false
			shaking = 1
			$Heartbeat.stream_paused = true
		4:
			$hud/HP/Face.texture = load("res://Images/base_000.png")
			$hud/HP/HP1.visible = true
			$hud/HP/HP2.visible = true
			$hud/HP/HP3.visible = true
			$hud/HP/HP4.visible = true
			$hud/HP/HP5.visible = false
			$Heartbeat.stream_paused = true
		5:
			
			$hud/HP/Face.texture = load("res://Images/base_005.png")
			$hud/HP/HP1.visible = true
			$hud/HP/HP2.visible = true
			$hud/HP/HP3.visible = true
			$hud/HP/HP4.visible = true
			$hud/HP/HP5.visible = true
			$Heartbeat.stream_paused = true
		67:
			$hud/HP/Face.texture = load("res://Images/base_006.png")

func _on_news_change_timeout() -> void:
	$hud/News/Splash.text = get_random_news()
