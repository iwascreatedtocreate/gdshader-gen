// fisheye_barrel · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: fisheye / barrel

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms fisheye;
uniform float fisheye_strength : hint_range(-1.0, 2.0, 0.01) = 0.4;
uniform float fisheye_zoom : hint_range(0.5, 2.0, 0.01) = 1.0;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	float aspect = px.y / px.x;
	// fisheye / barrel
	{
		vec2 d = uv - 0.5;
		d.x *= aspect;
		d *= (1.0 - fisheye_strength * 0.5 + fisheye_strength * dot(d, d)) / fisheye_zoom;
		d.x /= aspect;
		uv = 0.5 + d;
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	COLOR = col;
}
