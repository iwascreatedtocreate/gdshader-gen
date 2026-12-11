extends Node
## Browses every recipe in shaders/*/recipes.
## Left / Right: previous / next recipe. Tab: switch between 2D, screen and 3D. Space: pause the auto-animated values.
##
## The scene is built in code on purpose, so adding a recipe only means adding its files and a line in recipes.json.
## Run with `-- --capture=<folder>` to dump PNG frames of every recipe (that's how the README gifs are made).

const MODES := ["sprite", "screen", "spatial"]
const MODE_NAMES := {"sprite": "2D sprite", "screen": "Screen effect", "spatial": "3D material"}

const SPRITES := {
	"gem": preload("res://demo/assets/gem.png"),
	"slime": preload("res://demo/assets/slime.png"),
	"card": preload("res://demo/assets/card.png"),
	"grass": preload("res://demo/assets/grass.png"),
}
const SCENES := {
	"teton": preload("res://demo/assets/teton.jpg"),
	"city": preload("res://demo/assets/city.jpg"),
}
const TEXTURE := preload("res://demo/assets/bricks.jpg")

var recipes: Array = []
var mode := 0
var index := {"sprite": 0, "screen": 0, "spatial": 0}
var anim_paused := false
var t := 0.0

var root_2d: Node2D
var sprite: Sprite2D
var root_screen: Control
var backdrop: TextureRect
var screen_rect: ColorRect
var screen_layer: CanvasLayer
var root_3d: Node3D
var mesh: MeshInstance3D
var camera: Camera3D
var env: Environment
var label: Label
var material: ShaderMaterial

var capture_dir := ""


func _ready() -> void:
	recipes = JSON.parse_string(FileAccess.get_file_as_string("res://demo/recipes.json"))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			capture_dir = arg.trim_prefix("--capture=")
	_build_2d()
	_build_screen()
	_build_3d()
	_build_ui()
	_show()
	if capture_dir != "":
		_capture_all()


# ───────── scene setup ─────────

func _build_2d() -> void:
	root_2d = Node2D.new()
	add_child(root_2d)
	# checkerboard so transparency is visible, same as the site's preview
	var bg := ColorRect.new()
	bg.size = Vector2(4000, 4000)
	bg.position = Vector2(-2000, -2000)
	bg.material = _checker_material()
	root_2d.add_child(bg)
	sprite = Sprite2D.new()
	root_2d.add_child(sprite)


func _build_screen() -> void:
	root_screen = Control.new()
	root_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root_screen)
	backdrop = TextureRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	root_screen.add_child(backdrop)
	# the usual setup for a full screen shader: a ColorRect on its own CanvasLayer above the game
	# note: a CanvasLayer ignores its parent's visibility, so _show() toggles it by hand
	screen_layer = CanvasLayer.new()
	screen_layer.layer = 1
	root_screen.add_child(screen_layer)
	screen_rect = ColorRect.new()
	screen_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_layer.add_child(screen_rect)


func _build_3d() -> void:
	root_3d = Node3D.new()
	add_child(root_3d)
	var world := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.6, 0.7)
	env.ambient_light_energy = 0.6
	env.glow_enabled = true
	world.environment = env
	root_3d.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -35, 0)
	sun.shadow_enabled = true
	root_3d.add_child(sun)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.4, 4.2)
	camera.fov = 40
	root_3d.add_child(camera)
	camera.look_at(Vector3.ZERO)
	mesh = MeshInstance3D.new()
	root_3d.add_child(mesh)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	label = Label.new()
	label.position = Vector2(20, 14)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.2))
	label.add_theme_constant_override("outline_size", 6)
	layer.add_child(label)
	var hint := Label.new()
	hint.text = "← → recipe    Tab 2D / screen / 3D    Space pause animation"
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = 20
	hint.offset_top = -40
	hint.add_theme_color_override("font_color", Color.WHITE)
	hint.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.2))
	hint.add_theme_constant_override("outline_size", 5)
	layer.add_child(hint)
	# hide the overlay while capturing, the gifs show the shader only
	layer.visible = capture_dir == ""


func _checker_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
void fragment() {
	vec2 g = floor(FRAGCOORD.xy / 12.0);
	COLOR = vec4(mix(vec3(0.78, 0.81, 0.86), vec3(0.92, 0.94, 0.97), mod(g.x + g.y, 2.0)), 1.0);
}"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


# ───────── switching ─────────

func _list() -> Array:
	return recipes.filter(func(r): return r.target == MODES[mode])


func _current() -> Dictionary:
	var list := _list()
	return list[index[MODES[mode]] % list.size()]


