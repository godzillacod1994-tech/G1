extends Node

# Dictionary สำหรับเก็บ Array ของ Node ที่ถูก Deactivate แล้ว
var _pools: Dictionary = {}

# ฟังก์ชันดึง Object ออกมาใช้งาน (หรือสร้างใหม่ถ้า Pool ว่าง)
func spawn(script: Script, spawn_pos: Vector2, spawn_rot: float) -> Node2D:
	if not _pools.has(script):
		_pools[script] = []
	
	var node: Node2D
	if _pools[script].size() > 0:
		node = _pools[script].pop_back()
		node.process_mode = Node.PROCESS_MODE_INHERIT
		node.visible = true
	else:
		node = script.new()
		add_child(node) # นำไปเกาะไว้กับ Autoload Root
		
	node.global_position = spawn_pos
	node.global_rotation = spawn_rot
	
	# รีเซ็ตค่าต่างๆ เช่น อายุขัยกระสุน
	if node.has_method("reset"):
		node.reset()
		
	return node

# ฟังก์ชันส่ง Object กลับเข้า Pool แทนการลบทิ้ง
func despawn(node: Node2D) -> void:
	var script: Script = node.get_script()
	if not _pools.has(script):
		_pools[script] = []
		
	node.process_mode = Node.PROCESS_MODE_DISABLED
	node.visible = false
	_pools[script].append(node)
