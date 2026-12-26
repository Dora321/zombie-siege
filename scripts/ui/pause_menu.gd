extends Control
## 暂停菜单。树暂停时自身继续处理输入。

var game: Node

@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton
@onready var music_button: Button = %MusicButton
@onready var sfx_button: Button = %SfxButton
@onready var shake_button: Button = %ShakeButton
@onready var auto_aim_button: Button = %AutoAimButton
@onready var auto_fire_button: Button = %AutoFireButton
@onready var quit_button: Button = %QuitButton


func setup(g: Node) -> void:
	game = g
	visible = false
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	resume_button.pressed.connect(close)
	restart_button.pressed.connect(_restart)
	quit_button.pressed.connect(_to_title)
	music_button.pressed.connect(_toggle_music)
	sfx_button.pressed.connect(_toggle_sfx)
	shake_button.pressed.connect(_toggle_shake)
	auto_aim_button.pressed.connect(_toggle_auto_aim)
	auto_fire_button.pressed.connect(_toggle_auto_fire)
	_refresh_labels()


func open() -> void:
	if get_tree().paused:
		return
	Mobile.clear_controls()
	visible = true
	get_tree().paused = true
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var touch := Mobile.is_touch()
	var touch_input := Mobile.show_touch_overlay()
	for b: Button in [resume_button, restart_button, music_button, sfx_button, shake_button, auto_aim_button, auto_fire_button, quit_button]:
		b.focus_mode = Control.FOCUS_NONE if touch_input else Control.FOCUS_ALL
		b.custom_minimum_size.y = 22.0 if touch else 19.0
	_refresh_labels()
	queue_redraw()
	if not touch_input:
		resume_button.grab_focus()
	Sfx.play("ui_click")


func close() -> void:
	visible = false
	get_tree().paused = false
	Sfx.play("ui_click")


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause") and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()


func _refresh_labels() -> void:
	music_button.text = "音乐：" + ("开" if Save.music_on else "关")
	sfx_button.text = "音效：" + ("开" if Save.sfx_on else "关")
	shake_button.text = "屏幕震动：" + ("开" if Save.shake_on else "关")
	auto_aim_button.visible = Mobile.is_touch()
	auto_aim_button.text = "自动瞄准：" + ("开" if Save.auto_aim_on else "关")
	auto_fire_button.visible = Mobile.is_touch()
	auto_fire_button.text = "自动开火：" + ("开" if Save.auto_fire_on else "关")


func _toggle_music() -> void:
	Save.music_on = not Save.music_on
	Save.save_all()
	Sfx.refresh_music()
	_refresh_labels()


func _toggle_sfx() -> void:
	Save.sfx_on = not Save.sfx_on
	Save.save_all()
	Sfx.play("ui_click")
	_refresh_labels()


func _toggle_shake() -> void:
	Save.shake_on = not Save.shake_on
	Save.save_all()
	_refresh_labels()


func _toggle_auto_aim() -> void:
	Save.auto_aim_on = not Save.auto_aim_on
	Save.save_all()
	Sfx.play("ui_click")
	_refresh_labels()


func _toggle_auto_fire() -> void:
	Save.auto_fire_on = not Save.auto_fire_on
	Save.save_all()
	Sfx.play("ui_click")
	_refresh_labels()


func _restart() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _to_title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/title.tscn")


func _draw() -> void:
	if not visible or game == null or game.perks.is_empty():
		return
	var names: Array[String] = []
	for pid: String in game.perks:
		if GameData.PERKS.has(pid):
			names.append(String(GameData.PERKS[pid]["name"]))
	var line := "已选改装(%d)：" % names.size() + " · ".join(names)
	var bar := Rect2(8.0, size.y - 22.0, size.x - 16.0, 18.0)
	draw_rect(bar, Color(0.06, 0.05, 0.09, 0.88))
	draw_rect(bar, Color("#8a6a3a"), false, 1.0)
	Art.draw_text(self, line, Vector2(size.x * 0.5, size.y - 19.0), 12, Color("#ffe080"), 1)
