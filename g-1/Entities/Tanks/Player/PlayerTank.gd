class_name PlayerTank
extends CharacterBody2D

@export var speed: float = 200.0
@export var rotation_speed: float = 3.5

const _HullScript := preload("res://Entities/Tanks/Modules/HullModule.gd")
const _TurretScript := preload("res://Entities/Tanks/Modules/TurretModule.gd")
const _GunScript := preload("res://Entities/Tanks/Modules/GunModule.gd")

var hull: Node2D
var turret: Node2D
var gun: Node2D

func _ready() -> void:
	_setup_input_map()
	_assemble_tank()

func _assemble_tank() -> void:
	hull = _HullScript.new()
	add_child(hull)
	
	turret = _TurretScript.new()
	add_child(turret)
	
	gun = _GunScript.new()
	turret.add_child(gun)

func _setup_input_map() -> void:
	var actions = {
		"move_up": KEY_W,
		"move_down": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D
	}
	for action in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var event = InputEventKey.new()
			event.physical_keycode = actions[action]
			InputMap.action_add_event(action, event)
			
	# [V.1.3] เพิ่มระบบผูกปุ่มคลิกซ้ายสำหรับการยิง
	if not InputMap.has_action("shoot"):
		InputMap.add_action("shoot")
		var mouse_event = InputEventMouseButton.new()
		mouse_event.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("shoot", mouse_event)

func _physics_process(delta: float) -> void:
	var turn_input := Input.get_axis("ui_left", "ui_right")
	if turn_input == 0:
		turn_input = Input.get_axis("move_left", "move_right")
		
	var move_input := Input.get_axis("ui_down", "ui_up")
	if move_input == 0:
		move_input = Input.get_axis("move_down", "move_up")

	rotation += turn_input * rotation_speed * delta
	var direction := Vector2.RIGHT.rotated(rotation)
	velocity = direction * move_input * speed
	
	move_and_slide()

	if turret != null:
		var mouse_pos := get_global_mouse_position()
		var target_turret_rotation := (mouse_pos - global_position).angle() - rotation
		turret.rotation = lerp_angle(turret.rotation, target_turret_rotation, 15.0 * delta)
		
	# [V.1.3] รับคำสั่งยิงและส่งต่อให้ GunModule ทำงาน
	if Input.is_action_pressed("shoot") and gun != null:
		if gun.has_method("shoot"):
			gun.shoot()
