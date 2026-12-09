## bro claude did this, do not delete, might use later on

@tool
extends EditorScript
## Builds the player's SpriteFrames (body, head, left hand, right hand) from the sheets listed in SHEETS.
## Use: open this script in the script editor, then  File > Run  (Ctrl+Shift+X).
## It writes  body_frames.tres, head_frames.tres, left_hand_frames.tres, right_hand_frames.tres  to OUT_DIR.

const OUT_DIR := "res://data/player/"
const CELL := 32                 # every frame is drawn on a 32 x 32 canvas
const HALF := 16
const DIRECTIONS := ["down", "up", "left", "right"]

# Where each layer sits on a sheet, for every direction.
#   "col"  = first column of the direction. Its frames follow to the right.
#   other keys = where that layer's frames are. A source is
#       "2"     the whole cell in row 2
#       "1:L"   only the left half of the cells in row 1 (as you see it on the screen)
#       "1:R"   only the right half of the cells in row 1
#       ""      nothing: the layer is hidden in this direction
# left_hand / right_hand are the character's own hands.
const IDLE_LAYOUT := {
	"down":  {"col": 0, "head": "0", "body": "2", "left_hand": "1:R", "right_hand": "1:L"},
	"up":    {"col": 4, "head": "0", "body": "2", "left_hand": "1:L", "right_hand": "1:R"},
	"left":  {"col": 0, "head": "3", "body": "6", "left_hand": "4",   "right_hand": "5"},
	"right": {"col": 4, "head": "3", "body": "6", "left_hand": "",    "right_hand": "4"},
}

const WALK_LAYOUT := {
	"down":  {"col": 0, "head": "0", "body": "2", "left_hand": "1:R", "right_hand": "1:L"},
	"up":    {"col": 6, "head": "0", "body": "2", "left_hand": "1:L", "right_hand": "1:R"},
	"left":  {"col": 0, "head": "3", "body": "6", "left_hand": "4",   "right_hand": "5"},
	"right": {"col": 6, "head": "3", "body": "6", "left_hand": "",    "right_hand": "4"},
}

const SHEETS := [
	{
		"path": "res://sprites/animations/player/player_walk.png",
		"state": "walk", "frames": 6, "fps": 10.0, "loop": true,
		"layout": WALK_LAYOUT,
	 },
	{
		"path": "res://sprites/animations/player/player_idle.png",
		"state": "idle", "frames": 4, "fps": 5.0, "loop": true,
		"layout": IDLE_LAYOUT,
	},
	 #When the walking sheet exists, add it here. Give it its own layout if its cells are arranged differently:
	 
]

func _run() -> void:
	var layers := {
		"body": _new_frames(),
		"head": _new_frames(),
		"left_hand": _new_frames(),
		"right_hand": _new_frames(),
	}
	var built_any := false
	for info in SHEETS:
		var path: String = info["path"]
		if not ResourceLoader.exists(path):
			push_error("Sprite sheet not found: %s\nMove the PNG there, or change the \"path\" in SHEETS at the top of this script." % path)
			continue
		var sheet := load(path) as Texture2D
		if sheet == null:
			push_error("Can't load %s as a texture" % path)
			continue
		built_any = true
		for dir in DIRECTIONS:
			var layout: Dictionary = info["layout"][dir]
			var anim := "%s_%s" % [info["state"], dir]
			for layer_name in layers:
				_add_animation(layers[layer_name], anim, sheet, layout["col"], layout[layer_name], info)

	if not built_any:
		push_error("Nothing was built, so no files were written (your existing frames files are untouched).")
		return

	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	for layer_name in layers:
		_save(layers[layer_name], OUT_DIR + layer_name + "_frames.tres")
	EditorInterface.get_resource_filesystem().scan()
	print("Done. Now reload the scene (Scene > Reload Saved Scene) so the nodes pick up the new frames.")

func _new_frames() -> SpriteFrames:
	var f := SpriteFrames.new()
	if f.has_animation("default"):
		f.remove_animation("default")
	return f

func _add_animation(frames: SpriteFrames, anim: String, sheet: Texture2D, col0: int, source: String, info: Dictionary) -> void:
	if source == "":
		return
	var parts := source.split(":")
	var row := int(parts[0])
	var half := parts[1] if parts.size() > 1 else ""
	frames.add_animation(anim)
	frames.set_animation_speed(anim, info["fps"])
	frames.set_animation_loop(anim, info["loop"])
	for i in int(info["frames"]):
		var tex := AtlasTexture.new()
		tex.atlas = sheet
		var x := (col0 + i) * CELL
		var y := row * CELL
		if half == "L":
			tex.region = Rect2(x, y, HALF, CELL)
			tex.margin = Rect2(0, 0, HALF, 0)          # pads the texture back to 32 x 32
		elif half == "R":
			tex.region = Rect2(x + HALF, y, HALF, CELL)
			tex.margin = Rect2(HALF, 0, HALF, 0)
		else:
			tex.region = Rect2(x, y, CELL, CELL)
		frames.add_frame(anim, tex)

func _save(frames: SpriteFrames, path: String) -> void:
	var err := ResourceSaver.save(frames, path)
	print("%s  ->  %s   animations: %s" % [path, error_string(err), ", ".join(frames.get_animation_names())])
