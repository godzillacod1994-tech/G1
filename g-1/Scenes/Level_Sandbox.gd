class_name LevelSandbox
extends Node2D

var grid_size: int = 60 # ปรับขนาดตารางให้ดูพอดีสายตาขึ้น
var map_width: int = 2500
var map_height: int = 2500

func _ready() -> void:
	# --- [Optimization] ล็อคเฟรมเรตที่ 60 FPS ---
	Engine.max_fps = 60
	
	# ตั้งค่าสีพื้นหลังกระดาษ
	RenderingServer.set_default_clear_color(Color(0.98, 0.97, 0.92))

	# สร้างตัวละครผู้เล่น
	var player := PlayerTank.new()
	player.position = Vector2(map_width / 2.0, map_height / 2.0)
	player.name = "Player"
	add_child(player)

	# สร้างกล้อง
	var camera := Camera2D.new()
	camera.zoom = Vector2(1.2, 1.2) # ซูมออกมานิดหน่อยเพื่อให้เห็นฉากกว้างขึ้น
	camera.position_smoothing_enabled = true # ทำให้กล้องเคลื่อนที่นุ่มนวล
	player.add_child(camera)
	
	queue_redraw()

func _draw() -> void:
	# วาดลายตารางสมุดกราฟ
	var grid_color := Color(0.1, 0.5, 0.8, 0.15) # สีฟ้าจางๆ แบบสมุดคณิตศาสตร์
	var line_thickness := 1.0

	for x in range(0, map_width + 1, grid_size):
		draw_line(Vector2(x, 0), Vector2(x, map_height), grid_color, line_thickness)
		
	for y in range(0, map_height + 1, grid_size):
		draw_line(Vector2(0, y), Vector2(map_width, y), grid_color, line_thickness)
