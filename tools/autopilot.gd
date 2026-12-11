extends RefCounted
## Walks the real player from door to door through the input actions only (look_*
## and move_forward), like a player with a gamepad. Never teleports and never sets
## a transform. Used by the tests with the levels of the steps.
## In the goal room, which has no door, it walks onto the goal pad.
## Tutorial 04's, unchanged for tutorials 05 to 11: in a room whose door is locked it first walks to the key (a child of the room,
## named Key) and picks it up by walking into it, then goes to the door.
## Tutorial 15: in a gallery whose painting puzzle is not solved yet it first hangs every painting in its own outline, the way a
## player does it: it walks to the hook of a painting that hangs wrong and faces it, presses F (search) to take it down, walks to the
## hook whose outline is that painting's shape, presses F to hang it there (and holds the painting that hung there), and so on.
## Call physics_step() once per physics frame.

const TURN_IN_PLACE := 0.35 ## Radians. Stand still and turn while the target is further off than this.
const PASSED_DEPTH := 1.0 ## Metres behind the door plane before the next door becomes the target.
const THROUGH_DEPTH := 1.2 ## Metres in front of the door plane: from here on walk straight through.
const STICK_GAIN := 1.6 ## Stick strength per radian of error, on top of the 0.2 dead zone.
const PAD_REACHED := 0.3 ## Metres from the middle of the pad: stop walking.
const STAND_OUT := 1.1 ## Metres from the wall to where the player stands to use a hook.
const STAND_REACHED := 0.25 ## Metres from that point: stop walking and face the hook.
const FACE_ERROR := 0.08 ## Radians. Facing the hook this well, press F.
const PRESS_GAP := 12 ## Ticks between two presses of F, so the hands and the hook have their new state.

var fetch_keys := true ## Fetch the key of a locked room before going to its door. Off: walk straight at the door and get refused.
var fetch_every_key := false ## Also fetch a key whose door is not locked (step 1, where the key has no use yet).

var door_index := 0 ## The room whose exit door is the current target.
var presses := 0 ## Presses of F at a hook so far.
var _level: Node3D
var _press_wait := 0

func _init(level: Node3D) -> void:
	_level = level

func physics_step() -> void:
	var player: CharacterBody3D = _level.player
	var room: Node3D = _level.rooms.get(door_index)
	if room == null:
		release()
		return

	var exit_marker := room.get("exit") as Marker3D
	if exit_marker == null:
		_walk_to_pad(player, room.get_node("GoalPad") as Node3D)
		return

	var gallery := _unsolved_gallery(room)
	if gallery != null:
		_work_gallery(player, gallery)
		return

	var key := _key_to_fetch(room)
	if key != null:
		_walk_to_key(player, key)
		return

	var door_point := exit_marker.global_transform
	var forward := -door_point.basis.z
	var depth := (player.global_position - door_point.origin).dot(forward) ## Negative in front of the door.
	if depth > PASSED_DEPTH:
		door_index += 1
		return

	# First aim at the middle of the doorway, close to it straight through.
	var aim := door_point.origin if depth < -THROUGH_DEPTH else door_point.origin + forward * 3.0
	var direction := aim - player.global_position
	var error := wrapf(atan2(-direction.x, -direction.z) - player.rotation.y, -PI, PI)
	_steer(error)
	if absf(error) < TURN_IN_PLACE:
		Input.action_press("move_forward")
	else:
		Input.action_release("move_forward")

## How far the player is in front of the door of room index; negative before it.
## The goal room has no door: the player never gets past it (-INF).
func depth_at(index: int) -> float:
	var room: Node3D = _level.rooms.get(index)
	if room == null:
		return INF
	if room.get("exit") == null:
		return -INF
	var door_point: Transform3D = (room.get("exit") as Marker3D).global_transform
	var player: CharacterBody3D = _level.player
	return (player.global_position - door_point.origin).dot(-door_point.basis.z)

