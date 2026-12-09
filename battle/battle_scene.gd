class_name BattleScene
extends Control

## Scena principală de luptă (BattleScene).
## Gestionează interfața vizuală, butoanele accesibile (min. 48px), integrarea cu
## QuizEngine real (sau test double), datele din encounters.json și semnalul de final.
## Contract: docs/contracts.md, secțiunea 9 și 10.

signal battle_finished(result: Dictionary)
signal phase_changed(new_phase: int)

const KANA_FONT: String = "res://fonts/dotgothic16_kana.ttf"
const BATTLE_TRANSLATIONS: String = "res://battle/battle_ui.%s.translation"
const COLOR_BG: Color = Color("14213d")
const COLOR_BUTTON: Color = Color("25324d")
const COLOR_RIGHT: Color = Color("2e8f5a")
const COLOR_WRONG: Color = Color("c2541f")
const COLOR_TEXT: Color = Color("f4efe6")
const COLOR_MUTED: Color = Color("a9b3c4")

## Seed opțional pentru determinism în teste (-1 = aleatoriu).
@export var rng_seed: int = -1

## Sursa de date pentru întrebări (null = QuestionBank autoload).
var bank: Object = null

## Motorul de quiz (dacă e null, setup() creează o instanță reală de QuizEngine).
var engine: QuizEngine = null

## Combatantul jucătorului și al inamicului.
var player_battler: Battler = null
var enemy_battler: Battler = null

## Datele întâlnirii curente (din encounters.json).
var encounter_data: Dictionary = {}

## Gestiunea fazelor de boss (Faza 1 / Faza 2).
var current_phase: int = 1
var phase2_pool_id: String = ""
var phase2_hp_ratio: float = 0.5

## Contoare pentru statistici.
var correct_count: int = 0
var wrong_count: int = 0

## Stare internă.
var _is_setup: bool = false
var _battle_ended: bool = false
var _model: BattleModel = BattleModel.new()
var _current_question: Dictionary = {}
var _asked_at_ms: int = 0
var _answered: bool = false

# Noduri UI create dinamic pentru independență totală și robustețe.
var _enemy_info_label: Label
var _enemy_hp_bar: ProgressBar
var _player_hp_bar: ProgressBar
var _player_info_label: Label
var _kana_label: Label
var _feedback_label: Label
var _explain_label: Label
var _choices_container: HBoxContainer
var _actions_container: HBoxContainer
var _next_button: Button
var _flee_button: Button


func _ready() -> void:
	_build_ui()
	setup_accessible_buttons()
	if _is_setup:
		_start_encounter()
	else:
		_start_demo_if_needed.call_deferred()


func _start_demo_if_needed() -> void:
	# Dacă scena este rulată independent (F6) și setup() nu a fost apelat din exterior,
	# pornim o luptă demonstrativă implicită (conform contractului, secțiunea 9).
	if not _is_setup:
		setup(QuestionBank.get_encounter("c1_kappa_1"))


## Inițializează lupta pe baza dicționarului de întâlnire (din encounters.json).
func setup(encounter: Dictionary) -> void:
	encounter_data = encounter.duplicate(true)
	_is_setup = true
	_battle_ended = false
	correct_count = 0
	wrong_count = 0
	_answered = false
	if is_node_ready():
		_start_encounter()


