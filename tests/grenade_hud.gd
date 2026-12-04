extends SceneTree

var game
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: ", game.mission.title, " · ", label)


func press(key: Key) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = key
	game._unhandled_input(event)


func test_throws(index: int) -> void:
	game._start_mission(index)
	press(KEY_G)
	game._process(0.60)
	check(game.message == "Grenade out" and game.grenades.size() == 1, "single grenade in flight")
	game._process(0.06)
	check(game.message == "" and game.grenades.is_empty(), "single burst clears the HUD")

	press(KEY_G)
	game._process(0.20)
	press(KEY_G)
	game._process(0.46)
	check(game.message == "Grenade out" and game.grenades.size() == 1, "second throw outlasts first burst")
	press(KEY_G)
	check(game.grenades_left == 0 and game.grenades.size() == 1, "empty supply rejects extra throw")
	game._process(0.20)
	check(game.message == "" and game.grenades.is_empty(), "last burst clears the HUD on time")


func _run() -> void:
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.unlocked = 3
	for index in game.MISSIONS.size():
		test_throws(index)

	game._start_mission(0)
	game._shoot()
	press(KEY_G)
	press(KEY_R)
	game._process(0.66)
	check(game.message == "Reloading" and game.player_ammo == 7, "burst preserves active reload")
	game._process(0.35)
	check(game.message == "" and game.player_ammo == 8, "reload clears on completion")

	game._shoot()
	press(KEY_R)
	game._process(0.80)
	press(KEY_G)
	check(game.message == "Reloading", "throw during reload preserves the indicator")
	game._process(0.21)
	check(game.message == "Grenade out", "airborne grenade is visible when reload finishes")
	game._process(0.45)
	check(game.message == "" and game.grenades.is_empty(), "throw during reload clears at burst")

	game._start_mission(1)
	press(KEY_G)
	game.player_pos = game.mines[0].pos
	game._process(0.66)
	check(game.message == "MINE TRIGGERED", "burst preserves newer mine warning")
	game._start_mission(0)
	check(game.message == "" and game.grenades.is_empty() and game.grenades_left == 3, "fresh attempt resets HUD and supply")
	print("Grenade HUD regression failures: ", failures)
	quit(1 if failures else 0)
