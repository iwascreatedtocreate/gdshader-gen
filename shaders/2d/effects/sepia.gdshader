// sepia · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: sepia

shader_type canvas_item;

group_uniforms sepia;
uniform float sepia_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
group_uniforms;

varying vec4 vmodulate;

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 col = texture(TEXTURE, uv);
	// sepia
	{
		vec3 sp = vec3(dot(col.rgb, vec3(0.393, 0.769, 0.189)), dot(col.rgb, vec3(0.349, 0.686, 0.168)), dot(col.rgb, vec3(0.272, 0.534, 0.131)));
		col.rgb = mix(col.rgb, min(sp, vec3(1.0)), sepia_amount);
	}
	COLOR = col * vmodulate;
}
