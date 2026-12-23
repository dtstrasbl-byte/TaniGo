extends Node2D

# =====================================================================
# TANIGO FARM — GODOT 3.5.3 HD EDITION
# Game Simulasi Bertani 2D, Hama Tikus Sawah (3 Kesempatan Ladang),
# Cerita Pengantar Warisan Kakek, & Edukasi SDGs (2, 8, 12, 15)
# =====================================================================

const SAVE_PATH = "user://tanigo_farm_save.json"

var state = "splash" # splash, menu, intro, playing, won, lost
var splash_timer = 1.8
var intro_page = 0

var current_day = 1
var time_minutes = 360.0 # 06:00 pagi
var money = 500
var energy = 100
var farm_chances = 3     # 3 Kesempatan Ladang (Hama Tikus Sawah)
var max_water = 10
var current_water = 10
var hoe_upgraded = false
var water_upgraded = false
var endless_mode = false
var is_raining = false
var daily_bonus_crop = "padi"

# Statistik SDGs
var total_harvested = 0
var harvested_varieties = {}
var total_sales = 0
var obstacles_cleared = 0
var initial_obstacles = 1
var compost_used = 0
var wilted_count = 0
var pests_repelled = 0
var eco_score = 70
var shown_tips = {}

# Inventory (10 Hotbar + 20 Tas)
var hotbar = []
var bag = []
var selected_slot = 0

# Dunia & Entitas
var textures = {}
var grid = []
var world_root = null
var house_root = null
var in_house = false
var saved_outdoor_pos = Vector2(224, 240)
var highlight_sprite = null
var fade_rect = null
var fade_alpha = 0.0
var walk_phase = 0.0
var house_bed_pos = Vector2(180, 150)
var house_exit_pos = Vector2(320, 445)
var house_hint_lbl = null
var player_shadow_sprite = null
var is_sleeping = false
var sleep_timer = 0.0
var sleep_day_advanced = false
var sleep_zzz_timer = 0.0
var sleep_overlay_lbl = null
var house_window_glass = null
var door_cooldown = 0.0
var pest_arrow_bg = null
var pest_arrow_lbl = null
var tile_tip_bg = null
var tile_tip_lbl = null
var tut_panel = null
var tut_lbl = null
var tut_step = 0
var sparkle_time = 0.0

var player_node = null
var player_sprite = null
var held_item_sprite = null
var swing_timer = 0.0
var player_facing = Vector2(0, 1)
var anim_timer = 0.0
var anim_frame = 0

# Hama Tikus Sawah (approaching -> gnawing [bar bahaya] -> fleeing [kaget & kabur])
var pests = []
var pest_cooldown = 16.0

# Visual FX
var fx_root = null
var particles = []
var rain_drops = []
var float_texts = []

# Audio
var sfx_player = null
var bgm_player = null
var step_player = null
var rain_player = null
var bgm_menu_stream = null
var bgm_farm_stream = null
var current_bgm_mode = ""
var step_timer = 0.0
var sfx_clips = {}
var bgm_muted = false

# UI Nodes
var ui_layer = null
var day_night_rect = null
var splash_panel = null
var menu_panel = null
var menu_load_btn = null
var intro_panel = null
var intro_video_player = null
var intro_fallback_lbl = null
var intro_skip_btn = null
var npc_dialog_bg = null
var npc_dialog_lbl = null
var graphics_panel = null
var btn_fullscreen = null
var btn_vsync = null
var btn_bgm_opt = null
var controls_panel = null
var sub_parent_panel = null

var hud_root = null
var hud_top_lbl = null
var hud_zone_lbl = null
var goal_panel = null
var goal_lbl = null
var bar_energy = null
var lbl_energy = null
var bar_water = null
var lbl_water = null
var bar_eco = null
var lbl_eco = null
var sel_item_lbl = null
var toast_bg = null
var toast_lbl = null
var toast_timer = 0.0

var hb_bgs = []
var hb_icons = []
var hb_qtys = []
var bag_icons = []
var bag_qtys = []

var shop_panel = null
var shop_money_lbl = null
var shop_buy_box = null
var shop_sell_box = null
var inv_panel = null
var sdg_panel = null
var sdg_box = null
var pause_panel = null
var end_panel = null
var end_title_lbl = null
var end_body_lbl = null
var end_continue_btn = null

const INTRO_LINES = [
	"Selamat datang di TaniGo Farm!\n\nKamu baru saja mewarisi sebidang lahan pertanian tua peninggalan Kakek di pinggir desa. Lahan ini sudah lama terbengkalai dan dipenuhi gulma, ranting kayu, serta bebatuan.",
	"Pesan terakhir Kakek:\n\"Hidupkan kembali ladang ini, rawat tanahnya dengan penuh tanggung jawab, dan jadikan ladang ini sumber pangan yang bermanfaat bagi warga kota.\"",
	"Jelajahi 3 area utama: RUMAH (tidur di kasur untuk memulihkan energi), LADANG (bersihkan, cangkul, tanam, siram, panen), dan KOTA (jual panen & beli benih/perlengkapan).\n\nWaspadai Hama Tikus Sawah! Usir mereka sebelum bar bahaya penuh (maksimal 3 kesempatan ladang)!"
]

onready var cam = $Camera2D


func _ready():
	randomize()
	_load_assets()
	_setup_audio()
	_setup_ui()
	_init_inventory()
	_build_world()
	_setup_player()
	_refresh_slots_ui()
	_enter_splash()


func _load_assets():
	var dir = Directory.new()
	if dir.open("res://assets/sprites") == OK:
		dir.list_dir_begin(true, true)
		var fn = dir.get_next()
		while fn != "":
			if fn.ends_with(".png"):
				var key = fn.get_basename()
				var tex = load("res://assets/sprites/" + fn)
				if tex:
					tex.flags = Texture.FLAG_FILTER
					textures[key] = tex
			fn = dir.get_next()
		dir.list_dir_end()


func _setup_audio():
	sfx_player = AudioStreamPlayer.new()
	sfx_player.volume_db = -4.0
	add_child(sfx_player)

	bgm_player = AudioStreamPlayer.new()
	bgm_player.volume_db = -12.0
	add_child(bgm_player)

	step_player = AudioStreamPlayer.new()
	step_player.volume_db = -14.0
	add_child(step_player)

	rain_player = AudioStreamPlayer.new()
	rain_player.volume_db = -15.0
	add_child(rain_player)

	var names = [
		"sfx_hoe", "sfx_water", "sfx_chop", "sfx_mine", "sfx_plant",
		"sfx_harvest", "sfx_coin", "sfx_click", "sfx_sleep", "sfx_win",
		"sfx_lose", "sfx_pest", "sfx_save", "sfx_rain", "sfx_step"
	]
	for n in names:
		var stream = load("res://assets/audio/" + n + ".wav")
		if stream:
			sfx_clips[n] = stream

	bgm_menu_stream = load("res://assets/audio/bgm_menu.wav")
	if bgm_menu_stream and bgm_menu_stream is AudioStreamSample:
		bgm_menu_stream.loop_mode = AudioStreamSample.LOOP_FORWARD
		bgm_menu_stream.loop_end = int(bgm_menu_stream.data.size() / 2)

	bgm_farm_stream = load("res://assets/audio/bgm_farm.wav")
	if bgm_farm_stream and bgm_farm_stream is AudioStreamSample:
		bgm_farm_stream.loop_mode = AudioStreamSample.LOOP_FORWARD
		bgm_farm_stream.loop_end = int(bgm_farm_stream.data.size() / 2)

	var rain_amb = load("res://assets/audio/amb_rain.wav")
	if rain_amb:
		if rain_amb is AudioStreamSample:
			rain_amb.loop_mode = AudioStreamSample.LOOP_FORWARD
			rain_amb.loop_end = int(rain_amb.data.size() / 2)
		rain_player.stream = rain_amb


func _switch_bgm(mode):
	if mode == "none":
		current_bgm_mode = "none"
		if bgm_player and bgm_player.playing:
			bgm_player.stop()
		return
	if mode == current_bgm_mode and bgm_player.playing:
		bgm_player.stream_paused = bgm_muted
		return
	current_bgm_mode = mode
	var target_stream = bgm_menu_stream if mode == "menu" else bgm_farm_stream
	if target_stream == null:
		target_stream = bgm_farm_stream
	if target_stream:
		bgm_player.stream = target_stream
		bgm_player.play()
		bgm_player.stream_paused = bgm_muted


func _update_rain_audio():
	if rain_player == null or rain_player.stream == null:
		return
	var should_play = (state == "playing" and is_raining and not in_house and not bgm_muted and not is_sleeping)
	if should_play:
		if not rain_player.playing:
			rain_player.play()
	else:
		if rain_player.playing:
			rain_player.stop()


func _play_sfx(key):
	if sfx_clips.has(key):
		sfx_player.stream = sfx_clips[key]
		sfx_player.play()


func _toggle_bgm():
	bgm_muted = !bgm_muted
	bgm_player.stream_paused = bgm_muted
	_update_rain_audio()
	_refresh_graphics_labels()
	_play_sfx("sfx_click")


func _enter_splash():
	state = "splash"
	splash_timer = 1.8
	_hide_all_panels()
	hud_root.visible = false
	splash_panel.visible = true
	_switch_bgm("menu")
	_update_rain_audio()


func _enter_main_menu():
	state = "menu"
	if intro_video_player and intro_video_player.is_playing():
		intro_video_player.stop()
	_hide_all_panels()
	hud_root.visible = false
	menu_panel.visible = true
	var has_s = _has_save()
	menu_load_btn.disabled = not has_s
	menu_load_btn.modulate = Color(1, 1, 1, 1) if has_s else Color(0.62, 0.62, 0.62, 0.85)
	_switch_bgm("menu")
	_update_rain_audio()


func _on_new_game_pressed():
	_play_sfx("sfx_click")
	state = "intro"
	_hide_all_panels()
	hud_root.visible = false
	intro_panel.visible = true
	_switch_bgm("none")
	_update_rain_audio()
	var vpath = "res://assets/video/intro_video.ogv"
	if intro_video_player and ResourceLoader.exists(vpath):
		var vstream = load(vpath)
		if vstream:
			intro_video_player.stream = vstream
			intro_video_player.visible = true
			if intro_fallback_lbl:
				intro_fallback_lbl.visible = false
			if intro_skip_btn:
				intro_skip_btn.text = "Lewati Video >>"
			intro_video_player.play()
			return
	if intro_video_player:
		intro_video_player.visible = false
	if intro_fallback_lbl:
		intro_fallback_lbl.visible = true
	if intro_skip_btn:
		intro_skip_btn.text = "Mulai Bertani >>"


func _finish_intro_video():
	if state != "intro":
		return
	if intro_video_player and intro_video_player.is_playing():
		intro_video_player.stop()
	_play_sfx("sfx_click")
	_start_new_game()


func _init_inventory():
	hotbar.clear()
	bag.clear()
	for _i in range(GameData.HOTBAR_SIZE):
		hotbar.append({"id": "", "qty": 0})
	for _i in range(GameData.BAG_SIZE):
		bag.append({"id": "", "qty": 0})

	# Start menantang: Cangkul + Gembor + 1 Jenis Benih (Padi), alat & benih lain dibeli di Kios Bu Sari
	hotbar[0] = {"id": "tool_hoe", "qty": 1}
	hotbar[1] = {"id": "tool_water", "qty": 1}
	hotbar[2] = {"id": "seed_padi", "qty": 6}
	selected_slot = 0


func _build_world():
	if world_root:
		world_root.queue_free()
	world_root = Node2D.new()
	add_child(world_root)

	if fx_root:
		fx_root.queue_free()
	fx_root = Node2D.new()
	fx_root.z_index = 35
	add_child(fx_root)
	rain_drops.clear()
	particles.clear()

	grid.clear()
	var obs_count = 0
	var rng = RandomNumberGenerator.new()
	rng.seed = 2026

	for x in range(GameData.GRID_W):
		var col = []
		for y in range(GameData.GRID_H):
			var st = {
				"x": x, "y": y,
				"kind": "grass",
				"obs": "",
				"watered": false,
				"crop": "",
				"stage": 0,
				"days": 0,
				"dry_days": 0,
				"wilted": false,
				"ground_sp": null,
				"ov_sp": null,
				"ready_sp": null,
				"ready_sp2": null
			}

			if x == 0 or y == 0 or x == GameData.GRID_W - 1 or y == GameData.GRID_H - 1:
				st["kind"] = "blocked"
			elif x >= 2 and x <= 4 and y >= 13 and y <= 14:
				st["kind"] = "water"
			elif x >= 2 and x <= 4 and y >= 1 and y <= 2:
				st["kind"] = "blocked"
			elif (y == 3 and x >= 3 and x <= 16) or ((x == 15 or x == 16) and y >= 3 and y <= 8):
				st["kind"] = "path"
			elif x >= 17 and x <= 22 and y >= 3 and y <= 12:
				st["kind"] = "town"
				if x >= 19 and x <= 21 and y >= 5 and y <= 6:
					st["kind"] = "blocked"
			elif x >= 3 and x <= 13 and y >= 4 and y <= 12:
				st["kind"] = "dirt"
				var near_spawn = (x >= 4 and x <= 9 and y >= 4 and y <= 7)
				if not near_spawn:
					var r = rng.randf()
					if r < 0.14:
						st["obs"] = "wood"
						obs_count += 1
					elif r < 0.26:
						st["obs"] = "rock"
						obs_count += 1
					elif r < 0.44:
						st["obs"] = "weed"
						obs_count += 1

			var pos = _tile_to_world(x, y)
			var gsp = Sprite.new()
			gsp.position = pos
			gsp.z_index = 0
			gsp.scale = Vector2(0.5, 0.5)
			world_root.add_child(gsp)
			st["ground_sp"] = gsp

			var osp = Sprite.new()
			osp.position = pos
			osp.z_index = 5
			osp.scale = Vector2(0.5, 0.5)
			world_root.add_child(osp)
			st["ov_sp"] = osp

			var rsp = Sprite.new()
			rsp.texture = textures.get("fx_dot")
			rsp.position = pos + Vector2(14, -18)
			rsp.scale = Vector2(0.65, 0.65)
			rsp.modulate = Color(1.0, 0.94, 0.25, 0.98)
			rsp.z_index = 11
			rsp.visible = false
			world_root.add_child(rsp)
			st["ready_sp"] = rsp

			var rsp2 = Sprite.new()
			rsp2.texture = textures.get("fx_dot")
			rsp2.position = pos + Vector2(-14, -8)
			rsp2.scale = Vector2(0.48, 0.48)
			rsp2.modulate = Color(1.0, 1.0, 0.78, 0.95)
			rsp2.z_index = 11
			rsp2.visible = false
			world_root.add_child(rsp2)
			st["ready_sp2"] = rsp2

			_refresh_tile_visual(st)
			col.append(st)
		grid.append(col)

	_spawn_prop("building_house", _tile_to_world(3, 1.6), Vector2(0.85, 0.85), 15)
	_spawn_prop("building_shop", _tile_to_world(20, 5.5), Vector2(0.82, 0.82), 15)
	_spawn_prop("npc_merchant", _tile_to_world(18.5, 6.8), Vector2(0.56, 0.56), 18)

	# Label penanda 3 area utama & dekorasi Area Kota
	_spawn_prop("interior_mat", _tile_to_world(3, 2.85), Vector2(0.45, 0.45), 4)
	_spawn_prop("interior_mat", _tile_to_world(20.0, 7.1), Vector2(0.55, 0.45), 4)
	_spawn_prop("interior_mat", _tile_to_world(18.5, 7.25), Vector2(0.45, 0.40), 4)
	_spawn_world_label("RUMAH PETANI\n(Masuk: Tekan F / Spasi)", _tile_to_world(3, 3.2))
	_spawn_world_label("AREA LADANG", _tile_to_world(8, 3.2))
	_spawn_world_label("BU SARI\n[Dekati / Tekan E]", _tile_to_world(18.5, 5.75))
	_spawn_world_label("PASAR KOTA & TOKO\n(Tekan E di Area Kota)", _tile_to_world(20, 7.75))

	var trees = [
		Vector2(1.5, 2.0), Vector2(6.5, 1.5), Vector2(12.0, 1.5),
		Vector2(16.2, 1.8), Vector2(22.0, 1.8), Vector2(15.5, 13.8), Vector2(22.0, 13.8),
		Vector2(17.2, 2.4), Vector2(22.2, 4.8), Vector2(22.2, 9.6), Vector2(17.2, 12.6)
	]
	for t in trees:
		_spawn_prop("deco_tree", _tile_to_world(t.x, t.y), Vector2(0.62, 0.62), 14)

	var flowers = [
		Vector2(5.2, 2.6), Vector2(9.5, 2.2), Vector2(15.0, 5.0),
		Vector2(15.0, 10.5), Vector2(6.5, 13.8), Vector2(10.5, 13.8),
		Vector2(17.4, 4.3), Vector2(21.7, 7.5), Vector2(17.5, 9.6),
		Vector2(21.1, 11.4), Vector2(18.8, 11.6)
	]
	for f in flowers:
		_spawn_prop("deco_flowers", _tile_to_world(f.x, f.y), Vector2(0.45, 0.45), 3)

	_spawn_prop("deco_sign", _tile_to_world(14.5, 6.2), Vector2(0.48, 0.48), 12)
	_spawn_prop("deco_sign", _tile_to_world(5.2, 3.2), Vector2(0.48, 0.48), 12)
	_spawn_prop("deco_sign", _tile_to_world(17.3, 6.8), Vector2(0.50, 0.50), 12)

	highlight_sprite = Sprite.new()
	highlight_sprite.texture = textures.get("ui_highlight")
	highlight_sprite.z_index = 25
	highlight_sprite.scale = Vector2(2.0, 2.0)
	world_root.add_child(highlight_sprite)

	initial_obstacles = max(1, obs_count)
	_build_house_interior()