func _start_encounter() -> void:
	var pool_id: String = str(encounter_data.get("pool_id", "c1_rows_a_k"))
	var is_boss: bool = bool(encounter_data.get("is_boss", false))
	var enemy_path: String = str(encounter_data.get("enemy", "res://battle/data/enemies/placeholder.tres"))

	# 1. Încărcăm resursa de inamic (EnemyData sau BossData).
	var enemy_resource: Resource = null
	if ResourceLoader.exists(enemy_path):
		enemy_resource = load(enemy_path)
	elif is_boss and ResourceLoader.exists("res://battle/data/enemies/tengu.tres"):
		enemy_resource = load("res://battle/data/enemies/tengu.tres")
	elif ResourceLoader.exists("res://battle/data/enemies/placeholder.tres"):
		enemy_resource = load("res://battle/data/enemies/placeholder.tres")

	# Inițializare parametri faza de boss
	current_phase = 1
	phase2_pool_id = str(encounter_data.get("phase2_pool_id", "")) if is_boss else ""
	if enemy_resource != null and "phase2_hp_ratio" in enemy_resource:
		phase2_hp_ratio = float(enemy_resource.phase2_hp_ratio)
	else:
		phase2_hp_ratio = 0.5

	# 2. Inițializăm Battler-ul jucătorului și al inamicului.
	player_battler = Battler.new()
	player_battler.max_hp = 100
	player_battler.current_hp = 100
	player_battler.attack_power = 25
	player_battler.defense = 5

	enemy_battler = Battler.new()
	if enemy_resource != null:
		enemy_battler.initialize_from_data(enemy_resource)
	else:
		# Fallback dacă resursa nu există: boss-ul Tengu are 120 HP, inamicul de rând 50 HP.
		enemy_battler.max_hp = 120 if is_boss else 50
		enemy_battler.current_hp = enemy_battler.max_hp
		enemy_battler.attack_power = 15 if is_boss else 10
		enemy_battler.defense = 4 if is_boss else 2

	# 3. În joc, folosim QuizEngine real (testele pot injecta un FakeQuizEngine înainte de setup).
	if engine == null:
		engine = QuizEngine.new(bank)
	engine.start(pool_id, rng_seed)
	_model.setup(engine, player_battler, enemy_battler)

	# 4. Actualizăm interfața cu noile date.
	_update_ui_state()
	_show_next_question()


## Asigură că toate butoanele respectă dimensiunea minimă accesibilă de 48px.
func setup_accessible_buttons() -> void:
	for node in find_children("*", "Button", true, false):
		if node is Button:
			node.custom_minimum_size.x = maxf(node.custom_minimum_size.x, 48.0)
			node.custom_minimum_size.y = maxf(node.custom_minimum_size.y, 48.0)


## Încarcă următoarea întrebare din QuizEngine.
func _show_next_question() -> void:
	if engine == null or _battle_ended:
		return

	_current_question = engine.next_question()
	_answered = false
	_kana_label.text = str(_current_question.get("prompt_text", ""))
	_feedback_label.text = ""
	_explain_label.text = ""
	_next_button.visible = false
	_flee_button.disabled = false

	# Curățăm butoanele anterioare de opțiuni
	for child in _choices_container.get_children():
		_choices_container.remove_child(child)
		child.free()

	if _current_question.is_empty():
		_feedback_label.text = _battle_text("BATTLE_NO_QUESTIONS")
		_flee_button.grab_focus()
		return

	_model.choose_attack()

	# Creăm cele 4 butoane de opțiuni (romaji)
	var choices: Array = _current_question.get("choices", [])
	for choice in choices:
		var btn: Button = _create_styled_button(str(choice))
		btn.pressed.connect(_on_choice_selected.bind(str(choice)))
		_choices_container.add_child(btn)

	if _choices_container.get_child_count() > 0:
		(_choices_container.get_child(0) as Button).grab_focus()

	_asked_at_ms = Time.get_ticks_msec()
	setup_accessible_buttons()


## Tratează selectarea unei variante de răspuns de către jucător.
func _on_choice_selected(chosen: String) -> void:
	if _current_question.is_empty() or _answered or _battle_ended:
		return

	_answered = true
	var elapsed_ms: int = Time.get_ticks_msec() - _asked_at_ms
	var qid: String = str(_current_question.get("qid", ""))

	# Trimitem răspunsul la QuizEngine
	var result: Dictionary = _model.submit_answer(qid, chosen, elapsed_ms)
	if result.is_empty():
		_show_next_question()
		return
	var expected: String = str(result.get("expected", ""))
	var is_correct: bool = bool(result.get("correct", false))
	_log_answer(qid, chosen, is_correct, elapsed_ms)

	# Actualizăm butoanele vizual (dezactivare + culori)
	for child in _choices_container.get_children():
		if child is Button:
			child.disabled = true
			if child.text == expected:
				_paint_button(child, COLOR_RIGHT)
			elif child.text == chosen:
				_paint_button(child, COLOR_WRONG)

	# Regula Definition of Done: Răspunsul corect e afișat clar, nu doar o culoare!
	if is_correct:
		correct_count += 1
		_feedback_label.text = _battle_text("BATTLE_CORRECT") % expected
		_feedback_label.add_theme_color_override("font_color", COLOR_RIGHT.lightened(0.3))
		_check_boss_phase_transition()
	else:
		wrong_count += 1
		_feedback_label.text = _battle_text("BATTLE_WRONG") % [chosen, expected]
		_feedback_label.add_theme_color_override("font_color", COLOR_WRONG.lightened(0.3))

	var explain_data: Dictionary = result.get("explain", {})
	var language: String = _battle_language()
	_explain_label.text = str(explain_data.get(language, ""))
	if _explain_label.text.is_empty():
		_explain_label.text = str(explain_data.get("en" if language == "ro" else "ro", ""))

	_update_ui_state()

	# Verificăm condițiile de sfârșit de luptă
	if _model.current_state == BattleModel.State.WIN:
		_feedback_label.text += "  " + _battle_text("BATTLE_WIN")
		_finish_battle("win")
	elif _model.current_state == BattleModel.State.LOSE:
		_feedback_label.text += "  " + _battle_text("BATTLE_LOSE")
		_finish_battle("lose")
	else:
		_next_button.visible = true
		_next_button.grab_focus()


