extends Node2D
class_name RealmEnemy
signal defeated(enemy: Node2D)
var is_boss := false
var zone := 0
var health := 70
var phase := 0.0
func _ready() -> void:
	health = 450 if is_boss else 70 + zone * 35
	scale = Vector2.ONE * (1.8 if is_boss else 1.0)
func _process(delta: float) -> void:
	phase += delta * 3.0
	queue_redraw()
func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0: defeated.emit(self)
func _draw() -> void:
	var bob := sin(phase)*3.0
	var body_color: Color = [Color("#63804c"),Color("#5b465e"),Color("#a16c42"),Color("#9aa9b9")][zone]
	if is_boss: body_color = Color("#8f3448")
	draw_circle(Vector2.ZERO,22,Color(0,0,0,0.22))
	draw_colored_polygon(PackedVector2Array([Vector2(-16,-18+bob),Vector2(15,-18+bob),Vector2(21,10),Vector2(-20,10)]),body_color)
	draw_circle(Vector2(0,-29+bob),14,body_color.lightened(0.18))
	draw_circle(Vector2(-5,-30+bob),2.5,Color("#ffe4b4"))
	draw_circle(Vector2(6,-30+bob),2.5,Color("#ffe4b4"))
	if is_boss:
		draw_line(Vector2(-12,-40),Vector2(-24,-57),Color("#e3b76e"),5)
		draw_line(Vector2(12,-40),Vector2(24,-57),Color("#e3b76e"),5)
		draw_rect(Rect2(-32,-67,64,5),Color("#4b1e2a"))
		draw_rect(Rect2(-32,-67,64.0*maxf(health,0)/450.0,5),Color("#e34e58"))
