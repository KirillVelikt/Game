extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var player: CharacterBody3D
var status_label: Label
var prompt_label: Label
var result_panel: PanelContainer
var case_index := 0
var completed := false
var cases := [
	{"title":"Приёмное отделение","desc":"Пациент сообщает о боли после падения. Осмотрите учебный рентген и выберите следующий шаг.","choices":["Осмотреть учебный снимок","Сразу завершить осмотр"],"feedback":"Верно: сначала внимательно изучите снимок и описание. Это игровой учебный сценарий, не медицинская инструкция."},
	{"title":"Рентген-кабинет","desc":"На экране — схематичный снимок вымышленного случая. Найдите отмеченную область и подтвердите осмотр.","choices":["Подойти к экрану и нажать «Осмотреть»","Игнорировать снимок"],"feedback":"Осмотр отмечен. В реальной практике решения принимают квалифицированные специалисты по полным данным."},
	{"title":"Учебный разбор","desc":"Сопоставьте игровые наблюдения с карточкой случая и завершите разбор.","choices":["Завершить учебный разбор","Начать новый случай"],"feedback":"Сценарий пройден. Вы получили игровую отметку за завершение."}
]

func _ready() -> void:
	_build_world()
	_build_ui()
	_show_case()

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.68, 0.82)
	env.ambient_light_energy = 0.7
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	sun.light_energy = 1.1
	add_child(sun)
	_box("floor", Vector3(0, -0.15, 0), Vector3(18, 0.3, 18), Color(0.12, 0.17, 0.23))
	_box("back_wall", Vector3(0, 2, -8), Vector3(18, 4, 0.25), Color(0.75, 0.81, 0.85))
	_box("left_wall", Vector3(-9, 2, 0), Vector3(0.25, 4, 16), Color(0.68, 0.76, 0.82))
	_box("right_wall", Vector3(9, 2, 0), Vector3(0.25, 4, 16), Color(0.68, 0.76, 0.82))
	_box("ceiling", Vector3(0, 4.1, 0), Vector3(18, 0.2, 16), Color(0.86, 0.9, 0.92))
	_box("desk", Vector3(0, 0.85, -4.5), Vector3(4.5, 1.2, 1.3), Color(0.16, 0.27, 0.34))
	_box("monitor", Vector3(0, 2.15, -5.05), Vector3(2.4, 1.35, 0.18), Color(0.025, 0.09, 0.13))
	_box("screen", Vector3(0, 2.15, -4.94), Vector3(2.12, 1.08, 0.035), Color(0.15, 0.72, 0.8), false)
	_box("bed_base", Vector3(4.1, 0.55, -1.5), Vector3(2.1, 0.5, 4.2), Color(0.75, 0.8, 0.83))
	_box("bed_mattress", Vector3(4.1, 0.92, -1.5), Vector3(2.0, 0.25, 4.0), Color(0.9, 0.93, 0.95), false)
	_box("cabinet", Vector3(-5.4, 1.2, -5.8), Vector3(1.7, 2.4, 1.2), Color(0.25, 0.39, 0.48))
	_box("door", Vector3(-4.2, 1.4, 7.85), Vector3(2.3, 2.8, 0.15), Color(0.18, 0.36, 0.43))
	_make_xray()
	player = CharacterBody3D.new()
	player.name = "FirstPersonPlayer"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 0.1, 5.2)
	add_child(player)

func _box(n: String, p: Vector3, s: Vector3, color: Color, collision := true) -> void:
	var body: Node3D = StaticBody3D.new() if collision else Node3D.new()
	body.name = n
	body.position = p
	add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = s
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.72
	mesh.material_override = mat
	body.add_child(mesh)
	if collision:
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = s
		shape.shape = box_shape
		body.add_child(shape)

