extends Node2D
const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const GROUND := 540.0
const ZONES := ["Goldshire", "Duskwood", "Tanaris", "Northrend"]
const LEVELS := ["Safe haven", "Levels 1–10", "Levels 11–20", "Levels 21–30"]
var player: Node2D
var enemies: Array[Node2D] = []
var zone_index := 0
var world_x := 0.0
var xp := 0
var level := 1
var gold := 0
var message := "Welcome to RealmSide. Explore beyond Goldshire."
var message_timer := 5.0
var spawn_timer := 0.0
var boss_timer := 90.0
var boss_alive := false
var touch_left := false
var touch_right := false
var touch_attack := false
var touch_cast := false

func _ready() -> void:
	_setup_input()
	player = PlayerScript.new()
	player.position = Vector2(350, GROUND - 20)
	add_child(player)
	player.attacked.connect(_on_player_attack)
	for i in range(5):
		_spawn_enemy(700.0 + i * 300.0)

func _setup_input() -> void:
	var binds := {"move_left":[KEY_A,KEY_LEFT],"move_right":[KEY_D,KEY_RIGHT],"jump":[KEY_SPACE,KEY_W,KEY_UP],"attack":[KEY_J,KEY_Z],"cast":[KEY_K,KEY_X]}
	for action in binds:
		if not InputMap.has_action(action): InputMap.add_action(action)
		for code in binds[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = code
			InputMap.action_add_event(action, ev)

func _process(delta: float) -> void:
	if player == null: return
	if touch_left: player.position.x -= 300.0 * delta
	if touch_right: player.position.x += 300.0 * delta
	if touch_attack: Input.action_press("attack")
	else: Input.action_release("attack")
	if touch_cast: Input.action_press("cast")
	else: Input.action_release("cast")
	world_x = maxf(0.0, player.position.x - 350.0)
	spawn_timer -= delta
	boss_timer -= delta
	message_timer = maxf(0.0, message_timer - delta)
	if spawn_timer <= 0.0:
		_spawn_enemy(player.position.x + 850.0)
		spawn_timer = 10.0
	if boss_timer <= 0.0 and not boss_alive and zone_index > 0:
		_spawn_enemy(player.position.x + 950.0, true)
		boss_timer = 180.0
	if zone_index == 0 and player.position.x > 1550.0: _change_zone(1)
	elif zone_index == 1 and player.position.x > 5200.0: _change_zone(2)
	elif zone_index == 2 and player.position.x > 9000.0: _change_zone(3)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_set_touch(event.position, event.pressed)
	elif event is InputEventScreenDrag:
		_set_touch(event.position, true)

func _set_touch(pos: Vector2, pressed: bool) -> void:
	var p := pos / get_viewport().get_visible_rect().size * Vector2(1280,720)
	if p.y > 560.0:
		if p.x < 140.0: touch_left = pressed
		elif p.x < 270.0: touch_right = pressed
		elif p.x > 1160.0: touch_attack = pressed
		elif p.x > 1030.0: touch_cast = pressed

func _spawn_enemy(at_x: float, boss := false) -> void:
	var enemy: Node2D = EnemyScript.new()
	enemy.position = Vector2(at_x, GROUND - 14.0)
	enemy.is_boss = boss
	enemy.zone = zone_index
	enemy.defeated.connect(_on_enemy_defeated)
	add_child(enemy)
	enemies.append(enemy)
	if boss:
		boss_alive = true
		_set_message("A rare world boss has appeared!")

func _on_player_attack() -> void:
	for enemy in enemies:
		if is_instance_valid(enemy) and absf(enemy.position.x - player.position.x) < 105.0:
			enemy.take_damage(35)

func _on_enemy_defeated(enemy: Node2D) -> void:
	xp += 250 if enemy.is_boss else 25
	gold += 100 if enemy.is_boss else randi_range(1,8)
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
	player.position.x = 350.0
	for enemy in enemies:
		if is_instance_valid(enemy): enemy.queue_free()
	enemies.clear()
	for i in range(5): _spawn_enemy(650.0 + i * 310.0)
	_set_message("Entering %s — %s." % [ZONES[zone_index], LEVELS[zone_index]])

func _set_message(value: String) -> void:
	message = value
	message_timer = 4.0

func _draw() -> void:
	var t := Time.get_ticks_msec() * 0.001
	var skies := [Color("#8bb5c8"),Color("#4b5368"),Color("#e1a66c"),Color("#718da7")]
	draw_rect(Rect2(0,0,1280,720),skies[zone_index])
	for layer in range(3):
		var parallax := world_x * (0.10 + layer * 0.09)
		var cols := [Color("#6e9a9a"),Color("#527b78"),Color("#355b56")]
		var points := PackedVector2Array([Vector2(-100,420 + layer * 45)])
		for x in range(-100,1500,100):
			points.append(Vector2(x,350 + layer * 55 + sin((x+parallax)*0.006+layer)*(35+layer*9)))
		points.append(Vector2(1400,600))
		points.append(Vector2(-100,600))
		draw_colored_polygon(points,cols[layer])
	for i in range(8):
		var cx := fposmod(i*205.0 - t*(8.0+i),1450.0)-80.0
		var cy := 90.0+(i%3)*55.0
		draw_circle(Vector2(cx,cy),25,Color(1,1,1,0.16))
		draw_circle(Vector2(cx+25,cy-7),32,Color(1,1,1,0.13))
	draw_rect(Rect2(0,GROUND,1280,180),Color("#263d32"))
	draw_rect(Rect2(0,GROUND,1280,12),Color("#71935b"))
	for i in range(75):
		var gx := fposmod(i*73.0-world_x,1300.0)
		var sway := sin(t*1.7+i)*4.0
		draw_line(Vector2(gx,GROUND+4),Vector2(gx+sway,GROUND-8-(i%5)*2),Color("#9dbb73"),2)
	for i in range(10):
		var tx := fposmod(i*210.0-world_x*0.7,1450.0)-40.0
		var ty := 385.0+(i%3)*24
		draw_rect(Rect2(tx-8,ty,16,115),Color("#49392f"))
		var sway := sin(t*1.2+i)*3.0
		draw_circle(Vector2(tx+sway,ty-22),43,Color("#294f43"))
		draw_circle(Vector2(tx-25+sway,ty-5),30,Color("#37644a"))
		draw_circle(Vector2(tx+26+sway,ty-2),32,Color("#315941"))
	for i in range(22):
		var px := fposmod(i*61.0+sin(t+i)*24.0,1280.0)
		var py := 160.0+fposmod(i*47.0+t*(9+i%3),390.0)
		draw_circle(Vector2(px,py),2.0,Color(1.0,0.88,0.55,0.42))
	_draw_hud()

func _draw_hud() -> void:
	draw_rect(Rect2(20,18,370,94),Color(0.035,0.045,0.06,0.82),true,12)
	draw_string(ThemeDB.fallback_font,Vector2(38,48),"REALMSIDE  •  %s" % ZONES[zone_index],HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#f1dfb7"))
	draw_string(ThemeDB.fallback_font,Vector2(38,78),"Level %d   XP %d   Gold %d" % [level,xp,gold],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#e8e2d2"))
	draw_rect(Rect2(38,88,145,10),Color("#552c31"))
	draw_rect(Rect2(38,88,145.0*player.health/100.0,10),Color("#d45b55"))
	draw_rect(Rect2(195,88,145,10),Color("#243c5b"))
	draw_rect(Rect2(195,88,145.0*player.mana/100.0,10),Color("#5a9dd8"))
	if message_timer > 0.0:
		draw_rect(Rect2(390,22,500,48),Color(0.04,0.05,0.07,0.75),true,8)
		draw_string(ThemeDB.fallback_font,Vector2(410,52),message,HORIZONTAL_ALIGNMENT_LEFT,470,17,Color("#fff0cc"))
	draw_string(ThemeDB.fallback_font,Vector2(30,685),"A/D or arrows • Space jump • J attack • K cast",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#e4e4dc"))
	for item in [{"r":Rect2(30,590,100,90),"t":"◀"},{"r":Rect2(145,590,100,90),"t":"▶"},{"r":Rect2(1050,590,95,90),"t":"CAST"},{"r":Rect2(1160,590,95,90),"t":"HIT"}]:
		draw_rect(item.r,Color(0.08,0.10,0.14,0.58),true,14)
		draw_string(ThemeDB.fallback_font,item.r.position+Vector2(25,55),item.t,HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("#f6e7c8"))
