extends Node2D

## Shared campaign gameplay and presentation.

const WIDTH := 1280.0
const HEIGHT := 800.0
const PLAYER_SPEED := 205.0
const PLAYER_RADIUS := 15.0
const WEAPONS := [
	{"name": "Pistol", "note": "Steady single shots", "capacity": 8, "delay": 0.22, "damage": 28, "angles": [0.0], "color": Color("ffe09a")},
	{"name": "Pulse Caster", "note": "Rapid light pulses", "capacity": 16, "delay": 0.13, "damage": 15, "angles": [0.0], "color": Color("70e5ef")},
	{"name": "Prism Blaster", "note": "Three bolts in a fan", "capacity": 5, "delay": 0.55, "damage": 16, "angles": [-0.16, 0.0, 0.16], "color": Color("d8afff")},
	{"name": "Arc Driver", "note": "Slow, heavy arc bolts", "capacity": 4, "delay": 0.65, "damage": 60, "angles": [0.0], "color": Color("8cf5be")}
]
const MISSIONS := preload("res://campaign.gd").MISSIONS
const PROGRESS_PATH := "user://campaign.cfg"
const EXIT_PAD := Vector2(1170, 410)
const PAD_RADIUS := 44.0
const GRENADE_MESSAGE := "Grenade out"

const STARTING_WEAPONS := 3
const ROOM_FLOOR := Rect2(320, 230, 640, 390)
const ROOM_EXIT := Vector2(640, 595)
const MEDKIT := Vector2(447, 330)
const ARC_DRIVER := Vector2(833, 330)
const INTERACT_RADIUS := 45.0

var inside_shelter := false
var room_pos := ROOM_EXIT
var medkit_taken := false

var mission_index := 0
var unlocked := 0
var mission: Dictionary = MISSIONS[0]
var sections: Array
var section_index := 0
var section: Dictionary
var overlay := ColorRect.new()
var actions := VBoxContainer.new()
var inventory_button := Button.new()
var save_warning := ""

var state := "playing"
var message := ""
var shake := 0.0
var fire_timer := 0.0
var reload_timer := 0.0
var invulnerable_timer := 0.0
var player_pos := Vector2(140, 660)
var player_hp := 100.0
var equipped := 0
var magazines: Array[int] = []
var player_ammo: int:
	get: return magazines[equipped]
	set(value): magazines[equipped] = value
var grenades_left := 3
var aim_angle := 0.0
var mines: Array[Dictionary] = []

var enemies: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var enemy_bullets: Array[Dictionary] = []
var grenades: Array[Dictionary] = []
var particles: Array[Dictionary] = []

var cover: Array
var shelters: Array
var trees: Array


func _ready() -> void:
	var save := ConfigFile.new()
	if save.load(PROGRESS_PATH) == OK:
		var saved = save.get_value("campaign", "unlocked", 0)
		if saved is int:
			unlocked = clampi(saved, 0, MISSIONS.size() - 1)
	var menu_layer := CanvasLayer.new()
	add_child(menu_layer)
	menu_layer.add_child(inventory_button)
	inventory_button.text = "Inventory  [I]"
	inventory_button.position = Vector2(765, 8)
	inventory_button.size = Vector2(120, 38)
	inventory_button.focus_mode = Control.FOCUS_NONE
	inventory_button.pressed.connect(_show_inventory)
	menu_layer.add_child(overlay)
	overlay.visibility_changed.connect(func(): inventory_button.visible = not overlay.visible)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.025, 0.05, 0.045, 0.93)
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(actions)
	actions.add_theme_constant_override("separation", 14)
	_start_mission(unlocked)
	state = "select"
	_show_select()


func _process(delta: float) -> void:
	if state == "playing":
		if inside_shelter:
			room_pos = (room_pos + _movement(delta)).clamp(ROOM_FLOOR.position + Vector2.ONE * PLAYER_RADIUS, ROOM_FLOOR.end - Vector2.ONE * PLAYER_RADIUS)
		else:
			_update_playing(delta)
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if state == "playing":
			match event.keycode:
				KEY_E: _interact()
				KEY_G when not inside_shelter: _throw_grenade()
				KEY_R when not inside_shelter: _reload()
				KEY_ESCAPE: _show_select()
				KEY_I: _show_inventory()
		elif state == "inventory":
			match event.keycode:
				KEY_I, KEY_ESCAPE: _resume()
				KEY_1, KEY_2, KEY_3, KEY_4: _equip(event.keycode - KEY_1)
		elif event.keycode == KEY_R and state in ["won", "lost"]:
			_start_mission(mission_index)


func _show_panel(title: String, subtitle: String) -> void:
	for child in actions.get_children():
		actions.remove_child(child)
		child.queue_free()
	overlay.show()
	for line in [title, subtitle]:
		var label := Label.new()
		label.text = line
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 56 if line == title else 20)
		actions.add_child(label)
	queue_redraw()


