extends SceneTree

var failures := 0
var game

func _initialize() -> void:
	call_deferred("_run")


func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: ", label)


func press(code: Key, repeat := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	event.echo = repeat
	game._unhandled_input(event)


func finish_outpost() -> void:
	# Seed a clear firing lane to test normal bullet damage and the win transition.
	for enemy in game.enemies:
		enemy.pos = Vector2(200, 730)
	game.player_pos = Vector2(160, 730)
	game.aim_angle = 0
	for shot in 8:
		game.fire_timer = 0
		game._shoot()
		game._update_player_bullets(0.032)
		if game._living_enemies() == 0:
			break
	game._process(0)
	check(game.state == "won", "mission completes through its usual combat outcome")


func _run() -> void:
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.unlocked = 3  # Avoid touching the tester's saved campaign unlocks.
	game._start_mission(1)
	press(KEY_E)
	check(not game.inside_shelter, "E away from door does nothing")
	var upper_shelter: Rect2 = game.shelters[0]
	game.player_pos = Vector2(upper_shelter.get_center().x, upper_shelter.end.y + game.PLAYER_RADIUS + 2)
	press(KEY_E)
	check(not game.inside_shelter, "upper shelter stays closed at its door")
	game._show_inventory()
	press(KEY_4)
	check(game.state == "inventory" and game.equipped == 0, "locked weapon inaccessible")
	press(KEY_I)
	game.player_pos = game._supply_door()
	game.enemy_bullets.append({"pos": game.player_pos, "velocity": Vector2.ZERO, "life": 1.0, "damage": 7})
	game._update_enemy_bullets(0)
	check(game.player_hp == 93, "real damage before visiting")
	game._shoot()
	var enemies_before = game.enemies.duplicate(true)
	var bullets_before = game.bullets.duplicate(true)
	var return_position: Vector2 = game.player_pos
	press(KEY_E)
	press(KEY_E, true)
	game._process(0.75)
	check(game.inside_shelter and game.enemies == enemies_before and game.bullets == bullets_before, "held entry key and frozen encounter")
	press(KEY_ESCAPE)
	game._resume()
	check(game.inside_shelter, "menu resumes in room")
	press(KEY_E)
	check(not game.inside_shelter and game.player_pos == return_position, "immediate exit at original door")
	press(KEY_E)
	game.room_pos = game.MEDKIT
	press(KEY_E)
	check(game.medkit_taken and game.player_hp == 100, "medkit heals up to cap")
	game.room_pos = game.ARC_DRIVER
	press(KEY_E)
	press(KEY_E)
	check(game.magazines == [7, 16, 5, 4], "single new magazine")
	game._show_inventory()
	press(KEY_4)
	check(game.equipped == 3 and game.inside_shelter, "equip acquired weapon from inventory")
	game.room_pos = game.ROOM_EXIT
	press(KEY_E)
	check(game.enemies == enemies_before and game.player_pos == return_position, "exterior preserved")
	game.fire_timer = 0
	game._shoot()
	check(game.player_ammo == 3 and game.bullets.back().damage == 60, "fire collected weapon outside")
	press(KEY_E)
	game.player_hp = 90
	game.room_pos = game.MEDKIT
	press(KEY_E)
	check(game.player_hp == 90, "medkit cannot be farmed")
	game.room_pos = game.ARC_DRIVER
	press(KEY_E)
	check(game.magazines.size() == 4 and game.player_ammo == 3, "no weapon or ammo duplication")
	game.room_pos = game.ROOM_EXIT
	press(KEY_E)
	game._show_inventory()
	press(KEY_1)
	game._reload()
	game._process(1.01)
	finish_outpost()
	press(KEY_R)
	check(game.magazines == [8, 16, 5] and not game.medkit_taken and not game.inside_shelter, "retry resets loot")
	finish_outpost()
	game._start_mission(2)
	press(KEY_E)
	check(not game.inside_shelter, "other missions unaffected")
	print("Shelter regression failures: ", failures)
	quit(1 if failures else 0)