## Jucătorul alege să fugă din luptă.
func _on_flee_pressed() -> void:
	_model.choose_flee()
	if _model.current_state == BattleModel.State.FLEE:
		_finish_battle("flee")


func _log_answer(qid: String, chosen: String, correct: bool, elapsed_ms: int) -> void:
	var telemetry := get_node_or_null("/root/Telemetry")
	if telemetry == null:
		return
	var mode: String = str(_current_question.get("mode", QuizEngine.MODE_CHOICE))
	telemetry.call("log_event", "answer", {
		"encounter_id": str(encounter_data.get("id", "c1_kappa_1")),
		"qid": qid,
		"item_id": str(_current_question.get("item_id", "")),
		"mode": mode,
		"correct": correct,
		"elapsed_ms": elapsed_ms,
		"chosen": chosen if mode == QuizEngine.MODE_CHOICE else "",
	})


## Emite semnalul de final conform contractului din secțiunea 9.
func _finish_battle(outcome: String) -> void:
	if _battle_ended:
		return
	_battle_ended = true
	_flee_button.disabled = true
	_next_button.hide()
	for button: Button in _choices_container.get_children():
		button.disabled = true
	var enc_id: String = str(encounter_data.get("id", "c1_kappa_1"))
	var final_result: Dictionary = {
		"encounter_id": enc_id,
		"outcome": outcome,
		"correct": correct_count,
		"wrong": wrong_count,
	}
	emit_signal("battle_finished", final_result)


## Verifică și aplică tranziția la Faza 2 dacă inamicul este un boss și HP-ul a scăzut sub prag.
func check_boss_phase_transition() -> bool:
	return _check_boss_phase_transition()


func _check_boss_phase_transition() -> bool:
	if not _battle_ended and current_phase == 1 and phase2_pool_id != "" and enemy_battler != null and enemy_battler.is_alive():
		var threshold_hp: float = enemy_battler.max_hp * phase2_hp_ratio
		if enemy_battler.current_hp <= threshold_hp:
			current_phase = 2
			if engine != null:
				engine.start(phase2_pool_id, rng_seed)
			emit_signal("phase_changed", 2)
			_feedback_label.text += "  " + _battle_text("BATTLE_PHASE_2_NOTICE")
			_update_ui_state()
			return true
	return false


## Actualizează etichetele și barele de viață.
func _update_ui_state() -> void:
	if enemy_battler != null:
		var boss_tag: String = ""
		if current_phase == 2:
			boss_tag = " [%s]" % _battle_text("BATTLE_PHASE_2")
		elif encounter_data.get("is_boss", false):
			boss_tag = " [BOSS]"
		var enemy_name := _battle_text("BATTLE_ENEMY_PLACEHOLDER")
		var source := enemy_battler.source_data as EnemyData
		if source != null and not source.name_key.is_empty():
			enemy_name = _battle_text(source.name_key)
		enemy_name += boss_tag
		_enemy_info_label.text = "%s: %d / %d HP" % [enemy_name, enemy_battler.current_hp, enemy_battler.max_hp]
		_enemy_hp_bar.max_value = enemy_battler.max_hp
		_enemy_hp_bar.value = enemy_battler.current_hp

	if player_battler != null:
		_player_info_label.text = "%s: %d / %d HP" % [_battle_text("BATTLE_PLAYER"), player_battler.current_hp, player_battler.max_hp]
		_player_hp_bar.max_value = player_battler.max_hp
		_player_hp_bar.value = player_battler.current_hp


