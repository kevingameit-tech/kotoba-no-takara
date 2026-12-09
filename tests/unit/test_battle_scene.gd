class_name TestBattleScene
extends GutTest

const BattleSceneScript = preload("res://battle/battle_scene.gd")
const FakeQuizEngineScript = preload("res://tests/fakes/fake_quiz_engine.gd")

var _scene: BattleScene = null
var _previous_locale: String


func before_each() -> void:
	_previous_locale = TranslationServer.get_locale()
	TranslationServer.set_locale("ro")
	_scene = BattleSceneScript.new()
	add_child_autofree(_scene)


func after_each() -> void:
	TranslationServer.set_locale(_previous_locale)


func test_router_setup_prevents_starting_the_demo() -> void:
	var fake := FakeQuizEngineScript.new()
	_scene.engine = fake
	_scene.setup(QuestionBank.get_encounter("c1_boss_tengu"))
	var question: Dictionary = _scene._current_question
	await get_tree().process_frame
	assert_eq(fake.pool_id, "c1_boss_tengu")
	assert_eq(_scene._current_question, question)


func test_setup_before_add_child_uses_requested_encounter() -> void:
	var scene := BattleSceneScript.new()
	scene.setup(QuestionBank.get_encounter("c1_boss_tengu"))
	add_child_autofree(scene)
	assert_eq(scene.enemy_battler.max_hp, 120)
	assert_false(scene._current_question.is_empty())


func test_flee_emits_once_and_freezes_the_battle() -> void:
	_scene.engine = FakeQuizEngineScript.new()
	_scene.setup(QuestionBank.get_encounter("c1_kappa_1"))
	watch_signals(_scene)
	_scene._on_flee_pressed()
	_scene._on_flee_pressed()
	_scene._on_choice_selected("a")
	assert_eq(get_signal_emit_count(_scene, "battle_finished"), 1)
	assert_eq(_scene.enemy_battler.current_hp, 50)
	assert_eq(_scene.correct_count, 0)
	assert_true(_scene._flee_button.disabled)


func test_english_feedback_uses_english_explanation() -> void:
	TranslationServer.set_locale("en")
	var fake := FakeQuizEngineScript.new()
	fake.script_submit_result("fake_q_0001", true, "a", {"en": "English hint", "ro": "Indiciu"})
	_scene.engine = fake
	_scene.setup(QuestionBank.get_encounter("c1_kappa_1"))
	_scene._on_choice_selected("a")
	assert_string_contains(_scene._feedback_label.text, "Correct: a")
	assert_eq(_scene._explain_label.text, "English hint")


func test_initial_setup_regular_enemy() -> void:
	var encounter = {
		"id": "c1_kappa_1",
		"chapter": 1,
		"pool_id": "c1_rows_a_k",
		"is_boss": false,
		"enemy": "res://battle/data/enemies/placeholder.tres"
	}
	_scene.setup(encounter)

	assert_eq(_scene.player_battler.current_hp, 100, "Jucătorul începe cu 100 HP")
	assert_eq(_scene.enemy_battler.current_hp, 50, "Inamicul obișnuit are 50 HP")
	assert_false(_scene.encounter_data["is_boss"], "Nu este boss")


func test_setup_tengu_boss_has_higher_hp() -> void:
	var encounter = {
		"id": "c1_boss_tengu",
		"chapter": 1,
		"pool_id": "c1_boss_tengu",
		"is_boss": true,
		"enemy": "res://battle/data/enemies/tengu.tres"
	}
	_scene.setup(encounter)

	assert_true(_scene.encounter_data["is_boss"], "Tengu este marcat ca boss")
	assert_eq(_scene.enemy_battler.max_hp, 120, "Tengu are HP ridicat (120 HP) conform cerinței")
	assert_eq(_scene.encounter_data["pool_id"], "c1_boss_tengu", "Folosește pool-ul greu c1_boss_tengu")


func test_setup_tengu_boss_with_real_question_bank_data() -> void:
	var encounter = QuestionBank.get_encounter("c1_boss_tengu")
	assert_false(encounter.is_empty(), "Întâlnirea c1_boss_tengu există în QuestionBank")
	_scene.setup(encounter)

	assert_true(_scene.encounter_data.get("is_boss", false), "Tengu este marcat ca boss în datele reale din encounters.json")
	assert_eq(_scene.enemy_battler.max_hp, 120, "Tengu are 120 HP conform resursei reale din encounters.json")
	assert_eq(_scene.encounter_data.get("phase2_pool_id", ""), "c1_boss_tengu_phase2", "Pool-ul de faza 2 este definit în encounters.json")
	assert_eq(_scene.phase2_pool_id, "c1_boss_tengu_phase2", "BattleScene preia corect pool-ul de faza 2 din datele reale")


