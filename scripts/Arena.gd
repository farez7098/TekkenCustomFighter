extends Node3D

var player_nodes: Dictionary = {}
var enemy_nodes: Dictionary = {}

var player_hp: float = 100.0
var enemy_hp: float = 100.0
var player_wins: int = 0
var enemy_wins: int = 0
var round_num: int = 1

var move_dir: float = 0.0
var is_blocking: bool = false
var is_attacking: bool = false
var combo_count: int = 0
var combo_timer: float = 0.0
var walk_cycle: float = 0.0

var enemy_ai_timer: float = 0.0
var enemy_blocking: bool = false
var round_active: bool = false

var p_hp_bar: ProgressBar
var e_hp_bar: ProgressBar
var center_banner: Label
var combo_label: Label
var score_label: Label
var camera: Camera3D

func _ready() -> void:
    setup_environment()
    player_nodes = build_articulated_fighter(true)
    enemy_nodes = build_articulated_fighter(false)
    add_child(player_nodes["root"])
    add_child(enemy_nodes["root"])
    setup_hud()
    start_round()

func setup_environment() -> void:
    var env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.08, 0.09, 0.14)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.45, 0.45, 0.52)
    env.environment = environment
    add_child(env)

    var light = DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-50, 25, 0)
    light.light_energy = 1.4
    add_child(light)
    
    camera = Camera3D.new()
    camera.position = Vector3(0, 2.1, 5.2)
    camera.rotation_degrees = Vector3(-10, 0, 0)
    add_child(camera)
    
    var floor_mesh = MeshInstance3D.new()
    var box = BoxMesh.new()
    box.size = Vector3(15, 0.4, 8)
    floor_mesh.mesh = box
    floor_mesh.position = Vector3(0, -0.2, 0)
    var floor_mat = StandardMaterial3D.new()
    floor_mat.albedo_color = Color(0.16, 0.18, 0.24)
    floor_mesh.material_override = floor_mat
    add_child(floor_mesh)

    var border = MeshInstance3D.new()
    var b_mesh = BoxMesh.new()
    b_mesh.size = Vector3(15.2, 0.42, 0.25)
    border.mesh = b_mesh
    border.position = Vector3(0, -0.19, 3.9)
    var b_mat = StandardMaterial3D.new()
    b_mat.albedo_color = Color(0.9, 0.2, 0.2)
    border.material_override = b_mat
    add_child(border)

func build_articulated_fighter(is_player: bool) -> Dictionary:
    var root = Node3D.new()
    var dir = 1.0 if is_player else -1.0
    var primary_color = Color(0.12, 0.38, 0.85) if is_player else Color(0.75, 0.12, 0.16)
    if is_player and GlobalData.selected_fighter_id == "kazuya_style":
        primary_color = Color(0.45, 0.12, 0.65)
    elif is_player and GlobalData.selected_fighter_id == "paul_style":
        primary_color = Color(0.85, 0.15, 0.15)

    var cloth_mat = StandardMaterial3D.new()
    cloth_mat.albedo_color = primary_color

    var glove_mat = StandardMaterial3D.new()
    glove_mat.albedo_color = Color(0.95, 0.75, 0.1) if is_player else Color(0.15, 0.15, 0.18)

    var torso = MeshInstance3D.new()
    var t_mesh = BoxMesh.new()
    t_mesh.size = Vector3(0.55, 0.85, 0.38)
    torso.mesh = t_mesh
    torso.position = Vector3(0, 1.15, 0)
    torso.material_override = cloth_mat
    root.add_child(torso)

    var head = MeshInstance3D.new()
    var h_mesh = BoxMesh.new()
    h_mesh.size = Vector3(0.52, 0.52, 0.52)
    head.mesh = h_mesh
    head.position = Vector3(0, 1.88, 0)
    
    var head_mat = StandardMaterial3D.new()
    if is_player and GlobalData.selected_fighter_id == "custom" and GlobalData.custom_face_texture != null:
        head_mat.albedo_texture = GlobalData.custom_face_texture
        head_mat.uv1_scale = Vector3(3, 2, 1)
    else:
        head_mat.albedo_color = Color(0.92, 0.76, 0.62)
    head.material_override = head_mat
    root.add_child(head)

    var arm_front = MeshInstance3D.new()
    var a_mesh = BoxMesh.new()
    a_mesh.size = Vector3(0.55, 0.2, 0.2)
    arm_front.mesh = a_mesh
    arm_front.position = Vector3(0.35 * dir, 1.32, 0.22)
    arm_front.material_override = glove_mat
    root.add_child(arm_front)

    var leg_l = MeshInstance3D.new()
    var l_mesh = BoxMesh.new()
    l_mesh.size = Vector3(0.22, 0.75, 0.24)
    leg_l.mesh = l_mesh
    leg_l.position = Vector3(-0.14 * dir, 0.38, 0.12)
    leg_l.material_override = cloth_mat
    root.add_child(leg_l)

    var leg_r = MeshInstance3D.new()
    leg_r.mesh = l_mesh
    leg_r.position = Vector3(0.18 * dir, 0.38, -0.12)
    leg_r.material_override = cloth_mat
    root.add_child(leg_r)

    return {
        "root": root,
        "torso": torso,
        "head": head,
        "arm": arm_front,
        "leg_l": leg_l,
        "leg_r": leg_r
    }

