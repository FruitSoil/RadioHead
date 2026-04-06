extends RigidBody2D

enum types {PIZZA,PIG}
@export var type = types.PIZZA
var HP_add = 1
var amerikosia_add = -10

func _ready() -> void:
	match type:
		types.PIZZA:
			HP_add = 1
			amerikosia_add = 0
			$Sprite.texture = load("res://Images/Eatable/Pizza.png")
		types.PIG:
			HP_add = 2
			amerikosia_add = -10
			$Sprite.texture = load("res://Images/Eatable/Pig.png")

func _on_audio_finished() -> void:
	queue_free()

func _on_area_body_entered(body: Node2D) -> void:
	if body.has_meta("player"):
		body.HP += HP_add
		$"../..".change_face(body.HP, true)
		$Audio.play()
		$CPUParticles2D.emitting = true
		$Sprite.visible = false
		$Area/CollisionShape2D.visible = false
