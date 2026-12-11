// wave · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: wave

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms wave;
uniform float wave_amplitude : hint_range(0.0, 32.0, 0.25) = 4.0;
uniform float wave_frequency : hint_range(0.0, 20.0, 0.1) = 3.0;
uniform float wave_speed : hint_range(-10.0, 10.0, 0.05) = 2.0;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	// wave
	{
		float w = TIME * wave_speed;
		uv.x += sin(uv.y * wave_frequency * TAU + w) * wave_amplitude * px.x;
	}
	vec4 col = textureLod(screen_texture, uv, 0.0);
	COLOR = col;
}
