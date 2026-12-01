extends Control

const BG := Color("#080b1b")
const PANEL := Color("#111832")
const PANEL_2 := Color("#172344")
const CYAN := Color("#35e7ff")
const PURPLE := Color("#9b6cff")
const MUTED := Color("#9aa8ca")
const WHITE := Color("#f4f7ff")
const GOLD := Color("#ffd36a")

var language := "ar"
var mode := "ai" # ai or local
var difficulty := "hard"
var board: Array[String] = ["", "", "", "", "", "", "", "", ""]
var current_player := "X"
var game_over := false
var paused := false
var score_x := 0
var score_o := 0
var draws := 0
var wins := 0
var losses := 0
var moves := 0
var cell_buttons: Array[Button] = []
var status_label: Label
var score_label: Label
var result_label: Label
var board_box: GridContainer
var menu_panel: VBoxContainer
var game_panel: VBoxContainer
var settings_panel: VBoxContainer
var language_button: Button
var mode_button: Button
var difficulty_button: Button
var sound_on := true
var stats_label: Label

func _ready() -> void:
	_load_data()
	_build_interface()
	_show_menu()

func _load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://xo_data.cfg") == OK:
		language = str(cfg.get_value("save", "language", "ar"))
		score_x = int(cfg.get_value("save", "score_x", 0))
		score_o = int(cfg.get_value("save", "score_o", 0))
		draws = int(cfg.get_value("save", "draws", 0))
		wins = int(cfg.get_value("save", "wins", 0))
		losses = int(cfg.get_value("save", "losses", 0))
		sound_on = bool(cfg.get_value("save", "sound", true))

func _save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "language", language)
	cfg.set_value("save", "score_x", score_x)
	cfg.set_value("save", "score_o", score_o)
	cfg.set_value("save", "draws", draws)
	cfg.set_value("save", "wins", wins)
	cfg.set_value("save", "losses", losses)
	cfg.set_value("save", "sound", sound_on)
	cfg.save("user://xo_data.cfg")

func _tr(ar: String, en: String) -> String:
	return ar if language == "ar" else en

