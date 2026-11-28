extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const TASKS := [
	{"name":"Обучение","target":"training_terminal","objective":"Подойди к учебному терминалу и нажми E / ДЕЙСТВИЕ.","title":"Инструктаж","body":"Добро пожаловать в учебный центр. Осмотрись: WASD или экранный джойстик — движение, мышь/свайп — обзор. Все пациенты и случаи вымышлены."},
	{"name":"Осмотр","target":"xray_station","objective":"Подойди к рентген-станции и изучи условный снимок.","title":"Учебный снимок","body":"На экране схематичная иллюстрация. Найди выделенную область и запомни её для игрового разбора. Изображение не является настоящим рентгеном."},
	{"name":"Разбор","target":"case_table","objective":"Подойди к столу разбора и собери игровую последовательность.","title":"Разбор случая","body":"Собери последовательность из трёх игровых этапов: осмотр, проверка данных, командный разбор. Это абстрактная головоломка, а не руководство по лечению."},
	{"name":"Финал","target":"exit_door","objective":"Заверши учебную смену у выхода.","title":"Смена завершена","body":"Ты прошёл учебный маршрут. Можно свободно исследовать клинику или начать смену заново."}
]
var player: CharacterBody3D
var objective_label: Label
var hint_label: Label
var panel: PanelContainer
var panel_title: Label
var panel_body: Label
var panel_actions: VBoxContainer
var task_index := 0
var puzzle_step := 0
var panel_open := false
var completed := false
var interactables: Dictionary = {}

func _ready() -> void:
	_make_environment()
	_make_room()
	_make_interactables()
	_make_player()
	_make_hud()
	_update_objective()

func _make_environment() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.68, 0.82)
	env.ambient_light_energy = 0.75
	env_node.environment = env
	add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -25, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _make_room() -> void:
	_box("floor", Vector3(0, -0.15, 0), Vector3(22, 0.3, 22), Color(0.12, 0.17, 0.23))
	_box("back_wall", Vector3(0, 2, -10.8), Vector3(22, 4, 0.3), Color(0.72, 0.8, 0.84))
	_box("left_wall", Vector3(-10.8, 2, 0), Vector3(0.3, 4, 22), Color(0.64, 0.74, 0.81))
	_box("right_wall", Vector3(10.8, 2, 0), Vector3(0.3, 4, 22), Color(0.64, 0.74, 0.81))
	_box("ceiling", Vector3(0, 4.1, 0), Vector3(22, 0.2, 22), Color(0.86, 0.9, 0.92))
	_box("reception", Vector3(0, 0.65, 6.5), Vector3(5, 1.3, 1.2), Color(0.12, 0.3, 0.4))
	_box("reception_top", Vector3(0, 1.35, 6.5), Vector3(5.1, 0.12, 1.25), Color(0.25, 0.75, 0.79), false)
	_box("xray_desk", Vector3(-5.3, 0.75, -4.4), Vector3(3.2, 1.5, 1.1), Color(0.16, 0.27, 0.34))
	_box("xray_monitor", Vector3(-5.3, 2.0, -4.9), Vector3(2.5, 1.5, 0.16), Color(0.025, 0.08, 0.12))
	_box("xray_screen", Vector3(-5.3, 2.0, -4.79), Vector3(2.25, 1.22, 0.025), Color(0.12, 0.55, 0.64), false)
	_box("case_table", Vector3(5.2, 0.65, -4.4), Vector3(3.6, 1.3, 1.6), Color(0.2, 0.31, 0.39))
	_box("patient_bed", Vector3(5.5, 0.55, 1.0), Vector3(2.3, 0.5, 4.4), Color(0.76, 0.82, 0.87))
	_box("patient_mattress", Vector3(5.5, 0.85, 1.0), Vector3(2.2, 0.2, 4.3), Color(0.92, 0.95, 0.96), false)
	_box("cabinet", Vector3(-8.1, 1.2, -7.5), Vector3(1.7, 2.4, 1.1), Color(0.25, 0.39, 0.48))
	_box("exit_door", Vector3(0, 1.4, -10.55), Vector3(2.4, 2.8, 0.15), Color(0.18, 0.36, 0.43), false)
	for i in range(7):
		_box("ceiling_light_%d" % i, Vector3(-8 + i * 2.6, 3.92, 0), Vector3(1.1, 0.05, 0.25), Color(0.72, 0.95, 1.0), false)
	# Simplified mannequin silhouette, deliberately non-graphic.
	_box("patient_head", Vector3(5.5, 1.45, -0.45), Vector3(0.45, 0.45, 0.45), Color(0.78, 0.65, 0.56), false)
	_box("patient_body", Vector3(5.5, 1.2, 1.0), Vector3(0.75, 0.42, 2.1), Color(0.28, 0.57, 0.7), false)