func _spawn_prop(tex_key, pos, sc, z):
	var sp = Sprite.new()
	sp.texture = textures.get(tex_key)
	sp.position = pos
	sp.scale = sc
	sp.z_index = z
	world_root.add_child(sp)


func _spawn_world_label(txt, pos):
	var holder = Node2D.new()
	holder.position = pos
	holder.z_index = 26
	var l = Label.new()
	l.text = txt
	l.align = Label.ALIGN_CENTER
	l.rect_position = Vector2(-65, -14)
	l.rect_size = Vector2(130, 32)
	l.add_color_override("font_color", Color(1.0, 0.96, 0.72))
	l.add_color_override("font_color_shadow", Color(0, 0, 0, 0.9))
	holder.add_child(l)
	world_root.add_child(holder)


func _setup_player():
	if player_node:
		player_node.queue_free()
	player_node = Node2D.new()
	player_node.position = _tile_to_world(6, 5)
	player_node.z_index = 20
	add_child(player_node)

	player_shadow_sprite = Sprite.new()
	var sh_sp = player_shadow_sprite
	sh_sp.texture = textures.get("player_shadow")
	sh_sp.position = Vector2(0, 26)
	sh_sp.scale = Vector2(0.82, 0.82)
	player_node.add_child(sh_sp)

	player_sprite = Sprite.new()
	player_sprite.texture = textures.get("player_down")
	player_sprite.scale = Vector2(0.58, 0.58)
	_update_held_item_visual()
	player_node.add_child(player_sprite)

	held_item_sprite = Sprite.new()
	held_item_sprite.scale = Vector2(0.30, 0.30)
	held_item_sprite.z_index = 22
	held_item_sprite.visible = false
	player_node.add_child(held_item_sprite)
	_update_held_item_visual()


func _tile_to_world(tx, ty):
	return Vector2(tx * GameData.TILE_PX + 32, ty * GameData.TILE_PX + 32)


func _world_to_tile(pos):
	return Vector2(int(floor(pos.x / GameData.TILE_PX)), int(floor(pos.y / GameData.TILE_PX)))


func _in_bounds(tx, ty):
	return tx >= 0 and tx < GameData.GRID_W and ty >= 0 and ty < GameData.GRID_H


func _is_walkable(tx, ty):
	if not _in_bounds(tx, ty):
		return false
	var st = grid[tx][ty]
	if st["kind"] == "blocked" or st["kind"] == "water":
		return false
	if st["obs"] == "wood" or st["obs"] == "rock":
		return false
	return true


func _refresh_tile_visual(st):
	var gsp = st["ground_sp"]
	var osp = st["ov_sp"]
	match st["kind"]:
		"water": gsp.texture = textures.get("tile_water")
		"town": gsp.texture = textures.get("tile_town")
		"path": gsp.texture = textures.get("tile_path")
		"dirt": gsp.texture = textures.get("tile_dirt")
		"tilled": gsp.texture = textures.get("tile_watered" if st["watered"] else "tile_tilled")
		_: gsp.texture = textures.get("tile_grass")

	if st["x"] == 0 or st["y"] == 0 or st["x"] == GameData.GRID_W - 1 or st["y"] == GameData.GRID_H - 1:
		osp.texture = textures.get("tile_fence")
	elif st["obs"] != "":
		osp.texture = textures.get("obs_" + st["obs"])
	elif st["crop"] != "":
		osp.texture = textures.get("crop_wilted") if st["wilted"] else textures.get("crop_%s_%d" % [st["crop"], st["stage"]])
	else:
		osp.texture = null
	var is_ready = (st["crop"] != "" and not st["wilted"] and st["stage"] >= 3)
	if st.get("ready_sp") != null:
		st["ready_sp"].visible = is_ready
	if st.get("ready_sp2") != null:
		st["ready_sp2"].visible = is_ready
	if not is_ready:
		osp.modulate = Color(1, 1, 1, 1)


func _start_new_game():
	current_day = 1
	time_minutes = 360.0
	money = 500
	energy = GameData.MAX_ENERGY
	farm_chances = GameData.MAX_HEARTS
	max_water = 10
	current_water = 10
	hoe_upgraded = false
	water_upgraded = false
	endless_mode = false
	is_raining = false
	is_sleeping = false
	tut_step = 0

	total_harvested = 0
	harvested_varieties.clear()
	total_sales = 0
	obstacles_cleared = 0
	compost_used = 0
	wilted_count = 0
	pests_repelled = 0
	eco_score = 70
	shown_tips.clear()

	_clear_pests()
	_roll_daily_bonus()
	_init_inventory()
	_build_world()
	_setup_player()
	_set_rain(false)

	_set_in_house(false)
	state = "playing"
	_hide_all_panels()
	hud_root.visible = true
	_refresh_slots_ui()
	_switch_bgm("farm")
	_update_rain_audio()
	_show_toast("Ladang warisan Kakek menantimu! Cangkul tanah (1), tanam Benih Padi (3), siram (2), lalu jual panen di Kota (kanan) untuk beli alat baru!", Color(0.18, 0.52, 0.30))


func _roll_daily_bonus():
	var pool = ["padi", "wortel", "jagung", "tomat", "cabai"]
	daily_bonus_crop = pool[randi() % pool.size()]


func _is_modal_open():
	return splash_panel.visible or menu_panel.visible or intro_panel.visible or graphics_panel.visible or controls_panel.visible or shop_panel.visible or inv_panel.visible or sdg_panel.visible or pause_panel.visible or end_panel.visible


func _unhandled_input(event):
	if state == "splash" and ((event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed)):
		_enter_main_menu()
		return
	if state == "intro" and event is InputEventKey and event.pressed and not event.echo:
		if event.scancode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER]:
			_finish_intro_video()
		return
	if state != "playing" or is_sleeping:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var sc = event.scancode
		var shift = Input.is_key_pressed(KEY_SHIFT)

		var num_keys = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0]
		for i in range(num_keys.size()):
			if sc == num_keys[i]:
				selected_slot = i
				_play_sfx("sfx_click")
				_refresh_slots_ui()
				return

		if shift and sc == KEY_LEFT:
			selected_slot = (selected_slot - 1 + GameData.HOTBAR_SIZE) % GameData.HOTBAR_SIZE
			_play_sfx("sfx_click")
			_refresh_slots_ui()
			return
		elif shift and sc == KEY_RIGHT:
			selected_slot = (selected_slot + 1) % GameData.HOTBAR_SIZE
			_play_sfx("sfx_click")
			_refresh_slots_ui()
			return

		if sc == KEY_E:
			_toggle_shop()
			return
		elif sc == KEY_I or sc == KEY_TAB:
			_toggle_inventory()
			return
		elif sc == KEY_J:
			_toggle_sdg()
			return
		elif sc == KEY_ESCAPE:
			if _is_modal_open():
				_hide_all_panels()
			else:
				pause_panel.visible = true
			return
		elif sc == KEY_M:
			_toggle_bgm()
			return
		elif sc == KEY_F5 and not _is_modal_open():
			_save_game(true)
			return
		elif sc == KEY_F and not _is_modal_open():
			_handle_interact_key()
			return
		elif sc == KEY_SPACE and not _is_modal_open():
			if in_house:
				_handle_interact_key()
			elif _is_near_house_door():
				_enter_house()
			elif _is_near_bu_sari():
				_toggle_shop()
			else:
				_trigger_action(_get_target_tile())
			return

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == BUTTON_WHEEL_UP:
			selected_slot = (selected_slot - 1 + GameData.HOTBAR_SIZE) % GameData.HOTBAR_SIZE
			_play_sfx("sfx_click")
			_refresh_slots_ui()
		elif event.button_index == BUTTON_WHEEL_DOWN:
			selected_slot = (selected_slot + 1) % GameData.HOTBAR_SIZE
			_play_sfx("sfx_click")
			_refresh_slots_ui()
		elif event.button_index == BUTTON_LEFT and not _is_modal_open():
			if in_house:
				_handle_interact_key()
			else:
				var wp = get_global_mouse_position()
				var clicked = _world_to_tile(wp)
				if player_node.position.distance_to(_tile_to_world(clicked.x, clicked.y)) <= 160.0:
					_trigger_action(clicked)


func _process(delta):
	if state == "splash":
		splash_timer -= delta
		if splash_timer <= 0.0:
			_enter_main_menu()
		return

	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			toast_bg.visible = false

	if swing_timer > 0.0:
		swing_timer = max(0.0, swing_timer - delta)
		_update_held_item_visual()

	_update_fx(delta)

	if state != "playing":
		return

	_update_day_night_tint(delta)
	_update_hud()

	if _is_modal_open():
		return

	time_minutes += delta * 4.5
	if time_minutes >= 1440.0:
		_auto_sleep_exhausted("Terlalu larut malam (24:00)! Karakter otomatis tertidur kelelahan.")
		return

	if is_sleeping:
		_update_sleep_sequence(delta)
		return

	if fade_alpha > 0.0:
		fade_alpha = max(0.0, fade_alpha - delta * 2.2)
		if fade_rect:
			fade_rect.color.a = fade_alpha
			if sleep_overlay_lbl:
				sleep_overlay_lbl.text = ""

	_handle_movement(delta)
	if door_cooldown > 0.0:
		door_cooldown -= delta
	_update_rain_audio()
	_update_bu_sari_dialog()
	sparkle_time += delta * 5.5
	if not in_house:
		var pulse1 = abs(sin(sparkle_time))
		var pulse2 = abs(cos(sparkle_time * 1.35))
		var sp_sc1 = 0.48 + pulse1 * 0.48
		var sp_sc2 = 0.38 + pulse2 * 0.42
		var glow = 1.0 + pulse1 * 0.16
		for gx in range(GameData.GRID_W):
			for gy in range(GameData.GRID_H):
				var st_sp = grid[gx][gy]
				var rsp = st_sp.get("ready_sp")
				if rsp != null and rsp.visible:
					rsp.scale = Vector2(sp_sc1, sp_sc1)
					rsp.modulate.a = 0.55 + pulse1 * 0.45
					var rsp2 = st_sp.get("ready_sp2")
					if rsp2 != null:
						rsp2.scale = Vector2(sp_sc2, sp_sc2)
						rsp2.modulate.a = 0.45 + pulse2 * 0.55
					st_sp["ov_sp"].modulate = Color(glow, glow, 0.92 + pulse1 * 0.08, 1.0)

	if in_house:
		highlight_sprite.visible = false
		cam.position = Vector2(320, 260)
		# Keluar pintu otomatis saat berjalan menginjak keset pintu bawah!
		if door_cooldown <= 0.0 and player_node.position.y >= 442.0 and abs(player_node.position.x - 320.0) <= 46.0:
			_exit_house()
			return
		if house_hint_lbl:
			if player_node.position.distance_to(house_bed_pos) <= 105.0:
				house_hint_lbl.text = "KASUR — Tekan [F] atau [Spasi] untuk Tidur di Atas Kasur"
			else:
				house_hint_lbl.text = "Dekati Kasur (kiri atas) untuk tidur, atau jalan ke Keset Pintu (bawah) untuk keluar otomatis"
	else:
		_update_pests(delta)
		var tgt = _get_target_tile()
		highlight_sprite.visible = _in_bounds(tgt.x, tgt.y)
		if highlight_sprite.visible:
			highlight_sprite.position = _tile_to_world(tgt.x, tgt.y)
		var min_x = 340.0
		var max_x = GameData.GRID_W * GameData.TILE_PX - 340.0
		var min_y = 220.0
		var max_y = GameData.GRID_H * GameData.TILE_PX - 220.0
		cam.position = Vector2(clamp(player_node.position.x, min_x, max_x), clamp(player_node.position.y, min_y, max_y))


func _handle_movement(delta):
	var shift = Input.is_key_pressed(KEY_SHIFT)
	var dir = Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or (not shift and Input.is_key_pressed(KEY_LEFT)):
		dir.x -= 1
	if Input.is_key_pressed(KEY_D) or (not shift and Input.is_key_pressed(KEY_RIGHT)):
		dir.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1

	var moving = dir.length_squared() > 0.01
	if moving:
		dir = dir.normalized()
		if abs(dir.x) > abs(dir.y):
			player_facing = Vector2(1, 0) if dir.x > 0 else Vector2(-1, 0)
		else:
			player_facing = Vector2(0, 1) if dir.y > 0 else Vector2(0, -1)

		var spd = 240.0 if in_house else 280.0
		var next_pos = player_node.position + dir * spd * delta
		if in_house:
			next_pos.x = clamp(next_pos.x, 86.0, 554.0)
			next_pos.y = clamp(next_pos.y, 128.0, 456.0)
			# Hindari menembus meja di kanan atas
			if not (next_pos.x > 410.0 and next_pos.y < 210.0):
				player_node.position = next_pos
		else:
			var nt = _world_to_tile(next_pos)
			if _is_walkable(nt.x, nt.y):
				player_node.position = next_pos
			else:
				var tx = player_node.position + Vector2(dir.x, 0) * spd * delta
				var ty = player_node.position + Vector2(0, dir.y) * spd * delta
				if _is_walkable(_world_to_tile(tx).x, _world_to_tile(tx).y):
					player_node.position = tx
				elif _is_walkable(_world_to_tile(ty).x, _world_to_tile(ty).y):
					player_node.position = ty

		walk_phase += delta * 13.0
		step_timer -= delta
		if step_timer <= 0.0:
			step_timer = 0.30
			if step_player and sfx_clips.has("sfx_step"):
				step_player.stream = sfx_clips["sfx_step"]
				step_player.pitch_scale = rand_range(0.92, 1.08)
				step_player.play()
	else:
		walk_phase = 0.0
		step_timer = 0.05

	var dname = "down"
	if player_facing.y < 0:
		dname = "up"
	elif player_facing.x < 0:
		dname = "left"
	elif player_facing.x > 0:
		dname = "right"
	player_sprite.texture = textures.get("player_%s" % dname)
	player_sprite.rotation_degrees = 0.0
	if moving:
		var bob = abs(sin(walk_phase))
		player_sprite.position.y = -bob * 4.5
		player_sprite.scale = Vector2(0.58 + (1.0 - bob) * 0.025, 0.58 - (1.0 - bob) * 0.025)
	else:
		player_sprite.position.y = 0.0
		player_sprite.scale = Vector2(0.58, 0.58)
	_update_held_item_visual()