func _button(caption: String, callback: Callable, locked := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(320, 46)
	button.disabled = locked
	button.pressed.connect(callback)
	actions.add_child(button)
	return button


func _show_select() -> void:
	var paused := state == "playing"
	state = "select"
	_show_panel("Mission Select", "WASD  Move     Mouse  Aim / fire     G  Grenade     R  Reload     Esc  Missions")
	var resume_button: Button
	if paused:
		resume_button = _button("Resume · " + str(mission.title), _resume)
	for i in MISSIONS.size():
		var caption := "%d   %s" % [i + 1, MISSIONS[i].title]
		var button := _button(caption + ("   ·   Locked" if i > unlocked else ""), _start_mission.bind(i), i > unlocked)
		if i == unlocked:
			button.grab_focus()
	if paused:
		resume_button.grab_focus()


func _resume() -> void:
	state = "playing"
	overlay.hide()


func _show_inventory() -> void:
	if state != "playing":
		return
	state = "inventory"
	_show_panel("Inventory", "Mission paused   ·   Choose a weapon to equip and resume")
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 16)
	actions.add_child(cards)
	for slot in magazines.size():
		var weapon: Dictionary = WEAPONS[slot]
		var card := Button.new()
		card.custom_minimum_size = Vector2(240, 156)
		card.text = "%d   %s\n\n%s\n%d / %d loaded\n%s" % [
			slot + 1, weapon.name, weapon.note, magazines[slot], weapon.capacity,
			"Equipped" if slot == equipped else "Equip"]
		card.add_theme_color_override("font_color", weapon.color)
		card.pressed.connect(_equip.bind(slot))
		cards.add_child(card)
		if slot == equipped:
			card.grab_focus()
	_button("Back to mission   [I / Esc]", _resume)


func _equip(slot: int) -> void:
	if slot < 0 or slot >= magazines.size():
		return
	if slot != equipped:
		equipped = slot
		reload_timer = 0.0
		message = ""
	_resume()


func _finish(won: bool) -> void:
	state = "won" if won else "lost"
	var next := mission_index + 1
	if won and next < MISSIONS.size() and next > unlocked:
		unlocked = next
		var save := ConfigFile.new()
		save.set_value("campaign", "unlocked", unlocked)
		if save.save(PROGRESS_PATH) != OK:
			save_warning = " · Unlock saved for this session only"
	var title := "MISSION COMPLETE" if won else "MISSION FAILED"
	var detail := "%s secured" % mission.title if won else "Jack is down · %s" % mission.title
	if won and section.get("beacon", false):
		title = "CAMPAIGN COMPLETE"
		detail = "Beacon online · All four missions secured"
	_show_panel(title, detail + save_warning)
	var primary: Button
	if won and next < MISSIONS.size():
		primary = _button("Next Mission · " + str(MISSIONS[next].title), _start_mission.bind(next))
	var retry := _button("Replay" if won else "Retry Mission", _start_mission.bind(mission_index))
	var select := _button("Mission Select", _show_select)
	if not primary:
		primary = select if won else retry
	primary.grab_focus()


func _update_playing(delta: float) -> void:
	var mouse_pos := get_viewport().get_mouse_position()
	aim_angle = player_pos.angle_to_point(mouse_pos)
	fire_timer = maxf(0.0, fire_timer - delta)
	invulnerable_timer = maxf(0.0, invulnerable_timer - delta)
	shake = maxf(0.0, shake - delta * 12.0)

	if reload_timer > 0.0:
		reload_timer -= delta
		if reload_timer <= 0.0:
			reload_timer = 0.0
			player_ammo = WEAPONS[equipped].capacity
			if message == "Reloading":
				message = "" if grenades.is_empty() else GRENADE_MESSAGE

	_try_move_player(_movement(delta))

	if mouse_pos.y >= 54 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_shoot()

	_update_player_bullets(delta)
	_update_enemy_bullets(delta)
	_update_enemies(delta)
	_update_mines(delta)
	_update_grenades(delta)
	_update_particles(delta)

	if player_hp <= 0.0:
		player_hp = 0.0
		_finish(false)
	elif _living_enemies() == 0:
		if section_index + 1 < sections.size():
			if player_pos.distance_to(EXIT_PAD) <= PAD_RADIUS:
				_enter_section(section_index + 1)
		elif not section.get("beacon", false) or player_pos.distance_to(EXIT_PAD) <= PAD_RADIUS:
			_finish(true)


func _movement(delta: float) -> Vector2:
	var movement := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): movement.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): movement.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): movement.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): movement.x += 1.0
	return movement.normalized() * PLAYER_SPEED * delta