## Construiește structura vizuală a scenei în mod programatic pentru fiabilitate totală.
func _build_ui() -> void:
	if ResourceLoader.exists(KANA_FONT):
		var font_var: FontVariation = FontVariation.new()
		font_var.base_font = ThemeDB.fallback_font
		font_var.fallbacks = [load(KANA_FONT)]
		var battle_theme: Theme = Theme.new()
		battle_theme.default_font = font_var
		theme = battle_theme

	var bg: ColorRect = ColorRect.new()
	bg.color = COLOR_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)

	var margin: MarginContainer = MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	scroll.add_child(margin)

	var main_vbox: VBoxContainer = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 4)
	margin.add_child(main_vbox)

	# Zona Inamic (Sus)
	_enemy_info_label = _create_label("EnemyInfo", "", 16, COLOR_TEXT)
	main_vbox.add_child(_enemy_info_label)

	_enemy_hp_bar = ProgressBar.new()
	_enemy_hp_bar.custom_minimum_size = Vector2(0, 16)
	_enemy_hp_bar.show_percentage = false
	main_vbox.add_child(_enemy_hp_bar)

	# Zona Întrebare Kana (Mijloc)
	_kana_label = _create_label("KanaPrompt", "あ", 72, COLOR_TEXT)
	main_vbox.add_child(_kana_label)

	_feedback_label = _create_label("Feedback", "", 18, COLOR_TEXT)
	_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	main_vbox.add_child(_feedback_label)

	_explain_label = _create_label("Explain", "", 14, COLOR_MUTED)
	_explain_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	main_vbox.add_child(_explain_label)

	# Opțiunile de răspuns (4 butoane romaji)
	_choices_container = HBoxContainer.new()
	_choices_container.alignment = BoxContainer.ALIGNMENT_CENTER
	_choices_container.add_theme_constant_override("separation", 12)
	main_vbox.add_child(_choices_container)

	# Zona Jucător (Jos)
	_player_info_label = _create_label("PlayerInfo", "", 16, COLOR_TEXT)
	main_vbox.add_child(_player_info_label)

	_player_hp_bar = ProgressBar.new()
	_player_hp_bar.custom_minimum_size = Vector2(0, 16)
	_player_hp_bar.show_percentage = false
	main_vbox.add_child(_player_hp_bar)

	# Butoane de acțiune secundare (ex: Fugi)
	_actions_container = HBoxContainer.new()
	_actions_container.alignment = BoxContainer.ALIGNMENT_CENTER
	_actions_container.add_theme_constant_override("separation", 12)
	main_vbox.add_child(_actions_container)

	_next_button = _create_styled_button(_battle_text("BATTLE_NEXT"))
	_next_button.visible = false
	_next_button.pressed.connect(_show_next_question)
	_actions_container.add_child(_next_button)

	_flee_button = _create_styled_button(_battle_text("BATTLE_FLEE"))
	_flee_button.pressed.connect(_on_flee_pressed)
	_actions_container.add_child(_flee_button)


func _battle_language() -> String:
	return "ro" if TranslationServer.get_locale().get_slice("_", 0) == "ro" else "en"


func _battle_text(key: String) -> String:
	var shared_text: String = tr(key)
	if shared_text != key:
		return shared_text
	var translation := load(BATTLE_TRANSLATIONS % _battle_language()) as Translation
	var message: String = translation.get_message(key)
	return key if message.is_empty() else message


func _create_label(p_name: String, p_text: String, p_size: int, p_color: Color) -> Label:
	var lbl: Label = Label.new()
	lbl.name = p_name
	lbl.text = p_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", p_size)
	lbl.add_theme_color_override("font_color", p_color)
	return lbl


func _create_styled_button(p_text: String) -> Button:
	var btn: Button = Button.new()
	btn.text = p_text
	btn.custom_minimum_size = Vector2(110, 48) # Minim 48px pentru accesibilitate
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", COLOR_TEXT)
	btn.add_theme_color_override("font_disabled_color", COLOR_TEXT)
	for state in ["normal", "pressed", "disabled"]:
		btn.add_theme_stylebox_override(state, _make_flat_box(COLOR_BUTTON))
	btn.add_theme_stylebox_override("hover", _make_flat_box(COLOR_BUTTON.lightened(0.15)))
	var focus_box := _make_flat_box(Color.TRANSPARENT)
	focus_box.border_color = COLOR_TEXT
	focus_box.set_border_width_all(2)
	btn.add_theme_stylebox_override("focus", focus_box)
	return btn


func _paint_button(btn: Button, color: Color) -> void:
	btn.add_theme_stylebox_override("disabled", _make_flat_box(color))


func _make_flat_box(bg_color: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = bg_color
	box.set_corner_radius_all(6)
	return box
