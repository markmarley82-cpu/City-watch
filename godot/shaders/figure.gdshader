shader_type canvas_item;
// Street figures are painted brighter and richer than the city they stand in.
// Pull them a little toward the street so they sit in it.
uniform float rich = 0.85;
uniform float light = 1.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float g = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	c.rgb = mix(vec3(g), c.rgb, rich) * light * vec3(1.0, 0.985, 0.95);
	COLOR = c * COLOR;
}
