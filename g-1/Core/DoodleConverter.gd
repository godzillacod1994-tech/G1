class_name DoodleConverter
extends RefCounted

# ฟังก์ชันอ่านค่า Pixel จาก Texture2D และหาขอบเขตภาพ (Bounding Box)
# แล้วแปลงเป็นรูปทรง Polygon สำหรับวาดสไตล์ Doodle 100% Code
static func texture_to_doodle_points(texture: Texture2D) -> PackedVector2Array:
	var points := PackedVector2Array()
	if not texture: return points
	
	var image := texture.get_image()
	if not image: return points
	
	var width := image.get_width()
	var height := image.get_height()
	
	# สแกนหาขอบเขตภาพส่วนที่ไม่โปร่งใส (Alpha > 0.1)
	var min_x := width
	var max_x := 0
	var min_y := height
	var max_y := 0
	
	for y in range(height):
		for x in range(width):
			if image.get_pixel(x, y).a > 0.1:
				if x < min_x: min_x = x
				if x > max_x: max_x = x
				if y < min_y: min_y = y
				if y > max_y: max_y = y
				
	# หากภาพว่างเปล่า
	if max_x < min_x or max_y < min_y:
		return points
		
	# คำนวณจุดกึ่งกลางเพื่อจัด Center
	var w := max_x - min_x
	var h := max_y - min_y
	var center := Vector2(min_x + w/2.0, min_y + h/2.0)
	
	# สร้างจุดอ้างอิงเป็นสี่เหลี่ยมรอบๆ ขอบเขตภาพนั้น (สามารถพัฒนาเป็นอัลกอริทึม Marching Squares เพื่อหาขอบโค้งในอนาคตได้)
	points.append(Vector2(min_x, min_y) - center)
	points.append(Vector2(max_x, min_y) - center)
	points.append(Vector2(max_x, max_y) - center)
	points.append(Vector2(min_x, max_y) - center)
	
	return points
