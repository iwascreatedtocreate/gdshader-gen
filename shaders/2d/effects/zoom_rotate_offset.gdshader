// zoom_rotate_offset · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: zoom / rotate / offset

shader_type canvas_item;

group_uniforms transform;
uniform float transform_zoom : hint_range(0.1, 4.0, 0.01) = 1.0;
uniform float transform_rotation : hint_range(-180.0, 180.0, 0.5) = 0.0;
uniform float transform_spin : hint_range(-360.0, 360.0, 1.0) = 0.0;
uniform vec2 transform_offset = vec2(0.0, 0.0);
uniform vec2 transform_pivot = vec2(0.5, 0.5);
group_uniforms;

varying vec4 vmodulate;

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	float aspect = px.y / px.x;
	// zoom / rotate / offset
	{
		vec2 d = uv - transform_pivot;
		d.x *= aspect;
		d = rotate2d(d, radians(transform_rotation + TIME * transform_spin));
		d /= max(transform_zoom, 0.001);
		d.x /= aspect;
		uv = transform_pivot + d - transform_offset;
	}
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
