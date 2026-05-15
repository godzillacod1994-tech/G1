class_name BaseBullet
extends Area2D

const _DrawerScript := preload("res://Visuals/DoodleDrawer.gd")

var speed: float = 800.0
var max_lifetime: float = 1.5
var current_life: float = 0.0

var base_points: PackedVector2Array
var current_wobble: PackedVector2Array
var current_hatching: Array[PackedVector2Array] = []
var wobble_timer: float = 0.0
@export var wobble_interval: float = 0.08

var trail_lines: Array = []

func _init() -> void:
	top_level = true
	base_points = PackedVector2Array([
		Vector2(-10, -4), Vector2(5, -4),
		Vector2(15, 0),
		Vector2(5, 4), Vector2(-10, 4)
	])
	current_wobble = _DrawerScript.wobble_polygon(base_points, 1.0)
	_generate_trail()

func reset() -> void:
	current_life = 0.0
	_generate_trail()
	
func _generate_trail() -> void:
	trail_lines.clear()
	for i in range(6):
		var length = randf_range(15.0, 35.0)
		var offset_y = randf_range(-4.0, 4.0)
		var start_x = randf_range(-10.0, -15.0)
		trail_lines.append({
			"start": Vector2(start_x, offset_y),
			"end": Vector2(start_x - length, offset_y + randf_range(-3, 3))
		})

func _process(delta: float) -> void:
	position += transform.x * speed * delta
	
	current_life += delta
	if current_life >= max_lifetime:
		_despawn()
		
	wobble_timer += delta
	if wobble_timer >= wobble_interval:
		wobble_timer = 0.0
		current_wobble = _DrawerScript.wobble_polygon(base_points, 1.0)
		# แรเงาหัวกระสุนให้ดูมีน้ำหนัก (ความถี่แคบ)
		current_hatching = _DrawerScript.generate_hatching_lines(current_wobble, 120.0, 2.0, 0.2)
		_generate_trail()
		queue_redraw()

func _draw() -> void:
	if current_wobble.size() < 3: return
		
	var fill_color := Color(0.95, 0.95, 0.95, 0.9)
	var pencil_color := Color(0.15, 0.15, 0.15)
	var shadow_color := Color(0.2, 0.2, 0.2, 0.8)
	
	draw_colored_polygon(current_wobble, fill_color)
	
	for line in current_hatching:
		if line.size() == 2: draw_line(line[0], line[1], shadow_color, 1.0)
		
	var outline := current_wobble.duplicate()
	outline.append(current_wobble[0])
	draw_polyline(outline, pencil_color, 1.5, true)
	
	# วาดเส้นควันพุ่ง (Trail) ด้วยอารมณ์การฝนดินสอ
	for line in trail_lines:
		var p1 = line["start"] + Vector2(randf_range(-1, 1), randf_range(-1, 1))
		var p2 = line["end"] + Vector2(randf_range(-2, 2), randf_range(-2, 2))
		draw_line(p1, p2, shadow_color, 1.5)

func _despawn() -> void:
	var pool = get_node_or_null("/root/PoolManager")
	if pool != null and pool.has_method("despawn"):
		pool.despawn(self)
	else:
		queue_free()