func _get_target_tile():
	var pt = _world_to_tile(player_node.position)
	return Vector2(pt.x + int(player_facing.x), pt.y + int(player_facing.y))


func _show_swing(_sprite_key):
	swing_timer = 0.28
	_update_held_item_visual()


func _update_held_item_visual():
	if held_item_sprite == null or hotbar.empty():
		return
	var s = hotbar[selected_slot]
	if s["id"] == "" or s["qty"] <= 0:
		held_item_sprite.visible = false
		held_item_sprite.texture = null
		return
	var d = GameData.ITEMS.get(s["id"], null)
	if d == null:
		held_item_sprite.visible = false
		return

	held_item_sprite.texture = textures.get(d["sprite"])
	held_item_sprite.visible = (held_item_sprite.texture != null)
	if not held_item_sprite.visible:
		return

	var bob_y = player_sprite.position.y if player_sprite else 0.0
	var sway = sin(walk_phase) * 4.0 if walk_phase > 0.0 else 0.0
	var tool_kind = d.get("tool", "")
	var cat = d.get("cat", "")

	# Progress ayunan 0.0 -> 1.0 (kurva mulus naik lalu menghantam ke bawah/depan)
	var sp_t = 0.0
	if swing_timer > 0.0:
		sp_t = 1.0 - clamp(swing_timer / 0.28, 0.0, 1.0)
	var swing_arc = sin(sp_t * PI) # 0 -> 1 -> 0

	# 1. ALAT BERGAGANG PANJANG (Cangkul, Kapak, Beliung, Sabit): dipegang tepat di gagang kayunya!
	if tool_kind in ["hoe", "axe", "pickaxe", "sickle"]:
		held_item_sprite.scale = Vector2(0.32, 0.32)
		if player_facing.x < 0:
			# Menghadap kiri: flip horizontal & pivot tepat di gagang bawah-kanan
			held_item_sprite.flip_h = true
			held_item_sprite.offset = Vector2(-34, -34)
			held_item_sprite.position = Vector2(-8 - swing_arc * 6.0, 12 + bob_y)
			held_item_sprite.z_index = 22
			var base_rot = 12.0 - sway
			held_item_sprite.rotation_degrees = base_rot - (swing_arc * 78.0)
		elif player_facing.x > 0:
			# Menghadap kanan: pivot tepat di gagang bawah-kiri
			held_item_sprite.flip_h = false
			held_item_sprite.offset = Vector2(34, -34)
			held_item_sprite.position = Vector2(8 + swing_arc * 6.0, 12 + bob_y)
			held_item_sprite.z_index = 22
			var base_rot = -12.0 + sway
			held_item_sprite.rotation_degrees = base_rot + (swing_arc * 78.0)
		elif player_facing.y < 0:
			# Menghadap atas: dipegang di tangan kanan di belakang tubuh
			held_item_sprite.flip_h = false
			held_item_sprite.offset = Vector2(32, -34)
			held_item_sprite.position = Vector2(13, 8 + bob_y - swing_arc * 8.0)
			held_item_sprite.z_index = 19
			held_item_sprite.rotation_degrees = -18.0 + sway - (swing_arc * 55.0)
		else:
			# Menghadap bawah (depan): dipegang alami di tangan kanan sisi badan
			held_item_sprite.flip_h = false
			held_item_sprite.offset = Vector2(32, -34)
			held_item_sprite.position = Vector2(13, 13 + bob_y + swing_arc * 5.0)
			held_item_sprite.z_index = 22
			held_item_sprite.rotation_degrees = 18.0 + sway + (swing_arc * 68.0)

	# 2. GEMBOR AIR: dipegang pada pegangan atasnya & moncong mengarah ke depan, miring saat menyiram!
	elif tool_kind == "water":
		held_item_sprite.scale = Vector2(0.28, 0.28)
		held_item_sprite.offset = Vector2(0, 16)
		if player_facing.x < 0:
			held_item_sprite.flip_h = false # Moncong asli mengarah ke kiri
			held_item_sprite.position = Vector2(-12 - swing_arc * 6.0, 11 + bob_y)
			held_item_sprite.z_index = 22
			held_item_sprite.rotation_degrees = sway * 0.5 - (swing_arc * 36.0)
		elif player_facing.x > 0:
			held_item_sprite.flip_h = true # Flip agar moncong mengarah ke kanan
			held_item_sprite.position = Vector2(12 + swing_arc * 6.0, 11 + bob_y)
			held_item_sprite.z_index = 22
			held_item_sprite.rotation_degrees = -sway * 0.5 + (swing_arc * 36.0)
		elif player_facing.y < 0:
			held_item_sprite.flip_h = true
			held_item_sprite.position = Vector2(14, 8 + bob_y - swing_arc * 5.0)
			held_item_sprite.z_index = 19
			held_item_sprite.rotation_degrees = swing_arc * 24.0
		else:
			held_item_sprite.flip_h = false
			held_item_sprite.position = Vector2(14, 12 + bob_y + swing_arc * 4.0)
			held_item_sprite.z_index = 22
			held_item_sprite.rotation_degrees = sway * 0.4 - (swing_arc * 32.0)

	# 3. BENIH, HASIL PANEN, BEKAL, & PUPUK KOMPOS: dibopong/dipegang rapi di depan dada/tangan!
	else:
		held_item_sprite.scale = Vector2(0.24, 0.24) if cat == "seed" else Vector2(0.26, 0.26)
		held_item_sprite.offset = Vector2(0, 0)
		held_item_sprite.flip_h = false
		if player_facing.y < 0:
			held_item_sprite.position = Vector2(0, 4 + bob_y - swing_arc * 6.0)
			held_item_sprite.z_index = 19
			held_item_sprite.rotation_degrees = sway * 0.4
		elif player_facing.x < 0:
			held_item_sprite.position = Vector2(-11 - swing_arc * 5.0, 10 + bob_y)
			held_item_sprite.z_index = 22
			held_item_sprite.rotation_degrees = -6.0 + sway * 0.5 - swing_arc * 18.0
		elif player_facing.x > 0:
			held_item_sprite.position = Vector2(11 + swing_arc * 5.0, 10 + bob_y)
			held_item_sprite.z_index = 22
			held_item_sprite.rotation_degrees = 6.0 + sway * 0.5 + swing_arc * 18.0
		else:
			# Dibopong tepat di depan perut/tangan petani
			held_item_sprite.position = Vector2(0, 14 + bob_y + swing_arc * 4.0)
			held_item_sprite.z_index = 22
			held_item_sprite.rotation_degrees = sway * 0.4


func _trigger_action(tile_pos):
	if _try_repel_pest(tile_pos):
		return
	if not _in_bounds(tile_pos.x, tile_pos.y):
		return

	var st = grid[tile_pos.x][tile_pos.y]
	var world_pos = _tile_to_world(tile_pos.x, tile_pos.y)
	var slot = hotbar[selected_slot]
	var item = GameData.ITEMS.get(slot["id"], null)

	if slot["id"] == "item_food" and slot["qty"] > 0:
		energy = min(GameData.MAX_ENERGY, energy + item["energy"])
		_consume_selected(1)
		_play_sfx("sfx_harvest")
		_spawn_burst(player_node.position, Color(0.4, 0.95, 0.45), 10)
		_spawn_float_text(player_node.position, "+%d Energi!" % item["energy"], Color(0.45, 1, 0.55))
		return

	if st["crop"] != "" and not st["wilted"] and st["stage"] >= 3:
		var cdef = GameData.CROPS[st["crop"]]
		if _add_item(cdef["harvest"], 1):
			total_harvested += 1
			var is_new = not harvested_varieties.has(st["crop"])
			harvested_varieties[st["crop"]] = true
			_change_eco(4 if is_new else 1)
			_show_edu_once("harvest_" + st["crop"], cdef["fact"])
			st["crop"] = ""
			st["stage"] = 0
			st["days"] = 0
			st["dry_days"] = 0
			_refresh_tile_visual(st)
			_spend_energy(2)
			_play_sfx("sfx_harvest")
			_spawn_burst(world_pos, Color(1.0, 0.88, 0.25), 12)
			_spawn_float_text(world_pos, "+1 %s!" % cdef["name"], Color(1.0, 0.92, 0.32))
			_check_win()
		else:
			_show_toast("Hotbar & Tas penuh! Jual hasil panen di Toko Kota (E).", Color(0.75, 0.45, 0.15))
		return

	if st["crop"] != "" and st["wilted"]:
		st["crop"] = ""
		st["wilted"] = false
		st["stage"] = 0
		st["days"] = 0
		st["dry_days"] = 0
		_refresh_tile_visual(st)
		_spend_energy(2)
		_play_sfx("sfx_hoe")
		_spawn_burst(world_pos, Color(0.6, 0.48, 0.28), 8)
		return

	if item == null:
		return

	if slot["id"] == "item_compost" and slot["qty"] > 0:
		if st["crop"] != "" and not st["wilted"] and st["stage"] < 3:
			st["stage"] = min(3, st["stage"] + 1)
			st["days"] += 1
			st["watered"] = true
			_refresh_tile_visual(st)
			_consume_selected(1)
			compost_used += 1
			_change_eco(5)
			_show_edu_once("sdg12_compost", "SDG 12 & 15: Pupuk kompos organik mempercepat pertumbuhan tanpa merusak kesuburan tanah!")
			_show_swing("compost")
			_play_sfx("sfx_plant")
			_spawn_burst(world_pos, Color(0.35, 0.92, 0.35), 12)
			_spawn_float_text(world_pos, "Kompos! +5 Eco", Color(0.45, 1, 0.55))
			_check_win()
		else:
			_show_toast("Gunakan Pupuk Kompos pada tanaman yang sedang tumbuh!", Color(0.65, 0.45, 0.15))
		return

	if item.get("tool", "") == "water" and st["kind"] == "water":
		_show_swing("tool_water")
		current_water = max_water
		_play_sfx("sfx_water")
		_spawn_burst(world_pos, Color(0.35, 0.78, 1.0), 12)
		_spawn_float_text(world_pos, "Air Penuh!", Color(0.45, 0.88, 1.0))
		return

	if st["obs"] != "":
		var t = item.get("tool", "")
		if st["obs"] == "wood" and t == "axe":
			_show_swing("tool_axe")
			st["obs"] = ""
			_refresh_tile_visual(st)
			_spend_energy(4)
			obstacles_cleared += 1
			_show_edu_once("sdg15_clear", "SDG 15 (Ekosistem Daratan): Penataan lahan terencana menciptakan ruang tanam produktif.")
			_play_sfx("sfx_chop")
			_spawn_burst(world_pos, Color(0.72, 0.48, 0.24), 10)
			_check_win()
		elif st["obs"] == "rock" and t == "pickaxe":
			_show_swing("tool_pickaxe")
			st["obs"] = ""
			_refresh_tile_visual(st)
			_spend_energy(4)
			obstacles_cleared += 1
			_show_edu_once("sdg15_clear", "SDG 15 (Ekosistem Daratan): Penataan lahan terencana menciptakan ruang tanam produktif.")
			_play_sfx("sfx_mine")
			_spawn_burst(world_pos, Color(0.72, 0.75, 0.78), 10)
			_check_win()
		elif st["obs"] == "weed" and t == "sickle":
			_show_swing("tool_sickle")
			st["obs"] = ""
			_refresh_tile_visual(st)
			_spend_energy(2)
			obstacles_cleared += 1
			_change_eco(1)
			_show_edu_once("sdg15_weed", "SDG 15 (Ekosistem Daratan): Membersihkan gulma menjaga kesuburan tanah & kesehatan ekosistem.")
			_play_sfx("sfx_hoe")
			_spawn_burst(world_pos, Color(0.35, 0.82, 0.32), 10)
			_check_win()
		else:
			var need_id = "tool_axe" if st["obs"] == "wood" else ("tool_pickaxe" if st["obs"] == "rock" else "tool_sickle")
			var need_name = "Kapak" if st["obs"] == "wood" else ("Beliung" if st["obs"] == "rock" else "Sabit")
			if _has_item(need_id):
				_show_toast("Pilih %s di Hotbar/Tas untuk membersihkan rintangan ini!" % need_name, Color(0.72, 0.38, 0.18))
			else:
				_show_toast("Butuh %s! Beli dulu di Kios Bu Sari (Area Kota di sebelah kanan)." % need_name, Color(0.72, 0.38, 0.18))
		return

	if item.get("tool", "") == "hoe" and st["kind"] == "dirt":
		_show_swing("tool_hoe")
		st["kind"] = "tilled"
		st["watered"] = is_raining
		_refresh_tile_visual(st)
		_spend_energy(2 if hoe_upgraded else 4)
		if tut_step == 0:
			tut_step = 1
		_play_sfx("sfx_hoe")
		_spawn_burst(world_pos, Color(0.58, 0.38, 0.22), 8)
		return

	if item["cat"] == "seed":
		if st["kind"] == "tilled" and st["crop"] == "":
			st["crop"] = item["crop"]
			st["stage"] = 0
			st["days"] = 0
			st["dry_days"] = 0
			st["wilted"] = false
			if is_raining:
				st["watered"] = true
			_refresh_tile_visual(st)
			_consume_selected(1)
			_spend_energy(2)
			if tut_step <= 1:
				tut_step = 2
			_show_edu_once("sdg2_plant", "SDG 2 (Tanpa Kelaparan): Menanam benih berkelanjutan menyediakan pangan bagi masyarakat.")
			_show_swing("seed")
			_play_sfx("sfx_plant")
			_spawn_burst(world_pos, Color(0.85, 0.92, 0.45), 8)
		else:
			_show_toast("Cangkul tanah dulu dengan Cangkul (1) sebelum menanam!", Color(0.68, 0.45, 0.16))
		return

	if item.get("tool", "") == "water" and st["kind"] == "tilled":
		if current_water <= 0:
			_show_toast("Air gembor habis! Isi ulang di Kolam Air (kiri bawah).", Color(0.2, 0.48, 0.78))
			return
		_show_swing("tool_water")
		st["watered"] = true
		_refresh_tile_visual(st)
		current_water = max(0, current_water - 1)
		_spend_energy(1 if water_upgraded else 2)
		if tut_step <= 2:
			tut_step = 3
		_show_edu_once("sdg12_water", "SDG 12 (Produksi Bertanggung Jawab): Menyiram secukupnya melatih efisiensi air.")
		_play_sfx("sfx_water")
		_spawn_burst(world_pos, Color(0.32, 0.76, 1.0), 10)


# =====================================================================
# HAMA TIKUS SAWAH (BAR BAHAYA + KAGET/PANIK/KABUR + 3 KESEMPATAN LADANG)
# =====================================================================
func _clear_pests():
	for p in pests:
		if is_instance_valid(p["root"]):
			p["root"].queue_free()
	pests.clear()
	pest_cooldown = 16.0


func _find_random_crop_tile():
	var list = []
	for x in range(GameData.GRID_W):
		for y in range(GameData.GRID_H):
			var s = grid[x][y]
			if s["crop"] != "" and not s["wilted"]:
				list.append(Vector2(x, y))
	if list.empty():
		return null
	return list[randi() % list.size()]


