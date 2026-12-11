// scroll · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: scroll

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// on a sprite this only works on a whole texture, not an atlas region.
group_uniforms scroll;
uniform vec2 scroll_velocity = vec2(0.15, 0.0);
uniform bool scroll_wrap = true;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	// scroll
	{
		uv += TIME * scroll_velocity;
		if (scroll_wrap) {
			uv = fract(uv);
		}
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	COLOR = col;
}
