// 3d_card_tilt · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: 3d card tilt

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

varying vec4 vmodulate;

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	// outside the real texture is empty (the quad got bigger in vertex)
	c *= step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	return c;
}

void vertex() {
	// grow the quad so effects can draw outside the sprite
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	VERTEX += (UV * 2.0 - 1.0) * 12.0;
	UV = (UV - 0.5) * (tex_size + 24.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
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
	COLOR = col * vmodulate;
}