## The key the player has to fetch before this room's door can be passed, or null: the door is
## locked and shut, the player holds no key and the room still has one.
func _key_to_fetch(room: Node3D) -> Node3D:
	if not fetch_keys or _level.get("keys") != 0:
		return null
	var door: Node3D = room.get("door")
	if door == null or door.get("is_open") == true or (door.get("locked") != true and not fetch_every_key):
		return null
	var key := room.get_node_or_null("Key") as Node3D
	return key if key != null and not key.is_queued_for_deletion() else null

## Look at the key and walk until the key is gone (picked up).
func _walk_to_key(player: CharacterBody3D, key: Node3D) -> void:
	var direction := key.global_position - player.global_position
	var error := wrapf(atan2(-direction.x, -direction.z) - player.rotation.y, -PI, PI)
	_steer(error)
	if absf(error) < TURN_IN_PLACE:
		Input.action_press("move_forward")
	else:
		Input.action_release("move_forward")

## The goal room: look at the middle of the pad and walk until the player stands on it.
func _walk_to_pad(player: CharacterBody3D, pad: Node3D) -> void:
	var direction := pad.global_position - player.global_position
	var error := wrapf(atan2(-direction.x, -direction.z) - player.rotation.y, -PI, PI)
	_steer(error)
	if absf(error) < TURN_IN_PLACE and Vector2(direction.x, direction.z).length() > PAD_REACHED:
		Input.action_press("move_forward")
	else:
		Input.action_release("move_forward")

## The painting puzzle of the room while it is not solved, or null.
func _unsolved_gallery(room: Node3D) -> Node3D:
	for child in room.get_children():
		if child.get("hooks") != null and child.get("is_solved") == false:
			return child as Node3D
	return null

## One tick of solving: the hook to go to, then walk, face, press.
func _work_gallery(player: CharacterBody3D, gallery: Node3D) -> void:
	var hands: Node = player.get_node("Hands")
	var held: Node3D = hands.get("held")
	var target: Area3D
	for hook: Area3D in gallery.get("hooks"):
		var right: bool = hook.call("is_right")
		if held == null and not right:
			target = hook # empty hands: take down the first painting that hangs wrong
			break
		if held != null and hook.get("outline") == held.get("shape"):
			target = hook # a painting in the hands: hang it in its outline
			break
	if target == null:
		release()
		return
	var wall := target.global_transform
	var stand := wall.origin - wall.basis.z * STAND_OUT
	var to_stand := Vector3(stand.x - player.global_position.x, 0.0, stand.z - player.global_position.z)
	_press_wait = maxi(_press_wait - 1, 0)
	if to_stand.length() > STAND_REACHED:
		var error := wrapf(atan2(-to_stand.x, -to_stand.z) - player.rotation.y, -PI, PI)
		_steer(error)
		if absf(error) < TURN_IN_PLACE:
			Input.action_press("move_forward")
		else:
			Input.action_release("move_forward")
		return
	Input.action_release("move_forward")
	var to_hook := wall.origin - player.global_position
	var facing := wrapf(atan2(-to_hook.x, -to_hook.z) - player.rotation.y, -PI, PI)
	_steer(facing)
	if absf(facing) < FACE_ERROR and _press_wait == 0 and (hands.get("near") as Array).has(target):
		var press := InputEventAction.new()
		press.action = "search"
		press.pressed = true
		Input.parse_input_event(press)
		var lift := InputEventAction.new()
		lift.action = "search"
		lift.pressed = false
		Input.parse_input_event(lift)
		presses += 1
		_press_wait = PRESS_GAP

func release() -> void:
	for action: String in ["move_forward", "look_left", "look_right"]:
		Input.action_release(action)

## Positive error: the target is to the left, so the stick goes left (yaw grows).
func _steer(error: float) -> void:
	Input.action_release("look_left")
	Input.action_release("look_right")
	if absf(error) < 0.01:
		return
	var strength := clampf(0.2 + absf(error) * STICK_GAIN, 0.0, 1.0)
	Input.action_press("look_left" if error > 0.0 else "look_right", strength)
