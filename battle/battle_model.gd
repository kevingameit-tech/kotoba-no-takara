class_name BattleModel
extends RefCounted

## Gestionează logica și stările mașinii de stări pentru sistemul de luptă.

enum State { START, CHOOSE_ACTION, QUESTION, ENEMY_TURN, WIN, LOSE, FLEE }

var current_state: State = State.START
var player: Battler
var enemy: Battler
var player_hp: int:
	get:
		return player.current_hp
	set(value):
		player.current_hp = clampi(value, 0, player.max_hp)
var enemy_hp: int:
	get:
		return enemy.current_hp
	set(value):
		enemy.current_hp = clampi(value, 0, enemy.max_hp)
var quiz_engine: QuizEngine = null

signal battle_finished(result: String)


func _init() -> void:
	setup()
	current_state = State.START


## Inițializează lupta primind motorul de quiz și setările inițiale.
func setup(p_quiz_engine: QuizEngine = null, p_player: Battler = null, p_enemy: Battler = null) -> void:
	quiz_engine = p_quiz_engine
	player = p_player
	if player == null:
		player = Battler.new()
		player.attack_power = 25
	enemy = p_enemy
	if enemy == null:
		enemy = Battler.new()
		enemy.max_hp = 50
		enemy.current_hp = 50
		enemy.attack_power = 20
	current_state = State.CHOOSE_ACTION


## Jucătorul alege să atace (trece la starea de întrebare).
func choose_attack() -> void:
	if current_state != State.CHOOSE_ACTION:
		return
	current_state = State.QUESTION


## Jucătorul alege să fugă din luptă.
func choose_flee() -> void:
	if current_state != State.CHOOSE_ACTION and current_state != State.QUESTION:
		return
	current_state = State.FLEE
	emit_signal("battle_finished", "flee")


## Verifică răspunsul venit de la quiz și actualizează stările (HP).
func resolve_answer(is_correct: bool) -> void:
	if current_state != State.QUESTION:
		return

	if is_correct:
		enemy.take_damage(player.attack_power)
		if not enemy.is_alive():
			current_state = State.WIN
			emit_signal("battle_finished", "win")
			return
	else:
		player.take_damage(enemy.attack_power)
		if not player.is_alive():
			current_state = State.LOSE
			emit_signal("battle_finished", "lose")
			return

	current_state = State.CHOOSE_ACTION


## Validează răspunsul prin motorul injectat înainte de a aplica daune.
func submit_answer(qid: String, answer: String, elapsed_ms: int) -> Dictionary:
	if current_state != State.QUESTION or quiz_engine == null:
		return {}
	var result: Dictionary = quiz_engine.submit(qid, answer, elapsed_ms)
	if not result.is_empty():
		resolve_answer(bool(result.get("correct", false)))
	return result
