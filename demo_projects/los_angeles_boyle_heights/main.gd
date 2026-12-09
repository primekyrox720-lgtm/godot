extends Node3D

const BUILDING_A: PackedScene = preload("res://assets/buildings/kenney_building_a.glb")
const BUILDING_B: PackedScene = preload("res://assets/buildings/kenney_building_b.glb")
const ASPHALT: Texture2D = preload("res://assets/textures/asphalt_preview.png")
const BRICK: Texture2D = preload("res://assets/textures/brick_preview.png")
const CONCRETE: Texture2D = preload("res://assets/textures/concrete_preview.png")
var player: CharacterBody3D
var camera: Camera3D
var yaw := 0.0
var pitch := -0.18
var mouse_captured := false

func _ready() -> void:
    _setup_controls()
    _build_world()
    _build_player()

func _setup_controls() -> void:
    var keys := {"move_forward":KEY_W,"move_back":KEY_S,"move_left":KEY_A,"move_right":KEY_D}
    for action in keys:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var ev := InputEventKey.new()
        ev.physical_keycode = keys[action]
        InputMap.action_add_event(action,ev)

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.14,0.28,0.47)
    sky_mat.sky_horizon_color = Color(0.78,0.72,0.62)
    sky.sky_material = sky_mat
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42,-28,0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

    _box("Terrain",Vector3(0,-0.4,0),Vector3(190,0.7,190),Color(0.35,0.32,0.28))
    for z in [-48.0,0.0,48.0]:
        _textured_box("East-west arterial",Vector3(0,0.02,z),Vector3(155,0.14,13),ASPHALT,3.0,1.0)
        _textured_box("Sidewalk",Vector3(0,0.15,z-7.7),Vector3(155,0.25,2.4),CONCRETE,5.0,1.0)
        _textured_box("Sidewalk",Vector3(0,0.15,z+7.7),Vector3(155,0.25,2.4),CONCRETE,5.0,1.0)
        for x in range(-70,75,22):
            _box("Lane dash",Vector3(float(x),0.105,z),Vector3(7,0.025,0.18),Color(0.85,0.79,0.62))
    for x in [-48.0,0.0,48.0]:
        _textured_box("Cross street",Vector3(x,0.02,0),Vector3(12,0.14,130),ASPHALT,2.0,8.0)
        _textured_box("Sidewalk",Vector3(x-7.3,0.15,0),Vector3(2.2,0.25,130),CONCRETE,1.0,8.0)
        _textured_box("Sidewalk",Vector3(x+7.3,0.15,0),Vector3(2.2,0.25,130),CONCRETE,1.0,8.0)

    var i := 0
    for z in [-28.0,22.0]:
        for x in [-69.0,-24.0,23.0,69.0]:
            var model: Node3D = (BUILDING_A if i%2==0 else BUILDING_B).instantiate()
            model.position = Vector3(x,0.1,z)
            model.scale = Vector3(2.0,2.0,2.0)
            _apply_texture(model,BRICK)
            add_child(model)
            i += 1
            _textured_box("Apartment block shell",Vector3(x+13,3.2,z),Vector3(18,6.4,15),BRICK,3.0,1.0)

    for x in [-34.0,-15.0,4.0,23.0,42.0]:
        _box("Small shop",Vector3(x,2.0,8.8),Vector3(15,4,7),Color(0.68,0.54,0.40))
        _box("Shop awning",Vector3(x,3.65,5.1),Vector3(14.5,0.35,1.0),Color(0.63,0.13,0.09))
        _box("Shopfront glass",Vector3(x,1.9,5.15),Vector3(8,1.8,0.12),Color(0.12,0.23,0.27))

    _box("Rail ballast",Vector3(0,0.02,-76),Vector3(160,0.35,12),Color(0.29,0.27,0.24))
    for x in range(-75,80,3):
        _box("Rail sleeper",Vector3(float(x),0.25,-76),Vector3(0.35,0.18,8),Color(0.25,0.18,0.12))
    for z in [-78.0,-74.0]:
        _box("Rail",Vector3(0,0.48,z),Vector3(160,0.22,0.22),Color(0.34,0.36,0.37))
    for x in [-52.0,-24.0,4.0,32.0,60.0]:
        _box("Industrial warehouse",Vector3(x,4.0,-91),Vector3(24,8,16),Color(0.42,0.39,0.34))
    _box("Freeway deck",Vector3(82,9.0,0),Vector3(9,0.8,155),Color(0.32,0.33,0.33))
    for z in range(-70,80,22):
        _box("Freeway pier",Vector3(82,4.4,float(z)),Vector3(1.4,8.8,1.4),Color(0.48,0.47,0.43))

    for z in [-48.0,0.0,48.0]:
        for x in range(-60,70,30):
            _make_lamp(Vector3(float(x),0,z-9.0))
    for x in [-42.0,42.0]:
        for z in [-24.0,25.0]:
            _make_palm(Vector3(x,0,z))
    _box("Taco stand",Vector3(12,1.5,15),Vector3(5,3,3.5),Color(0.74,0.46,0.22))
    _box("Taco canopy",Vector3(12,3.1,15),Vector3(5.6,0.25,4),Color(0.68,0.13,0.08))
    for x in [-22.0,26.0]:
        _box("Mural wall",Vector3(x,3.0,36.0),Vector3(12,6,0.35),Color(0.22,0.39,0.47))

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0,1.2,28)
    var visual := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.7
    visual.mesh = capsule
    visual.position.y = 0.85
    player.add_child(visual)
    var col := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.7
    col.shape = shape
    col.position.y = 0.85
    player.add_child(col)
    add_child(player)
    var pivot := Node3D.new()
    pivot.position.y = 1.5
    player.add_child(pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0,2.1,6.2)
    camera.rotation.x = -0.22
    camera.current = true
    pivot.add_child(camera)

