// vignette · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: vignette

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// for a low health warning: red color, pulse on, drive vignette_intensity from the hp.
group_uniforms vignette;
uniform vec4 vignette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float vignette_intensity : hint_range(0.0, 1.0, 0.01) = 0.6;
uniform float vignette_radius : hint_range(0.0, 1.5, 0.01) = 0.95;
uniform float vignette_softness : hint_range(0.01, 1.5, 0.01) = 0.6;
uniform float vignette_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 buv = uv;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// vignette
	{
		vec2 d = buv - 0.5;
		float v = smoothstep(vignette_radius - vignette_softness, vignette_radius, length(d) * 1.4142);
		float k = vignette_intensity * (vignette_pulse > 0.0 ? 0.7 + 0.3 * sin(TIME * vignette_pulse) : 1.0);
		col.rgb = mix(col.rgb, vignette_color.rgb, clamp(v * k, 0.0, 1.0) * vignette_color.a);
	}
	COLOR = col;
}