func _try_move_player(movement: Vector2) -> void:
	var next_x := player_pos + Vector2(movement.x, 0)
	if not _blocked(next_x, PLAYER_RADIUS):
		player_pos.x = next_x.x
	var next_y := player_pos + Vector2(0, movement.y)
	if not _blocked(next_y, PLAYER_RADIUS):
		player_pos.y = next_y.y


func _shoot() -> void:
	if reload_timer > 0.0 or fire_timer > 0.0:
		return
	if player_ammo <= 0:
		reload_timer = 0.7
		message = "Reloading"
		return
	player_ammo -= 1
	var weapon: Dictionary = WEAPONS[equipped]
	fire_timer = weapon.delay
	shake = 2.0
	for offset: float in weapon.angles:
		var direction := Vector2.from_angle(aim_angle + offset)
		bullets.append({"pos": player_pos + direction * 19.0, "velocity": direction * 650.0,
			"life": 0.9, "damage": weapon.damage, "color": weapon.color})
	_add_burst(player_pos + Vector2.from_angle(aim_angle) * 22.0, weapon.color, 4)


func _reload() -> void:
	if player_ammo < int(WEAPONS[equipped].capacity) and reload_timer <= 0.0:
		reload_timer = 1.0
		message = "Reloading"


func _throw_grenade() -> void:
	if grenades_left <= 0:
		return
	grenades_left -= 1
	var direction := Vector2.from_angle(aim_angle)
	var distance := minf(270.0, player_pos.distance_to(get_viewport().get_mouse_position()))
	grenades.append({"start": player_pos, "target": player_pos + direction * distance, "time": 0.0, "duration": 0.65})
	if reload_timer <= 0.0:
		message = GRENADE_MESSAGE


func _update_player_bullets(delta: float) -> void:
	for bullet in bullets:
		var previous: Vector2 = bullet["pos"]
		bullet["pos"] += bullet["velocity"] * delta
		bullet["life"] -= delta
		if _line_hits_cover(previous, bullet["pos"]):
			bullet["life"] = 0.0
			continue
		for enemy in enemies:
			if enemy["alive"] and bullet["pos"].distance_to(enemy["pos"]) < 19.0:
				enemy["hp"] -= bullet["damage"]
				bullet["life"] = 0.0
				_add_burst(enemy["pos"], Color("e7a18a"), 7)
				if enemy["hp"] <= 0.0:
					enemy["alive"] = false
					_add_burst(enemy["pos"], Color("dc6252"), 16)
	_bullets_cleanup(bullets)


func _update_enemy_bullets(delta: float) -> void:
	for bullet in enemy_bullets:
		var previous: Vector2 = bullet["pos"]
		bullet["pos"] += bullet["velocity"] * delta
		bullet["life"] -= delta
		if _line_hits_cover(previous, bullet["pos"]):
			bullet["life"] = 0.0
			continue
		if bullet["pos"].distance_to(player_pos) < PLAYER_RADIUS + 4.0:
			bullet["life"] = 0.0
			if invulnerable_timer <= 0.0:
				player_hp -= bullet["damage"]
				invulnerable_timer = 0.35
				shake = 5.0
				_add_burst(player_pos, Color("dc6252"), 7)
	_bullets_cleanup(enemy_bullets)


func _update_enemies(delta: float) -> void:
	for enemy in enemies:
		if not enemy["alive"]:
			continue
		enemy["fire_timer"] -= delta
		enemy["wander"] += delta
		var distance: float = enemy["pos"].distance_to(player_pos)
		var clear_line := not _line_hits_cover(enemy["pos"], player_pos)
		if distance < 430.0 and clear_line and enemy["fire_timer"] <= 0.0:
			var angle: float = enemy["pos"].angle_to_point(player_pos) + randf_range(-mission.spread, mission.spread)
			enemy_bullets.append({"pos": enemy["pos"], "velocity": Vector2.from_angle(angle) * 245.0, "life": 2.3, "damage": 7.0})
			enemy["fire_timer"] = randf_range(1.2, 1.9)
		elif distance > 230.0 and clear_line:
			var direction: Vector2 = enemy["pos"].direction_to(player_pos)
			var next_position: Vector2 = enemy["pos"] + direction * float(mission.speed) * delta
			if not _blocked(next_position, 16.0):
				enemy["pos"] = next_position


func _build_mines() -> void:
	mines.clear()
	var mine_count := 2
	if mission.difficulty == "medium":
		mine_count = 4
	elif mission.difficulty == "hard":
		mine_count = 6
	var positions: Array = section.get("mine_positions", [])
	var count := positions.size() if sections.size() > 1 else mini(mine_count, positions.size())
	for i in count:
		mines.append({"pos": positions[i], "active": true, "flash": 0.0})


