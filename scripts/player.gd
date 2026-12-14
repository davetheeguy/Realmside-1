extends CharacterBody2D
class_name RealmPlayer
signal attacked
@export var move_speed := 300.0
@export var gravity := 1500.0
@export var jump_velocity := -610.0
var facing := 1
var attack_time := 0.0
var cast_time := 0.0
var walk_phase := 0.0
var health := 100
var mana := 100
var hurt_cooldown := 0.0
@export_range(0.0, 0.5, 0.01) var controller_deadzone := 0.18
var touch_move_axis := 0.0
var animated_sprite: AnimatedSprite2D

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	var collision := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 14.0
	capsule.height = 74.0
	collision.shape = capsule
	add_child(collision)

	# Load the hand-prepared production mage frames from the uploaded art pack.
	var sprite_frames := load("res://assets/characters/player/mage/player_frames.tres") as SpriteFrames
	if sprite_frames != null:
		animated_sprite = AnimatedSprite2D.new()
		animated_sprite.name = "MageSprite"
		animated_sprite.sprite_frames = sprite_frames
		animated_sprite.position = Vector2(0, -10)
		animated_sprite.scale = Vector2(0.38, 0.38)
		animated_sprite.animation = "idle"
		animated_sprite.play()
		add_child(animated_sprite)

func _physics_process(delta: float) -> void:
	var axis := _get_horizontal_input()
	if absf(axis) > 0.001:
		facing = 1 if axis > 0.0 else -1
		velocity.x = move_toward(velocity.x, axis * move_speed, move_speed * 10.0 * delta)
		walk_phase += delta * 10.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 9.0 * delta)
	if not is_on_floor():
		velocity.y += gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	if Input.is_action_just_pressed("attack"):
		attack_time = 0.28
		attacked.emit()
	if Input.is_action_just_pressed("cast") and mana >= 12:
		mana -= 12
		cast_time = 0.5
	attack_time = maxf(0.0, attack_time - delta)
	cast_time = maxf(0.0, cast_time - delta)
	hurt_cooldown = maxf(0.0, hurt_cooldown - delta)
	move_and_slide()
	_update_animation()
	queue_redraw()

func _update_animation() -> void:
	if animated_sprite == null:
		return
	animated_sprite.flip_h = facing < 0
	var desired := "idle"
	if cast_time > 0.0:
		desired = "cast"
	elif absf(velocity.x) > 12.0:
		desired = "run" if absf(velocity.x) >= move_speed * 0.72 else "walk"
	if animated_sprite.animation != desired:
		animated_sprite.play(desired)

func _get_horizontal_input() -> float:
	# Keyboard and on-screen controls remain digital; controller stick remains analog.
	var keyboard_axis := Input.get_axis("move_left", "move_right")
	var controller_axis := 0.0
	for device in Input.get_connected_joypads():
		var raw_axis := Input.get_joy_axis(device, JOY_AXIS_LEFT_X)
		var magnitude := absf(raw_axis)
		if magnitude > controller_deadzone:
			var remapped := (magnitude - controller_deadzone) / (1.0 - controller_deadzone)
			var analog_value := signf(raw_axis) * clampf(remapped, 0.0, 1.0)
			if absf(analog_value) > absf(controller_axis):
				controller_axis = analog_value
		var dpad_left := Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_LEFT)
		var dpad_right := Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_RIGHT)
		if dpad_left != dpad_right:
			controller_axis = -1.0 if dpad_left else 1.0
	if absf(touch_move_axis) > absf(keyboard_axis):
		keyboard_axis = touch_move_axis
	if absf(controller_axis) > absf(keyboard_axis):
		keyboard_axis = controller_axis
	return clampf(keyboard_axis, -1.0, 1.0)

func take_damage(amount: int) -> void:
	if hurt_cooldown > 0.0:
		return
	health = maxi(0, health - amount)
	hurt_cooldown = 0.65

func _draw() -> void:
	# Keep the old procedural drawing only as a fallback if the production frames fail to load.
	if animated_sprite != null:
		return
	var bob := sin(walk_phase) * (2.5 if absf(velocity.x) > 8.0 else 0.8)
	var wave := sin(Time.get_ticks_msec() * 0.004) * 5.0
	var flip := float(facing)
	draw_circle(Vector2(0, 33), 22, Color(0, 0, 0, 0.25))
	var cloak := PackedVector2Array([Vector2(-10,-29),Vector2(-25+wave,-13),Vector2(-34+wave*1.6,43),Vector2(5,36),Vector2(16,-17)])
	draw_colored_polygon(_mirror_points(cloak, flip), Color("#273b58"))
	draw_colored_polygon(_mirror_points(PackedVector2Array([Vector2(-20,-10),Vector2(-29,38),Vector2(-4,30)]), flip), Color("#496487"))
	draw_rect(Rect2(-13+bob,20,10,18), Color("#342c35"))
	draw_rect(Rect2(3-bob,20,10,18), Color("#342c35"))
	draw_rect(Rect2(-16+bob,36,15,7), Color("#171d2a"))
	draw_rect(Rect2(1-bob,36,15,7), Color("#171d2a"))
	draw_colored_polygon(PackedVector2Array([Vector2(-17,-20+bob),Vector2(16,-20+bob),Vector2(20,18),Vector2(-18,18)]), Color("#9a754b"))
	draw_rect(Rect2(-20,-23+bob,40,12), Color("#c2a16c"))
	draw_circle(Vector2(0,-39+bob), 15, Color("#d8ad86"))
	draw_arc(Vector2(0,-41+bob), 15, PI, TAU, 18, Color("#4b302b"), 7)
	draw_circle(Vector2(6*flip,-39+bob), 2, Color("#29222a"))
	var staff_end := Vector2(30*flip,-67)
	draw_line(Vector2(19*flip,10), staff_end, Color("#6b4934"), 5)
	draw_circle(staff_end, 7, Color("#b6e8ff"))
	if attack_time > 0.0:
		draw_arc(Vector2(25*flip,-13), 38, -1.0, 1.0, 24, Color("#d9f4ff"), 7.0)
	if cast_time > 0.0:
		draw_circle(Vector2(32*flip,-64), 18.0*(1.0-cast_time), Color(0.35,0.8,1.0,0.35))

func _mirror_points(points: PackedVector2Array, direction: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for point in points:
		result.append(Vector2(point.x * direction, point.y))
	return result
