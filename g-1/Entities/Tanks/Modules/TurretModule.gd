class_name TurretModule
extends DoodleModule

var hatch_points: PackedVector2Array
var antenna_points: PackedVector2Array
var current_hatch_wobble: PackedVector2Array
var current_antenna_wobble: PackedVector2Array
var hatch_hatching: Array[PackedVector2Array] = []

var rivet_positions: Array[Vector2] = [
	Vector2(-20, -14), Vector2(5, -14), Vector2(25, -6),
	Vector2(-20, 14), Vector2(5, 14), Vector2(25, 6)
]

func _ready() -> void:
	hatching_angle = 30.0 # แรเงาตัดกันกับ Hull สร้างมิติ
	hatching_spacing = 4.0
	
	base_points = PackedVector2Array([
		Vector2(-25, -18), Vector2(10, -18),
		Vector2(30, -8), Vector2(30, 8),
		Vector2(10, 18), Vector2(-25, 18),
		Vector2(-30, 0)
	])
	current_wobble = _DrawerScript.wobble_polygon(base_points, 1.0)
	
	hatch_points = PackedVector2Array()
	for i in range(12):
		var angle = i * (PI * 2.0 / 12.0)
		hatch_points.append(Vector2(-5, 0) + Vector2(cos(angle), sin(angle)) * 8)
		
	antenna_points = PackedVector2Array([
		Vector2(-20, -15), Vector2(-40, -28)
	])
	
	_update_details_wobble()

func _process(delta: float) -> void:
	super._process(delta)
	if wobble_timer == 0.0:
		_update_details_wobble()

func _update_details_wobble() -> void:
	current_hatch_wobble = _DrawerScript.wobble_polygon(hatch_points, 0.8)
	current_antenna_wobble = _DrawerScript.wobble_polygon(antenna_points, 1.5)
	hatch_hatching = _DrawerScript.generate_hatching_lines(current_hatch_wobble, -60.0, 2.5, 0.3)

func _draw() -> void:
	super._draw()
	
	var pencil_color := Color(0.15, 0.15, 0.15)
	var shadow_pencil := Color(0.2, 0.2, 0.2, 0.7)
	
	# วาดฝาปิดพร้อมแรเงาลึก
	if current_hatch_wobble.size() > 0:
		for line in hatch_hatching:
			if line.size() == 2: draw_line(line[0], line[1], shadow_pencil, 1.0)
		var hatch_outline = current_hatch_wobble.duplicate()
		hatch_outline.append(current_hatch_wobble[0])
		draw_polyline(hatch_outline, pencil_color, 1.5, true)
		
	# วาดจุดหมุด (Rivets) ด้วยดินสอเข้มๆ
	for pos in rivet_positions:
		var wobble_pos = pos + Vector2(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5))
		draw_circle(wobble_pos, 1.2, pencil_color)
		
	# วาดเสาอากาศ
	if current_antenna_wobble.size() > 0:
		draw_polyline(current_antenna_wobble, pencil_color, 1.0, false)