func _update_mines(delta: float) -> void:
	for mine in mines:
		if mine["flash"] > 0.0:
			mine["flash"] = maxf(0.0, mine["flash"] - delta)
		if mine["active"] and player_pos.distance_to(mine["pos"]) < PLAYER_RADIUS + 12.0:
			mine["active"] = false
			mine["flash"] = 0.45
			player_hp -= 42.0
			invulnerable_timer = 0.6
			shake = 10.0
			message = "MINE TRIGGERED"
			_add_burst(mine["pos"], Color("e8a34d"), 28)


func _update_grenades(delta: float) -> void:
	for grenade in grenades:
		grenade["time"] += delta
		if grenade["time"] >= grenade["duration"]:
			grenade["time"] = -99.0
			var target: Vector2 = grenade["target"]
			_add_burst(target, Color("e8bd6c"), 24)
			for enemy in enemies:
				if enemy["alive"] and target.distance_to(enemy["pos"]) < 94.0:
					enemy["hp"] -= 68.0
					if enemy["hp"] <= 0.0:
						enemy["alive"] = false
			if target.distance_to(player_pos) < 54.0:
				player_hp -= 18.0
	while not grenades.is_empty() and grenades[0]["time"] == -99.0:
		grenades.pop_front()
	if grenades.is_empty() and message == GRENADE_MESSAGE:
		message = ""


func _update_particles(delta: float) -> void:
	for particle in particles:
		particle["pos"] += particle["velocity"] * delta
		particle["velocity"] *= 0.92
		particle["life"] -= delta
	while particles.size() > 0 and particles[0]["life"] <= 0.0:
		particles.pop_front()


func _bullets_cleanup(collection: Array[Dictionary]) -> void:
	for i in range(collection.size() - 1, -1, -1):
		if collection[i]["life"] <= 0.0:
			collection.remove_at(i)


func _add_burst(at: Vector2, color: Color, count: int) -> void:
	for i in count:
		particles.append({"pos": at, "velocity": Vector2.from_angle(randf() * TAU) * randf_range(30.0, 110.0), "life": randf_range(0.25, 0.6), "max_life": 0.6, "color": color})


func _living_enemies() -> int:
	var living := 0
	for enemy in enemies:
		if enemy["alive"]:
			living += 1
	return living


func _active_mines() -> int:
	var active := 0
	for mine in mines:
		if mine["active"]:
			active += 1
	return active


func _blocked(at: Vector2, radius: float) -> bool:
	if at.x < 24.0 or at.x > WIDTH - 24.0 or at.y < 66.0 or at.y > HEIGHT - 24.0:
		return true
	for rectangle in cover:
		if rectangle.grow(radius).has_point(at):
			return true
	for shelter in shelters:
		if shelter.grow(radius).has_point(at):
			return true
	return false


func _point_in_cover(at: Vector2) -> bool:
	for rectangle in cover:
		if rectangle.has_point(at):
			return true
	for shelter in shelters:
		if shelter.has_point(at):
			return true
	return false


func _line_hits_cover(from: Vector2, to: Vector2) -> bool:
	for i in 25:
		var point := from.lerp(to, float(i) / 24.0)
		if _point_in_cover(point):
			return true
	return false


func _start_mission(index: int) -> void:
	mission_index = index
	mission = MISSIONS[index]
	sections = mission.get("sections", [mission])
	overlay.hide()
	shake = 0.0
	state = "playing"
	message = ""
	player_hp = 100.0
	equipped = 0
	magazines.clear()
	inside_shelter = false
	medkit_taken = false
	for slot in STARTING_WEAPONS:
		magazines.append(WEAPONS[slot].capacity)
	grenades_left = 3
	fire_timer = 0.0
	reload_timer = 0.0
	invulnerable_timer = 0.0
	_enter_section(0)


func _enter_section(index: int) -> void:
	section_index = index
	section = sections[index]
	cover = section.cover
	shelters = section.get("shelters", [])
	trees = section.get("trees", [])
	player_pos = mission.start
	message = ""
	bullets.clear()
	enemy_bullets.clear()
	grenades.clear()
	particles.clear()
	enemies.clear()
	for i in section.guards.size():
		enemies.append({"pos": section.guards[i], "hp": 56.0, "max_hp": 56.0,
			"fire_timer": 0.8 + 0.4 * i, "wander": 0.0, "alive": true, "variant": i % 4})
	_build_mines()


func _supply_door() -> Vector2:
	var shelter: Rect2 = shelters[section.supply_shelter]
	return Vector2(shelter.get_center().x, shelter.end.y + PLAYER_RADIUS + 2)


func _near_supply_door() -> bool:
	return section.has("supply_shelter") and player_pos.distance_to(_supply_door()) <= INTERACT_RADIUS and player_pos.y >= _supply_door().y - 3


