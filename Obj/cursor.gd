extends Node2D

func _ready() -> void:
	change_sprite(1)

func _physics_process(delta: float) -> void:
	global_position = get_global_mouse_position()
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	

func change_sprite(value:int):
	match value:
		1:
			$Sprite.texture = load("res://Images/asDASKopDKPASDPASIJDI)ADIOPASd.png")
			$Sprite.scale = Vector2(4,4)
			$Sprite.position = Vector2(0,0)
		2:
			$Sprite.texture = load("res://Images/Лупа.png")
			$Sprite.scale = Vector2(0.6,0.6)
			$Sprite.position = Vector2(-100.0,49.0)
