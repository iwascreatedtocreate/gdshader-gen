// holo_card · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: 3d card tilt, rainbow / holo foil, shine sweep

shader_type canvas_item;

// feed tilt_x / tilt_y from the mouse position to make a card follow the cursor. needs padding so the corners are not cut.
group_uniforms card3d;
uniform float card3d_tilt_x : hint_range(-70.0, 70.0, 0.5) = 12.0;
uniform float card3d_tilt_y : hint_range(-70.0, 70.0, 0.5) = 18.0;
/** 0 keeps the tilt still */
uniform float card3d_wobble : hint_range(0.0, 5.0, 0.05) = 1.0;
uniform float card3d_spin : hint_range(-360.0, 360.0, 1.0) = 0.0;
uniform float card3d_perspective : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float card3d_shade : hint_range(0.0, 1.0, 0.01) = 0.35;
group_uniforms;

group_uniforms rainbow;
uniform float rainbow_amount : hint_range(0.0, 1.0, 0.01) = 0.4;
uniform float rainbow_scale : hint_range(0.1, 10.0, 0.05) = 1.5;
uniform float rainbow_angle : hint_range(-180.0, 180.0, 1.0) = 35.0;
uniform float rainbow_speed : hint_range(-2.0, 2.0, 0.01) = 0.25;
uniform float rainbow_saturation : hint_range(0.0, 1.0, 0.01) = 0.7;
group_uniforms;

group_uniforms shine;
uniform vec4 shine_color : source_color = vec4(1.0, 1.0, 1.0, 0.85);
uniform float shine_width : hint_range(0.01, 0.5, 0.005) = 0.14;
uniform float shine_softness : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float shine_angle : hint_range(-90.0, 90.0, 1.0) = 25.0;
uniform float shine_speed : hint_range(0.1, 5.0, 0.05) = 1.2;
uniform float shine_pause : hint_range(0.0, 6.0, 0.1) = 1.0;
group_uniforms;

varying vec4 vmodulate;

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

vec3 hsv_to_rgb(vec3 c) {
	vec4 k = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + k.xyz) * 6.0 - k.www);
	return c.z * mix(k.xxx, clamp(p - k.xxx, 0.0, 1.0), c.y);
}

vec3 blend_overlay(vec3 base, vec3 b) {
	return mix(2.0 * base * b, 1.0 - 2.0 * (1.0 - base) * (1.0 - b), step(0.5, base));
}

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	// outside the real texture is empty (the quad got bigger in vertex)
	c *= step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	return c;
}

void vertex() {
	// grow the quad so effects can draw outside the sprite
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	VERTEX += (UV * 2.0 - 1.0) * 24.0;
	UV = (UV - 0.5) * (tex_size + 48.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 buv = uv;
	vec2 px = TEXTURE_PIXEL_SIZE;
	float aspect = px.y / px.x;
	float card_mask = 1.0;
	float card_light = 1.0;
	// 3d card tilt
	{
		float wob = card3d_wobble > 0.0 ? 1.0 : 0.0;
		float ax = radians(card3d_tilt_x) * mix(1.0, sin(TIME * card3d_wobble), wob);
		float ay = radians(card3d_tilt_y) * mix(1.0, cos(TIME * card3d_wobble * 0.8), wob) + radians(TIME * card3d_spin);
		mat3 ry = mat3(vec3(cos(ay), 0.0, -sin(ay)), vec3(0.0, 1.0, 0.0), vec3(sin(ay), 0.0, cos(ay)));
		mat3 rx = mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(ax), sin(ax)), vec3(0.0, -sin(ax), cos(ax)));
		mat3 r = ry * rx;
		float dist = mix(12.0, 1.4, card3d_perspective);
		vec3 ro = vec3(0.0, 0.0, -dist);
		vec3 rd = vec3((uv.x - 0.5) * aspect, uv.y - 0.5, dist);
		vec3 n = r * vec3(0.0, 0.0, 1.0);
		float denom = dot(n, rd);
		vec3 hit = ro + rd * (-dot(n, ro) / denom);
		vec3 l = transpose(r) * hit;
		uv = vec2(l.x / aspect, l.y) + 0.5;
		card_mask = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
		card_light = mix(1.0, abs(n.z), card3d_shade);
	}
	vec4 col = src_sample(TEXTURE, px, TIME, uv);
	// 3d card tilt
	{
		col.rgb *= card_light;
		col.a *= card_mask;
	}
	// rainbow / holo foil
	{
		vec2 d = rotate2d(buv - 0.5, radians(rainbow_angle));
		vec3 rb = hsv_to_rgb(vec3(fract(d.x * rainbow_scale + TIME * rainbow_speed), rainbow_saturation, 1.0));
		col.rgb = mix(col.rgb, blend_overlay(col.rgb, rb), rainbow_amount);
	}
	// shine sweep
	{
		float period = 1.0 / shine_speed + shine_pause;
		float ph = mod(TIME, period) * shine_speed;
		vec2 d = rotate2d(uv - 0.5, radians(shine_angle));
		float pos = mix(-0.8 - shine_width, 0.8 + shine_width, ph);
		float band = 1.0 - smoothstep(shine_width * (1.0 - shine_softness), shine_width, abs(d.x - pos));
		col.rgb += shine_color.rgb * band * shine_color.a;
	}
	COLOR = col * vmodulate;
}
