class_name GunModule
extends DoodleModule

@export var muzzle_position: Vector2 = Vector2(85, 0)
@export var fire_rate: float = 0.25 

var _cooldown_timer: float = 0.0
var _is_flashing: bool = false
var _flash_timer: float = 0.0

const _BulletScript := preload("res://Entities/Weapons/Bullets/BaseBullet.gd")

func _ready() -> void:
	hatching_angle = 90.0 # แรเงาแนวตั้งสำหรับกระบอกปืนทรงกระบอก
	hatching_spacing = 3.5
	
	base_points = PackedVector2Array([
		Vector2(10, -5), Vector2(30, -3), 
		Vector2(75, -2), 
		Vector2(75, -6), Vector2(82, -6), Vector2(82, -2), 
		Vector2(85, -2), Vector2(85, 2), 
		Vector2(82, 2), Vector2(82, 6), Vector2(75, 6), 
		Vector2(75, 2), 
		Vector2(30, 3), Vector2(10, 5) 
	])
	current_wobble = _DrawerScript.wobble_polygon(base_points, 0.8)

func _process(delta: float) -> void:
	super._process(delta)
	
	if _cooldown_timer > 0.0:
		_cooldown_timer -= delta
		
	if _is_flashing:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			_is_flashing = false
			queue_redraw()

func shoot() -> void:
	if _cooldown_timer <= 0.0:
		_cooldown_timer = fire_rate
		_is_flashing = true
		_flash_timer = 0.05
		queue_redraw()
		
		var spawn_pos := global_position + muzzle_position.rotated(global_rotation)
		var spawn_rot := global_rotation
		var pool = get_node_or_null("/root/PoolManager")
		if pool != null and pool.has_method("spawn"):
			pool.spawn(_BulletScript, spawn_pos, spawn_rot)

func _draw() -> void:
	super._draw()
	
	if _is_flashing:
		var flash_color := Color(1.0, 0.8, 0.2, 0.8)
		var flash_points := PackedVector2Array([
			muzzle_position + Vector2(0, -8),
			muzzle_position + Vector2(22, -15),
			muzzle_position + Vector2(35, 0),
			muzzle_position + Vector2(22, 15),
			muzzle_position + Vector2(0, 8)
		])
		var wobble_flash = _DrawerScript.wobble_polygon(flash_points, 3.0)
		draw_colored_polygon(wobble_flash, flash_color)
		
		var flash_outline := wobble_flash.duplicate()
		flash_outline.append(wobble_flash[0])
		
		# วาดเส้นแฉกดินสอกระจายแสง
		for i in range(1, flash_outline.size() - 1):
			draw_line(muzzle_position, flash_outline[i], Color(0.9, 0.5, 0.1, 0.8), 1.5)
		draw_polyline(flash_outline, Color(0.15, 0.15, 0.15), 1.5, true)
