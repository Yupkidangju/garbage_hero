extends RefCounted
## 비음수 높이의 최상단 면을 보전하면서 평지 내부 삼각형 접촉을 없앤다 (CELL_SIZE 대응).
const Height = preload("res://scripts/world/height.gd")


static func add_to(parent: Node3D, mesh: ArrayMesh, region: int) -> void:
	var values := Height.samples(region).heights
	for height in values:
		if height < 0.0:
			add_body(parent, mesh.create_trimesh_shape(), "TerrainCollision")
			return
	var faces := PackedVector3Array()
	var step := float(Height.CELL_SIZE)
	for row in Height.DEPTH - 1:
		var z := float(row - Height.GRID_HALF_Z) * step
		for col in Height.WIDTH - 1:
			var index := row * Height.WIDTH + col
			if values[index] == 0.0 and values[index + 1] == 0.0 and values[index + Height.WIDTH] == 0.0 and values[index + Height.WIDTH + 1] == 0.0:
				continue
			var x := float(col - Height.GRID_HALF_X) * step
			var a := Vector3(x, values[index], z)
			var b := Vector3(x + step, values[index + 1], z)
			var c := Vector3(x, values[index + Height.WIDTH], z + step)
			var d := Vector3(x + step, values[index + Height.WIDTH + 1], z + step)
			faces.append_array(PackedVector3Array([a, b, c, b, d, c]))
	if not faces.is_empty():
		var slope := ConcavePolygonShape3D.new()
		slope.set_faces(faces)
		add_body(parent, slope, "SlopingTerrainCollision")
	var level := WorldBoundaryShape3D.new()
	level.plane = Plane(Vector3.UP, 0.0)
	add_body(parent, level, "LevelTerrainCollision")


static func add_body(parent: Node3D, shape: Shape3D, label: String) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)
