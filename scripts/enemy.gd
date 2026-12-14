extends CharacterBody2D
class_name RealmEnemy
signal defeated(enemy: Node2D)
signal player_hit(amount: int)
var is_boss := false
var zone := 0
var health := 70
var phase := 0.0
var target: CharacterBody2D
var attack_cooldown := 0.0
var facing := -1
var gravity := 1500.0
var move_speed := 105.0

func _ready() -> void:
	health = 450 if is_boss else 70 + zone * 35
	if is_boss:
		scale = Vector2.ONE * 1.65
		move_speed = 75.0
	collision_layer = 2
	collision_mask = 1
	var collision := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 15.0
	capsule.height = 58.0
	collision.shape = capsule
	add_child(collision)

func _physics_process(delta: float) -> void:
	phase += delta * 3.0
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if is_instance_valid(target):
		var dx := target.global_position.x - global_position.x
		var dy := absf(target.global_position.y - global_position.y)
		if absf(dx) > 48.0:
			facing = 1 if dx > 0.0 else -1
			velocity.x = move_toward(velocity.x, facing * move_speed, move_speed * 4.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 6.0 * delta)
			if dy < 80.0 and attack_cooldown <= 0.0:
				player_hit.emit(12 if is_boss else 6)
				attack_cooldown = 1.4 if is_boss else 1.8
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
	if not is_on_floor():
		velocity.y += gravity * delta
	move_and_slide()
	queue_redraw()

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		defeated.emit(self)

func _draw() -> void:
	var bob := sin(phase) * 2.0
	var body_color: Color = [Color("#63804c"),Color("#5b465e"),Color("#a16c42"),Color("#9aa9b9")][clampi(zone, 0, 3)]
	if is_boss:
		body_color = Color("#8f3448")
	draw_circle(Vector2(0, 25), 21, Color(0,0,0,0.22))
	draw_colored_polygon(PackedVector2Array([Vector2(-16,-10+bob),Vector2(15,-10+bob),Vector2(21,18),Vector2(-20,18)]), body_color)
	draw_circle(Vector2(0,-21+bob), 14, body_color.lightened(0.18))
	draw_circle(Vector2(-5,-22+bob), 2.5, Color("#ffe4b4"))
	draw_circle(Vector2(6,-22+bob), 2.5, Color("#ffe4b4"))
	if is_boss:
		draw_line(Vector2(-12,-32),Vector2(-24,-49),Color("#e3b76e"),5)
		draw_line(Vector2(12,-32),Vector2(24,-49),Color("#e3b76e"),5)
		draw_rect(Rect2(-32,-59,64,5),Color("#4b1e2a"))
		draw_rect(Rect2(-32,-59,64.0*maxf(health,0)/450.0,5),Color("#e34e58"))