func _physics_process(delta: float) -> void:
    var input := Vector2(Input.get_action_strength("move_right")-Input.get_action_strength("move_left"),Input.get_action_strength("move_back")-Input.get_action_strength("move_forward"))
    var dir := (player.transform.basis*Vector3(input.x,0,input.y)).normalized()
    player.velocity.x = dir.x*7.0
    player.velocity.z = dir.z*7.0
    player.velocity.y -= 24.0*delta
    player.move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
        mouse_captured = true
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if event is InputEventKey and event.keycode==KEY_ESCAPE:
        mouse_captured = false
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseMotion and mouse_captured:
        yaw -= event.relative.x*0.003
        pitch = clampf(pitch-event.relative.y*0.002,-0.65,0.2)
        player.rotation.y = yaw
        camera.rotation.x = pitch

func _textured_box(label: String,pos: Vector3,size: Vector3,texture: Texture2D,rx: float,ry: float) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh := BoxMesh.new()
    mesh.size = size
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_texture = texture
    mat.uv1_scale = Vector3(rx,ry,1)
    mat.roughness = 0.92
    visual.material_override = mat
    body.add_child(visual)
    var col := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    col.shape = box
    body.add_child(col)
    add_child(body)

func _box(label: String,pos: Vector3,size: Vector3,color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh := BoxMesh.new()
    mesh.size = size
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    visual.material_override = mat
    body.add_child(visual)
    var col := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    col.shape = box
    body.add_child(col)
    add_child(body)

func _apply_texture(node: Node,texture: Texture2D) -> void:
    for child in node.get_children():
        if child is MeshInstance3D:
            var mat := StandardMaterial3D.new()
            mat.albedo_texture = texture
            mat.roughness = 0.9
            child.material_override = mat
        _apply_texture(child,texture)

func _make_lamp(pos: Vector3) -> void:
    _box("Street lamp",pos+Vector3(0,3.2,0),Vector3(0.16,6.4,0.16),Color(0.13,0.14,0.15))
    _box("Lamp head",pos+Vector3(0,6.4,0),Vector3(0.9,0.18,0.32),Color(0.84,0.75,0.54))

func _make_palm(pos: Vector3) -> void:
    _box("Palm trunk",pos+Vector3(0,3.2,0),Vector3(0.45,6.4,0.45),Color(0.38,0.28,0.18))
    for n in range(6):
        var frond := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(3.2,0.12,0.34)
        frond.mesh = mesh
        frond.position = pos+Vector3(0,6.4,0)
        frond.rotation.y = float(n)*TAU/6.0
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.13,0.31,0.17)
        frond.material_override = mat
        add_child(frond)