func _make_interactables() -> void:
	_add_interactable("training_terminal", Vector3(0, 1.5, 5.3), "Учебный терминал")
	_add_interactable("xray_station", Vector3(-5.3, 1.4, -3.6), "Рентген-станция")
	_add_interactable("case_table", Vector3(5.2, 1.4, -3.2), "Стол разбора")
	_add_interactable("exit_door", Vector3(0, 1.4, -9.2), "Выход")

func _add_interactable(id: String, pos: Vector3, label: String) -> void:
	var marker := Area3D.new()
	marker.name = id
	marker.position = pos
	marker.set_meta("display_name", label)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.8
	shape.shape = sphere
	marker.add_child(shape)
	add_child(marker)
	interactables[id] = marker

func _make_player() -> void:
	player = CharacterBody3D.new()
	player.name = "FirstPersonPlayer"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 0.1, 8.5)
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

func _make_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := VBoxContainer.new()
	hud.position = Vector2(18, 14)
	hud.add_theme_constant_override("separation", 5)
	layer.add_child(hud)
	var brand := Label.new()
	brand.text = "TRAUMA 3D  /  УЧЕБНАЯ СМЕНА"
	brand.add_theme_font_size_override("font_size", 20)
	hud.add_child(brand)
	objective_label = Label.new()
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(objective_label)
	hint_label = Label.new()
	hint_label.text = "WASD — ходьба · мышь/свайп — обзор · E — действие"
	hud.add_child(hint_label)
	var cross := Label.new()
	cross.text = "＋"
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.add_theme_font_size_override("font_size", 26)
	layer.add_child(cross)
	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(460, 300)
	panel.visible = false
	layer.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	panel_title = Label.new()
	panel_title.add_theme_font_size_override("font_size", 23)
	content.add_child(panel_title)
	panel_body = Label.new()
	panel_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_body.custom_minimum_size.y = 90
	content.add_child(panel_body)
	panel_actions = VBoxContainer.new()
	panel_actions.add_theme_constant_override("separation", 8)
	content.add_child(panel_actions)
	var close := Button.new()
	close.text = "Закрыть"
	close.pressed.connect(_close_panel)
	content.add_child(close)
	var footer := Label.new()
	footer.text = "На телефоне: используй экранные кнопки ниже"
	footer.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	footer.position = Vector2(18, -96)
	layer.add_child(footer)
	var mobile := HBoxContainer.new()
	mobile.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	mobile.offset_top = -70
	mobile.offset_left = 14
	mobile.offset_right = -14
	mobile.add_theme_constant_override("separation", 8)
	layer.add_child(mobile)
	for key in ["◀", "▲", "▼", "▶"]:
		var b := Button.new()
		b.text = key
		b.custom_minimum_size = Vector2(54, 50)
		b.button_down.connect(_mobile_start.bind(key))
		b.button_up.connect(_mobile_stop.bind(key))
		mobile.add_child(b)
	var sprint := Button.new()
	sprint.text = "БЕГ"
	sprint.custom_minimum_size = Vector2(68, 50)
	sprint.button_down.connect(_mobile_start.bind("БЕГ"))
	sprint.button_up.connect(_mobile_stop.bind("БЕГ"))
	mobile.add_child(sprint)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mobile.add_child(spacer)
	var action := Button.new()
	action.text = "ДЕЙСТВИЕ"
	action.custom_minimum_size = Vector2(150, 50)
	action.pressed.connect(_interact)
	mobile.add_child(action)

func _mobile_start(key: String) -> void:
	player.set_mobile_key(key, true)

func _mobile_stop(key: String) -> void:
	player.set_mobile_key(key, false)

