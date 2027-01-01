extends CanvasLayer

## Handles scene transitions between maps with a short fade overlay
## and places the player at the target spawn position after loading.

const FADE_DURATION: float = 0.13

var _fade_rect: ColorRect
var _is_transitioning: bool = false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_fade_rect)


## Changes to `scene_path` without overriding the player's initial position.
func goto_map(scene_path: String) -> void:
	await _transition_to(scene_path, false, Vector2.ZERO)


## Changes to `scene_path` and moves the player to `spawn_pos` (in pixels).
func goto_map_pos(scene_path: String, spawn_pos: Vector2) -> void:
	await _transition_to(scene_path, true, spawn_pos)


func _transition_to(scene_path: String, use_spawn: bool, spawn_pos: Vector2) -> void:
	if _is_transitioning or scene_path == "":
		return
	_is_transitioning = true

	await _fade_to(1.0)
	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("SceneRouter: failed to load '%s' (error %d)" % [scene_path, err])
		await _fade_to(0.0)
		_is_transitioning = false
		return

	# Wait for the new scene tree and node _ready() calls to complete.
	await get_tree().process_frame
	if use_spawn:
		_place_player(spawn_pos)

	await _fade_to(0.0)
	_is_transitioning = false


func _fade_to(target_alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_fade_rect, "color:a", target_alpha, FADE_DURATION)
	await tween.finished


func _place_player(spawn_pos: Vector2) -> void:
	var player: Node = get_tree().get_first_node_in_group("player")
	if player == null and get_tree().current_scene != null:
		player = get_tree().current_scene.find_child("CharacterBody", true, false)
	if player is Node2D:
		(player as Node2D).global_position = spawn_pos
		var cam: Camera2D = player.find_child("Camera2D*", true, false) as Camera2D
		if cam != null:
			cam.reset_smoothing()