func _show() -> void:
	var r := _current()
	var target: String = r.target
	material = load(r.tres)
	root_2d.visible = target == "sprite"
	root_screen.visible = target == "screen"
	screen_layer.visible = target == "screen"
	root_3d.visible = target == "spatial"
	camera.current = target == "spatial"
	sprite.material = null
	screen_rect.material = null
	mesh.material_override = null

	var p: Dictionary = r.preview
	if target == "sprite":
		var key: String = p.get("sprite", "gem")
		sprite.texture = SPRITES.get(key, SPRITES.gem)
		var pixel := key == "slime"
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if pixel else CanvasItem.TEXTURE_FILTER_LINEAR
		var size := get_viewport().get_visible_rect().size
		var tex_size := sprite.texture.get_size()
		var fit := minf(size.x / tex_size.x, size.y / tex_size.y) * 0.7
		sprite.scale = Vector2.ONE * (floorf(fit) if pixel else fit)
		sprite.position = size / 2
		sprite.material = material
	elif target == "screen":
		backdrop.texture = SCENES.get(p.get("scene", "teton"), SCENES.teton)
		screen_rect.material = material
	else:
		mesh.mesh = _mesh(p.get("mesh", "sphere"))
		# glowy see-through recipes read better on a dark backdrop, same as on the site
		env.background_color = Color(0.05, 0.07, 0.11) if p.get("spatialBg", "") == "dark" else Color(0.86, 0.9, 0.95)
		mesh.material_override = material
		for tex_param in r.texture:
			material.set_shader_parameter(tex_param, TEXTURE)
	label.text = "%s  ·  %s   (%d / %d)" % [MODE_NAMES[target], r.name, index[target] % _list().size() + 1, _list().size()]


func _mesh(kind: String) -> Mesh:
	match kind:
		"cube":
			var b := BoxMesh.new()
			b.size = Vector3.ONE * 1.4
			b.subdivide_width = 16
			b.subdivide_height = 16
			b.subdivide_depth = 16
			return b
		"torus":
			var tor := TorusMesh.new()
			tor.inner_radius = 0.5
			tor.outer_radius = 1.2
			tor.rings = 96
			tor.ring_segments = 48
			return tor
		"plane":
			var pl := PlaneMesh.new()
			pl.size = Vector2(3, 3)
			pl.subdivide_width = 96
			pl.subdivide_depth = 96
			return pl
		"cylinder":
			var c := CylinderMesh.new()
			c.top_radius = 0.2
			c.bottom_radius = 0.45
			c.height = 1.7
			c.radial_segments = 48
			c.rings = 32
			return c
		_:
			var s := SphereMesh.new()
			s.radius = 1.0
			s.height = 2.0
			s.radial_segments = 96
			s.rings = 48
			return s


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action("ui_right"):
		index[MODES[mode]] += 1
		_show()
	elif event.is_action("ui_left"):
		index[MODES[mode]] = (index[MODES[mode]] - 1 + _list().size()) % _list().size()
		_show()
	elif event is InputEventKey and event.keycode == KEY_TAB:
		mode = (mode + 1) % MODES.size()
		_show()
	elif event is InputEventKey and event.keycode == KEY_SPACE:
		anim_paused = not anim_paused


func _process(delta: float) -> void:
	if not anim_paused:
		t += delta
	# values like hit flash or dissolve amount are meant to be driven from game code. here they just ping-pong
	var r := _current()
	for a in r.anim:
		var k := 0.5 - 0.5 * cos(t * TAU / 3.0)
		material.set_shader_parameter(a.name, lerpf(a.min, a.max, k))
	if root_3d.visible:
		mesh.rotation.y += delta * 0.45


# ───────── capture (for the readme) ─────────

func _capture_all() -> void:
	DirAccess.make_dir_recursive_absolute(capture_dir)
	for m in MODES.size():
		mode = m
		for i in _list().size():
			index[MODES[m]] = i
			t = 0.0
			mesh.rotation.y = 0.6
			_show()
			# two targets can share a recipe name (burn away), so the file name carries the folder too
			var slug: String = "%s_%s" % [_current().tres.get_slice("/", 1), _current().slug]
			for w in 10:
				await get_tree().process_frame
			# 30 frames, one every 0.1s of shader time = a 3 second loop at 10 fps
			for f in 30:
				for k in 6:
					await get_tree().process_frame
				var img := get_viewport().get_texture().get_image()
				img.save_png("%s/%s_%02d.png" % [capture_dir, slug, f])
	get_tree().quit()