func _find_all_crop_tiles():
	var list = []
	for x in range(GameData.GRID_W):
		for y in range(GameData.GRID_H):
			var s = grid[x][y]
			if s["crop"] != "" and not s["wilted"]:
				list.append(Vector2(x, y))
	return list


func _spawn_pest(tgt, spawn_pos, spd_val):
	var root = Node2D.new()
	root.position = spawn_pos
	root.z_index = 19
	world_root.add_child(root)

	var sp = Sprite.new()
	sp.texture = textures.get("pest_rat_0")
	sp.scale = Vector2(0.46, 0.46)
	root.add_child(sp)

	# Bar Bahaya di atas Tikus Sawah
	var bar_bg = ColorRect.new()
	bar_bg.rect_position = Vector2(-24, -36)
	bar_bg.rect_size = Vector2(48, 8)
	bar_bg.color = Color(0.1, 0.1, 0.1, 0.88)
	bar_bg.visible = false
	root.add_child(bar_bg)

	var bar_fill = ColorRect.new()
	bar_fill.rect_position = Vector2(1, 1)
	bar_fill.rect_size = Vector2(0, 6)
	bar_fill.color = Color(0.95, 0.22, 0.18)
	bar_bg.add_child(bar_fill)

	# Label Petunjuk Interaksi ("[Spasi] Usir!" / "!")
	var hint = Label.new()
	hint.rect_position = Vector2(-42, -56)
	hint.rect_size = Vector2(84, 18)
	hint.align = Label.ALIGN_CENTER
	hint.add_color_override("font_color", Color(1.0, 0.92, 0.25))
	hint.add_color_override("font_color_shadow", Color(0, 0, 0, 0.95))
	hint.text = ""
	root.add_child(hint)

	pests.append({
		"root": root, "sp": sp, "bar_bg": bar_bg, "bar_fill": bar_fill, "hint": hint,
		"tgt": tgt, "state": "approach", "danger": 0.0, "at": 0.0, "f": 0, "flee_dir": Vector2(-1, 0), "spd": spd_val
	})


func _spawn_pest_wave():
	var crops = _find_all_crop_tiles()
	if crops.empty():
		return
	crops.shuffle()
	# Munculkan 2 sampai 3 ekor Tikus Sawah sekaligus per gelombang!
	var wave_count = 2 + (randi() % 2)
	var spawn_points = [
		_tile_to_world(1.4, rand_range(4.0, 7.0)),
		_tile_to_world(1.4, rand_range(8.5, 12.2)),
		_tile_to_world(rand_range(5.0, 12.0), 13.4)
	]
	spawn_points.shuffle()
	for k in range(wave_count):
		var tgt = crops[k % crops.size()]
		var sp_pos = spawn_points[k % spawn_points.size()]
		var spd_val = rand_range(68.0, 88.0)
		_spawn_pest(tgt, sp_pos, spd_val)
	_play_sfx("sfx_pest")
	_show_toast("SERANGAN HAMA! %d ekor Tikus Sawah masuk ke ladang! Segera usir dengan Spasi/Klik!" % wave_count, Color(0.86, 0.28, 0.14))


func _update_pests(delta):
	if pests.empty():
		pest_cooldown -= delta
		if pest_cooldown <= 0.0:
			pest_cooldown = rand_range(22.0, 34.0)
			_spawn_pest_wave()

	for i in range(pests.size() - 1, -1, -1):
		var p = pests[i]
		p["at"] += delta
		if p["at"] >= 0.15:
			p["at"] = 0.0
			p["f"] = 1 - p["f"]
			p["sp"].texture = textures.get("pest_rat_%d" % p["f"])

		# State FLEEING: kaget, panik, dan berlari kabur meninggalkan ladang!
		if p["state"] == "flee":
			p["root"].position += p["flee_dir"] * 240.0 * delta
			p["sp"].flip_h = p["flee_dir"].x > 0
			p["sp"].rotation_degrees = sin(OS.get_ticks_msec() * 0.04) * 14.0
			if p["root"].position.x < -40 or p["root"].position.x > GameData.GRID_W * 64 + 40 or p["root"].position.y < -40 or p["root"].position.y > GameData.GRID_H * 64 + 40:
				p["root"].queue_free()
				pests.remove(i)
			continue

		var st = grid[int(p["tgt"].x)][int(p["tgt"].y)]
		if st["crop"] == "" or st["wilted"]:
			var nxt = _find_random_crop_tile()
			if nxt != null:
				p["tgt"] = nxt
				p["state"] = "approach"
				p["danger"] = 0.0
				p["bar_bg"].visible = false
			else:
				p["state"] = "flee"
				p["flee_dir"] = Vector2(-1, 0)
				continue

		var near_player = player_node.position.distance_to(p["root"].position) <= 135.0
		p["hint"].text = "[Spasi] Usir!" if near_player else ""

		var dest = _tile_to_world(p["tgt"].x, p["tgt"].y)
		var diff = dest - p["root"].position
		if diff.length() > 12.0 and p["state"] == "approach":
			p["sp"].flip_h = diff.x > 1.0
			p["root"].position += diff.normalized() * p.get("spd", 78.0) * delta
		else:
			# State GNAWING: menggerogoti tanaman, Bar Bahaya terisi!
			p["state"] = "gnaw"
			p["bar_bg"].visible = true
			p["danger"] += delta / 5.5 # 5.5 detik untuk penuh
			p["bar_fill"].rect_size.x = 46.0 * clamp(p["danger"], 0.0, 1.0)
			p["sp"].position.y = sin(OS.get_ticks_msec() * 0.03) * 2.5

			if p["danger"] >= 1.0:
				st["wilted"] = true
				_refresh_tile_visual(st)
				farm_chances -= 1
				_change_eco(-4)
				_spawn_float_text(dest, "Tanaman dimakan! (-1 Kesempatan)", Color(1.0, 0.30, 0.25))
				_play_sfx("sfx_lose")
				p["root"].queue_free()
				pests.remove(i)

				if farm_chances <= 0:
					_trigger_lose("GAGAL PANEN", "Hama Tikus Sawah berhasil memakan tanaman sebanyak 3 kali hingga 3 kesempatan ladang habis.\nSegera usir tikus sawah sebelum Bar Bahaya penuh!")
					return
				else:
					_show_toast("Awas! Tikus memakan tanaman! Sisa Kesempatan Ladang: %d/3." % farm_chances, Color(0.85, 0.22, 0.20))


func _try_repel_pest(tile_pos):
	var tw = _tile_to_world(tile_pos.x, tile_pos.y)
	for p in pests:
		if p["state"] == "flee":
			continue
		if player_node.position.distance_to(p["root"].position) <= 135.0 or tw.distance_to(p["root"].position) <= 95.0:
			p["state"] = "flee"
			p["bar_bg"].visible = false
			p["hint"].text = "! PANIK !"
			p["hint"].add_color_override("font_color", Color(1.0, 0.4, 0.2))
			var away = (p["root"].position - player_node.position).normalized()
			if away.length() < 0.1:
				away = Vector2(-1, 0)
			p["flee_dir"] = away
			pests_repelled += 1
			_change_eco(2)
			_show_edu_once("sdg2_pest", "SDG 2 & 15: Mengusir Tikus Sawah secara sigap melindungi panen tanpa merusak ekosistem!")
			_spawn_burst(p["root"].position, Color(1, 1, 1), 10)
			_spawn_float_text(p["root"].position, "Tikus Kaget & Kabur!", Color(0.55, 1.0, 0.65))
			_play_sfx("sfx_pest")
			_check_win()
			return true
	return false


# =====================================================================
# INVENTORY & TOKO
# =====================================================================
func _add_item(item_id, qty):
	var data = GameData.ITEMS.get(item_id)
	if data == null:
		return false
	if data["stack"]:
		for arr in [hotbar, bag]:
			for s in arr:
				if s["id"] == item_id:
					s["qty"] += qty
					_refresh_slots_ui()
					return true
	for arr in [hotbar, bag]:
		for s in arr:
			if s["id"] == "":
				s["id"] = item_id
				s["qty"] = qty
				_refresh_slots_ui()
				return true
	return false


func _consume_selected(qty):
	var s = hotbar[selected_slot]
	s["qty"] -= qty
	if s["qty"] <= 0:
		s["id"] = ""
		s["qty"] = 0
	_refresh_slots_ui()


func _remove_item(item_id, qty):
	var rem = qty
	for arr in [hotbar, bag]:
		for s in arr:
			if s["id"] == item_id and rem > 0:
				var take = min(s["qty"], rem)
				s["qty"] -= take
				rem -= take
				if s["qty"] <= 0:
					s["id"] = ""
					s["qty"] = 0
	_refresh_slots_ui()
	return rem == 0


func _transfer_slot(from_hotbar, idx):
	var src_arr = hotbar if from_hotbar else bag
	var dst_arr = bag if from_hotbar else hotbar
	var src = src_arr[idx]
	if src["id"] == "":
		return false
	var data = GameData.ITEMS.get(src["id"])
	if data and data["stack"]:
		for d in dst_arr:
			if d["id"] == src["id"]:
				d["qty"] += src["qty"]
				src["id"] = ""
				src["qty"] = 0
				_play_sfx("sfx_click")
				_refresh_slots_ui()
				return true
	for d in dst_arr:
		if d["id"] == "":
			d["id"] = src["id"]
			d["qty"] = src["qty"]
			src["id"] = ""
			src["qty"] = 0
			_play_sfx("sfx_click")
			_refresh_slots_ui()
			return true
	return false


func _get_effective_sell_price(item):
	if item["cat"] == "harvest" and item.get("crop", "") == daily_bonus_crop:
		return int(round(item["sell"] * 1.25))
	return item["sell"]


func _has_item(item_id):
	for arr in [hotbar, bag]:
		for s in arr:
			if s["id"] == item_id and s["qty"] > 0:
				return true
	return false


func _buy_item(item_id):
	var item = GameData.ITEMS[item_id]
	if item.get("cat", "") == "tool" and _has_item(item_id):
		_show_toast("%s sudah kamu miliki!" % item["name"], Color(0.24, 0.50, 0.68))
		return
	if money < item["buy"]:
		_show_toast("Uang tidak cukup! Jual hasil panen dulu.", Color(0.75, 0.25, 0.22))
		return
	if not _add_item(item_id, 1):
		_show_toast("Hotbar & Tas penuh!", Color(0.75, 0.45, 0.15))
		return
	money -= item["buy"]
	_play_sfx("sfx_coin")
	if item.get("cat", "") == "tool":
		_show_toast("%s berhasil dibeli! Sekarang kamu bisa membersihkan lebih banyak lahan." % item["name"], Color(0.20, 0.56, 0.32))
	_refresh_shop_ui()


func _buy_hoe_upgrade():
	if hoe_upgraded or money < GameData.HOE_UPGRADE_COST:
		return
	money -= GameData.HOE_UPGRADE_COST
	hoe_upgraded = true
	_play_sfx("sfx_win")
	_show_toast("Cangkul Baja aktif! Energi mencangkul lebih hemat 50%.", Color(0.2, 0.55, 0.35))
	_refresh_shop_ui()


func _buy_water_upgrade():
	if water_upgraded or money < GameData.WATER_UPGRADE_COST:
		return
	money -= GameData.WATER_UPGRADE_COST
	water_upgraded = true
	max_water = 20
	current_water = 20
	_play_sfx("sfx_win")
	_show_toast("Gembor Besar aktif! Kapasitas air naik jadi 20.", Color(0.18, 0.52, 0.78))
	_refresh_shop_ui()


func _sell_one(item_id):
	var item = GameData.ITEMS[item_id]
	if _remove_item(item_id, 1):
		var price = _get_effective_sell_price(item)
		money += price
		total_sales += price
		_show_edu_once("sdg8_sell", "SDG 8 (Pertumbuhan Ekonomi): Menjual hasil panen di Pasar Kota meningkatkan pendapatan petani.")
		_play_sfx("sfx_coin")
		_check_win()
		_refresh_shop_ui()


func _sell_all():
	var counts = _get_harvest_counts()
	var total = 0
	for k in counts.keys():
		var item = GameData.ITEMS[k]
		if _remove_item(k, counts[k]):
			total += _get_effective_sell_price(item) * counts[k]
	if total > 0:
		money += total
		total_sales += total
		_show_edu_once("sdg8_sell", "SDG 8 (Pertumbuhan Ekonomi): Menjual hasil panen di Pasar Kota meningkatkan pendapatan petani.")
		_play_sfx("sfx_coin")
		_show_toast("Semua hasil panen terjual ke Bu Sari! +Rp %d" % total, Color(0.2, 0.6, 0.3))
		_check_win()
		_refresh_shop_ui()
	else:
		_show_toast("Belum ada hasil panen untuk dijual.", Color(0.65, 0.45, 0.15))


func _get_harvest_counts():
	var res = {}
	for arr in [hotbar, bag]:
		for s in arr:
			if s["id"] != "":
				var d = GameData.ITEMS[s["id"]]
				if d["cat"] == "harvest":
					res[s["id"]] = res.get(s["id"], 0) + s["qty"]
	return res


# =====================================================================
# TIDUR DI KASUR, ENERGI, MENANG / KALAH, SAVE / LOAD
# =====================================================================
func _spend_energy(cost):
	energy = max(0, energy - cost)
	if energy <= 0:
		_auto_sleep_exhausted("Energi habis (0/100)! Karakter otomatis tertidur kelelahan.")


func _change_eco(delta):
	eco_score = int(clamp(eco_score + delta, 0, 100))


func _land_cleared_pct():
	return clamp((float(obstacles_cleared) / float(initial_obstacles)) * 100.0, 0.0, 100.0)


func _is_win_met():
	var money_ok = money >= GameData.TARGET_MONEY or total_sales >= GameData.TARGET_MONEY
	var food_ok = total_harvested >= GameData.TARGET_HARVEST and harvested_varieties.size() >= GameData.TARGET_VARIETY
	var land_ok = _land_cleared_pct() >= GameData.TARGET_LAND_PCT
	var eco_ok = eco_score >= GameData.TARGET_ECO
	return money_ok and food_ok and land_ok and eco_ok


func _sleep_at_bed():
	if state != "playing" or is_sleeping:
		return
	_set_in_house(true)
	is_sleeping = true
	sleep_timer = 0.0
	sleep_day_advanced = false
	sleep_zzz_timer = 0.0
	# Karakter naik & berbaring di atas kasur (kepala di bantal kiri, badan di selimut batik)
	player_node.position = house_bed_pos + Vector2(-10, -10)
	player_facing = Vector2(0, 1)
	player_sprite.texture = textures.get("player_down")
	player_sprite.position = Vector2(0, 0)
	player_sprite.scale = Vector2(0.56, 0.56)
	player_sprite.rotation_degrees = -90.0
	if player_shadow_sprite:
		player_shadow_sprite.visible = false
	if held_item_sprite:
		held_item_sprite.visible = false
	if house_hint_lbl:
		house_hint_lbl.text = "Sedang tidur nyenyak di atas kasur... Zzz"
	if tut_step == 3:
		tut_step = 4
	_play_sfx("sfx_sleep")


