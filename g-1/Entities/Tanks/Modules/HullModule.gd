class_name HullModule
extends DoodleModule

var track_points_left: PackedVector2Array
var track_points_right: PackedVector2Array
var current_track_wobble_l: PackedVector2Array
var current_track_wobble_r: PackedVector2Array
var track_hatch_l: Array[PackedVector2Array] = []
var track_hatch_r: Array[PackedVector2Array] = []

func _ready() -> void:
	# ตั้งค่าให้แรเงาตัวถังเอียง 60 องศา
	hatching_angle = 60.0
	hatching_spacing = 5.0
	
	base_points = PackedVector2Array([
		Vector2(-45, -20), Vector2(45, -20),
		Vector2(55, -10), Vector2(55, 10),
		Vector2(45, 20), Vector2(-45, 20),
		Vector2(-50, 0) 
	])
	current_wobble = _DrawerScript.wobble_polygon(base_points, 1.5)
	
	track_points_left = PackedVector2Array([
		Vector2(-50, -28), Vector2(50, -28),
		Vector2(60, -20), Vector2(-60, -20)
	])
	track_points_right = PackedVector2Array([
		Vector2(-50, 28), Vector2(50, 28),
		Vector2(60, 20), Vector2(-60, 20)
	])
	
	_update_tracks_wobble()

func _process(delta: float) -> void:
	super._process(delta)
	if wobble_timer == 0.0: 
		_update_tracks_wobble()

func _update_tracks_wobble() -> void:
	current_track_wobble_l = _DrawerScript.wobble_polygon(track_points_left, 1.2)
	current_track_wobble_r = _DrawerScript.wobble_polygon(track_points_right, 1.2)
	
	# แรเงาสายพานให้ถี่และเข้มกว่าตัวถัง
	track_hatch_l = _DrawerScript.generate_hatching_lines(current_track_wobble_l, -45.0, 3.0, 0.5)
	track_hatch_r = _DrawerScript.generate_hatching_lines(current_track_wobble_r, -45.0, 3.0, 0.5)

func _draw() -> void:
	var pencil_color := Color(0.15, 0.15, 0.15)
	var dark_paper := Color(0.85, 0.85, 0.85, 0.9)
	var shadow_pencil := Color(0.2, 0.2, 0.2, 0.8)
	
	# 1. วาดสายพานซ้าย
	if current_track_wobble_l.size() > 0:
		draw_colored_polygon(current_track_wobble_l, dark_paper)
		for line in track_hatch_l:
			if line.size() == 2: draw_line(line[0], line[1], shadow_pencil, 1.0)
		var out_l = current_track_wobble_l.duplicate()
		out_l.append(out_l[0])
		draw_polyline(out_l, pencil_color, 1.5, true)
		
	# 2. วาดสายพานขวา
	if current_track_wobble_r.size() > 0:
		draw_colored_polygon(current_track_wobble_r, dark_paper)
		for line in track_hatch_r:
			if line.size() == 2: draw_line(line[0], line[1], shadow_pencil, 1.0)
		var out_r = current_track_wobble_r.duplicate()
		out_r.append(out_r[0])
		draw_polyline(out_r, pencil_color, 1.5, true)

	# 3. ลายเส้นรอยต่อสายพาน (เพิ่มความสมจริง)
	_draw_hatching_joint(Vector2(-45, -24), Vector2(45, -24))
	_draw_hatching_joint(Vector2(-45, 24), Vector2(45, 24))

	# 4. เรียกคลาสแม่ให้วาดตัวถังหลักทับ
	super._draw()
	
func _draw_hatching_joint(start: Vector2, end: Vector2) -> void:
	var steps := 18
	var step_vec := (end - start) / float(steps)
	for i in range(steps):
		var p1 = start + (step_vec * i) + Vector2(0, randf_range(-4, 4))
		var p2 = start + (step_vec * i) + Vector2(5, randf_range(-4, 4))
		draw_line(p1, p2, Color(0.2, 0.2, 0.2, 0.8), 1.5)