func setup_hud() -> void:
    var canvas = CanvasLayer.new()
    add_child(canvas)
    
    p_hp_bar = ProgressBar.new()
    p_hp_bar.position = Vector2(40, 28)
    p_hp_bar.size = Vector2(480, 32)
    p_hp_bar.value = 100
    canvas.add_child(p_hp_bar)
    
    e_hp_bar = ProgressBar.new()
    e_hp_bar.position = Vector2(760, 28)
    e_hp_bar.size = Vector2(480, 32)
    e_hp_bar.value = 100
    e_hp_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN
    canvas.add_child(e_hp_bar)

    score_label = Label.new()
    score_label.position = Vector2(530, 24)
    score_label.size = Vector2(220, 40)
    score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    score_label.add_theme_font_size_override("font_size", 24)
    score_label.text = "0  -  0"
    canvas.add_child(score_label)

    combo_label = Label.new()
    combo_label.position = Vector2(45, 85)
    combo_label.size = Vector2(300, 50)
    combo_label.add_theme_color_override("font_color", Color(1, 0.85, 0.1))
    combo_label.add_theme_font_size_override("font_size", 32)
    combo_label.text = ""
    canvas.add_child(combo_label)
    
    center_banner = Label.new()
    center_banner.position = Vector2(340, 140)
    center_banner.size = Vector2(600, 90)
    center_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    center_banner.add_theme_color_override("font_color", Color(1, 0.9, 0.2))
    center_banner.add_theme_font_size_override("font_size", 52)
    canvas.add_child(center_banner)
    
    create_touch_button(canvas, "BACK", Vector2(30, 560), Vector2(130, 110), func(): move_dir = -1.0, func(): move_dir = 0.0)
    create_touch_button(canvas, "FWD", Vector2(175, 560), Vector2(130, 110), func(): move_dir = 1.0, func(): move_dir = 0.0)
    create_touch_button(canvas, "GUARD", Vector2(320, 560), Vector2(130, 110), func(): set_player_guard(true), func(): set_player_guard(false))

    create_touch_button(canvas, "PUNCH", Vector2(810, 560), Vector2(135, 110), func(): perform_player_attack("punch"), func(): pass)
    create_touch_button(canvas, "KICK", Vector2(960, 560), Vector2(135, 110), func(): perform_player_attack("kick"), func(): pass)
    create_touch_button(canvas, "RAGE", Vector2(1110, 560), Vector2(135, 110), func(): perform_player_attack("special"), func(): pass)

    create_touch_button(canvas, "EXIT", Vector2(590, 72), Vector2(100, 42), func(): get_tree().change_scene_to_file("res://scenes/CharacterSelect.tscn"), func(): pass)

func create_touch_button(parent: Node, label_text: String, pos: Vector2, btn_size: Vector2, on_down: Callable, on_up: Callable) -> void:
    var btn = Button.new()
    btn.text = label_text
    btn.position = pos
    btn.size = btn_size
    btn.add_theme_font_size_override("font_size", 21)
    btn.button_down.connect(on_down)
    btn.button_up.connect(on_up)
    parent.add_child(btn)

func start_round() -> void:
    round_active = false
    player_hp = 100.0
    enemy_hp = 100.0
    p_hp_bar.value = 100
    e_hp_bar.value = 100
    player_nodes["root"].position = Vector3(-2.2, 0, 0)
    enemy_nodes["root"].position = Vector3(2.2, 0, 0)
    score_label.text = str(player_wins) + "  -  " + str(enemy_wins)
    center_banner.text = "ROUND " + str(round_num)
    await get_tree().create_timer(1.0).timeout
    center_banner.text = "FIGHT!"
    round_active = true
    await get_tree().create_timer(0.8).timeout
    if round_active:
        center_banner.text = ""

func set_player_guard(active: bool) -> void:
    is_blocking = active
    player_nodes["arm"].position = Vector3(0.32, 1.65, 0.0) if active else Vector3(0.35, 1.32, 0.22)
    player_nodes["arm"].rotation_degrees.z = 75.0 if active else 0.0