func _update_sleep_sequence(delta):
	sleep_timer += delta
	cam.position = Vector2(320, 260)

	# Efek napas lembut + teks Zzz melayang saat berbaring di kasur (0.0s - 1.5s)
	if sleep_timer < 1.5:
		var breath = sin(sleep_timer * 4.5) * 0.02
		player_sprite.scale = Vector2(0.56 + breath, 0.56 - breath)
		sleep_zzz_timer -= delta
		if sleep_zzz_timer <= 0.0:
			sleep_zzz_timer = 0.45
			var z_lbl = Label.new()
			z_lbl.text = "Zzz..."
			z_lbl.add_color_override("font_color", Color(0.85, 0.94, 1.0))
			z_lbl.add_color_override("font_color_shadow", Color(0, 0, 0, 0.9))
			z_lbl.rect_position = house_bed_pos + Vector2(-28, -44)
			house_root.add_child(z_lbl)
			float_texts.append({"lbl": z_lbl, "life": 1.0, "max_life": 1.0})

	# Layar meredup perlahan (1.2s - 2.1s)
	if sleep_timer >= 1.2 and sleep_timer < 2.2:
		fade_alpha = clamp((sleep_timer - 1.2) / 0.9, 0.0, 1.0)
		fade_rect.color.a = fade_alpha
		if sleep_overlay_lbl:
			sleep_overlay_lbl.text = "Tidur nyenyak di atas kasur... Menuju Hari ke-%d" % (current_day + 1)

	# Ganti hari saat layar gelap penuh (2.2s)
	if sleep_timer >= 2.2 and not sleep_day_advanced:
		sleep_day_advanced = true
		current_day += 1
		time_minutes = 360.0
		energy = GameData.MAX_ENERGY
		is_raining = randf() < 0.28
		_process_new_day_grid(is_raining)
		_clear_pests()
		_roll_daily_bonus()
		_set_rain(is_raining)
		_save_game(false)
		# Bangun pagi berdiri rapi di samping kasur
		player_node.position = Vector2(258, 208)
		player_sprite.rotation_degrees = 0.0
		player_sprite.scale = Vector2(0.58, 0.58)
		if player_shadow_sprite:
			player_shadow_sprite.visible = true
		_update_held_item_visual()
		if is_raining:
			_play_sfx("sfx_rain")

	# Terang kembali di pagi hari (2.2s - 2.9s)
	if sleep_timer >= 2.2:
		fade_alpha = clamp(1.0 - (sleep_timer - 2.2) / 0.7, 0.0, 1.0)
		fade_rect.color.a = fade_alpha
		if sleep_timer >= 2.9:
			is_sleeping = false
			fade_alpha = 0.0
			fade_rect.color.a = 0.0
			if sleep_overlay_lbl:
				sleep_overlay_lbl.text = ""
			if is_raining:
				_show_edu_once("sdg12_rain", "SDG 12 & 15: Hari ini hujan! Air hujan alami menyiram seluruh tanaman sehingga hemat energi & air.")
			else:
				_show_toast("Bangun segar di Hari ke-%d (Cerah)! Energi 100%% & progres tersimpan otomatis." % current_day, Color(0.22, 0.50, 0.72))
			_check_win()


func _auto_sleep_exhausted(reason):
	current_day += 1
	time_minutes = 480.0 # Bangun kesiangan 08:00
	energy = 55          # Energi tidak penuh karena kelelahan
	is_raining = randf() < 0.25
	_set_rain(is_raining)
	_process_new_day_grid(is_raining)
	_clear_pests()
	_roll_daily_bonus()
	_set_in_house(true)
	player_node.position = Vector2(260, 210)
	fade_alpha = 1.0
	_play_sfx("sfx_lose")
	_save_game(false)
	_show_toast(reason + " Bangun pukul 08:00 (Energi 55%).", Color(0.84, 0.36, 0.16))


func _process_new_day_grid(rain_today):
	for x in range(GameData.GRID_W):
		for y in range(GameData.GRID_H):
			var st = grid[x][y]
			if st["crop"] != "" and not st["wilted"]:
				var cdef = GameData.CROPS[st["crop"]]
				if st["watered"]:
					st["dry_days"] = 0
					if st["stage"] < 3:
						st["days"] += 1
						var prog = float(st["days"]) / float(max(1, cdef["days"]))
						st["stage"] = int(clamp(floor(prog * 3.0), 1, 3))
						if st["days"] >= cdef["days"]:
							st["stage"] = 3
				elif st["stage"] < 3:
					st["dry_days"] += 1
					if st["dry_days"] >= 2:
						st["wilted"] = true
						wilted_count += 1
						_change_eco(-4)
			st["watered"] = rain_today and st["kind"] == "tilled"
			_refresh_tile_visual(st)


func _check_win():
	if state == "playing" and not endless_mode and _is_win_met():
		state = "won"
		_play_sfx("sfx_win")
		_hide_all_panels()
		end_panel.visible = true
		end_continue_btn.visible = true
		end_title_lbl.text = "MENANG! LADANG KAKEK KEMBALI PRODUKTIF"
		end_title_lbl.add_color_override("font_color", Color(0.95, 0.85, 0.25))
		end_body_lbl.text = "Selamat! Kamu berhasil menghidupkan ladang warisan Kakek di Hari ke-%d!\n\n• SDG 2: %d panen (%d jenis tanaman) | %d Tikus Sawah diusir\n• SDG 8: Uang Rp %d | Total Penjualan Rp %d\n• SDG 12 & 15: Eco-Score %d/100 | Lahan Bersih %d%%" % [
			current_day, total_harvested, harvested_varieties.size(), pests_repelled, money, total_sales, eco_score, int(_land_cleared_pct())
		]


func _trigger_lose(title_txt, detail_txt):
	state = "lost"
	_play_sfx("sfx_lose")
	_hide_all_panels()
	end_panel.visible = true
	end_continue_btn.visible = false
	end_title_lbl.text = title_txt
	end_title_lbl.add_color_override("font_color", Color(0.95, 0.35, 0.32))
	end_body_lbl.text = detail_txt


func _save_game(show_msg):
	var tiles_data = []
	for x in range(GameData.GRID_W):
		for y in range(GameData.GRID_H):
			var s = grid[x][y]
			tiles_data.append({
				"x": x, "y": y, "kind": s["kind"], "obs": s["obs"],
				"watered": s["watered"], "crop": s["crop"],
				"stage": s["stage"], "days": s["days"],
				"dry_days": s["dry_days"], "wilted": s["wilted"]
			})
	var payload = {
		"day": current_day, "time": time_minutes, "money": money, "energy": energy,
		"chances": farm_chances, "max_water": max_water, "water": current_water,
		"hoe_up": hoe_upgraded, "water_up": water_upgraded, "endless": endless_mode,
		"rain": is_raining, "bonus": daily_bonus_crop,
		"px": player_node.position.x, "py": player_node.position.y,
		"hotbar": hotbar, "bag": bag,
		"harvested": total_harvested, "varieties": harvested_varieties.keys(),
		"sales": total_sales, "cleared": obstacles_cleared, "init_obs": initial_obstacles,
		"compost": compost_used, "wilted": wilted_count, "pests": pests_repelled,
		"eco": eco_score, "tiles": tiles_data
	}
	var f = File.new()
	if f.open(SAVE_PATH, File.WRITE) == OK:
		f.store_string(to_json(payload))
		f.close()
		if show_msg:
			_play_sfx("sfx_save")
			_show_toast("Progres permainan berhasil disimpan!", Color(0.18, 0.50, 0.68))


func _has_save():
	var f = File.new()
	return f.file_exists(SAVE_PATH)


func _load_game():
	var f = File.new()
	if not f.file_exists(SAVE_PATH):
		return
	if f.open(SAVE_PATH, File.READ) != OK:
		return
	var data = parse_json(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return

	_build_world()
	_setup_player()
	current_day = int(data.get("day", 1))
	tut_step = 4 if current_day > 1 else 0
	time_minutes = float(data.get("time", 360.0))
	money = int(data.get("money", 500))
	energy = int(data.get("energy", 100))
	farm_chances = int(data.get("chances", 3))
	max_water = int(data.get("max_water", 10))
	current_water = int(data.get("water", 10))
	hoe_upgraded = bool(data.get("hoe_up", false))
	water_upgraded = bool(data.get("water_up", false))
	endless_mode = bool(data.get("endless", false))
	is_raining = bool(data.get("rain", false))
	daily_bonus_crop = str(data.get("bonus", "padi"))
	player_node.position = Vector2(float(data.get("px", 384)), float(data.get("py", 320)))

	hotbar = data.get("hotbar", hotbar)
	bag = data.get("bag", bag)
	total_harvested = int(data.get("harvested", 0))
	harvested_varieties.clear()
	for v in data.get("varieties", []):
		harvested_varieties[str(v)] = true
	total_sales = int(data.get("sales", 0))
	obstacles_cleared = int(data.get("cleared", 0))
	initial_obstacles = max(1, int(data.get("init_obs", 1)))
	compost_used = int(data.get("compost", 0))
	wilted_count = int(data.get("wilted", 0))
	pests_repelled = int(data.get("pests", 0))
	eco_score = int(data.get("eco", 70))

	for t in data.get("tiles", []):
		var x = int(t["x"])
		var y = int(t["y"])
		if _in_bounds(x, y):
			var s = grid[x][y]
			s["kind"] = str(t["kind"])
			s["obs"] = str(t["obs"])
			s["watered"] = bool(t["watered"])
			s["crop"] = str(t["crop"])
			s["stage"] = int(t["stage"])
			s["days"] = int(t["days"])
			s["dry_days"] = int(t["dry_days"])
			s["wilted"] = bool(t["wilted"])
			_refresh_tile_visual(s)

	_clear_pests()
	_set_rain(is_raining)
	_set_in_house(false)
	state = "playing"
	_hide_all_panels()
	hud_root.visible = true
	_refresh_slots_ui()
	_switch_bgm("farm")
	_update_rain_audio()
	_show_toast("Progres Hari ke-%d berhasil dimuat!" % current_day, Color(0.18, 0.50, 0.68))


# =====================================================================
# VISUAL FX
# =====================================================================
func _spawn_burst(pos, col, count):
	var dot = textures.get("fx_dot")
	if dot == null:
		return
	for _i in range(count):
		var sp = Sprite.new()
		sp.texture = dot
		sp.modulate = col
		sp.position = pos + Vector2(rand_range(-8, 8), rand_range(-6, 6))
		var sc = rand_range(0.35, 0.65)
		sp.scale = Vector2(sc, sc)
		fx_root.add_child(sp)
		particles.append({"sp": sp, "vel": Vector2(rand_range(-90, 90), rand_range(-120, -45)), "life": 0.45, "max_life": 0.45})


func _spawn_float_text(world_pos, msg, col):
	var lbl = Label.new()
	lbl.text = msg
	lbl.add_color_override("font_color", col)
	lbl.add_color_override("font_color_shadow", Color(0, 0, 0, 0.95))
	lbl.rect_position = world_pos - Vector2(54, 24)
	fx_root.add_child(lbl)
	float_texts.append({"lbl": lbl, "life": 1.15, "max_life": 1.15})


func _set_rain(active):
	if active and rain_drops.empty():
		var rtex = textures.get("fx_rain")
		if rtex:
			for _i in range(52):
				var sp = Sprite.new()
				sp.texture = rtex
				sp.position = Vector2(rand_range(0, GameData.GRID_W * 64), rand_range(0, GameData.GRID_H * 64))
				fx_root.add_child(sp)
				rain_drops.append(sp)
	for r in rain_drops:
		r.visible = active


func _update_fx(delta):
	for i in range(particles.size() - 1, -1, -1):
		var p = particles[i]
		p["life"] -= delta
		if p["life"] <= 0.0:
			p["sp"].queue_free()
			particles.remove(i)
			continue
		p["vel"].y += 260.0 * delta
		p["sp"].position += p["vel"] * delta
		p["sp"].modulate.a = p["life"] / p["max_life"]

	for i in range(float_texts.size() - 1, -1, -1):
		var f = float_texts[i]
		f["life"] -= delta
		if f["life"] <= 0.0:
			f["lbl"].queue_free()
			float_texts.remove(i)
			continue
		f["lbl"].rect_position.y -= 36.0 * delta
		f["lbl"].modulate.a = clamp(f["life"] / 0.5, 0.0, 1.0)

	if is_raining:
		for r in rain_drops:
			r.position += Vector2(-95.0, 380.0) * delta
			if r.position.y > GameData.GRID_H * 64 + 16:
				r.position = Vector2(rand_range(0, GameData.GRID_W * 64 + 64), -16)


func _update_day_night_tint(delta):
	var target = Color(0, 0, 0, 0)
	if time_minutes < 480.0:
		target = Color(0.95, 0.85, 0.65, 0.08)
	elif time_minutes < 960.0:
		target = Color(0.20, 0.32, 0.48, 0.18) if is_raining else Color(0, 0, 0, 0)
	elif time_minutes < 1140.0:
		var t = (time_minutes - 960.0) / 180.0
		target = Color(0.88, 0.42, 0.14, lerp(0.05, 0.24, t))
	else:
		var t = clamp((time_minutes - 1140.0) / 240.0, 0.0, 1.0)
		target = Color(0.05, 0.08, 0.24, lerp(0.24, 0.48, t))
	day_night_rect.color = day_night_rect.color.linear_interpolate(target, delta * 2.0)
	if house_window_glass:
		var wcol = Color(0.56, 0.84, 0.98, 1.0)
		if time_minutes < 480.0:
			wcol = Color(0.75, 0.90, 0.98, 1.0)
		elif time_minutes < 960.0:
			wcol = Color(0.38, 0.50, 0.62, 1.0) if is_raining else Color(0.56, 0.84, 0.98, 1.0)
		elif time_minutes < 1140.0:
			wcol = Color(0.95, 0.56, 0.24, 1.0)
		else:
			wcol = Color(0.08, 0.12, 0.28, 1.0)
		house_window_glass.color = house_window_glass.color.linear_interpolate(wcol, delta * 2.5)


func _show_toast(msg, bg_col):
	toast_bg.visible = true
	toast_bg.color = bg_col
	toast_lbl.text = msg
	toast_timer = 4.6


func _show_edu_once(key, msg):
	if not shown_tips.has(key):
		shown_tips[key] = true
		_show_toast(msg, Color(0.18, 0.52, 0.30))


# =====================================================================
# UI SETUP (SPLASH, MENU UTAMA, INTRO KAKEK, GRAFIS, KONTROL, HUD, JEDA)
# =====================================================================
func _setup_ui():
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)

	day_night_rect = ColorRect.new()
	day_night_rect.rect_size = Vector2(1280, 720)
	day_night_rect.color = Color(0, 0, 0, 0)
	day_night_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(day_night_rect)
	fade_rect = ColorRect.new()
	fade_rect.rect_size = Vector2(1280, 720)
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(fade_rect)
	sleep_overlay_lbl = _mk_lbl(fade_rect, Vector2(240, 330), Vector2(800, 48), "", Label.ALIGN_CENTER, Color(1.0, 0.96, 0.78))

	hud_root = Control.new()
	hud_root.rect_size = Vector2(1280, 720)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(hud_root)

	var top_bar = _mk_rect(hud_root, Vector2(0, 0), Vector2(1280, 82), Color(0.08, 0.14, 0.12, 0.92))
	hud_top_lbl = _mk_lbl(top_bar, Vector2(12, 4), Vector2(1256, 24), "", Label.ALIGN_CENTER, Color(1, 1, 1))

	var b1 = _mk_bar(top_bar, Vector2(260, 30), Vector2(230, 20), Color(0.28, 0.78, 0.36))
	bar_energy = b1[0]; lbl_energy = b1[1]
	var b2 = _mk_bar(top_bar, Vector2(525, 30), Vector2(230, 20), Color(0.24, 0.64, 0.92))
	bar_water = b2[0]; lbl_water = b2[1]
	var b3 = _mk_bar(top_bar, Vector2(790, 30), Vector2(230, 20), Color(0.42, 0.80, 0.30))
	bar_eco = b3[0]; lbl_eco = b3[1]

	hud_zone_lbl = _mk_lbl(top_bar, Vector2(12, 56), Vector2(1256, 22), "", Label.ALIGN_CENTER, Color(0.84, 0.95, 0.80))

	# Panel Checklist Target Menang (Pojok Kiri Atas)
	goal_panel = _mk_rect(hud_root, Vector2(12, 88), Vector2(268, 106), Color(0.07, 0.13, 0.11, 0.86))
	goal_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goal_lbl = _mk_lbl(goal_panel, Vector2(10, 6), Vector2(248, 94), "", Label.ALIGN_LEFT, Color(0.95, 0.96, 0.88))
	goal_lbl.valign = Label.VALIGN_TOP
	goal_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var qx = 760
	_mk_btn(hud_root, Vector2(qx, 88), Vector2(78, 30), "Toko (E)", "_toggle_shop")
	_mk_btn(hud_root, Vector2(qx + 84, 88), Vector2(74, 30), "Tas (I)", "_toggle_inventory")
	_mk_btn(hud_root, Vector2(qx + 164, 88), Vector2(82, 30), "SDGs (J)", "_toggle_sdg")
	_mk_btn(hud_root, Vector2(qx + 252, 88), Vector2(82, 30), "Rumah (F)", "_handle_interact_key")
	_mk_btn(hud_root, Vector2(qx + 340, 88), Vector2(80, 30), "Simpan", "_on_save_btn")
	_mk_btn(hud_root, Vector2(qx + 426, 88), Vector2(80, 30), "Jeda (Esc)", "_open_pause")

	# Indikator Panah Arah Hama Tikus Sawah (muncul otomatis saat ada hama di ladang)
	pest_arrow_bg = _mk_rect(hud_root, Vector2(410, 88), Vector2(340, 32), Color(0.84, 0.18, 0.14, 0.94))
	pest_arrow_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pest_arrow_lbl = _mk_lbl(pest_arrow_bg, Vector2(6, 2), Vector2(328, 28), "", Label.ALIGN_CENTER, Color(1.0, 0.96, 0.72))
	pest_arrow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pest_arrow_bg.visible = false

	# Kartu Tutorial Hari ke-1 (Pojok Kanan Atas di bawah tombol cepat)
	tut_panel = _mk_rect(hud_root, Vector2(952, 126), Vector2(316, 98), Color(0.16, 0.24, 0.12, 0.92))
	tut_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tut_lbl = _mk_lbl(tut_panel, Vector2(10, 8), Vector2(296, 82), "", Label.ALIGN_LEFT, Color(1.0, 0.95, 0.72))
	tut_lbl.autowrap = true
	tut_lbl.valign = Label.VALIGN_TOP
	tut_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Tooltip Info Petak & Tanaman (tepat di atas keterangan Hotbar)
	tile_tip_bg = _mk_rect(hud_root, Vector2(380, 576), Vector2(520, 26), Color(0.06, 0.14, 0.12, 0.88))
	tile_tip_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile_tip_lbl = _mk_lbl(tile_tip_bg, Vector2(8, 2), Vector2(504, 22), "", Label.ALIGN_CENTER, Color(0.86, 0.98, 0.84))
	tile_tip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile_tip_bg.visible = false

	toast_bg = _mk_rect(hud_root, Vector2(245, 126), Vector2(790, 42), Color(0.18, 0.52, 0.30, 0.95))
	toast_lbl = _mk_lbl(toast_bg, Vector2(10, 4), Vector2(770, 34), "", Label.ALIGN_CENTER, Color(1, 1, 1))
	toast_lbl.autowrap = true
	toast_bg.visible = false

	# Dialog interaktif NPC Bu Sari (muncul otomatis saat mendekati Kios di Area Kota)
	npc_dialog_bg = _mk_rect(hud_root, Vector2(250, 494), Vector2(780, 76), Color(0.10, 0.20, 0.16, 0.95))
	var npc_port = TextureRect.new()
	npc_port.texture = textures.get("npc_merchant")
	npc_port.rect_position = Vector2(12, 8)
	npc_port.rect_size = Vector2(60, 60)
	npc_port.expand = true
	npc_port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	npc_dialog_bg.add_child(npc_port)
	npc_dialog_lbl = _mk_lbl(npc_dialog_bg, Vector2(82, 8), Vector2(536, 60), "", Label.ALIGN_LEFT, Color(0.98, 0.96, 0.84))
	npc_dialog_lbl.autowrap = true
	_mk_btn(npc_dialog_bg, Vector2(628, 18), Vector2(140, 40), "Buka Toko [E]", "_toggle_shop")
	npc_dialog_bg.visible = false

	var sel_bg = _mk_rect(hud_root, Vector2(295, 608), Vector2(690, 24), Color(0.08, 0.12, 0.12, 0.80))
	sel_item_lbl = _mk_lbl(sel_bg, Vector2(8, 3), Vector2(674, 18), "", Label.ALIGN_CENTER, Color(0.98, 0.94, 0.72))

	var hb_bg = _mk_rect(hud_root, Vector2(295, 636), Vector2(690, 74), Color(0.08, 0.12, 0.12, 0.90))
	for i in range(GameData.HOTBAR_SIZE):
		var klbl = "0" if i == 9 else str(i + 1)
		var slot_ui = _mk_slot(hb_bg, Vector2(10 + i * 67, 7), Vector2(61, 60), klbl, true, i)
		hb_bgs.append(slot_ui[0]); hb_icons.append(slot_ui[1]); hb_qtys.append(slot_ui[2])

	_build_splash_panel()
	_build_menu_panel()
	_build_intro_panel()
	_build_graphics_panel()
	_build_controls_panel()
	_build_inventory_panel()
	_build_shop_panel()
	_build_sdg_panel()
	_build_pause_panel()
	_build_end_panel()


