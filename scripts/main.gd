extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const GROUND := 540.0
const ZONES := ["Goldshire", "Duskwood", "Tanaris", "Northrend"]
const LEVELS := ["Safe haven", "Levels 1–10", "Levels 11–20", "Levels 21–30"]

var player: CharacterBody2D
var enemies: Array[CharacterBody2D] = []
var zone_index := 0
var xp := 0
var level := 1
var gold := 0
var message := "Welcome to RealmSide."
var message_timer := 5.0
var spawn_timer := 10.0
var boss_timer := 90.0
var boss_alive := false
var touch_left := false
var touch_right := false
var touch_attack := false
var touch_cast := false
var hud: Node

func _ready() -> void:
	_setup_input()
	_create_ground()
	player = PlayerScript.new()
	player.position = Vector2(350, GROUND - 37)
	add_child(player)
	player.attacked.connect(_on_player_attack)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_bottom = 720
	camera.limit_right = 20000
	camera.position = Vector2(0, -143)
	player.add_child(camera)
	camera.make_current()
	hud = load("res://scripts/hud.gd").new()
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	for i in range(5):
		_spawn_enemy(700.0 + i * 300.0)

func _create_ground() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.position = Vector2(10000, GROUND + 100)
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20000, 200)
	shape_node.shape = shape
	floor_body.add_child(shape_node)
	add_child(floor_body)

func _setup_input() -> void:
	var key_binds := {
		"move_left":[KEY_A, KEY_LEFT],
		"move_right":[KEY_D, KEY_RIGHT],
		"jump":[KEY_SPACE, KEY_W, KEY_UP],
		"attack":[KEY_J, KEY_Z],
		"cast":[KEY_K]
	}
	for action in key_binds:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in key_binds[action]:
			var key := InputEventKey.new()
			key.physical_keycode = code
			InputMap.action_add_event(action, key)
	_add_button("jump", JOY_BUTTON_A)
	_add_button("attack", JOY_BUTTON_X)
	_add_button("cast", JOY_BUTTON_Y)
	_add_button("interact", JOY_BUTTON_B)
	_add_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_add_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_add_button("move_left", JOY_BUTTON_DPAD_LEFT)
	_add_button("move_right", JOY_BUTTON_DPAD_RIGHT)

func _add_button(action: String, button: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventJoypadButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)

