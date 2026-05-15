class_name DoodleModule
extends Node2D

var base_points: PackedVector2Array
var current_wobble: PackedVector2Array
var current_hatching: Array[PackedVector2Array] = []

var wobble_timer: float = 0.0
@export var wobble_interval: float = 0.1 

# ตั้งค่าสำหรับระบบแรเงา (Hatching Settings)
var use_hatching: bool = true
var hatching_angle: float = 45.0
var hatching_spacing: float = 4.0

const _DrawerScript := preload("res://Visuals/DoodleDrawer.gd")

func _process(delta: float) -> void:
	wobble_timer += delta
	if wobble_timer >= wobble_interval:
		wobble_timer = 0.0
		if base_points.size() > 0:
			current_wobble = _DrawerScript.wobble_polygon(base_points, 1.0)
			# ประมวลผลเส้นแรเงาใหม่ตามรูปทรงที่ขยับ
			if use_hatching:
				current_hatching = _DrawerScript.generate_hatching_lines(current_wobble, hatching_angle, hatching_spacing, 0.5)
			queue_redraw()

func _draw() -> void:
	if current_wobble.size() < 3:
		return
		
	# ปรับสีให้โปร่งแสงเล็กน้อยเพื่อให้กลืนกับตารางพื้นหลัง
	var paper_color := Color(0.95, 0.95, 0.95, 0.85)
	var pencil_color := Color(0.15, 0.15, 0.15)
	var shadow_pencil := Color(0.2, 0.2, 0.2, 0.7)
	
	draw_colored_polygon(current_wobble, paper_color)

	# วาดเส้นแรเงาเงาด้านใน
	if use_hatching:
		for line in current_hatching:
			if line.size() == 2:
				draw_line(line[0], line[1], shadow_pencil, 1.0)
	
	var outline := current_wobble.duplicate()
	outline.append(current_wobble[0]) 
	draw_polyline(outline, pencil_color, 2.0, true)