func _build_splash_panel():
	splash_panel = _mk_rect(ui_layer, Vector2(0, 0), Vector2(1280, 720), Color(0.06, 0.18, 0.11, 1.0))
	var sbg = TextureRect.new()
	sbg.expand = true
	sbg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sbg.rect_position = Vector2(0, 0)
	sbg.rect_size = Vector2(1280, 720)
	sbg.texture = textures.get("menu_bg")
	sbg.modulate = Color(0.68, 0.72, 0.68, 1.0)
	splash_panel.add_child(sbg)

	var slogo = TextureRect.new()
	slogo.expand = true
	slogo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	slogo.rect_position = Vector2(320, 180)
	slogo.rect_size = Vector2(640, 278)
	slogo.texture = textures.get("menu_logo")
	splash_panel.add_child(slogo)

	var slbl = _mk_lbl(splash_panel, Vector2(240, 490), Vector2(800, 32), "Game Simulasi Pertanian 2D & Edukasi SDGs — Memuat...", Label.ALIGN_CENTER, Color(1.0, 0.96, 0.80))
	slbl.add_color_override("font_color_shadow", Color(0, 0, 0, 0.9))


func _mk_menu_tex_btn(parent, pos, sz, tex_key, method_name):
	var tb = TextureButton.new()
	tb.rect_position = pos
	tb.rect_size = sz
	tb.expand = true
	tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	tb.texture_normal = textures.get(tex_key)
	tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tb.connect("pressed", self, method_name)
	tb.connect("mouse_entered", self, "_on_menu_btn_hover", [tb])
	tb.connect("mouse_exited", self, "_on_menu_btn_unhover", [tb])
	parent.add_child(tb)
	return tb


func _on_menu_btn_hover(tb):
	if not tb.disabled:
		tb.modulate = Color(1.10, 1.10, 1.04, 1.0)


func _on_menu_btn_unhover(tb):
	if tb.disabled:
		tb.modulate = Color(0.62, 0.62, 0.62, 0.85)
	else:
		tb.modulate = Color(1.0, 1.0, 1.0, 1.0)


func _build_menu_panel():
	menu_panel = _mk_rect(ui_layer, Vector2(0, 0), Vector2(1280, 720), Color(0.05, 0.14, 0.09, 1.0))

	var bg = TextureRect.new()
	bg.expand = true
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.rect_position = Vector2(0, 0)
	bg.rect_size = Vector2(1280, 720)
	bg.texture = textures.get("menu_bg")
	menu_panel.add_child(bg)

	var logo = TextureRect.new()
	logo.expand = true
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.rect_position = Vector2(340, 12)
	logo.rect_size = Vector2(600, 246)
	logo.texture = textures.get("menu_logo")
	menu_panel.add_child(logo)

	_mk_menu_tex_btn(menu_panel, Vector2(450, 274), Vector2(380, 78), "menu_btn_new", "_on_new_game_pressed")
	menu_load_btn = _mk_menu_tex_btn(menu_panel, Vector2(450, 356), Vector2(380, 78), "menu_btn_continue", "_load_game")
	_mk_menu_tex_btn(menu_panel, Vector2(450, 438), Vector2(380, 78), "menu_btn_controls", "_open_controls")
	_mk_menu_tex_btn(menu_panel, Vector2(450, 520), Vector2(380, 78), "menu_btn_graphics", "_open_graphics")
	_mk_menu_tex_btn(menu_panel, Vector2(450, 602), Vector2(380, 78), "menu_btn_quit", "_on_quit_pressed")
	menu_panel.visible = false


func _on_quit_pressed():
	_play_sfx("sfx_click")
	get_tree().quit()


func _build_intro_panel():
	intro_panel = _mk_rect(ui_layer, Vector2(0, 0), Vector2(1280, 720), Color(0.02, 0.04, 0.03, 1.0))
	intro_video_player = VideoPlayer.new()
	intro_video_player.rect_position = Vector2(0, 0)
	intro_video_player.rect_size = Vector2(1280, 720)
	intro_video_player.expand = true
	intro_video_player.volume_db = 0.0
	intro_video_player.connect("finished", self, "_finish_intro_video")
	intro_panel.add_child(intro_video_player)

	intro_fallback_lbl = _mk_lbl(intro_panel, Vector2(180, 250), Vector2(920, 180),
		"VIDEO PENGANTAR TANIGO FARM\n\nFile 'assets/video/intro_video.ogv' belum ditemukan.\nLetakkan video tutorial berformat .ogv dengan nama 'intro_video.ogv' di folder assets/video/ agar diputar otomatis di sini.\n\nKlik tombol di kanan bawah untuk langsung mulai bertani!",
		Label.ALIGN_CENTER, Color(0.96, 0.95, 0.84))
	intro_fallback_lbl.autowrap = true
	intro_fallback_lbl.visible = false

	intro_skip_btn = _mk_btn(intro_panel, Vector2(1046, 654), Vector2(210, 44), "Lewati Video >>", "_finish_intro_video")
	intro_panel.visible = false


func _build_graphics_panel():
	graphics_panel = _mk_rect(ui_layer, Vector2(370, 185), Vector2(540, 350), Color(0.10, 0.16, 0.16, 0.98))
	_mk_lbl(graphics_panel, Vector2(20, 18), Vector2(500, 30), "PENGATURAN GRAFIS & AUDIO", Label.ALIGN_CENTER, Color(0.98, 0.86, 0.30))
	btn_fullscreen = _mk_btn(graphics_panel, Vector2(110, 80), Vector2(320, 42), "", "_toggle_fullscreen")
	btn_vsync = _mk_btn(graphics_panel, Vector2(110, 136), Vector2(320, 42), "", "_toggle_vsync")
	btn_bgm_opt = _mk_btn(graphics_panel, Vector2(110, 192), Vector2(320, 42), "", "_toggle_bgm")
	_mk_btn(graphics_panel, Vector2(190, 278), Vector2(160, 40), "Kembali", "_close_sub_panel")
	_refresh_graphics_labels()
	graphics_panel.visible = false


func _refresh_graphics_labels():
	if btn_fullscreen:
		btn_fullscreen.text = "Mode Layar: Layar Penuh (Fullscreen)" if OS.window_fullscreen else "Mode Layar: Jendela (Windowed)"
	if btn_vsync:
		btn_vsync.text = "VSync: Aktif" if OS.vsync_enabled else "VSync: Nonaktif"
	if btn_bgm_opt:
		btn_bgm_opt.text = "Musik Latar (BGM): Nonaktif" if bgm_muted else "Musik Latar (BGM): Aktif"


func _toggle_fullscreen():
	OS.window_fullscreen = not OS.window_fullscreen
	_refresh_graphics_labels()
	_play_sfx("sfx_click")


func _toggle_vsync():
	OS.vsync_enabled = not OS.vsync_enabled
	_refresh_graphics_labels()
	_play_sfx("sfx_click")


func _build_controls_panel():
	controls_panel = _mk_rect(ui_layer, Vector2(270, 130), Vector2(740, 460), Color(0.09, 0.14, 0.16, 0.99))
	var lbl = _mk_lbl(controls_panel, Vector2(36, 24), Vector2(668, 350),
		"PANDUAN KONTROL TANIGO FARM\n\n" +
		"• WASD / Panah : Gerakkan karakter Petani (Rumah, Ladang, Kota)\n" +
		"• Spasi / Klik Kiri : Pakai alat, tanam, siram, panen, & usir Tikus Sawah\n" +
		"• Tombol Angka 1–9 dan 0 : Memilih item pada Hotbar\n" +
		"• Scroll Mouse : Mengganti item pada Hotbar\n" +
		"• Shift + Panah Kiri/Kanan : Mengganti item Hotbar\n" +
		"• Tombol E : Membuka / menutup Menu Toko di Kota\n" +
		"• Tombol I / Tab : Membuka Inventaris (Tas)\n" +
		"• Shift + Klik Kiri Mouse : Pindah item antara Inventaris & Hotbar\n" +
		"• Tombol F : Tidur di kasur (pulihkan energi & lanjut hari)\n" +
		"• Tombol J : Jurnal SDGs   |   Esc : Menu Jeda & Simpan",
		Label.ALIGN_LEFT, Color(1, 1, 1))
	lbl.autowrap = true
	_mk_btn(controls_panel, Vector2(290, 396), Vector2(160, 40), "Kembali", "_close_sub_panel")
	controls_panel.visible = false


func _open_controls():
	_play_sfx("sfx_click")
	if pause_panel.visible:
		sub_parent_panel = pause_panel
		pause_panel.visible = false
	elif menu_panel.visible:
		sub_parent_panel = menu_panel
		menu_panel.visible = false
	graphics_panel.visible = false
	controls_panel.visible = true
	controls_panel.raise()


func _open_graphics():
	_play_sfx("sfx_click")
	if pause_panel.visible:
		sub_parent_panel = pause_panel
		pause_panel.visible = false
	elif menu_panel.visible:
		sub_parent_panel = menu_panel
		menu_panel.visible = false
	controls_panel.visible = false
	_refresh_graphics_labels()
	graphics_panel.visible = true
	graphics_panel.raise()


func _open_pause():
	_play_sfx("sfx_click")
	sub_parent_panel = null
	_hide_all_panels()
	pause_panel.visible = true
	pause_panel.raise()


func _close_sub_panel():
	_play_sfx("sfx_click")
	graphics_panel.visible = false
	controls_panel.visible = false
	if sub_parent_panel:
		sub_parent_panel.visible = true
		sub_parent_panel.raise()
		sub_parent_panel = null


func _build_inventory_panel():
	inv_panel = _mk_rect(ui_layer, Vector2(330, 165), Vector2(620, 390), Color(0.11, 0.16, 0.18, 0.96))
	_mk_lbl(inv_panel, Vector2(16, 12), Vector2(588, 28), "INVENTARIS (TAS) — [Shift + Klik Kiri] untuk pindah item antara Tas & Hotbar", Label.ALIGN_CENTER, Color(0.95, 0.88, 0.55))
	for i in range(GameData.BAG_SIZE):
		var col = i % 5
		var row = int(i / 5)
		var slot_ui = _mk_slot(inv_panel, Vector2(36 + col * 112, 52 + row * 70), Vector2(96, 60), "", false, i)
		bag_icons.append(slot_ui[1]); bag_qtys.append(slot_ui[2])
	_mk_btn(inv_panel, Vector2(240, 342), Vector2(140, 34), "Tutup (I)", "_hide_all_panels")
	inv_panel.visible = false


