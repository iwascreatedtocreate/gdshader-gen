// tile_repeat · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: tile / repeat

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// on a sprite this only works on a whole texture, not an atlas region.
group_uniforms tile;
uniform vec2 tile_count = vec2(2.0, 2.0);
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	// tile / repeat
	{
		uv = fract(uv * tile_count);
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	COLOR = col;
}
