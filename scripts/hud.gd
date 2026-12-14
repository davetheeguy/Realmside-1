extends Control

var zone_name := "Goldshire"
var level := 1
var xp := 0
var gold := 0
var health := 100
var mana := 100
var message := ""
var message_time := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func update_display(zone: String, player_level: int, player_xp: int, player_gold: int, player_health: int, player_mana: int, status: String, status_time: float) -> void:
	zone_name = zone
	level = player_level
	xp = player_xp
	gold = player_gold
	health = player_health
	mana = player_mana
	message = status
	message_time = status_time
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(20,18,390,100),Color(0.035,0.045,0.06,0.84),true)
	draw_string(ThemeDB.fallback_font,Vector2(38,48),"REALMSIDE  •  " + zone_name,HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#f1dfb7"))
	draw_string(ThemeDB.fallback_font,Vector2(38,78),"Level %d   XP %d   Gold %d" % [level,xp,gold],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#e8e2d2"))
	draw_rect(Rect2(38,88,145,10),Color("#552c31"),true)
	draw_rect(Rect2(38,88,145.0*health/100.0,10),Color("#d45b55"),true)
	draw_rect(Rect2(195,88,145,10),Color("#243c5b"),true)
	draw_rect(Rect2(195,88,145.0*mana/100.0,10),Color("#5a9dd8"),true)
	if message_time > 0.0:
		draw_rect(Rect2(430,22,500,48),Color(0.04,0.05,0.07,0.75),true)
		draw_string(ThemeDB.fallback_font,Vector2(450,52),message,HORIZONTAL_ALIGNMENT_LEFT,470,17,Color("#fff0cc"))
	draw_string(ThemeDB.fallback_font,Vector2(30,685),"Xbox: Left Stick/D-pad move • A jump • X attack • Y cast • B interact",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#e4e4dc"))