func _build_shop_panel():
	shop_panel = _mk_rect(ui_layer, Vector2(170, 95), Vector2(940, 530), Color(0.12, 0.17, 0.15, 0.97))
	_mk_lbl(shop_panel, Vector2(20, 12), Vector2(900, 30), "TOKO KOTA — KIOS BU SARI", Label.ALIGN_CENTER, Color(0.98, 0.84, 0.30))
	shop_money_lbl = _mk_lbl(shop_panel, Vector2(20, 44), Vector2(900, 26), "", Label.ALIGN_CENTER, Color(1, 1, 1))

	var buy_bg = _mk_rect(shop_panel, Vector2(18, 76), Vector2(455, 396), Color(0.16, 0.22, 0.19, 0.92))
	var buy_scroll = ScrollContainer.new()
	buy_scroll.rect_position = Vector2(8, 8)
	buy_scroll.rect_size = Vector2(439, 380)
	buy_bg.add_child(buy_scroll)
	shop_buy_box = VBoxContainer.new()
	shop_buy_box.rect_min_size = Vector2(420, 0)
	buy_scroll.add_child(shop_buy_box)

	var sell_bg = _mk_rect(shop_panel, Vector2(485, 76), Vector2(437, 344), Color(0.18, 0.20, 0.16, 0.92))
	shop_sell_box = VBoxContainer.new()
	shop_sell_box.rect_position = Vector2(10, 10)
	shop_sell_box.rect_size = Vector2(417, 324)
	sell_bg.add_child(shop_sell_box)

	_mk_btn(shop_panel, Vector2(560, 430), Vector2(290, 38), "JUAL SEMUA HASIL PANEN", "_sell_all")
	_mk_btn(shop_panel, Vector2(380, 482), Vector2(180, 34), "Tutup Toko (E)", "_hide_all_panels")
	shop_panel.visible = false


func _build_sdg_panel():
	sdg_panel = _mk_rect(ui_layer, Vector2(210, 105), Vector2(860, 510), Color(0.08, 0.16, 0.14, 0.98))
	_mk_lbl(sdg_panel, Vector2(20, 14), Vector2(820, 28), "JURNAL EDUKASI SDGs & TARGET PRODUKTIVITAS LADANG", Label.ALIGN_CENTER, Color(0.98, 0.86, 0.30))
	sdg_box = VBoxContainer.new()
	sdg_box.rect_position = Vector2(24, 52)
	sdg_box.rect_size = Vector2(812, 392)
	sdg_panel.add_child(sdg_box)
	_mk_btn(sdg_panel, Vector2(340, 458), Vector2(180, 36), "Tutup Jurnal (J)", "_hide_all_panels")
	sdg_panel.visible = false


func _build_pause_panel():
	pause_panel = _mk_rect(ui_layer, Vector2(420, 150), Vector2(440, 420), Color(0.10, 0.15, 0.16, 0.98))
	_mk_lbl(pause_panel, Vector2(20, 20), Vector2(400, 32), "MENU JEDA — TANIGO FARM", Label.ALIGN_CENTER, Color(0.98, 0.86, 0.30))
	_mk_btn(pause_panel, Vector2(90, 76), Vector2(260, 42), "Lanjutkan Permainan", "_hide_all_panels")
	_mk_btn(pause_panel, Vector2(90, 130), Vector2(260, 42), "Simpan Progres", "_on_save_btn")
	_mk_btn(pause_panel, Vector2(90, 184), Vector2(260, 42), "Lihat Kontrol", "_open_controls")
	_mk_btn(pause_panel, Vector2(90, 238), Vector2(260, 42), "Pengaturan Grafis", "_open_graphics")
	_mk_btn(pause_panel, Vector2(90, 292), Vector2(260, 42), "Mulai Ulang", "_start_new_game")
	_mk_btn(pause_panel, Vector2(90, 346), Vector2(260, 42), "Kembali ke Menu Utama", "_enter_main_menu")
	pause_panel.visible = false


func _build_end_panel():
	end_panel = _mk_rect(ui_layer, Vector2(270, 155), Vector2(740, 410), Color(0.08, 0.12, 0.14, 0.98))
	end_title_lbl = _mk_lbl(end_panel, Vector2(20, 28), Vector2(700, 36), "", Label.ALIGN_CENTER, Color(1, 0.35, 0.32))
	end_body_lbl = _mk_lbl(end_panel, Vector2(36, 90), Vector2(668, 210), "", Label.ALIGN_CENTER, Color(1, 1, 1))
	end_body_lbl.autowrap = true
	end_continue_btn = _mk_btn(end_panel, Vector2(45, 336), Vector2(230, 42), "Lanjut Bermain (Mode Bebas)", "_continue_endless")
	_mk_btn(end_panel, Vector2(295, 336), Vector2(190, 42), "Main Lagi", "_start_new_game")
	_mk_btn(end_panel, Vector2(505, 336), Vector2(190, 42), "Menu Utama", "_enter_main_menu")
	end_panel.visible = false


func _continue_endless():
	endless_mode = true
	_set_in_house(false)
	state = "playing"
	_hide_all_panels()


func _on_save_btn():
	_save_game(true)


func _hide_all_panels():
	splash_panel.visible = false
	menu_panel.visible = false
	intro_panel.visible = false
	graphics_panel.visible = false
	controls_panel.visible = false
	shop_panel.visible = false
	inv_panel.visible = false
	sdg_panel.visible = false
	pause_panel.visible = false
	end_panel.visible = false


func _is_in_town_area():
	if in_house or player_node == null:
		return false
	var px = player_node.position.x / GameData.TILE_PX
	return px >= 16.0 or player_node.position.distance_to(_tile_to_world(18.5, 6.8)) <= 185.0


func _is_near_bu_sari():
	if in_house or player_node == null:
		return false
	return player_node.position.distance_to(_tile_to_world(18.5, 6.8)) <= 145.0


func _update_bu_sari_dialog():
	if npc_dialog_bg == null:
		return
	if state == "playing" and _is_near_bu_sari() and not _is_modal_open() and not is_sleeping:
		npc_dialog_bg.visible = true
		npc_dialog_lbl.text = "Bu Sari: \"Halo Nak! Selamat datang di Pasar Kota. Hari ini harga %s sedang naik +25%%! Mau jual hasil panen atau beli benih & alat baru?\"" % daily_bonus_crop.capitalize()
	else:
		npc_dialog_bg.visible = false


func _toggle_shop():
	if shop_panel.visible:
		_hide_all_panels()
		_play_sfx("sfx_click")
		return
	if not _is_in_town_area():
		_play_sfx("sfx_click")
		_show_toast("Toko hanya bisa dibuka di Area Kota! Jalan ke kanan menuju Kios Bu Sari lalu tekan [E].", Color(0.75, 0.45, 0.15))
		return
	_hide_all_panels()
	shop_panel.visible = true
	_refresh_shop_ui()
	_play_sfx("sfx_click")


func _toggle_inventory():
	var nxt = not inv_panel.visible
	_hide_all_panels()
	inv_panel.visible = nxt
	if nxt:
		_refresh_slots_ui()
	_play_sfx("sfx_click")


func _toggle_sdg():
	var nxt = not sdg_panel.visible
	_hide_all_panels()
	sdg_panel.visible = nxt
	if nxt:
		_refresh_sdg_ui()
	_play_sfx("sfx_click")


func _on_slot_gui_input(event, is_hb, idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		if Input.is_key_pressed(KEY_SHIFT):
			if not _transfer_slot(is_hb, idx):
				var tgt = "Inventaris (Tas)" if is_hb else "Hotbar"
				_show_toast("%s penuh atau slot kosong!" % tgt, Color(0.75, 0.45, 0.15))
		elif is_hb:
			selected_slot = idx
			_play_sfx("sfx_click")
			_refresh_slots_ui()
		else:
			_show_toast("Tip: Tekan Shift + Klik Kiri untuk pindah item antara Tas & Hotbar!", Color(0.22, 0.48, 0.72))


func _refresh_slots_ui():
	for i in range(GameData.HOTBAR_SIZE):
		hb_bgs[i].color = Color(0.95, 0.80, 0.25, 0.96) if i == selected_slot else Color(0.15, 0.19, 0.21, 0.90)
		_set_slot_visual(hotbar[i], hb_icons[i], hb_qtys[i])
	for i in range(GameData.BAG_SIZE):
		_set_slot_visual(bag[i], bag_icons[i], bag_qtys[i])

	var s = hotbar[selected_slot]
	if s["id"] != "":
		var d = GameData.ITEMS[s["id"]]
		sel_item_lbl.text = "Terpilih: %s — %s" % [d["name"], d["desc"]]
		_update_held_item_visual()
	else:
		sel_item_lbl.text = "Slot kosong — Pilih item dengan 1-9, 0, Scroll Mouse, atau Shift + Panah Kiri/Kanan"
	_update_held_item_visual()


func _set_slot_visual(slot, icon_rect, qty_lbl):
	if slot["id"] == "" or slot["qty"] <= 0:
		icon_rect.texture = null
		qty_lbl.text = ""
	else:
		var d = GameData.ITEMS[slot["id"]]
		icon_rect.texture = textures.get(d["sprite"])
		qty_lbl.text = str(slot["qty"]) if d["stack"] else ""


func _refresh_shop_ui():
	shop_money_lbl.text = "Uang: Rp %d   |   Bu Sari: \"Hari ini harga %s naik +25%%!\"   [E: Tutup]" % [money, daily_bonus_crop.capitalize()]
	for c in shop_buy_box.get_children():
		c.queue_free()
	for c in shop_sell_box.get_children():
		c.queue_free()

	for tid in GameData.BUYABLE_TOOL_IDS:
		var t_item = GameData.ITEMS[tid]
		var owned = _has_item(tid)
		_mk_shop_row(shop_buy_box,
			"%s (SUDAH DIMILIKI)" % t_item["name"] if owned else "Alat: %s — Rp %d" % [t_item["name"], t_item["buy"]],
			"Dimiliki" if owned else "Beli", "_buy_item", [tid])

	for id in GameData.BUYABLE_IDS:
		var item = GameData.ITEMS[id]
		_mk_shop_row(shop_buy_box, "%s — Rp %d" % [item["name"], item["buy"]], "Beli", "_buy_item", [id])

	_mk_shop_row(shop_buy_box,
		"Cangkul Baja (SUDAH DIMILIKI)" if hoe_upgraded else "Upgrade Cangkul Baja — Rp %d" % GameData.HOE_UPGRADE_COST,
		"Aktif" if hoe_upgraded else "Upgrade", "_buy_hoe_upgrade", [])
	_mk_shop_row(shop_buy_box,
		"Gembor Besar (SUDAH DIMILIKI)" if water_upgraded else "Upgrade Gembor Besar — Rp %d" % GameData.WATER_UPGRADE_COST,
		"Aktif" if water_upgraded else "Upgrade", "_buy_water_upgrade", [])

	var harvests = _get_harvest_counts()
	if harvests.empty():
		var l = Label.new()
		l.text = "Belum ada hasil panen di Hotbar/Tas.\nPanen tanaman dulu di ladang!"
		l.align = Label.ALIGN_CENTER
		shop_sell_box.add_child(l)
	else:
		for k in harvests.keys():
			var item = GameData.ITEMS[k]
			var price = _get_effective_sell_price(item)
			var tag = " [BONUS +25%]" if item["crop"] == daily_bonus_crop else ""
			_mk_shop_row(shop_sell_box, "%s (x%d) — Rp %d%s" % [item["name"], harvests[k], price, tag], "Jual 1", "_sell_one", [k])


func _refresh_sdg_ui():
	for c in sdg_box.get_children():
		c.queue_free()
	_mk_sdg_card("sdg_2", Color(0.86, 0.65, 0.22), "SDG 2 — TANPA KELAPARAN",
		"Panen: %d/%d  |  Variasi: %d/%d jenis  |  Tikus Sawah diusir: %d" % [total_harvested, GameData.TARGET_HARVEST, harvested_varieties.size(), GameData.TARGET_VARIETY, pests_repelled],
		clamp((float(total_harvested) / GameData.TARGET_HARVEST + float(harvested_varieties.size()) / GameData.TARGET_VARIETY) * 0.5, 0.0, 1.0))
	var econ = max(money, total_sales)
	_mk_sdg_card("sdg_8", Color(0.63, 0.10, 0.26), "SDG 8 — PEKERJAAN LAYAK & PERTUMBUHAN EKONOMI",
		"Uang: Rp %d  |  Total Penjualan: Rp %d  |  Target: Rp %d" % [money, total_sales, GameData.TARGET_MONEY],
		clamp(float(econ) / GameData.TARGET_MONEY, 0.0, 1.0))
	_mk_sdg_card("sdg_12", Color(0.74, 0.54, 0.18), "SDG 12 — KONSUMSI & PRODUKSI BERTANGGUNG JAWAB",
		"Eco-Score: %d/%d  |  Kompos: %d  |  Tanaman Layu: %d" % [eco_score, GameData.TARGET_ECO, compost_used, wilted_count],
		clamp(float(eco_score) / GameData.TARGET_ECO, 0.0, 1.0))
	var lpct = _land_cleared_pct()
	_mk_sdg_card("sdg_15", Color(0.34, 0.75, 0.17), "SDG 15 — EKOSISTEM DARATAN",
		"Lahan Dibersihkan: %d%% / %d%% (%d/%d rintangan)" % [int(lpct), int(GameData.TARGET_LAND_PCT), obstacles_cleared, initial_obstacles],
		clamp(lpct / GameData.TARGET_LAND_PCT, 0.0, 1.0))


func _update_hud():
	var hh = int(time_minutes / 60.0) % 24
	var mm = int(int(time_minutes) % 60 / 10) * 10
	var hearts = ""
	for i in range(GameData.MAX_HEARTS):
		hearts += "♥" if i < farm_chances else "♡"
	var weather = "Hujan" if is_raining else "Cerah"
	hud_top_lbl.text = "Hari %d  |  %02d:%02d  |  Cuaca: %s  |  Uang: Rp %d  |  Kesempatan Ladang: %s  |  Bonus Kota: %s (+25%%)" % [
		current_day, hh, mm, weather, money, hearts, daily_bonus_crop.capitalize()
	]

	var ep = float(energy) / GameData.MAX_ENERGY
	bar_energy.rect_size.x = 226.0 * ep
	bar_energy.color = Color(0.28, 0.78, 0.36) if ep > 0.5 else (Color(0.92, 0.72, 0.16) if ep > 0.25 else Color(0.88, 0.25, 0.22))
	lbl_energy.text = "Energi %d/%d" % [energy, GameData.MAX_ENERGY]

	bar_water.rect_size.x = 226.0 * (float(current_water) / max(1, max_water))
	lbl_water.text = "Air %d/%d" % [current_water, max_water]

	bar_eco.rect_size.x = 226.0 * (float(eco_score) / 100.0)
	lbl_eco.text = "Eco-Score %d%%" % eco_score

	if in_house:
		hud_zone_lbl.text = "DI DALAM RUMAH PETANI  |  Dekati Kasur [F/Spasi] untuk Tidur  |  Dekati Pintu Bawah [F/Spasi] untuk Keluar"
	else:
		var px = player_node.position.x / GameData.TILE_PX
		var py = player_node.position.y / GameData.TILE_PX
		var area = "AREA LADANG"
		if px >= 16.5:
			area = "AREA KOTA & TOKO"
		elif px <= 5.5 and py <= 4.2:
			area = "DEPAN RUMAH (Tekan F / Spasi untuk Masuk)"
		hud_zone_lbl.text = "%s  |  [Spasi/Klik] Aksi & Usir Tikus  |  [E] Toko  |  [I] Tas  |  [F] Masuk Rumah  |  [Esc] Jeda" % area
	if goal_lbl:
		if endless_mode:
			goal_lbl.text = "★ MODE BEBAS AKTIF ★\nLadang Kakek Produktif!\nPanen: %d | Uang: Rp %d\nTikus Diusir: %d | Eco: %d%%" % [total_harvested, money, pests_repelled, eco_score]
		else:
			var econ_now = max(money, total_sales)
			var lpct = int(_land_cleared_pct())
			var c1 = "✓" if (total_harvested >= GameData.TARGET_HARVEST and harvested_varieties.size() >= GameData.TARGET_VARIETY) else "•"
			var c2 = "✓" if econ_now >= GameData.TARGET_MONEY else "•"
			var c3 = "✓" if lpct >= int(GameData.TARGET_LAND_PCT) else "•"
			var c4 = "✓" if eco_score >= GameData.TARGET_ECO else "•"
			goal_lbl.text = "TARGET MENANG (SDGs):\n%s Panen: %d/%d (%d/%d jenis)\n%s Uang/Jual: Rp %d/%d\n%s Lahan: %d%%/%d%% | %s Eco: %d%%/%d%%" % [
				c1, total_harvested, GameData.TARGET_HARVEST, harvested_varieties.size(), GameData.TARGET_VARIETY,
				c2, econ_now, GameData.TARGET_MONEY,
				c3, lpct, int(GameData.TARGET_LAND_PCT),
				c4, eco_score, GameData.TARGET_ECO
			]
	_update_polish_hud()


# =====================================================================
# UI FACTORY HELPERS
# =====================================================================
func _mk_rect(parent, pos, sz, col):
	var r = ColorRect.new()
	r.rect_position = pos
	r.rect_size = sz
	r.color = col
	parent.add_child(r)
	return r

func _mk_lbl(parent, pos, sz, txt, align, col):
	var l = Label.new()
	l.rect_position = pos
	l.rect_size = sz
	l.text = txt
	l.align = align
	l.valign = Label.VALIGN_CENTER
	l.add_color_override("font_color", col)
	parent.add_child(l)
	return l

func _mk_btn(parent, pos, sz, txt, method_name):
	var b = Button.new()
	b.rect_position = pos
	b.rect_size = sz
	b.text = txt
	b.connect("pressed", self, method_name)
	parent.add_child(b)
	return b

func _mk_bar(parent, pos, sz, fill_col):
	var bg = _mk_rect(parent, pos, sz, Color(0.04, 0.06, 0.06, 0.92))
	var fill = _mk_rect(bg, Vector2(2, 2), Vector2(sz.x - 4, sz.y - 4), fill_col)
	var lbl = _mk_lbl(bg, Vector2(0, 0), sz, "", Label.ALIGN_CENTER, Color(1, 1, 1))
	return [fill, lbl]

func _mk_slot(parent, pos, sz, key_txt, is_hb, idx):
	var bg = _mk_rect(parent, pos, sz, Color(0.18, 0.22, 0.24, 0.92))
	bg.connect("gui_input", self, "_on_slot_gui_input", [is_hb, idx])
	var icon = TextureRect.new()
	icon.rect_position = Vector2(8, 6)
	icon.rect_size = Vector2(sz.x - 16, sz.y - 12)
	icon.expand = true
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(icon)
	if key_txt != "":
		var kl = _mk_lbl(bg, Vector2(3, 1), Vector2(18, 16), key_txt, Label.ALIGN_LEFT, Color(0.95, 0.90, 0.55))
		kl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ql = _mk_lbl(bg, Vector2(4, sz.y - 18), Vector2(sz.x - 8, 16), "", Label.ALIGN_RIGHT, Color(1, 1, 1))
	ql.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return [bg, icon, ql]

func _mk_shop_row(parent, text_str, btn_str, method_name, binds):
	var row = HBoxContainer.new()
	row.rect_min_size = Vector2(0, 34)
	var lbl = Label.new()
	lbl.text = text_str
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lbl)
	var btn = Button.new()
	btn.text = btn_str
	btn.rect_min_size = Vector2(88, 30)
	btn.connect("pressed", self, method_name, binds)
	row.add_child(btn)
	parent.add_child(row)

