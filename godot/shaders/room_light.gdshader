shader_type canvas_item;
// Indoors: the room is dimmed to a warm half-light, whatever is painted bright
// (fires, candles, lamps) glows and flickers, and you carry a small pool of light.
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
uniform vec3 ambient = vec3(0.5, 0.42, 0.36);
uniform vec2 view = vec2(1920.0, 1080.0);
uniform vec2 you = vec2(960.0, 540.0);
uniform float reach = 300.0;
uniform float clock = 0.0;
uniform float strength = 1.0;
uniform float glow = 1.0;    // 0 by day: no carried lamp, no warm spill; 1 at night

void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	if (lum < 0.012) { COLOR = vec4(c, 1.0); }   // the black round the room stays black
	else {
		vec2 p = SCREEN_UV * view;
		float flick = 1.0 + 0.06 * sin(clock * 7.0) + 0.04 * sin(clock * 17.3 + 1.0);
		// Painted flames: bright and warm.
		float flame = smoothstep(0.55, 0.9, lum) * smoothstep(0.05, 0.3, c.r - c.b);
		vec3 soft = textureLod(screen, SCREEN_UV, 5.0).rgb;
		vec3 softer = textureLod(screen, SCREEN_UV, 6.5).rgb;
		float warm_near = smoothstep(0.1, 0.5, dot(soft, vec3(0.5, 0.4, 0.1))) ;
		vec2 d = p - you;
		d.y *= 1.6;
		float f = clamp(1.0 - length(d) / reach, 0.0, 1.0);
		vec3 light = ambient + vec3(1.0, 0.85, 0.62) * (f * f * 0.55 + warm_near * 0.5 * flick) * glow;
		light = light / (1.0 + max(light - 1.0, 0.0) * 0.5);
		vec3 lit = c * light;
		lit = mix(lit, c * 1.25 * flick, flame);
		lit += max(softer - 0.3, 0.0) * vec3(1.0, 0.7, 0.4) * 0.35 * flick * glow;
		COLOR = vec4(mix(c, lit, strength), 1.0);
	}
}