func perform_player_attack(attack_type: String) -> void:
    if is_attacking or is_blocking or not round_active:
        return
    is_attacking = true
    var dmg = 10.0
    var reach = 1.65
    var recovery = 0.22
    if attack_type == "punch":
        player_nodes["arm"].position.x = 0.85
        dmg = 11.0
        reach = 1.65
    elif attack_type == "kick":
        player_nodes["leg_r"].rotation_degrees.z = 75.0
        player_nodes["leg_r"].position = Vector3(0.65, 0.95, -0.12)
        dmg = 16.0
        reach = 1.95
        recovery = 0.30
    elif attack_type == "special":
        player_nodes["arm"].position.x = 1.0
        player_nodes["leg_r"].rotation_degrees.z = 85.0
        player_nodes["leg_r"].position = Vector3(0.75, 1.15, -0.12)
        dmg = 24.0
        reach = 2.1
        recovery = 0.42

    var dist = abs(player_nodes["root"].position.x - enemy_nodes["root"].position.x)
    if dist <= reach:
        if enemy_blocking:
            dmg *= 0.25
        else:
            combo_count += 1
            combo_timer = 1.4
            if combo_count >= 2:
                combo_label.text = str(combo_count) + " HIT COMBO!"
        enemy_hp = max(0.0, enemy_hp - dmg)
        e_hp_bar.value = enemy_hp
        enemy_nodes["root"].position.x = min(6.2, enemy_nodes["root"].position.x + 0.35)
        check_round_end()

    await get_tree().create_timer(recovery).timeout
    player_nodes["arm"].position = Vector3(0.35, 1.32, 0.22)
    player_nodes["leg_r"].rotation_degrees.z = 0.0
    player_nodes["leg_r"].position = Vector3(0.18, 0.38, -0.12)
    is_attacking = false

func _process(delta: float) -> void:
    if combo_timer > 0.0:
        combo_timer -= delta
        if combo_timer <= 0.0:
            combo_count = 0
            combo_label.text = ""

    if not round_active:
        return

    var speed = 2.0 if is_blocking else 4.2
    player_nodes["root"].position.x = clamp(
        player_nodes["root"].position.x + move_dir * speed * delta,
        -6.2,
        enemy_nodes["root"].position.x - 1.05
    )
    
    if abs(move_dir) > 0.1:
        walk_cycle += delta * 12.0
        player_nodes["leg_l"].rotation_degrees.z = sin(walk_cycle) * 25.0
        if not is_attacking:
            player_nodes["leg_r"].rotation_degrees.z = -sin(walk_cycle) * 25.0
    else:
        player_nodes["leg_l"].rotation_degrees.z = 0.0

    var p_x = player_nodes["root"].position.x
    var e_x = enemy_nodes["root"].position.x
    var mid_x = (p_x + e_x) * 0.5
    var dist = abs(p_x - e_x)
    camera.position.x = lerp(camera.position.x, mid_x, 6.0 * delta)
    camera.position.z = lerp(camera.position.z, clamp(3.6 + dist * 0.48, 4.2, 7.8), 6.0 * delta)

    enemy_ai_timer += delta
    if dist > 1.75:
        enemy_blocking = false
        enemy_nodes["arm"].rotation_degrees.z = 0.0
        enemy_nodes["root"].position.x -= 2.4 * delta
    elif enemy_ai_timer >= 0.95:
        enemy_ai_timer = 0.0
        var action = randi() % 4
        if action == 0:
            enemy_blocking = true
            enemy_nodes["arm"].position = Vector3(-0.32, 1.65, 0.0)
            enemy_nodes["arm"].rotation_degrees.z = -75.0
        else:
            enemy_blocking = false
            enemy_nodes["arm"].rotation_degrees.z = 0.0
            enemy_nodes["arm"].position.x = -0.85
            var incoming = 12.0 if action == 1 else 16.0
            if is_blocking:
                incoming *= 0.2
            player_hp = max(0.0, player_hp - incoming)
            p_hp_bar.value = player_hp
            player_nodes["root"].position.x = max(-6.2, player_nodes["root"].position.x - 0.28)
            check_round_end()
            get_tree().create_timer(0.22).timeout.connect(func(): enemy_nodes["arm"].position = Vector3(-0.35, 1.32, 0.22))

func check_round_end() -> void:
    if enemy_hp <= 0.0 or player_hp <= 0.0:
        round_active = false
        if enemy_hp <= 0.0:
            player_wins += 1
            center_banner.text = "PERFECT K.O!" if player_hp == 100.0 else "K.O!"
        else:
            enemy_wins += 1
            center_banner.text = "K.O!"
        score_label.text = str(player_wins) + "  -  " + str(enemy_wins)
        await get_tree().create_timer(2.0).timeout
        if player_wins >= 2:
            center_banner.text = "YOU WIN THE MATCH!"
        elif enemy_wins >= 2:
            center_banner.text = "YOU LOSE!"
        else:
            round_num += 1
            start_round()
