extends Node2D
class_name RealmPlayer
signal attacked
@export var move_speed := 300.0
@export var gravity := 1450.0
@export var jump_velocity := -610.0
var velocity := Vector2.ZERO
var grounded := true
var facing := 1
var attack_time := 0.0
var cast_time := 0.0
var walk_phase := 0.0
var health := 100
var mana := 100
func _physics_process(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	if axis != 0.0:
		facing = sign(axis)
		velocity.x = move_toward(velocity.x, axis * move_speed, move_speed * 7.0 * delta)
		walk_phase += delta * 10.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 8.0 * delta)
	if not grounded:
		velocity.y += gravity * delta
	if Input.is_action_just_pressed("jump") and grounded:
		velocity.y = jump_velocity
		grounded = false
	if Input.is_action_just_pressed("attack"):
		attack_time = 0.28
		attacked.emit()
	if Input.is_action_just_pressed("cast") and mana >= 12:
		mana -= 12
		cast_time = 0.5
	attack_time = maxf(0.0, attack_time - delta)
	cast_time = maxf(0.0, cast_time - delta)
	position.x += velocity.x * delta
	position.y += velocity.y * delta
	if position.y >= 520.0:
		position.y = 520.0
		velocity.y = 0.0
		grounded = true
	queue_redraw()
func _draw() -> void:
	var bob := sin(walk_phase) * (2.5 if absf(velocity.x) > 8.0 else 0.8)
	var wave := sin(Time.get_ticks_msec() * 0.004) * 5.0
	var flip := float(facing)
	draw_circle(Vector2(0,2),24,Color(0,0,0,0.25))
	var cloak := PackedVector2Array([Vector2(-10,-65),Vector2(-25+wave,-49),Vector2(-34+wave*1.6,7),Vector2(5,-4),Vector2(16,-53)])
	draw_colored_polygon(_mirror_points(cloak,flip),Color("#273b58"))
	draw_colored_polygon(_mirror_points(PackedVector2Array([Vector2(-20,-46),Vector2(-29+wave,2),Vector2(-4,-8)]),flip),Color("#496487"))
	draw_rect(Rect2(-13+bob,-16,10,18),Color("#342c35"))
	draw_rect(Rect2(3-bob,-16,10,18),Color("#342c35"))
	draw_rect(Rect2(-16+bob,-2,15,7),Color("#171d2a"))
	draw_rect(Rect2(1-bob,-2,15,7),Color("#171d2a"))
	draw_colored_polygon(PackedVector2Array([Vector2(-17,-56+bob),Vector2(16,-56+bob),Vector2(20,-18),Vector2(-18,-18)]),Color("#9a754b"))
	draw_rect(Rect2(-20,-59+bob,40,12),Color("#c2a16c"))
	draw_circle(Vector2(0,-75+bob),15,Color("#d8ad86"))
	draw_arc(Vector2(0,-77+bob),15,PI,TAU,18,Color("#4b302b"),7)
	draw_circle(Vector2(6*flip,-75+bob),2,Color("#29222a"))
	var staff_end := Vector2(30*flip,-103)
	draw_line(Vector2(19*flip,-26),staff_end,Color("#6b4934"),5)
	draw_circle(staff_end,7,Color("#b6e8ff"))
	if attack_time > 0.0: draw_arc(Vector2(25*flip,-49),38,-1.0,1.0,24,Color("#d9f4ff"),7.0)
	if cast_time > 0.0: draw_circle(Vector2(32*flip,-100),18.0*(1.0-cast_time),Color(0.35,0.8,1.0,0.35))
func _mirror_points(points: PackedVector2Array, direction: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for p in points: result.append(Vector2(p.x*direction,p.y))
	return result
