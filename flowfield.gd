extends Node3D

var costfield: Array[int]
var integrationfield: Array[int]
var flowfield: Array[int]

# needs to be given from raycast on object
var goal: Vector3 

const SQUARE_SIZE = 10

func _enter_tree() -> void:
	print("HELLO WORLD")
	make_grid(10)

func draw_line_3d(pos1: Vector3, pos2: Vector3, color = Color.WHITE_SMOKE, persist_ms = 0):
	var mesh_instance := MeshInstance3D.new()
	var immediate_mesh := ImmediateMesh.new()
	var material := ORMMaterial3D.new()

	mesh_instance.mesh = immediate_mesh
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	immediate_mesh.surface_begin(Mesh.PRIMITIVE_LINES, material)
	immediate_mesh.surface_add_vertex(pos1)
	immediate_mesh.surface_add_vertex(pos2)
	immediate_mesh.surface_end()

	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color

	return await final_cleanup(mesh_instance, persist_ms)
	
func place_cost() -> Vector3:
	var mouse_pos = get_viewport().get_mouse_position()
	var direction = get_viewport().get_camera_3d().project_ray_normal(mouse_pos)
	var cam_pos = get_viewport().get_camera_3d().global_position
	var t = -cam_pos.y / direction.y;
	return Vector3(cam_pos.x + t * direction.x, 0, cam_pos.z + t * direction.z)

func make_cell(_position: Vector3, duration: float, size: float):
	_position = _position.snapped(Vector3(SQUARE_SIZE, SQUARE_SIZE, SQUARE_SIZE))
	var a = _position + Vector3.FORWARD / 2 * size + Vector3.LEFT / 2 * size
	var b = _position + Vector3.BACK / 2  * size + Vector3.LEFT / 2  * size
	var c = _position + Vector3.BACK / 2  * size + Vector3.RIGHT / 2  * size
	var d = _position + Vector3.FORWARD / 2  * size + Vector3.RIGHT / 2  * size
	draw_line_3d(a, b)
	draw_line_3d(b, c)
	draw_line_3d(c, d)
	draw_line_3d(d, a)

func make_cell_instant(_position: Vector3, size: float):
	var a = _position + Vector3.FORWARD / 2 * size + Vector3.LEFT / 2 * size
	var b = _position + Vector3.BACK / 2  * size + Vector3.LEFT / 2  * size
	var c = _position + Vector3.BACK / 2  * size + Vector3.RIGHT / 2  * size
	var d = _position + Vector3.FORWARD / 2  * size + Vector3.RIGHT / 2  * size
	draw_line_3d(a, b)
	draw_line_3d(b, c)
	draw_line_3d(c, d)
	draw_line_3d(d, a)

func make_grid(grid_size):
	var amount = grid_size * grid_size
	var start_pos = Vector3.BACK * SQUARE_SIZE * grid_size / 2 + Vector3.RIGHT * SQUARE_SIZE * grid_size / 2
	for i in range(amount):
		make_cell_instant(start_pos, SQUARE_SIZE)
		if (i + 1) % grid_size == 0:
			start_pos += Vector3.FORWARD * SQUARE_SIZE
			start_pos += Vector3.RIGHT * SQUARE_SIZE * grid_size
		start_pos += Vector3.LEFT * SQUARE_SIZE

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton: 
		var place = place_cost()
		make_cell(place, 1, SQUARE_SIZE)
func final_cleanup(mesh_instance: MeshInstance3D, persist_ms: float):
	get_tree().get_root().add_child(mesh_instance)
	if persist_ms == 1:
		await get_tree().physics_frame
		mesh_instance.queue_free()
	elif persist_ms > 0:
		await get_tree().create_timer(persist_ms).timeout
		mesh_instance.queue_free()
	else:
		return mesh_instance
