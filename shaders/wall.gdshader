shader_type canvas_item;

uniform float offset = 0.0;

void fragment() {
	vec2 uv = UV;
	uv.y *= 6.0;
	uv.y += offset;
	uv.y = mod(uv.y, 1.0);
	COLOR = texture(TEXTURE, uv);
}