func _make_xray() -> void:
	_box("xray_panel", Vector3(-4.9, 1.85, -5.05), Vector3(2.2, 2.5, 0.16), Color(0.025, 0.04, 0.06), false)
	_box("xray_glow", Vector3(-4.9, 1.85, -4.94), Vector3(1.8, 2.15, 0.025), Color(0.13, 0.38, 0.48), false)
	for i in range(6):
		_box("spine_%d" % i, Vector3(-4.9, 2.55 - i * 0.25, -4.91), Vector3(0.16, 0.13, 0.03), Color(0.78, 0.9, 0.92), false)
	_box("bone_left", Vector3(-5.22, 1.85, -4.91), Vector3(0.12, 1.35, 0.03), Color(0.75, 0.9, 0.93), false)
	_box("bone_right", Vector3(-4.58, 1.85, -4.91), Vector3(0.12, 1.35, 0.03), Color(0.75, 0.9, 0.93), false)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := VBoxContainer.new()
	hud.position = Vector2(18, 16)
	hud.add_theme_constant_override("separation", 6)
	layer.add_child(hud)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.text = "TRAUMA 3D  •  УЧЕБНЫЙ РЕЖИМ"
	hud.add_child(status_label)
	prompt_label = Label.new()
	prompt_label.text = "WASD — движение · мышь — обзор · E — взаимодействие"
	hud.add_child(prompt_label)
	var cross := Label.new()
	cross.text = "+"
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.add_theme_font_size_override("font_size", 28)
	layer.add_child(cross)
	var bottom := HBoxContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -76
	bottom.offset_left = 18
	bottom.offset_right = -18
	bottom.add_theme_constant_override("separation", 8)
	layer.add_child(bottom)
	for label in ["◀","▲","▼","▶"]:
		var b := Button.new()
		b.text = label
		b.custom_minimum_size = Vector2(58, 54)
		b.button_down.connect(_mobile_move.bind(label))
		b.button_up.connect(_mobile_stop)
		bottom.add_child(b)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(spacer)
	var use := Button.new()
	use.text = "ОСМОТРЕТЬ / ДЕЙСТВИЕ"
	use.custom_minimum_size = Vector2(240, 54)
	use.pressed.connect(_interact)
	bottom.add_child(use)
	result_panel = PanelContainer.new()
	result_panel.set_anchors_preset(Control.PRESET_CENTER)
	result_panel.custom_minimum_size = Vector2(440, 250)
	result_panel.visible = false
	layer.add_child(result_panel)

func _mobile_move(key: String) -> void:
	var dir := Vector2.ZERO
	match key:
		"◀": dir.x = -1
		"▶": dir.x = 1
		"▲": dir.y = -1
		"▼": dir.y = 1
	player.mobile_move = dir

func _mobile_stop() -> void:
	player.mobile_move = Vector2.ZERO

func _show_case() -> void:
	completed = false
	var c: Dictionary = cases[case_index]
	status_label.text = "СЦЕНАРИЙ %d/%d  •  %s" % [case_index + 1, cases.size(), c.title]
	prompt_label.text = c.desc + "  |  E / кнопка: действие"
	for child in result_panel.get_children():
		result_panel.remove_child(child)
		child.queue_free()
	result_panel.visible = true
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	result_panel.add_child(v)
	var title := Label.new()
	title.text = c.title
	title.add_theme_font_size_override("font_size", 22)
	v.add_child(title)
	var desc := Label.new()
	desc.text = c.desc
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(desc)
	for i in range(c.choices.size()):
		var b := Button.new()
		b.text = c.choices[i]
		b.custom_minimum_size.y = 44
		b.pressed.connect(_choose.bind(i))
		v.add_child(b)
	var close := Button.new()
	close.text = "Закрыть карточку"
	close.pressed.connect(func(): result_panel.visible = false)
	v.add_child(close)

func _choose(_choice: int) -> void:
	if completed: return
	completed = true
	var c: Dictionary = cases[case_index]
	prompt_label.text = c.feedback
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	result_panel.add_child(v)
	var feedback := Label.new()
	feedback.text = c.feedback
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(feedback)
	var next := Button.new()
	next.text = "Следующий сценарий" if case_index < cases.size() - 1 else "Пройти заново"
	next.pressed.connect(func():
		case_index = (case_index + 1) % cases.size()
		_show_case()
	)
	v.add_child(next)
	status_label.text = "СЦЕНАРИЙ ЗАВЕРШЁН  •  %d/%d" % [case_index + 1, cases.size()]

func _interact() -> void:
	if not result_panel.visible:
		_show_case()
	else:
		result_panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_interact()
		elif event.keycode == KEY_ESCAPE:
			result_panel.visible = not result_panel.visible