func _add_axis(action: String, axis: int, direction: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = direction
	InputMap.action_set_deadzone(action, 0.25)
	InputMap.action_add_event(action, event)

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	if touch_left:
		Input.action_press("move_left")
	else:
		Input.action_release("move_left")
	if touch_right:
		Input.action_press("move_right")
	else:
		Input.action_release("move_right")
	if touch_attack:
		Input.action_press("attack")
	else:
		Input.action_release("attack")
	if touch_cast:
		Input.action_press("cast")
	else:
		Input.action_release("cast")
	player.position.x = maxf(30.0, player.position.x)
	spawn_timer -= delta
	boss_timer -= delta
	message_timer = maxf(0.0, message_timer - delta)
	if spawn_timer <= 0.0:
		_spawn_enemy(player.position.x + 850.0)
		spawn_timer = 10.0
	if boss_timer <= 0.0 and not boss_alive and zone_index > 0:
		_spawn_enemy(player.position.x + 950.0, true)
		boss_timer = 180.0
	if zone_index == 0 and player.position.x > 1550.0:
		_change_zone(1)
	elif zone_index == 1 and player.position.x > 5200.0:
		_change_zone(2)
	elif zone_index == 2 and player.position.x > 9000.0:
		_change_zone(3)
	if is_instance_valid(hud):
		hud.update_display(ZONES[zone_index], level, xp, gold, player.health, player.mana, message, message_timer)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_set_touch(event.position, event.pressed)
	elif event is InputEventScreenDrag:
		_set_touch(event.position, true)

func _set_touch(pos: Vector2, pressed: bool) -> void:
	var size := get_viewport().get_visible_rect().size
	var p := pos / size * Vector2(1280, 720)
	if p.y < 550.0:
		return
	if p.x < 140.0:
		touch_left = pressed
	elif p.x < 270.0:
		touch_right = pressed
	elif p.x > 1160.0:
		touch_attack = pressed
	elif p.x > 1030.0:
		touch_cast = pressed

func _spawn_enemy(at_x: float, boss := false) -> void:
	var enemy: CharacterBody2D = EnemyScript.new()
	enemy.position = Vector2(at_x, GROUND - 29)
	enemy.is_boss = boss
	enemy.zone = zone_index
	enemy.target = player
	enemy.defeated.connect(_on_enemy_defeated)
	enemy.player_hit.connect(_on_player_hit)
	add_child(enemy)
	enemies.append(enemy)
	if boss:
		boss_alive = true
		_set_message("A rare world boss has appeared!")

func _on_player_attack() -> void:
	for enemy in enemies:
		if is_instance_valid(enemy) and absf(enemy.position.x - player.position.x) < 115.0 and absf(enemy.position.y - player.position.y) < 85.0:
			enemy.take_damage(35)

func _on_player_hit(amount: int) -> void:
	player.take_damage(amount)

func _on_enemy_defeated(enemy: Node2D) -> void:
	xp += 250 if enemy.is_boss else 25
	gold += 100 if enemy.is_boss else randi_range(1, 8)
	if enemy.is_boss:
		boss_alive = false
		_set_message("World boss defeated! Rare treasure recovered.")
	else:
		_set_message("Enemy defeated. +25 XP")
	if xp >= level * 100:
		xp -= level * 100
		level += 1
		player.health = mini(100, player.health + 20)
		player.mana = mini(100, player.mana + 20)
		_set_message("Level up! You are now level %d." % level)
	enemies.erase(enemy)
	enemy.queue_free()

func _change_zone(next_zone: int) -> void:
	zone_index = next_zone
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	enemies.clear()
	boss_alive = false
	for i in range(5):
		_spawn_enemy(player.position.x + 500.0 + i * 310.0)
	_set_message("Entering %s — %s." % [ZONES[zone_index], LEVELS[zone_index]])

func _set_message(value: String) -> void:
	message = value
	message_timer = 4.0

func _draw() -> void:
	var t := Time.get_ticks_msec() * 0.001
	var left := maxf(0.0, player.position.x - 720.0)
	var right := left + 1440.0
	var sky_colors := [Color("#8bb5c8"), Color("#4b5368"), Color("#e1a66c"), Color("#718da7")]
	draw_rect(Rect2(left, 0, 1440, 720), sky_colors[zone_index])
	for layer in range(3):
		var parallax := left * (0.10 + layer * 0.09)
		var colors := [Color("#6e9a9a"), Color("#527b78"), Color("#355b56")]
		var points := PackedVector2Array([Vector2(left - 100, 420 + layer * 45)])
		for x in range(int(left) - 100, int(right) + 100, 100):
			points.append(Vector2(x, 350 + layer * 55 + sin((x + parallax) * 0.006 + layer) * (35 + layer * 9)))
		points.append(Vector2(right + 100, 600))
		points.append(Vector2(left - 100, 600))
		draw_colored_polygon(points, colors[layer])
	for i in range(8):
		var cx := left + fposmod(i * 205.0 - t * (8.0 + i), 1450.0) - 80.0
		var cy := 90.0 + (i % 3) * 55.0
		draw_circle(Vector2(cx, cy), 25, Color(1, 1, 1, 0.16))
		draw_circle(Vector2(cx + 25, cy - 7), 32, Color(1, 1, 1, 0.13))
	draw_rect(Rect2(left - 100, GROUND, 1640, 180), Color("#263d32"))
	draw_rect(Rect2(left - 100, GROUND, 1640, 12), Color("#71935b"))
	for i in range(75):
		var gx := left + fposmod(i * 73.0, 1300.0)
		var sway := sin(t * 1.7 + i) * 4.0
		draw_line(Vector2(gx, GROUND + 4), Vector2(gx + sway, GROUND - 8 - (i % 5) * 2), Color("#9dbb73"), 2)
	for i in range(10):
		var tx := left + fposmod(i * 210.0, 1450.0) - 40.0
		var ty := 385.0 + (i % 3) * 24
		draw_rect(Rect2(tx - 8, ty, 16, 115), Color("#49392f"))
		var sway := sin(t * 1.2 + i) * 3.0
		draw_circle(Vector2(tx + sway, ty - 22), 43, Color("#294f43"))
		draw_circle(Vector2(tx - 25 + sway, ty - 5), 30, Color("#37644a"))
		draw_circle(Vector2(tx + 26 + sway, ty - 2), 32, Color("#315941"))
	for i in range(22):
		var px := left + fposmod(i * 61.0 + sin(t + i) * 24.0, 1280.0)
		var py := 160.0 + fposmod(i * 47.0 + t * (9 + i % 3), 390.0)
		draw_circle(Vector2(px, py), 2.0, Color(1.0, 0.88, 0.55, 0.42))
