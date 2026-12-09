extends Node3D

# Hove Beach-inspired blockout. All dimensions are metres.
# Kenney buildings are temporary low-poly placeholders, not photoreal final art.
const BUILDING_A: PackedScene = preload("res://assets/buildings/kenney_building_a.glb")
const BUILDING_B: PackedScene = preload("res://assets/buildings/kenney_building_b.glb")

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var yaw := 0.0
var pitch := -0.18
var move_speed := 7.0
var mouse_captured := false

func _ready() -> void:
    _setup_controls()
    _build_world()
    _build_player()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _setup_controls() -> void:
    var keys := {
        "move_forward": KEY_W,
        "move_back": KEY_S,
        "move_left": KEY_A,
        "move_right": KEY_D
    }
    for action in keys:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var key_event := InputEventKey.new()
        key_event.physical_keycode = keys[action]
        InputMap.action_add_event(action, key_event)

func _build_world() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.18, 0.34, 0.52)
    sky_mat.sky_horizon_color = Color(0.72, 0.78, 0.82)
    sky_mat.ground_bottom_color = Color(0.12, 0.13, 0.14)
    sky_mat.ground_horizon_color = Color(0.48, 0.51, 0.52)
    sky.sky_material = sky_mat
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = e
    add_child(env)

    _box("Ground", Vector3(0, -0.35, 0), Vector3(190, 0.6, 190), Color(0.28, 0.30, 0.29))
    _box("Water", Vector3(-77, -0.18, 0), Vector3(38, 0.25, 190), Color(0.045, 0.19, 0.27))
    _box("Quay", Vector3(-56, 0.05, 0), Vector3(4, 0.45, 190), Color(0.34, 0.34, 0.31))

    for z in [-48.0, 0.0, 48.0]:
        _box("Asphalt avenue", Vector3(0, 0.01, z), Vector3(150, 0.12, 12), Color(0.105, 0.115, 0.12))
        _box("North sidewalk", Vector3(0, 0.12, z - 7.2), Vector3(150, 0.28, 2.2), Color(0.48, 0.46, 0.41))
        _box("South sidewalk", Vector3(0, 0.12, z + 7.2), Vector3(150, 0.28, 2.2), Color(0.48, 0.46, 0.41))
        for x in range(-65, 70, 20):
            _box("Lane dash", Vector3(float(x), 0.085, z), Vector3(7, 0.025, 0.18), Color(0.78, 0.73, 0.56))
    for x in [-48.0, 0.0, 48.0]:
        _box("Cross street", Vector3(x, 0.015, 0), Vector3(10, 0.13, 130), Color(0.105, 0.115, 0.12))
        _box("Sidewalk", Vector3(x - 6.2, 0.13, 0), Vector3(2.0, 0.28, 130), Color(0.48, 0.46, 0.41))
        _box("Sidewalk", Vector3(x + 6.2, 0.13, 0), Vector3(2.0, 0.28, 130), Color(0.48, 0.46, 0.41))

    var index := 0
    for z in [-30.0, 18.0]:
        for x in [-68.0, -27.0, 20.0, 67.0]:
            var scene: PackedScene = BUILDING_A if index % 2 == 0 else BUILDING_B
            var building := scene.instantiate()
            building.position = Vector3(x, 0.15, z)
            building.scale = Vector3(1.5, 1.5, 1.5)
            add_child(building)
            index += 1

    for i in range(5):
        _box("Warehouse", Vector3(-34.0 + i * 15.0, 3.0, 70.0), Vector3(13, 6, 18), Color(0.34, 0.32, 0.29))
        _box("Warehouse roof", Vector3(-34.0 + i * 15.0, 6.2, 70.0), Vector3(13.5, 0.35, 18.5), Color(0.18, 0.19, 0.19))
    _box("Elevated roadway deck", Vector3(0, 8.5, -73), Vector3(155, 0.8, 9), Color(0.27, 0.28, 0.28))
    for x in range(-70, 80, 22):
        _box("Elevated support", Vector3(float(x), 4.1, -73), Vector3(1.2, 8.2, 1.2), Color(0.43, 0.43, 0.41))

    for z in [-48.0, 0.0, 48.0]:
        for x in range(-60, 70, 30):
            _make_lamp(Vector3(float(x), 0.0, z - 8.4))
    for x in [-42.0, 42.0]:
        for z in [-27.0, 22.0]:
            _make_tree(Vector3(x, 0.0, z))
    _box("Corner shop kiosk", Vector3(13, 1.4, 11), Vector3(4.5, 2.8, 3.5), Color(0.63, 0.42, 0.22))
    _box("Kiosk awning", Vector3(13, 2.9, 11), Vector3(5.2, 0.25, 4.1), Color(0.72, 0.16, 0.12))

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1.2, 28)
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.7
    var visual := MeshInstance3D.new()
    visual.mesh = capsule
    visual.position.y = 0.85
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.14, 0.22, 0.32)
    visual.material_override = mat
    player.add_child(visual)
    var collider := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.7
    collider.shape = shape
    collider.position.y = 0.85
    player.add_child(collider)
    add_child(player)

    camera_pivot = Node3D.new()
    camera_pivot.position.y = 1.5
    player.add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 2.1, 6.2)
    camera.rotation.x = -0.22
    camera.current = true
    camera_pivot.add_child(camera)

func _physics_process(delta: float) -> void:
    if player == null:
        return
    var input := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    var dir := (player.transform.basis * Vector3(input.x, 0, input.y)).normalized()
    player.velocity.x = dir.x * move_speed
    player.velocity.z = dir.z * move_speed
    player.velocity.y -= 24.0 * delta
    player.move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        mouse_captured = true
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if event is InputEventKey and event.keycode == KEY_ESCAPE:
        mouse_captured = false
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseMotion and mouse_captured:
        yaw -= event.relative.x * 0.003
        pitch = clampf(pitch - event.relative.y * 0.002, -0.65, 0.2)
        player.rotation.y = yaw
        camera.rotation.x = pitch

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh := BoxMesh.new()
    mesh.size = size
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.88
    visual.material_override = mat
    body.add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _make_lamp(pos: Vector3) -> void:
    _box("Lamp post", pos + Vector3(0, 3.2, 0), Vector3(0.16, 6.4, 0.16), Color(0.12, 0.13, 0.14))
    _box("Lamp head", pos + Vector3(0, 6.4, 0), Vector3(0.9, 0.18, 0.32), Color(0.8, 0.73, 0.52))

func _make_tree(pos: Vector3) -> void:
    _box("Tree trunk", pos + Vector3(0, 2.0, 0), Vector3(0.5, 4.0, 0.5), Color(0.27, 0.18, 0.11))
    var crown := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 2.0
    mesh.height = 4.0
    crown.mesh = mesh
    crown.position = pos + Vector3(0, 5.0, 0)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.27, 0.15)
    crown.material_override = mat
    add_child(crown)
