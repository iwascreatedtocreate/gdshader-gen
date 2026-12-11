// scroll · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: scroll

shader_type canvas_item;

// on a sprite this only works on a whole texture, not an atlas region.
group_uniforms scroll;
uniform vec2 scroll_velocity = vec2(0.15, 0.0);
uniform bool scroll_wrap = true;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	// scroll
	{
		uv += TIME * scroll_velocity;
		if (scroll_wrap) {
			uv = fract(uv);
		}
	}
	vec4 col = texture(TEXTURE, uv);
	COLOR = col * vmodulate;
}
