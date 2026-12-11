// squash_and_stretch · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: squash & stretch

shader_type canvas_item;

// assumes the sprite is centered (Sprite2D default).
group_uniforms squash;
uniform float squash_amount : hint_range(0.0, 0.5, 0.01) = 0.1;
uniform float squash_speed : hint_range(0.0, 20.0, 0.1) = 4.0;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// squash & stretch
	{
		float k = sin(TIME * squash_speed) * squash_amount;
		float pivot = 0.5 / TEXTURE_PIXEL_SIZE.y;
		VERTEX.x *= 1.0 + k;
		VERTEX.y = (VERTEX.y - pivot) * (1.0 - k) + pivot;
	}
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