func _interact() -> void:
	if not inside_shelter:
		if _near_supply_door():
			inside_shelter = true
			room_pos = ROOM_EXIT
		return
	if room_pos.distance_to(ROOM_EXIT) <= INTERACT_RADIUS:
		inside_shelter = false
	elif room_pos.distance_to(MEDKIT) <= INTERACT_RADIUS and not medkit_taken and player_hp < 100:
		player_hp = minf(100, player_hp + 40)
		medkit_taken = true
	elif room_pos.distance_to(ARC_DRIVER) <= INTERACT_RADIUS and magazines.size() == STARTING_WEAPONS:
		magazines.append(WEAPONS[STARTING_WEAPONS].capacity)


func _draw() -> void:
	if inside_shelter:
		_draw_supply_room()
		_draw_hud()
		return
	var offset := Vector2.ZERO
	if shake > 0.0:
		offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	draw_set_transform(offset)
	_draw_background()
	for mine in mines:
		_draw_mine(mine)
	for bullet in bullets:
		draw_circle(bullet["pos"], 3.0, bullet["color"])
	for bullet in enemy_bullets:
		draw_circle(bullet["pos"], 3.0, Color("e58d70"))
	for grenade in grenades:
		if grenade["time"] >= 0.0:
			var progress: float = minf(1.0, grenade["time"] / grenade["duration"])
			var position: Vector2 = grenade["start"].lerp(grenade["target"], progress)
			position.y -= sin(progress * PI) * 35.0
			draw_circle(position, 7.0, Color("1b211c"))
			draw_arc(position, 8.0, 0.0, TAU, 16, Color("e8bd6c"), 1.0)
	for particle in particles:
		var alpha: float = maxf(0.0, particle["life"] / particle["max_life"])
		draw_circle(particle["pos"], 3.0, Color(particle["color"], alpha))
	for enemy in enemies:
		_draw_actor(enemy["pos"], _enemy_color(int(enemy["variant"])), enemy["alive"], false, enemy["hp"], enemy["max_hp"])
	_draw_actor(player_pos, Color("f0d198") if invulnerable_timer > 0.0 else Color("5fb5c8"), true, true, 0.0, 0.0)
	draw_set_transform(Vector2.ZERO)
	if section.has("supply_shelter"):
		var door := _supply_door()
		if state == "playing" and _near_supply_door():
			_draw_sign(door + Vector2(0, 42), "[E]  Enter supply room")
	_draw_hud()


func _draw_sign(at: Vector2, caption: String) -> void:
	draw_rect(Rect2(at - Vector2(118, 20), Vector2(236, 28)), Color("172820"))
	draw_string(ThemeDB.fallback_font, at - Vector2(118, 0), caption, HORIZONTAL_ALIGNMENT_CENTER, 236, 16, Color("c4efcf"))


