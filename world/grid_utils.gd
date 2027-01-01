class_name GridUtils
extends RefCounted

## Pure grid math helpers used by Player movement, NPC interaction, and camera limits.
## All methods are static so callers never need to instantiate GridUtils.


## Converts a world position in pixels to its grid cell coordinates.
## Uses floori() so negative positions map to the correct cell (e.g. -1 -> -1, not 0).
static func world_to_cell(pos: Vector2, tile: int) -> Vector2i:
	return Vector2i(floori(pos.x / tile), floori(pos.y / tile))


## Converts grid cell coordinates to the world position of that cell's center in pixels.
static func cell_to_world(cell: Vector2i, tile: int) -> Vector2:
	return Vector2((cell.x + 0.5) * tile, (cell.y + 0.5) * tile)


## Returns the adjacent cell directly in front of `cell` along `dir`.
static func facing_cell(cell: Vector2i, dir: Vector2i) -> Vector2i:
	return cell + dir


## Returns true if `cell` is marked as blocked in the `blocked` dictionary.
## Uses get(..., false) so both missing entries and entries set to false are walkable.
static func is_blocked(cell: Vector2i, blocked: Dictionary) -> bool:
	return bool(blocked.get(cell, false))
