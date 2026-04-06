extends npc
class_name friend

@export var Dialogue: Array = ["1LOSIENTE!!!", "2WUILSON LOSIENTE!!!"]
@export var speed: float = 200.0

@onready var agent: NavigationAgent2D = $Agent
var icon: Texture 
var icon2: Texture

var is_scared: bool = false
var player: Node2D = null

func _ready() -> void:
	super._ready()
	match visual_type:
		types.Friend_skuf:
			icon = load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png")
			icon2 = load("res://Images/Characters Faces/Character_FaceNPC4.1.2.png")
		types.Friend_yakuza:
			icon = load("res://Images/Characters Faces/Character_FaceNPC5.1.1.png")
			icon2 = load("res://Images/Characters Faces/Character_FaceNPC5.1.2.png")

func _physics_process(delta: float) -> void:
	$UI.rotation = -rotation 
	
	if is_scared:
		run_away(delta)
	elif player:
		var target_rotation = (player.global_position - global_position).angle()
		rotation = lerp_angle(rotation, target_rotation, 0.1)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, speed * delta)

func run_away(delta: float):
	# Теперь мы просто идем к уже установленной цели
	if not agent.is_navigation_finished():
		var next_path_pos = agent.get_next_path_position()
		var direction = global_position.direction_to(next_path_pos)
		
		velocity = direction * speed
		rotation = lerp_angle(rotation, velocity.angle(), 0.1)
		move_and_slide()
	else:
		# Если дошел до точки раньше 4 секунд — просто стоим
		velocity = Vector2.ZERO

func _on_area_area_entered(area: Area2D) -> void:
	super._on_area_area_entered(area)
	
	if area.has_meta("Bullet") or area.has_meta("melee") or area.has_meta("bulletenemy"):
		if is_scared: 
			return
		
		# Находим игрока, чтобы знать от кого бежать
		if not player:
			player = get_tree().get_first_node_in_group("player")
		
		if player:
			is_scared = true
			$UI.visible = false
			additional()
			
			# СТРОИМ ПУТЬ ОДИН РАЗ ЗДЕСЬ
			var dir_away = (global_position - player.global_position).normalized()
			var target_pos = global_position + dir_away * 600 # Увеличил дистанцию
			agent.target_position = target_pos
			
			# Запускаем таймер успокоения
			get_tree().create_timer(4.0).timeout.connect(stop_scaring)

func stop_scaring():
	is_scared = false
	velocity = Vector2.ZERO
	$Dialogue/Collision.set_deferred("disabled", false)

func _on_dialogue_body_entered(body: Node2D) -> void:
	if body.has_meta("player"):
		player = body
		if not is_scared:
			$UI.visible = true
			if body.has_method("change_dialogue"):
				body.change_dialogue(Dialogue, icon, icon2)

func _on_dialogue_body_exited(body: Node2D) -> void:
	if body.has_meta("player"):
		if not is_scared:
			$UI.visible = false
			if body.has_method("change_dialogue"):
				body.change_dialogue(null, load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"),load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"))
			player = null

func additional():
	$UI/ColorRect.visible = false
	$Dialogue/Collision.set_deferred("disabled", true)

func disabled():
	$Dialogue/Collision.disabled = true