func _draw_supply_room() -> void:
	draw_rect(Rect2(0, 0, WIDTH, HEIGHT), Color("16221f"))
	draw_rect(ROOM_FLOOR.grow(14), Color("776e55"))
	draw_rect(ROOM_FLOOR, Color("38433d"))
	for y in range(240, 620, 32):
		draw_line(Vector2(320, y), Vector2(960, y), Color("46514a"))
	draw_string(ThemeDB.fallback_font, Vector2(320, 165), "OUTPOST  /  SUPPLY ROOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("e9dec4"))
	draw_string(ThemeDB.fallback_font, Vector2(320, 198), "Approach supplies, then press E to collect.", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("b2beb0"))
	for at: Vector2 in [MEDKIT, ARC_DRIVER]:
		draw_rect(Rect2(at - Vector2(48, 24), Vector2(96, 48)), Color("25322e"))
		draw_rect(Rect2(at - Vector2(48, 24), Vector2(96, 48)), Color("9a916e"), false, 2)
	if not medkit_taken:
		draw_rect(Rect2(MEDKIT - Vector2(18, 13), Vector2(36, 26)), Color("bb674f"))
		draw_rect(Rect2(MEDKIT - Vector2(4, 9), Vector2(8, 18)), Color("fff2d9"))
		draw_rect(Rect2(MEDKIT - Vector2(10, 3), Vector2(20, 6)), Color("fff2d9"))
	if magazines.size() == STARTING_WEAPONS:
		draw_line(ARC_DRIVER - Vector2(22, 1), ARC_DRIVER + Vector2(24, -3), Color("8cf5be"), 7)
		draw_line(ARC_DRIVER - Vector2(7, 1), ARC_DRIVER - Vector2(12, -12), Color("aa966b"), 6)
	var med_label := "Empty case" if medkit_taken else "Medkit  +40 HP"
	if not medkit_taken and room_pos.distance_to(MEDKIT) <= INTERACT_RADIUS:
		med_label = "Health full" if player_hp >= 100 else "[E]  Use medkit"
	_draw_sign(MEDKIT + Vector2(0, 55), med_label)
	var arc_label := "Arc Driver in inventory" if magazines.size() > STARTING_WEAPONS else "Arc Driver"
	if magazines.size() == STARTING_WEAPONS and room_pos.distance_to(ARC_DRIVER) <= INTERACT_RADIUS:
		arc_label = "[E]  Take Arc Driver"
	_draw_sign(ARC_DRIVER + Vector2(0, 55), arc_label)
	draw_rect(Rect2(ROOM_EXIT + Vector2(-38, 22), Vector2(76, 15)), Color("9dc6a4"))
	_draw_sign(ROOM_EXIT + Vector2(0, 68), "[E]  Return to Outpost" if room_pos.distance_to(ROOM_EXIT) <= INTERACT_RADIUS else "Exit to Outpost")
	_draw_actor(room_pos, Color("5fb5c8"), true, true, player_hp, 100)


func _draw_background() -> void:
	var outpost: bool = mission.get("outpost_palette", false)
	draw_rect(Rect2(0, 0, WIDTH, HEIGHT), mission.get("ground", Color("24372d")))
	for i in range(90):
		var x := fmod(float(i * 173), WIDTH)
		var y := 54.0 + fmod(float(i * 97), HEIGHT - 54.0)
		draw_rect(Rect2(x, y, 2, 2), Color("747950") if outpost else Color("2b4335"))
	for x in range(30, int(WIDTH) - 30, 48):
		draw_line(Vector2(x, 58), Vector2(x, HEIGHT - 15), Color(0.57, 0.64, 0.48, 0.16), 1.0)
	for y in range(76, int(HEIGHT), 48):
		draw_line(Vector2(22, y), Vector2(WIDTH - 22, y), Color(0.57, 0.64, 0.48, 0.16), 1.0)
	draw_rect(Rect2(18, 52, WIDTH - 36, HEIGHT - 70), Color(0.04, 0.07, 0.06, 0.24), true)
	draw_rect(Rect2(18, 52, WIDTH - 36, HEIGHT - 70), Color("607362"), false, 1.0)
	for tree in trees:
		draw_circle(tree + Vector2(3, 7), 23.0, Color("14271e"))
		draw_circle(tree, 20.0, Color("31553c"))
		draw_circle(tree + Vector2(-6, -7), 11.0, Color("47724d"))
		draw_rect(Rect2(tree.x - 3, tree.y + 17, 6, 14), Color("5e6849"))
	for rectangle in cover:
		var is_ruin: bool = rectangle.size.x > 150.0
		var masonry := Color("817b70") if outpost else Color("665e4c")
		draw_rect(rectangle, masonry if is_ruin else Color("806e4c"), true)
		draw_rect(rectangle, Color("a08a61"), false, 1.0)
		for x in range(int(rectangle.position.x + 9), int(rectangle.end.x - 5), 26):
			draw_rect(Rect2(x, rectangle.position.y + 7, 12, 7), Color(0.09, 0.11, 0.09, 0.25))
		if is_ruin:
			draw_rect(Rect2(rectangle.position + Vector2(28, rectangle.size.y - 30), Vector2(44, 30)), Color("25362b"), true)
			draw_rect(Rect2(rectangle.position + Vector2(105, 31), Vector2(28, 38)), Color("25362b"), true)
	for i in shelters.size():
		var shelter: Rect2 = shelters[i]
		draw_rect(shelter, Color("767168") if outpost else Color("514f43"), true)
		draw_rect(shelter, Color("aaa396") if outpost else Color("b09868"), false, 2.0)
		draw_colored_polygon(PackedVector2Array([
		Vector2(shelter.position.x - 8, shelter.position.y),
		Vector2(shelter.end.x + 8, shelter.position.y),
		Vector2(shelter.end.x - 10, shelter.position.y - 22),
		Vector2(shelter.position.x + 14, shelter.position.y - 22)
		]), Color("948d81") if outpost else Color("786344"))
		var doorway := Rect2(shelter.position + Vector2(shelter.size.x * 0.42, shelter.size.y - 42), Vector2(28, 42))
		draw_rect(doorway, Color("303331") if outpost else Color("26332a"))
		draw_rect(Rect2(shelter.position + Vector2(18, 25), Vector2(24, 18)), Color("26332a"), true)
		draw_rect(Rect2(shelter.position + Vector2(shelter.size.x - 42, 25), Vector2(24, 18)), Color("26332a"), true)
		var sign := "SUPPLIES" if i == section.get("supply_shelter", -1) else "SHELTER"
		if i == section.get("supply_shelter", -1):
			var handle := doorway.get_center() + Vector2(4, 1)
			draw_circle(handle, 4.5, Color.WHITE)
			draw_line(handle, handle + Vector2(-13, 0), Color.WHITE, 4.5)
		draw_string(ThemeDB.fallback_font, shelter.position + Vector2(12, -30), sign, HORIZONTAL_ALIGNMENT_LEFT, -1, 13 if outpost else 10, Color("f0eee5") if outpost else Color("d7b06b"))
	draw_string(ThemeDB.fallback_font, Vector2(920, 82), str(mission.title).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("d7b06b"))
	if sections.size() > 1:
		_draw_relay_pad()


func _draw_relay_pad() -> void:
	var online := _living_enemies() == 0
	var light := Color("80e4bf") if online else Color("ddac65")
	draw_circle(EXIT_PAD, PAD_RADIUS, Color("1a282b"))
	draw_arc(EXIT_PAD, PAD_RADIUS, 0, TAU, 48, light, 3.0, true)
	var foot := EXIT_PAD + Vector2(0, 16)
	var top := EXIT_PAD - Vector2(0, 24)
	draw_line(foot - Vector2(13, 0), top, light, 2)
	draw_line(foot + Vector2(13, 0), top, light, 2)
	draw_line(foot - Vector2(9, 9), foot + Vector2(9, -9), light, 2)
	draw_circle(top, 4, light)
	for i in sections.size():
		var lit := i < section_index or (online and i == section_index)
		draw_circle(foot + Vector2((i - 1) * 12, 12), 3, light if lit else Color("505d60"))
	var caption := "LOCKED"
	if online:
		caption = "RESTORE BEACON" if section.get("beacon", false) else "ENTER GATE"
	draw_string(ThemeDB.fallback_font, EXIT_PAD + Vector2(-95, 66), caption, HORIZONTAL_ALIGNMENT_CENTER, 190, 15, light)


func _draw_mine(mine: Dictionary) -> void:
	var position: Vector2 = mine["pos"]
	if mine["active"]:
		if mission.get("outpost_palette", false):
			draw_circle(position, 16, Color("302a21"), true, -1, true)
			for stripe in 6:
				var angle := stripe * TAU / 6.0
				draw_arc(position, 13, angle, angle + TAU / 10.0, 8, Color("ffbf39"), 5, true)
			draw_circle(position, 8, Color("ffbf39"))
			draw_string(ThemeDB.fallback_font, position + Vector2(-7, 5), "!", HORIZONTAL_ALIGNMENT_CENTER, 14, 14, Color("302a21"))
			return
		draw_circle(position, 11.0, Color("3d3326"))
		draw_circle(position, 7.0, Color("b56e35"))
		draw_arc(position, 14.0, 0.0, TAU, 16, Color("efb04f"), 2.0)
		for angle in [0.0, PI / 2.0, PI, PI * 1.5]:
			draw_line(position + Vector2.from_angle(angle) * 11.0, position + Vector2.from_angle(angle) * 16.0, Color("efb04f"), 2.0, true)
		draw_string(ThemeDB.fallback_font, position + Vector2(-4, 4), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("251c13"))
	else:
		draw_circle(position, 10.0, Color("2a2924"))
		if mine["flash"] > 0.0:
			draw_arc(position, 20.0 + mine["flash"] * 25.0, 0.0, TAU, 24, Color(1.0, 0.68, 0.22, mine["flash"] / 0.45), 4.0)


func _draw_actor(at: Vector2, color: Color, alive: bool, is_player: bool, hp: float, max_hp: float) -> void:
	if not alive:
		return
	var scale := 1.0 if is_player else 1.05
	var facing := aim_angle if is_player else at.angle_to_point(player_pos)
	draw_set_transform(at, facing, Vector2(scale, scale))
	var skin := Color("c7a66d") if is_player else Color("dca18a")
	var seam := Color("202827")
	_draw_ellipse(Vector2(-1, 3), 14, 12, Color(0, 0, 0, 0.28))
	# A staggered stance leaves a toe and a heel visible from above.
	draw_line(Vector2(-11, -6), Vector2(-5, -6), seam, 6, true)
	draw_line(Vector2(3, 6), Vector2(10, 6), seam, 6, true)
	draw_line(Vector2(7, 6), Vector2(10, 6), Color("697068"), 3, true)
	draw_line(Vector2(1, -8), Vector2(9, -7), color.darkened(0.12), 6, true)
	draw_line(Vector2(9, -7), Vector2(14, -3), skin, 4, true)
	draw_line(Vector2(1, 8), Vector2(10, 9), color.darkened(0.12), 6, true)
	draw_line(Vector2(10, 9), Vector2(15, 3), skin, 4, true)
	if is_player:
		# The jacket flares at the shoulders and narrows to a short hem.
		draw_colored_polygon(PackedVector2Array([
			Vector2(-9, -6), Vector2(-2, -11), Vector2(5, -9),
			Vector2(6, 8), Vector2(-2, 11), Vector2(-9, 6)
		]), color)
		draw_line(Vector2(-7, -6), Vector2(-7, 6), color.darkened(0.35), 3)
		_draw_ellipse(Vector2(-9, 0), 6, 7, seam)
		_draw_ellipse(Vector2(-10, 0), 4.5, 6, Color("b2b29b"))
		draw_line(Vector2(-11, -4), Vector2(-11, 4), Color("707564"), 2)
		if mission.get("outpost_palette", false):
			draw_line(Vector2(-3, -9), Vector2(2, -9), Color("46bcff"), 5, true)
	else:
		draw_rect(Rect2(-8, -9, 14, 18), color.darkened(0.3))
		for side in [-1, 1]:
			var y: int = 10 * side
			draw_rect(Rect2(-6, y - 4, 12, 8), seam)
			draw_rect(Rect2(-5, y - 3, 10, 6), color.lightened(0.2))
			draw_line(Vector2(-4, y + side * 2), Vector2(4, y + side * 2), color.lightened(0.46), 2)
	# Face and helmet brim point along the same local +X axis as the gear.
	_draw_ellipse(Vector2(5, 0), 6, 5, skin)
	draw_circle(Vector2(2, 0), 6.5, seam, true, -1, true)
	draw_circle(Vector2(2, 0), 5.5, Color("43686b") if is_player else color.darkened(0.18), true, -1, true)
	draw_line(Vector2(6, -4), Vector2(6, 4), seam, 2, true)
	# Weapon silhouette aligned with the facing direction.
	draw_line(Vector2(13, -1), Vector2(23, -1), Color("242c27"), 4.0, true)
	draw_line(Vector2(16, -1), Vector2(14, 4), Color("242c27"), 3.0, true)
	if is_player and equipped != 0:
		draw_rect(Rect2(12, -4, 14, 6), WEAPONS[equipped].color)
		if equipped == 2:
			draw_line(Vector2(21, -2), Vector2(27, -6), WEAPONS[equipped].color, 3.0)
			draw_line(Vector2(21, 0), Vector2(27, 4), WEAPONS[equipped].color, 3.0)
	draw_set_transform(Vector2.ZERO)
	if not is_player:
		draw_rect(Rect2(at.x - 20, at.y - 28, 40, 4), Color("281f1d"), true)
		draw_rect(Rect2(at.x - 20, at.y - 28, 40.0 * maxf(0.0, hp / max_hp), 4), Color("d06455"), true)


func _enemy_color(variant: int) -> Color:
	var palette := [Color("b45048"), Color("9c5c46"), Color("a04b5a"), Color("8f6040")]
	return palette[clampi(variant, 0, palette.size() - 1)]


func _draw_ellipse(center: Vector2, radius_x: float, radius_y: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 32:
		var angle := TAU * float(i) / 32.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_colored_polygon(points, color)


func _draw_hud() -> void:
	draw_rect(Rect2(0, 0, WIDTH, 54), Color(0.04, 0.07, 0.06, 0.88), true)
	draw_string(ThemeDB.fallback_font, Vector2(24, 23), "JACK · %02d" % (mission_index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("e8eee8"))
	draw_string(ThemeDB.fallback_font, Vector2(24, 42), str(mission.objective).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("aab7aa"))
	draw_rect(Rect2(96, 14, 130, 9), Color("25372f"), true)
	draw_rect(Rect2(96, 14, 130.0 * player_hp / 100.0, 9), Color("7ac58d") if player_hp > 35.0 else Color("d06455"), true)
	draw_string(ThemeDB.fallback_font, Vector2(232, 23), "%d HP" % ceili(player_hp), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("e8eee8"))
	var weapon: Dictionary = WEAPONS[equipped]
	draw_string(ThemeDB.fallback_font, Vector2(605, 23), "%s  %d/%d" % [str(weapon.name).to_upper(), player_ammo, weapon.capacity], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, weapon.color)
	draw_string(ThemeDB.fallback_font, Vector2(620, 42), "GRENADES  %d" % grenades_left, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("aab7aa"))
	draw_string(ThemeDB.fallback_font, Vector2(900, 23), "HOSTILES  %d" % _living_enemies(), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("aab7aa"))
	draw_string(ThemeDB.fallback_font, Vector2(900, 42), "MINES  %d · %s" % [_active_mines(), str(mission.difficulty).to_upper()], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("efb04f"))
	if not message.is_empty():
		draw_string(ThemeDB.fallback_font, Vector2(420, 35), message, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("f0d198"))
	if sections.size() > 1:
		draw_string(ThemeDB.fallback_font, Vector2(1040, 23), "%d/%d · %s" % [section_index + 1, sections.size(), section.name], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("e8eee8"))
		var prompt := "Clear this section"
		if _living_enemies() == 0:
			prompt = "Reach the beacon →" if section.get("beacon", false) else "Reach the east gate →"
		draw_string(ThemeDB.fallback_font, Vector2(1040, 42), prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("d7b06b"))