func _mk_sdg_card(badge_key, accent, title_str, desc_str, prog):
	var card = ColorRect.new()
	card.color = Color(0.14, 0.20, 0.19, 0.96)
	card.rect_min_size = Vector2(800, 88)
	sdg_box.add_child(card)
	var icon = TextureRect.new()
	icon.texture = textures.get(badge_key)
	icon.rect_position = Vector2(12, 12)
	icon.rect_size = Vector2(64, 64)
	icon.expand = true
	card.add_child(icon)
	_mk_lbl(card, Vector2(90, 6), Vector2(700, 22), title_str, Label.ALIGN_LEFT, accent)
	var dl = _mk_lbl(card, Vector2(90, 28), Vector2(700, 38), desc_str, Label.ALIGN_LEFT, Color(1, 1, 1))
	dl.autowrap = true
	var bbg = _mk_rect(card, Vector2(90, 70), Vector2(695, 10), Color(0.06, 0.08, 0.08, 1.0))
	_mk_rect(bbg, Vector2(0, 0), Vector2(695.0 * prog, 10), accent)


# =====================================================================
# INTERIOR RUMAH PETANI (TIDUR DI KASUR DI DALAM RUMAH)
# =====================================================================
func _build_house_interior():
	if house_root:
		house_root.queue_free()
	house_root = Node2D.new()
	house_root.visible = false
	add_child(house_root)

	# Latar gelap di luar ruangan rumah
	var bg_dark = ColorRect.new()
	bg_dark.rect_position = Vector2(-500, -400)
	bg_dark.rect_size = Vector2(1800, 1400)
	bg_dark.color = Color(0.06, 0.05, 0.05, 1.0)
	house_root.add_child(bg_dark)

	# Dinding kayu hangat (atas & samping)
	var wall_frame = ColorRect.new()
	wall_frame.rect_position = Vector2(44, 36)
	wall_frame.rect_size = Vector2(552, 464)
	wall_frame.color = Color(0.32, 0.20, 0.11, 1.0)
	house_root.add_child(wall_frame)

	var wall_top = ColorRect.new()
	wall_top.rect_position = Vector2(64, 52)
	wall_top.rect_size = Vector2(512, 64)
	wall_top.color = Color(0.48, 0.32, 0.19, 1.0)
	house_root.add_child(wall_top)

	# Jendela cahaya di dinding atas
	var win_frame = ColorRect.new()
	win_frame.rect_position = Vector2(280, 62)
	win_frame.rect_size = Vector2(80, 42)
	win_frame.color = Color(0.24, 0.14, 0.08, 1.0)
	house_root.add_child(win_frame)
	house_window_glass = ColorRect.new()
	var win_glass = house_window_glass
	win_glass.rect_position = Vector2(285, 67)
	win_glass.rect_size = Vector2(70, 32)
	win_glass.color = Color(0.62, 0.86, 0.96, 1.0)
	house_root.add_child(win_glass)

	# Lantai papan kayu 8x6 tile (64px per tile)
	for x in range(8):
		for y in range(6):
			var sp = Sprite.new()
			sp.texture = textures.get("interior_floor")
			sp.position = Vector2(96 + x * 64, 144 + y * 64)
			sp.scale = Vector2(0.5, 0.5)
			sp.z_index = 1
			house_root.add_child(sp)

	# Karpet tenun di tengah ruangan
	var rug = Sprite.new()
	rug.texture = textures.get("interior_rug")
	rug.position = Vector2(320, 290)
	rug.scale = Vector2(0.75, 0.65)
	rug.z_index = 2
	house_root.add_child(rug)

	# Kasur Batik di kiri atas (interaktif untuk tidur!)
	var bed = Sprite.new()
	bed.texture = textures.get("interior_bed")
	bed.position = house_bed_pos
	bed.scale = Vector2(0.56, 0.56)
	bed.z_index = 6
	house_root.add_child(bed)

	# Meja kayu & lentera di kanan atas
	var tbl = Sprite.new()
	tbl.texture = textures.get("interior_table")
	tbl.position = Vector2(475, 165)
	tbl.scale = Vector2(0.52, 0.52)
	tbl.z_index = 6
	house_root.add_child(tbl)

	# Keset Pintu Keluar di bagian bawah tengah
	var mat = Sprite.new()
	mat.texture = textures.get("interior_mat")
	mat.position = house_exit_pos
	mat.scale = Vector2(0.75, 0.65)
	mat.z_index = 4
	house_root.add_child(mat)

	# Petunjuk di dalam ruangan (dibungkus Node2D agar z_index aman!)
	var h_wrap = Node2D.new()
	h_wrap.position = Vector2(320, 490)
	h_wrap.z_index = 28
	house_hint_lbl = Label.new()
	house_hint_lbl.rect_position = Vector2(-260, -10)
	house_hint_lbl.rect_size = Vector2(520, 24)
	house_hint_lbl.align = Label.ALIGN_CENTER
	house_hint_lbl.add_color_override("font_color", Color(1.0, 0.95, 0.72))
	house_hint_lbl.add_color_override("font_color_shadow", Color(0, 0, 0, 0.95))
	h_wrap.add_child(house_hint_lbl)
	house_root.add_child(h_wrap)


func _set_in_house(flag):
	in_house = flag
	if world_root:
		world_root.visible = not flag
	if house_root:
		house_root.visible = flag
	if fx_root:
		fx_root.visible = not flag


func _is_near_house_door():
	return (not in_house) and player_node.position.distance_to(_tile_to_world(3, 3.0)) <= 125.0


func _enter_house():
	saved_outdoor_pos = _tile_to_world(3, 3.3)
	_set_in_house(true)
	player_node.position = Vector2(320, 392)
	door_cooldown = 0.55
	player_facing = Vector2(0, -1)
	fade_alpha = 0.85
	_play_sfx("sfx_click")
	_show_toast("Di dalam Rumah! Dekati Kasur lalu tekan [F] atau [Spasi] untuk tidur.", Color(0.24, 0.48, 0.68))


func _exit_house():
	_set_in_house(false)
	player_node.position = saved_outdoor_pos
	player_facing = Vector2(0, 1)
	fade_alpha = 0.85
	_play_sfx("sfx_click")


func _handle_interact_key():
	if in_house:
		if player_node.position.distance_to(house_bed_pos) <= 115.0:
			_sleep_at_bed()
		elif player_node.position.distance_to(house_exit_pos) <= 95.0:
			_exit_house()
		else:
			_show_toast("Dekati Kasur (kiri atas) untuk tidur, atau Keset Pintu (bawah) untuk keluar!", Color(0.65, 0.45, 0.15))
	else:
		if _is_near_house_door():
			_enter_house()
		elif _is_near_bu_sari():
			_toggle_shop()
		else:
			_show_toast("Pulanglah ke depan Pintu Rumah (kiri atas) lalu tekan [F] untuk masuk & tidur di kasur!", Color(0.24, 0.48, 0.68))


func _update_polish_hud():
	# 1. Tutorial Hari ke-1
	if tut_panel:
		if tut_step < 4 and current_day == 1 and not endless_mode:
			tut_panel.visible = true
			match tut_step:
				0: tut_lbl.text = "PANDUAN HARI 1 (1/4):\nPilih Cangkul (1), lalu tekan Spasi/Klik di tanah kosong untuk mencangkul."
				1: tut_lbl.text = "PANDUAN HARI 1 (2/4):\nPilih Benih Padi (3), lalu tekan Spasi/Klik di tanah yang sudah dicangkul."
				2: tut_lbl.text = "PANDUAN HARI 1 (3/4):\nPilih Gembor (2) & tekan Spasi di atas tanamanmu untuk menyiramnya."
				3: tut_lbl.text = "PANDUAN HARI 1 (4/4):\nPulang ke Rumah (kiri atas), tekan F & tidur di Kasur! Panen & jual ke Kota untuk beli alat baru."
		else:
			tut_panel.visible = false

	# 2. Panah Arah Hama Tikus Sawah
	if pest_arrow_bg:
		var active_pests = []
		for p in pests:
			if p["state"] != "flee":
				active_pests.append(p)
		if active_pests.empty() or in_house:
			pest_arrow_bg.visible = false
		else:
			pest_arrow_bg.visible = true
			var target_p = active_pests[0]
			var best_d = 999999.0
			for p in active_pests:
				var d = player_node.position.distance_to(p["root"].position)
				if p["state"] == "gnaw":
					d *= 0.4 # Prioritaskan tikus yang sedang menggerogoti!
				if d < best_d:
					best_d = d
					target_p = p
			var diff = target_p["root"].position - player_node.position
			var ang = rad2deg(diff.angle())
			var arrow = "→ KANAN"
			if ang >= -22.5 and ang < 22.5: arrow = "→ KANAN"
			elif ang >= 22.5 and ang < 67.5: arrow = "↘ KANAN BAWAH"
			elif ang >= 67.5 and ang < 112.5: arrow = "↓ BAWAH"
			elif ang >= 112.5 and ang < 157.5: arrow = "↙ KIRI BAWAH"
			elif ang >= 157.5 or ang < -157.5: arrow = "← KIRI"
			elif ang >= -157.5 and ang < -112.5: arrow = "↖ KIRI ATAS"
			elif ang >= -112.5 and ang < -67.5: arrow = "↑ ATAS"
			else: arrow = "↗ KANAN ATAS"
			var status_txt = "MENGGEROGOTI!" if target_p["state"] == "gnaw" else "MENDEKAT"
			pest_arrow_lbl.text = "⚠ TIKUS (%d) %s %s" % [active_pests.size(), status_txt, arrow]
			var pulse = 0.72 + abs(sin(OS.get_ticks_msec() * 0.008)) * 0.28
			pest_arrow_bg.color = Color(0.86 * pulse, 0.16, 0.12, 0.95)

	# 3. Tooltip Info Petak & Tanaman
	if tile_tip_bg:
		if in_house:
			tile_tip_bg.visible = false
		else:
			var tgt = _get_target_tile()
			var tip = ""
			if _in_bounds(tgt.x, tgt.y):
				var st = grid[tgt.x][tgt.y]
				if st["crop"] != "":
					var cdef = GameData.CROPS[st["crop"]]
					if st["wilted"]:
						tip = "%s (Layu) — Tekan Spasi/Klik untuk bersihkan" % cdef["name"]
					elif st["stage"] >= 3:
						tip = "★ %s — SIAP PANEN! Tekan Spasi / Klik Kiri ★" % cdef["name"]
					else:
						var w_str = "Sudah Disiram" if st["watered"] else "BELUM DISIRAM (Gembor 2)"
						tip = "%s • Tumbuh %d/%d hari • %s" % [cdef["name"], st["days"], cdef["days"], w_str]
				elif st["obs"] == "wood":
					tip = "Ranting Kayu — Bersihkan dengan Kapak (Beli di Toko Kota)"
				elif st["obs"] == "rock":
					tip = "Batu — Pecahkan dengan Beliung (Beli di Toko Kota)"
				elif st["obs"] == "weed":
					tip = "Gulma / Rumput Liar — Potong dengan Sabit (Beli di Toko Kota)"
				elif st["kind"] == "water":
					tip = "Kolam Air — Gunakan Gembor (2) untuk isi ulang air"
				elif st["kind"] == "tilled":
					tip = "Tanah Gembur (%s) — Tanam Benih (6–8)" % ("Basah" if st["watered"] else "Kering")
				elif st["kind"] == "dirt":
					tip = "Tanah Ladang — Gemburkan dengan Cangkul (1)"
			tile_tip_bg.visible = (tip != "")
			tile_tip_lbl.text = tip