func test_correct_answer_damages_enemy_and_shows_feedback() -> void:
	var fake_engine = FakeQuizEngineScript.new()
	fake_engine.queue_question({
		"qid": "test_q1",
		"item_id": "h_a",
		"mode": "choice",
		"prompt_text": "あ",
		"choices": ["a", "i", "u", "e"]
	}, "a")

	_scene.engine = fake_engine
	_scene.setup({
		"id": "c1_kappa_1",
		"pool_id": "c1_rows_a_k",
		"is_boss": false
	})

	watch_signals(_scene)
	# Simulăm alegerea răspunsului corect
	_scene._on_choice_selected("a")

	assert_eq(_scene.correct_count, 1, "Contorul de răspunsuri corecte este incrementat")
	assert_lt(_scene.enemy_battler.current_hp, 50, "Inamicul primește daune la răspuns corect")
	assert_true("Corect: a" in _scene._feedback_label.text, "Răspunsul corect este afișat explicit în UI")


func test_wrong_answer_damages_player_and_shows_expected() -> void:
	var fake_engine = FakeQuizEngineScript.new()
	fake_engine.queue_question({
		"qid": "test_q2",
		"item_id": "h_a",
		"mode": "choice",
		"prompt_text": "あ",
		"choices": ["a", "i", "u", "e"]
	}, "a")

	_scene.engine = fake_engine
	_scene.setup({
		"id": "c1_kappa_1",
		"pool_id": "c1_rows_a_k",
		"is_boss": false
	})

	# Simulăm alegerea unui răspuns greșit
	_scene._on_choice_selected("i")

	assert_eq(_scene.wrong_count, 1, "Contorul de răspunsuri greșite este incrementat")
	assert_lt(_scene.player_battler.current_hp, 100, "Jucătorul primește daune la răspuns greșit")
	assert_true("Răspuns corect: a" in _scene._feedback_label.text, "Răspunsul corect așteptat este afișat la greșeală")


func test_battle_win_signal_emission() -> void:
	_scene.engine = FakeQuizEngineScript.new()
	_scene.setup({
		"id": "c1_kappa_1",
		"pool_id": "c1_rows_a_k",
		"is_boss": false
	})

	watch_signals(_scene)
	_scene.enemy_battler.current_hp = 25
	_scene._on_choice_selected("a")

	assert_signal_emitted(_scene, "battle_finished")
	var signal_args = get_signal_parameters(_scene, "battle_finished")
	assert_not_null(signal_args, "Semnalul trebuie să aibă parametri")
	assert_eq(signal_args[0]["outcome"], "win", "Rezultatul luptei este win")
	assert_eq(signal_args[0]["encounter_id"], "c1_kappa_1", "ID-ul întâlnirii este transmis corect")


func test_battle_flee_signal_emission() -> void:
	_scene.setup({
		"id": "c1_kappa_1",
		"pool_id": "c1_rows_a_k",
		"is_boss": false
	})

	watch_signals(_scene)
	_scene._on_flee_pressed()

	assert_signal_emitted(_scene, "battle_finished")
	var signal_args = get_signal_parameters(_scene, "battle_finished")
	assert_eq(signal_args[0]["outcome"], "flee", "Rezultatul luptei este flee")


func test_wrong_answer_can_end_the_battle_once() -> void:
	_scene.engine = FakeQuizEngineScript.new()
	_scene.setup(QuestionBank.get_encounter("c1_kappa_1"))
	_scene.player_battler.current_hp = 1
	watch_signals(_scene)
	_scene._on_choice_selected("i")
	_scene._on_flee_pressed()
	assert_eq(_scene.player_battler.current_hp, 0)
	assert_eq(get_signal_emit_count(_scene, "battle_finished"), 1)
	var result: Dictionary = get_signal_parameters(_scene, "battle_finished")[0]
	assert_eq(result["outcome"], "lose")
	assert_eq(result["wrong"], 1)


func test_buttons_meet_48px_accessibility_constraint() -> void:
	_scene.setup({
		"id": "c1_kappa_1",
		"pool_id": "c1_rows_a_k",
		"is_boss": false
	})

	var buttons = _scene.find_children("*", "Button", true, false)
	assert_gt(buttons.size(), 0, "Trebuie să existe butoane în scenă")
	for btn in buttons:
		var button: Button = btn
		assert_true(button.custom_minimum_size.x >= 48.0, "Lățimea butonului '%s' e >= 48px" % button.text)
		assert_true(button.custom_minimum_size.y >= 48.0, "Înălțimea butonului '%s' e >= 48px" % button.text)
