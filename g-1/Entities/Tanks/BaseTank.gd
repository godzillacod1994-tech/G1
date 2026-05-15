class_name BaseTank
extends CharacterBody2D

var hull_points: PackedVector2Array
var turret_points: PackedVector2Array
var gun_points: PackedVector2Array

var current_hull_wobble: PackedVector2Array
var current_turret_wobble: PackedVector2Array
var current_gun_wobble: PackedVector2Array

var turret_rotation: float = 0.0
var wobble_timer: float = 0.0
@export var wobble_interval: float = 0.1 # ความเร็วในการสั่นของลายเส้น (0.1 วินาที/เฟรม)

func _ready() -> void:
	_setup_doodle_shapes()
	_generate_wobbles()

# กำหนดรูปร่างของรถถัง (อ้างอิงโครงสร้างสัดส่วนจากภาพ Top-Down)
func _setup_doodle_shapes() -> void:
	# ตัวถังหลัก
	hull_points = PackedVector2Array([
		Vector2(-40, -25), Vector2(40, -25),
		Vector2(50, -15), Vector2(50, 15),
		Vector2(40, 25), Vector2(-40, 25)
	])
	# ป้อมปืน
	turret_points = PackedVector2Array([
		Vector2(-20, -15), Vector2(15, -15),
		Vector2(25, 0), Vector2(15, 15),
		Vector2(-20, 15)
	])
	# กระบอกปืน
	gun_points = PackedVector2Array([
		Vector2(15, -3), Vector2(70, -2),
		Vector2(70, 2), Vector2(15, 3)
	])

# คำนวณลายเส้นใหม่
func _generate_wobbles() -> void:
	current_hull_wobble = DoodleDrawer.wobble_polygon(hull_points, 1.5)
	current_turret_wobble = DoodleDrawer.wobble_polygon(turret_points, 1.0)
	current_gun_wobble = DoodleDrawer.wobble_polygon(gun_points, 0.8)

func _process(delta: float) -> void:
	wobble_timer += delta
	if wobble_timer >= wobble_interval:
		wobble_timer = 0.0
		_generate_wobbles()
		queue_redraw() # สั่งให้ระบบเรียกฟังก์ชัน _draw() ใหม่

func _draw() -> void:
	var paper_color := Color(0.95, 0.95, 0.95)
	var pencil_color := Color(0.1, 0.1, 0.1)
	var pencil_thickness := 2.0
	
	# 1. วาดตัวถังรถ (Hull)
	draw_colored_polygon(current_hull_wobble, paper_color) # ลงสีพื้นกระดาษทับเส้นตาราง
	var hull_outline := current_hull_wobble.duplicate()
	hull_outline.append(current_hull_wobble[0]) # ปิดลูปเส้นขอบ
	draw_polyline(hull_outline, pencil_color, pencil_thickness, true)

	# 2. หมุนพิกัดเพื่อวาดป้อมปืน (Turret)
	draw_set_transform(Vector2.ZERO, turret_rotation, Vector2.ONE)

	# วาดกระบอกปืน
	draw_colored_polygon(current_gun_wobble, paper_color)
	var gun_outline := current_gun_wobble.duplicate()
	gun_outline.append(current_gun_wobble[0])
	draw_polyline(gun_outline, pencil_color, pencil_thickness, true)

	# วาดฐานป้อมปืน
	draw_colored_polygon(current_turret_wobble, paper_color)
	var turret_outline := current_turret_wobble.duplicate()
	turret_outline.append(current_turret_wobble[0])
	draw_polyline(turret_outline, pencil_color, pencil_thickness, true)

	# รีเซ็ตพิกัดกลับสู่ปกติ
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
