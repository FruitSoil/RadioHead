extends Camera2D

@onready var target: Node2D = %Player
var shake_power = 0
var shake_dying = 0


func _physics_process(delta: float) -> void:
	if shake_power > 0:
		offset.x += randi_range(-1,1) * shake_power
		offset.y += randi_range(-1,1) * shake_power
	else:
		shake_power = 0
	offset.x = lerpf(offset.x, 0, 0.1)
	offset.y = lerpf(offset.y, 0, 0.1)
	shake_power -= shake_dying
	
	if Input.is_action_pressed("aim"):
		var mid_point = target.global_position.lerp(get_global_mouse_position(), 0.45)
		global_position = lerp(global_position, mid_point, 0.4)
	else:
		global_position = lerp(global_position, target.global_position, 0.8)
	
	if Input.is_action_just_pressed("aim"):
		var tws = create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_parallel(true)
		$"../Cursor".change_sprite(2)
		tws.tween_property($"../Cursor","scale", Vector2(0.6,0.6), 0.6)
		tws.tween_property($"../Cursor","modulate", Color("ffffff8a"), 0.6)
	
	if Input.is_action_just_released("aim"):
		var tws = create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_parallel(true)
		$"../Cursor".change_sprite(1)
		tws.tween_property($"../Cursor","scale", Vector2(1.373,1.373), 0.6)
		tws.tween_property($"../Cursor","modulate", Color("00ff00"), 0.6)

func apply_powers(power: int, speed: int):
	shake_power += power
	shake_dying = speed * 0.5
