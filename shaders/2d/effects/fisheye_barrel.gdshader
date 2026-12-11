// fisheye_barrel · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: fisheye / barrel

shader_type canvas_item;

group_uniforms fisheye;
uniform float fisheye_strength : hint_range(-1.0, 2.0, 0.01) = 0.4;
uniform float fisheye_zoom : hint_range(0.5, 2.0, 0.01) = 1.0;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	float aspect = px.y / px.x;
	// fisheye / barrel
	{
		vec2 d = uv - 0.5;
		d.x *= aspect;
		d *= (1.0 - fisheye_strength * 0.5 + fisheye_strength * dot(d, d)) / fisheye_zoom;
		d.x /= aspect;
		uv = 0.5 + d;
	}
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
