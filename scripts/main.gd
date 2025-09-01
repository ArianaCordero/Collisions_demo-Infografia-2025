extends Node2D

@onready var door: Area2D = $Door
@onready var enemies_vulnerable := false

var lives: int = 3
var gem_time_left: float = 0.0
var gem_timer: Timer

func _ready() -> void:
	$Key.collected.connect(on_key_collected)

	if $Player.has_signal("hurt"):
		$Player.hurt.connect(_on_player_hurt)

	var hud := CanvasLayer.new()
	hud.name = "HUD"
	add_child(hud)

	var life_label := Label.new()
	life_label.name = "LifeLabel"
	life_label.text = "Vidas: %d" % lives
	life_label.position = Vector2(8, 8)
	hud.add_child(life_label)

	var gem_label := Label.new()
	gem_label.name = "GemLabel"
	gem_label.text = "Gema: ---"
	gem_label.position = Vector2(8, 28)
	hud.add_child(gem_label)

	gem_timer = Timer.new()
	gem_timer.one_shot = true
	add_child(gem_timer)
	gem_timer.timeout.connect(_on_gem_timeout)

func on_key_collected():
	door.open()

func _on_door_entered() -> void:
	$WinLabel.text = "Ganasteee"
	$WinLabel.visible = true

func _on_door_door_entered() -> void:
	$WinLabel.text = "Ganasteee"
	$WinLabel.visible = true

func _on_gem_collected() -> void:
	enemies_vulnerable = true
	get_tree().call_group("enemies", "set_vulnerable", true)
	print("Tomaste la gema, ahora puedes matar a tus enemigos")

	gem_time_left = 5.0
	gem_timer.start(5.0)
	if has_node("HUD/GemLabel"):
		get_node("HUD/GemLabel").text = "Gema: 5.0s"

func _process(delta: float) -> void:
	if gem_time_left > 0.0:
		gem_time_left = max(0.0, gem_time_left - delta)
		if has_node("HUD/GemLabel"):
			get_node("HUD/GemLabel").text = "Gema: %.1fs" % gem_time_left
	if gem_time_left == 0.0 and enemies_vulnerable:
		_on_gem_timeout()

func _on_gem_timeout() -> void:
	enemies_vulnerable = false
	get_tree().call_group("enemies", "set_vulnerable", false)
	if has_node("HUD/GemLabel"):
		get_node("HUD/GemLabel").text = "Gema: ---"

func _on_player_hurt() -> void:
	lives -= 1
	if has_node("HUD/LifeLabel"):
		get_node("HUD/LifeLabel").text = "Vidas: %d" % lives
	if lives <= 0:
		get_tree().reload_current_scene()