func _style_box(color: Color, border: Color = Color.TRANSPARENT, radius: int = 22, border_width: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.border_color = border
	s.border_width_left = border_width
	s.border_width_right = border_width
	s.border_width_top = border_width
	s.border_width_bottom = border_width
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	return s

func _build_interface() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var glow_top := ColorRect.new()
	glow_top.color = Color("#182456")
	glow_top.position = Vector2(-150, -230)
	glow_top.size = Vector2(1020, 500)
	glow_top.rotation = deg_to_rad(-8)
	glow_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(glow_top)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	root.add_theme_constant_override("margin_left", 28)
	root.add_theme_constant_override("margin_right", 28)
	root.add_theme_constant_override("margin_top", 24)
	root.add_theme_constant_override("margin_bottom", 24)
	add_child(root)

	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(top)
	var brand := Label.new()
	brand.text = "✦  XO  HD  PRO"
	brand.add_theme_font_size_override("font_size", 31)
	brand.add_theme_color_override("font_color", CYAN)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(brand)
	language_button = _button("عربي / EN", PANEL_2, CYAN, 15)
	language_button.custom_minimum_size = Vector2(120, 48)
	language_button.pressed.connect(_toggle_language)
	top.add_child(language_button)

	var subtitle := Label.new()
	subtitle.text = _tr("اللعبة الكلاسيكية... بتجربة مختلفة", "THE CLASSIC GAME. REIMAGINED.")
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", MUTED)
	root.add_child(subtitle)

	menu_panel = VBoxContainer.new()
	menu_panel.add_theme_constant_override("separation", 14)
	root.add_child(menu_panel)

	game_panel = VBoxContainer.new()
	game_panel.add_theme_constant_override("separation", 12)
	root.add_child(game_panel)

	settings_panel = VBoxContainer.new()
	settings_panel.add_theme_constant_override("separation", 12)
	root.add_child(settings_panel)

func _button(label_text: String, fill: Color, text_color: Color = WHITE, font_size: int = 20) -> Button:
	var b := Button.new()
	b.text = label_text
	b.custom_minimum_size = Vector2(0, 58)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", text_color)
	b.add_theme_color_override("font_hover_color", WHITE)
	b.add_theme_stylebox_override("normal", _style_box(fill))
	b.add_theme_stylebox_override("hover", _style_box(fill.lightened(0.12), CYAN, 22, 1))
	b.add_theme_stylebox_override("pressed", _style_box(PANEL_2, PURPLE, 22, 2))
	b.add_theme_stylebox_override("focus", _style_box(fill, CYAN, 22, 1))
	return b

func _label(text_value: String, size: int, color: Color = WHITE, centered: bool = true) -> Label:
	var l := Label.new()
	l.text = text_value
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()

func _show_menu() -> void:
	game_panel.hide()
	settings_panel.hide()
	menu_panel.show()
	_clear(menu_panel)
	menu_panel.add_child(_label(_tr("مرحباً بك في", "WELCOME TO"), 18, MUTED))
	menu_panel.add_child(_label("XO HD PRO", 42, CYAN))
	menu_panel.add_child(_label(_tr("تحدّى ذكاءك. وارفع سلسلة انتصاراتك.", "Challenge your mind. Build your winning streak."), 16, WHITE))
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 18
	menu_panel.add_child(spacer)
	var ai := _button(_tr("⚡  لاعب ضد الكمبيوتر", "⚡  PLAY VS AI"), PANEL_2, CYAN, 21)
	ai.pressed.connect(func(): mode = "ai"; _show_game())
	menu_panel.add_child(ai)
	var local := _button(_tr("👥  لاعبان على نفس الجهاز", "👥  TWO PLAYERS"), PANEL_2, PURPLE, 21)
	local.pressed.connect(func(): mode = "local"; _show_game())
	menu_panel.add_child(local)
	menu_panel.add_child(_label(_tr("مستوى الذكاء الاصطناعي", "AI DIFFICULTY"), 16, MUTED))
	var diffs := HBoxContainer.new()
	diffs.add_theme_constant_override("separation", 8)
	menu_panel.add_child(diffs)
	for item in [["easy", _tr("سهل", "EASY")], ["medium", _tr("متوسط", "MEDIUM")], ["hard", _tr("صعب", "HARD")]]:
		var d := _button(item[1], PANEL, CYAN if difficulty == item[0] else MUTED, 15)
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		d.custom_minimum_size.y = 48
		d.pressed.connect(func(): difficulty = item[0]; _show_menu())
		diffs.add_child(d)
	var settings := _button(_tr("⚙  الإعدادات والإحصائيات", "⚙  SETTINGS & STATS"), PANEL, WHITE, 17)
	settings.pressed.connect(_show_settings)
	menu_panel.add_child(settings)
	menu_panel.add_child(_label("OFFLINE • NO ADS • YOUR DEVICE", 12, MUTED))

func _show_game() -> void:
	menu_panel.hide()
	settings_panel.hide()
	game_panel.show()
	_clear(game_panel)
	var header := HBoxContainer.new()
	game_panel.add_child(header)
	var back := _button("‹  " + _tr("القائمة", "MENU"), PANEL, MUTED, 15)
	back.custom_minimum_size = Vector2(112, 48)
	back.pressed.connect(_show_menu)
	header.add_child(back)
	var heading := _label(_tr("المباراة", "MATCH"), 23, CYAN)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	var pause := _button(_tr("إيقاف", "PAUSE"), PANEL, GOLD, 15)
	pause.custom_minimum_size = Vector2(112, 48)
	pause.pressed.connect(_toggle_pause)
	header.add_child(pause)

	score_label = _label("", 18, WHITE)
	game_panel.add_child(score_label)
	_update_score()

	var status_card := PanelContainer.new()
	status_card.add_theme_stylebox_override("panel", _style_box(PANEL, Color("#263b70"), 18, 1))
	game_panel.add_child(status_card)
	status_label = _label("", 20, CYAN)
	status_card.add_child(status_label)

	board_box = GridContainer.new()
	board_box.columns = 3
	board_box.add_theme_constant_override("h_separation", 10)
	board_box.add_theme_constant_override("v_separation", 10)
	board_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	game_panel.add_child(board_box)
	cell_buttons.clear()
	for i in range(9):
		var cell := Button.new()
		cell.custom_minimum_size = Vector2(178, 154)
		cell.add_theme_font_size_override("font_size", 66)
		cell.add_theme_color_override("font_color", CYAN)
		cell.add_theme_stylebox_override("normal", _style_box(PANEL, Color("#263b70"), 18, 1))
		cell.add_theme_stylebox_override("hover", _style_box(PANEL_2, CYAN, 18, 2))
		cell.add_theme_stylebox_override("pressed", _style_box(PANEL_2, PURPLE, 18, 2))
		cell.pressed.connect(_on_cell_pressed.bind(i))
		board_box.add_child(cell)
		cell_buttons.append(cell)

	result_label = _label("", 17, GOLD)
	game_panel.add_child(result_label)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	game_panel.add_child(actions)
	var restart := _button(_tr("↻  جولة جديدة", "↻  NEW ROUND"), PANEL_2, CYAN, 17)
	restart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	restart.pressed.connect(_new_round)
	actions.add_child(restart)
	var reset := _button(_tr("تصفير النقاط", "RESET SCORE"), PANEL, MUTED, 15)
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset.pressed.connect(_reset_score)
	actions.add_child(reset)
	_new_round()

func _update_score() -> void:
	if score_label:
		score_label.text = "✕  %s     •     %s  ◯     •     %s  %s" % [score_x, score_o, draws, _tr("تعادل", "DRAWS")]

func _new_round() -> void:
	board = ["", "", "", "", "", "", "", "", ""]
	current_player = "X"
	game_over = false
	paused = false
	moves = 0
	result_label.text = ""
	_refresh_board()
	_update_status()

func _refresh_board() -> void:
	for i in range(9):
		var b := cell_buttons[i]
		b.text = board[i]
		b.disabled = paused or game_over or board[i] != ""
		b.add_theme_color_override("font_color", CYAN if board[i] == "X" else PURPLE)

func _update_status() -> void:
	if status_label == null:
		return
	if paused:
		status_label.text = _tr("المباراة متوقفة مؤقتاً", "GAME PAUSED")
	elif game_over:
		status_label.text = result_label.text
	elif mode == "ai" and current_player == "O":
		status_label.text = _tr("الذكاء الاصطناعي يفكر...", "AI IS THINKING...")
	else:
		status_label.text = _tr("دور اللاعب ", "PLAYER ") + current_player

func _on_cell_pressed(index: int) -> void:
	if paused or game_over or board[index] != "":
		return
	_make_move(index, current_player)
	if game_over:
		return
	if mode == "ai" and current_player == "O":
		_refresh_board()
		_update_status()
		await get_tree().create_timer(0.38).timeout
		if not paused and not game_over:
			_make_move(_choose_ai_move(), "O")

func _make_move(index: int, mark: String) -> void:
	if index < 0 or index >= 9 or board[index] != "" or game_over:
		return
	board[index] = mark
	moves += 1
	Input.vibrate_handheld(20)
	_refresh_board()
	var winner := _winner(board)
	if winner != "":
		game_over = true
		if winner == "X":
			score_x += 1
			if mode == "ai": wins += 1
			result_label.text = _tr("انتصار رائع! ✦", "VICTORY! ✦")
		else:
			score_o += 1
			if mode == "ai": losses += 1
			result_label.text = _tr("هذه الجولة للخصم", "OPPONENT WINS")
		_highlight_winner()
	elif moves >= 9:
		game_over = true
		draws += 1
		result_label.text = _tr("تعادل! مباراة متكافئة", "DRAW! WELL MATCHED")
	else:
		current_player = "O" if mark == "X" else "X"
	_update_score()
	_update_status()
	_save_data()

func _winner(state: Array[String]) -> String:
	var lines := [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]
	for line in lines:
		if state[line[0]] != "" and state[line[0]] == state[line[1]] and state[line[1]] == state[line[2]]:
			return state[line[0]]
	return ""

func _highlight_winner() -> void:
	var lines := [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]
	for line in lines:
		if board[line[0]] != "" and board[line[0]] == board[line[1]] and board[line[1]] == board[line[2]]:
			for idx in line:
				cell_buttons[idx].add_theme_stylebox_override("normal", _style_box(Color("#203b58"), GOLD, 18, 2))
			break

func _choose_ai_move() -> int:
	var available: Array[int] = []
	for i in range(9):
		if board[i] == "":
			available.append(i)
	if available.is_empty():
		return -1
	if difficulty == "easy":
		return available.pick_random()
	if difficulty == "medium":
		var win_move := _find_tactical("O")
		if win_move != -1: return win_move
		var block_move := _find_tactical("X")
		if block_move != -1: return block_move
		if 4 in available: return 4
		return available.pick_random()
	var best_score := -999
	var best_move := available[0]
	for move in available:
		var copy := board.duplicate()
		copy[move] = "O"
		var score := _minimax(copy, false, 0)
		if score > best_score:
			best_score = score
			best_move = move
	return best_move

func _find_tactical(mark: String) -> int:
	for i in range(9):
		if board[i] == "":
			var copy := board.duplicate()
			copy[i] = mark
			if _winner(copy) == mark:
				return i
	return -1

func _minimax(state: Array[String], maximizing: bool, depth: int) -> int:
	var result := _winner(state)
	if result == "O": return 10 - depth
	if result == "X": return depth - 10
	var empty := false
	for c in state:
		if c == "":
			empty = true
			break
	if not empty: return 0
	if maximizing:
		var best := -999
		for i in range(9):
			if state[i] == "":
				var next := state.duplicate()
				next[i] = "O"
				best = maxi(best, _minimax(next, false, depth + 1))
		return best
	else:
		var best := 999
		for i in range(9):
			if state[i] == "":
				var next := state.duplicate()
				next[i] = "X"
				best = mini(best, _minimax(next, true, depth + 1))
		return best

func _toggle_pause() -> void:
	paused = not paused
	_refresh_board()
	_update_status()

func _reset_score() -> void:
	score_x = 0
	score_o = 0
	draws = 0
	wins = 0
	losses = 0
	_update_score()
	_save_data()
	_new_round()

func _show_settings() -> void:
	menu_panel.hide()
	game_panel.hide()
	settings_panel.show()
	_clear(settings_panel)
	settings_panel.add_child(_label(_tr("الإعدادات والإحصائيات", "SETTINGS & STATS"), 28, CYAN))
	var stats := _label(_tr("انتصاراتك: %d     خسائر: %d     تعادلات: %d" % [wins, losses, draws], "WINS: %d     LOSSES: %d     DRAWS: %d" % [wins, losses, draws]), 17, WHITE)
	settings_panel.add_child(stats)
	var lang := _button(_tr("اللغة: العربية / English", "Language: English / Arabic"), PANEL_2, CYAN, 18)
	lang.pressed.connect(_toggle_language)
	settings_panel.add_child(lang)
	var sound := _button(_tr("الصوت: ", "SOUND: ") + (_tr("مفعّل", "ON") if sound_on else _tr("متوقف", "OFF")), PANEL, GOLD, 18)
	sound.pressed.connect(func(): sound_on = not sound_on; _save_data(); _show_settings())
	settings_panel.add_child(sound)
	var reset := _button(_tr("مسح الإحصائيات", "RESET STATISTICS"), PANEL, MUTED, 17)
	reset.pressed.connect(_reset_score)
	settings_panel.add_child(reset)
	var back := _button(_tr("رجوع للقائمة", "BACK TO MENU"), PANEL_2, WHITE, 18)
	back.pressed.connect(_show_menu)
	settings_panel.add_child(back)

func _toggle_language() -> void:
	language = "en" if language == "ar" else "ar"
	_save_data()
	if game_panel.visible:
		_show_game()
	elif settings_panel.visible:
		_show_settings()
	else:
		_show_menu()
