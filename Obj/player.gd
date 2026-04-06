extends CharacterBody2D

const bullet = preload("res://Obj/bullet.tscn")
const SPEED = 600
const weapon = preload("res://Obj/weapon.tscn")

var HP: int = 5
var current_weapon = "rifle"
var ammo_size = 30
var ammo = 30
var ammo_in_stock = 90
var cooldown_weapon = 0.12
var reload_time = 1
var miss_chance = 15 ## В процентах

var reload: bool
var cooldown: float
var invinsible = false
var in_dialogue: bool = false
var dialogue:Array
var dialogue_icon_1: Texture = load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png")
var dialogue_icon_2: Texture = load("res://Images/Characters Faces/Character_FaceNPC4.1.2.png")
var dialogue_step: int = 0

func _ready() -> void:
	change_weapon("rifle")

func _physics_process(delta: float) -> void:
	$line.look_at(get_global_mouse_position())
	$line.scale.x = global_position.distance_to(get_global_mouse_position()) /255
	var direction := Input.get_vector("A", "D", "W","S")
	if direction == Vector2(0,0):
		$footstep/step_timer.start()
	velocity = direction * SPEED
	if reload:
		$Weapon.rotation_degrees += 30
	else:
		lerp_angle($Weapon.rotation_degrees, 0, 0.1)
	look_at(get_global_mouse_position())
	if cooldown > 0:
		cooldown -= delta
	if HP > 5:
		HP = 5
	
	if !reload:
		match current_weapon:
			"rifle":
				if Input.is_action_pressed("Attack") and ammo > 0 and cooldown <= 0:
					cooldown = cooldown_weapon
					ammo -= 1
					update()
					%Camera.apply_powers(10,10)
					var inst = bullet.instantiate()
					var miss = randi_range(0,100)
					if miss <= miss_chance:
						inst.dodge = true
					%Bullets.add_child(inst)
					inst.global_position = $Weapon/Marker2D.global_position
					inst.rotation = rotation
					inst.set_meta("dmg", 30)
					if ammo == 0:
						$Reload_time.start()
						reload = true
						$Weapon/Reload.play()
					$Weapon/Shoot.stream = load("res://Audio/FX/Ak-69-shots-01.mp3")
					$Weapon/Shoot.pitch_scale = 0.9
					$Weapon/Shoot.play()
					change_dialogue(null, load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"),load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"))
			"melee":
				if Input.is_action_just_pressed("Attack") and ammo > 0 and cooldown <= 0:
					cooldown = cooldown_weapon
					ammo -= 1
					update()
					%Camera.apply_powers(25,10)
					$melee/Sprite.visible = true
					$melee/Area/Collision.disabled = false
					await get_tree().create_timer(0.1).timeout
					$melee/Sprite.visible = false
					$melee/Area/Collision.disabled = true
					change_dialogue(null, load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"),load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"))
			"superhots":
				if Input.is_action_just_pressed("Attack") and ammo > 0 and cooldown <= 0:
					cooldown = cooldown_weapon
					ammo -= 1
					update()
					%Camera.apply_powers(30,15)
					for i in 7:
						await get_tree().process_frame
						var inst = bullet.instantiate()
						var miss = randi_range(0,100)
						if miss <= miss_chance:
							inst.dodge = true
						%Bullets.add_child(inst)
						inst.global_position = $Weapon/Marker2D.global_position
						inst.rotation_degrees = rotation_degrees - 17.5 + (i * 5) + randf_range(-0.5,0.5)
						inst.tag = 1
					if ammo == 0:
						$Reload_time.start()
						$Weapon/Reload.play()
						reload = true
					$Weapon/Shoot.stream = load("res://Audio/FX/shotgun-fire.wav")
					$Weapon/Shoot.pitch_scale = 1
					$Weapon/Shoot.play()
					change_dialogue(null, load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"),load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"))
	if Input.is_action_just_pressed("Reload"):
		$Reload_time.start()
		reload = true
		$Weapon/Reload.play()
	
	if Input.is_action_pressed("Drop") and current_weapon != "melee":
		$Weapon/Drop.play()
		%Camera.apply_powers(15,5)
		var inst = weapon.instantiate()
		inst.type = current_weapon
		%Bullets.add_child(inst)
		inst.global_position = global_position
		inst.rotation = rotation
		inst.move()
		change_weapon("melee")
	
	if Input.is_action_just_pressed("Interact"):
		if in_dialogue:
			if $"../Dialogue".visible == false:
				$"../Dialogue".visible = true
				$"..".dialogue(true)
				$"../Dialogue/1/Label".text = dialogue[dialogue_step]
			else:
				dialogue_step += 1
				if dialogue_step <= dialogue.size() -1:
					$"../Dialogue/1/Label".text = dialogue[dialogue_step]
				else: 
					change_dialogue(null, load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"),load("res://Images/Characters Faces/Character_FaceNPC4.1.1.png"))
	move_and_slide()

func update():
	$"../hud/ammo".text = str(ammo)
	$"../hud/ammo_in_stock".text = str(ammo_in_stock)

func _on_reload() -> void:
	$Weapon/Reload_end.play()
	reload = false
	var add_size = ammo_size - ammo
	if ammo_in_stock > ammo_size:
		ammo_in_stock -= add_size
		ammo += add_size
	else:
		ammo += ammo_in_stock
		ammo_in_stock = 0
	update()
	$Weapon.rotation_degrees = 0
	reload = false

func add_weapon(type: String, node: Node):
	if current_weapon == "melee":
		change_weapon(type)
		node.pick_up()
		print("pick_up: ", type)

func change_weapon(type: String):
	match type:
		"melee":
			$Weapon/sprite.visible = false
			$"../hud/Weap_name".text = "Your arms\n(are getting tired)"
			ammo_size = 67
			ammo = 67
			ammo_in_stock = 0
			cooldown_weapon = 0.5
			miss_chance = 0
			$Reload_time.wait_time = 4
		"rifle":
			$Weapon/sprite.visible = true
			$Weapon/sprite.texture = load("res://Images/GUN24-export.png")
			$Weapon/sprite.scale.y = 2
			$"../hud/Weap_name".text = "AK-69"
			ammo_size = 20
			ammo = 20
			ammo_in_stock = 60
			cooldown_weapon = 0.15
			miss_chance = 10
			$Reload_time.wait_time = 1.2
		"superhots":
			$Weapon/sprite.visible = true
			$Weapon/sprite.texture = load("res://Images/ShotGun_Up.png")
			$Weapon/sprite.scale.y = -2
			$"../hud/Weap_name".text = "SUPERHOTS"
			ammo_size = 3
			ammo = 3
			ammo_in_stock = 3
			cooldown_weapon = 1.15
			miss_chance = 30
			$Reload_time.wait_time = 1.8
	current_weapon = type
	update()

func change_dialogue(given_dialogue, icon_1, icon_2):
	dialogue_step = 0
	dialogue_icon_1 = icon_1
	dialogue_icon_2 = icon_2
	if given_dialogue == null:
		in_dialogue = false
		dialogue = ["BUUUUUUUUUUUG!!!"]
		$"../Dialogue".visible = false
		$"..".dialogue(false)
		return
	in_dialogue = true
	dialogue = given_dialogue

func _on_damage_check_area_entered(area: Area2D) -> void:
	if area.has_meta("bulletenemy") and !invinsible:
		HP -= 1
		$"..".change_face(HP, false)
		$"../hud/HP/HP".text = "HP: " + str(HP) + "/5"
		%Camera.apply_powers(30,10)
		invinsible = true
		await get_tree().create_timer(0.3).timeout
		invinsible = false

func _on_step_timer_timeout() -> void:
	$footstep.pitch_scale = randf_range(0.7,1.1)
	$footstep.play()
