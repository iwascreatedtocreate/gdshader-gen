// flashback · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: sepia, vignette, film grain, old film damage

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms sepia;
uniform float sepia_amount : hint_range(0.0, 1.0, 0.01) = 0.9;
group_uniforms;

// for a low health warning: red color, pulse on, drive vignette_intensity from the hp.
group_uniforms vignette;
uniform vec4 vignette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float vignette_intensity : hint_range(0.0, 1.0, 0.01) = 0.7;
uniform float vignette_radius : hint_range(0.0, 1.5, 0.01) = 0.95;
uniform float vignette_softness : hint_range(0.01, 1.5, 0.01) = 0.6;
uniform float vignette_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

group_uniforms grain;
uniform float grain_amount : hint_range(0.0, 0.6, 0.005) = 0.08;
uniform float grain_size : hint_range(1.0, 8.0, 0.5) = 1.0;
/** 0 = static noise */
uniform float grain_fps : hint_range(0.0, 60.0, 1.0) = 24.0;
uniform bool grain_colored = false;
group_uniforms;

group_uniforms oldfilm;
uniform float oldfilm_flicker : hint_range(0.0, 0.6, 0.01) = 0.15;
uniform float oldfilm_scratches : hint_range(0.0, 1.0, 0.01) = 0.4;
uniform float oldfilm_dust : hint_range(0.0, 1.0, 0.01) = 0.4;
group_uniforms;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 buv = uv;
	vec2 px = SCREEN_PIXEL_SIZE;
	float aspect = px.y / px.x;
	vec4 col = textureLod(screen_texture, uv, 0.0);
	// sepia
	{
		vec3 sp = vec3(dot(col.rgb, vec3(0.393, 0.769, 0.189)), dot(col.rgb, vec3(0.349, 0.686, 0.168)), dot(col.rgb, vec3(0.272, 0.534, 0.131)));
		col.rgb = mix(col.rgb, min(sp, vec3(1.0)), sepia_amount);
	}
	// vignette
	{
		vec2 d = buv - 0.5;
		d.x *= aspect;
		float v = smoothstep(vignette_radius - vignette_softness, vignette_radius, length(d) * 1.4142);
		float k = vignette_intensity * (vignette_pulse > 0.0 ? 0.7 + 0.3 * sin(TIME * vignette_pulse) : 1.0);
		col.rgb = mix(col.rgb, vignette_color.rgb, clamp(v * k, 0.0, 1.0) * vignette_color.a);
	}
	// film grain
	{
		vec2 g = floor((uv / px) / grain_size);
		float tt = floor(TIME * grain_fps);
		vec3 n = grain_colored ? vec3(hash12(g + tt * 17.31), hash12(g + tt * 17.31 + 3.7), hash12(g + tt * 17.31 + 7.9)) : vec3(hash12(g + tt * 17.31));
		col.rgb += (n - 0.5) * grain_amount;
	}
	// old film damage
	{
		float tt = floor(TIME * 18.0);
		col.rgb *= 1.0 + (hash12(vec2(tt, 2.0)) - 0.5) * oldfilm_flicker;
		for (int i = 0; i < 3; i++) {
			float fi = float(i);
			float x = hash12(vec2(tt, fi * 13.0));
			float on = step(1.0 - oldfilm_scratches * 0.6, hash12(vec2(tt, fi * 7.0 + 1.0)));
			float line = 1.0 - smoothstep(0.0, 1.5 * px.x, abs(uv.x - x));
			col.rgb = mix(col.rgb, vec3(0.92), line * on * 0.5);
		}
		float dust = step(1.0 - oldfilm_dust * 0.004, hash12(floor(uv / px / 3.0) + tt * 3.7));
		col.rgb = mix(col.rgb, vec3(0.06), dust);
	}
	COLOR = col;
}
