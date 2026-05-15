class_name DoodleDrawer
extends RefCounted

# ฟังก์ชันสุ่มขยับจุด Vertex เพื่อสร้างเส้นที่ดูเหมือนถูกวาดด้วยมือแบบสั่นๆ
static func wobble_polygon(points: PackedVector2Array, intensity: float = 2.0) -> PackedVector2Array:
	var result := PackedVector2Array()
	for pt in points:
		var offset := Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		result.append(pt + offset)
	return result

# [V.1.5] อัลกอริทึมวาดเส้นแรเงา (Hatching) เพื่อสร้างความสมจริงแบบงาน Sketch
static func generate_hatching_lines(polygon: PackedVector2Array, angle_degrees: float, spacing: float, wobble_intensity: float = 1.0) -> Array[PackedVector2Array]:
	var lines: Array[PackedVector2Array] = []
	if polygon.size() < 3: return lines

	# หาขอบเขต (Bounding Box) ของรูปทรง
	var min_p = polygon[0]
	var max_p = polygon[0]
	for p in polygon:
		min_p.x = min(min_p.x, p.x)
		min_p.y = min(min_p.y, p.y)
		max_p.x = max(max_p.x, p.x)
		max_p.y = max(max_p.y, p.y)

	var center = (min_p + max_p) / 2.0
	var radius = center.distance_to(min_p) * 1.5 # ขยายเผื่อการหมุนเส้น

	var direction = Vector2.RIGHT.rotated(deg_to_rad(angle_degrees))
	var normal = direction.rotated(PI/2.0)

	# สร้างเส้นขนานและหาจุดตัดเพื่อตัดเส้นให้อยู่แค่ในกรอบรูปทรง
	var start_offset = -radius
	while start_offset <= radius:
		var line_center = center + normal * start_offset
		var p1 = line_center - direction * radius
		var p2 = line_center + direction * radius

		# เพิ่มความยุกยิกให้ปลายเส้นแรเงา
		p1 += Vector2(randf_range(-wobble_intensity, wobble_intensity), randf_range(-wobble_intensity, wobble_intensity))
		p2 += Vector2(randf_range(-wobble_intensity, wobble_intensity), randf_range(-wobble_intensity, wobble_intensity))

		var polyline = PackedVector2Array([p1, p2])
		# ใช้ Geometry2D ของ Godot (C++ ระดับล่างสุด) เพื่อการประมวลผลที่ไวที่สุด
		var intersected = Geometry2D.intersect_polyline_with_polygon(polyline, polygon)
		for segment in intersected:
			lines.append(segment)

		start_offset += spacing

	return lines