func _process(_delta: float) -> void:
	if panel_open or completed:
		return
	var current: Dictionary = TASKS[task_index]
	var target: Node3D = interactables[current.target]
	var distance := player.global_position.distance_to(target.global_position)
	if distance <= 2.8:
		hint_label.text = "Рядом: %s  ·  нажми E / ДЕЙСТВИЕ" % str(target.get_meta("display_name"))
	else:
		hint_label.text = "До цели: %.1f м  ·  WASD/джойстик — ходьба · мышь/свайп — обзор" % distance

func _update_objective() -> void:
	var t: Dictionary = TASKS[task_index]
	objective_label.text = "ЗАДАЧА %d/%d — %s\n%s" % [task_index + 1, TASKS.size(), t.name, t.objective]

func _interact() -> void:
	if panel_open:
		return
	var current: Dictionary = TASKS[task_index]
	var target: Node3D = interactables[current.target]
	if player.global_position.distance_to(target.global_position) > 2.8:
		hint_label.text = "Подойди ближе к объекту: " + str(target.get_meta("display_name"))
		return
	_open_task_panel(current)

func _open_task_panel(task: Dictionary) -> void:
	panel_open = true
	panel.visible = true
	panel_title.text = task.title
	panel_body.text = task.body
	for child in panel_actions.get_children():
		panel_actions.remove_child(child)
		child.queue_free()
	if task_index == 2:
		_add_puzzle_buttons()
	elif task_index == 3:
		_add_finish_button()
	else:
		var b := Button.new()
		b.text = "Подтвердить этап"
		b.pressed.connect(_complete_task)
		panel_actions.add_child(b)

func _add_puzzle_buttons() -> void:
	puzzle_step = 0
	var prompt := Label.new()
	prompt.text = "Шаг 1 из 3: выбери карточку «Осмотр»."
	panel_actions.add_child(prompt)
	for item in ["Осмотр", "Проверка данных", "Командный разбор"]:
		var b := Button.new()
		b.text = item
		b.pressed.connect(_puzzle_pick.bind(item, prompt))
		panel_actions.add_child(b)

func _puzzle_pick(item: String, prompt: Label) -> void:
	var expected := ["Осмотр", "Проверка данных", "Командный разбор"]
	if item == expected[puzzle_step]:
		puzzle_step += 1
		if puzzle_step >= expected.size():
			panel_body.text = "Головоломка пройдена. Последовательность собрана."
			for child in panel_actions.get_children():
				child.queue_free()
			var finish := Button.new()
			finish.text = "Завершить разбор"
			finish.pressed.connect(_complete_task)
			panel_actions.add_child(finish)
		else:
			prompt.text = "Верно. Следующий этап: " + expected[puzzle_step]
	else:
		prompt.text = "Не та карточка. Попробуй ещё раз: " + expected[puzzle_step]

func _add_finish_button() -> void:
	var b := Button.new()
	b.text = "Завершить смену"
	b.pressed.connect(func():
		completed = true
		objective_label.text = "СМЕНА ЗАВЕРШЕНА\nТы прошёл учебный маршрут. Можно начать заново или исследовать клинику."
		hint_label.text = "Смена завершена. Нажми «Начать заново» или исследуй клинику."
		panel_body.text = "Смена завершена! Ты прошёл 3D-учебный маршрут. Можно начать заново или исследовать клинику."
		for child in panel_actions.get_children():
			child.queue_free()
		var restart := Button.new()
		restart.text = "Начать заново"
		restart.pressed.connect(_restart)
		panel_actions.add_child(restart)
	)
	panel_actions.add_child(b)

func _complete_task() -> void:
	panel_open = false
	panel.visible = false
	if task_index < TASKS.size() - 1:
		task_index += 1
		_update_objective()
		hint_label.text = "Этап выполнен. Следуй к следующей цели."
	else:
		completed = true
		objective_label.text = "СМЕНА ЗАВЕРШЕНА\nТы прошёл учебный маршрут. Нажми «Начать заново» в панели или исследуй клинику."
		hint_label.text = "Учебная смена завершена."

func _restart() -> void:
	task_index = 0
	puzzle_step = 0
	completed = false
	panel_open = false
	panel.visible = false
	_update_objective()
	hint_label.text = "Новая смена началась."

func _close_panel() -> void:
	panel_open = false
	panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_interact()
		elif event.keycode == KEY_ESCAPE:
			_close_panel()
