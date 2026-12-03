shader_type canvas_item;
// Night on the streets: the dark is laid over the finished picture and every lamp
// in view lifts it again, so things near a lamp keep their own colours.
// Optional extras: bloom, ground fog, rain with wet cobbles, and a fake-depth emboss.
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
uniform vec3 ambient = vec3(0.2, 0.24, 0.42);
uniform vec3 lamp_colour = vec3(1.25, 0.92, 0.55);
uniform float night = 1.0;
uniform vec2 view = vec2(1920.0, 1080.0);
uniform vec2 cam = vec2(0.0);       // world position of the screen's top-left
uniform float zoom = 1.0;
uniform float clock = 0.0;
uniform float bloom = 0.0;
uniform float fog = 0.0;
uniform float rain = 0.0;
uniform float depth = 0.0;
uniform float head = 58.0;          // how far above its pool a lamp's flame is, in pixels
uniform int count = 0;
uniform vec2 at[48];
uniform vec2 power[48];             // x: reach in pixels, y: strength

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { return 0.5 * noise(p) + 0.3 * noise(p * 2.1 + 7.0) + 0.2 * noise(p * 4.3 + 19.0); }

void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	vec2 p = SCREEN_UV * view;
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 light = ambient;
	vec2 pull = vec2(0.0);     // which way the light comes from, summed
	float halo = 0.0;          // glow round the flames
	float wet = 0.0;           // long reflections under each lamp
	for (int i = 0; i < count; i++) {
		vec2 d = p - at[i];
		vec2 flat_d = vec2(d.x, d.y * 1.75);            // pools lie flat on the ground
		float f = clamp(1.0 - length(flat_d) / power[i].x, 0.0, 1.0);
		f = f * f * power[i].y;
		light += lamp_colour * f;
		pull += normalize(d + vec2(0.001)) * f;
		vec2 h = p - (at[i] - vec2(0.0, head * zoom));
		halo += power[i].y * exp(-dot(h, h) / (2200.0 * zoom * zoom));
		if (rain > 0.0) {
			vec2 r = vec2(d.x * 3.2, d.y < 0.0 ? d.y * 3.0 : d.y * 0.55);
			float g = clamp(1.0 - length(r) / power[i].x, 0.0, 1.0);
			wet += g * g * g * power[i].y;
		}
	}
	if (depth > 0.0) {
		// Edges that face a lamp catch it; edges that face away fall dark.
		vec2 slope = vec2(dFdx(lum), dFdy(lum));
		light *= 1.0 + depth * clamp(dot(slope, pull) * 14.0, -0.45, 0.9);
	}
	light = light / (1.0 + max(light - 1.0, 0.0) * 0.6);   // soft knee
	float edge = smoothstep(0.55, 1.05, length(SCREEN_UV - 0.5) * 1.25);
	light *= 1.0 - 0.25 * edge;
	vec3 lit = c * light;
	if (rain > 0.0) {
		// Wet stone: darker, glossier, with the lamps smeared down it.
		lit = mix(lit, lit * lit * 1.5, 0.35 * rain);
		lit += lamp_colour * wet * (0.25 + lum) * 0.24 * rain;
	}
	if (bloom > 0.0) {
		vec3 soft = textureLod(screen, SCREEN_UV, 4.5).rgb * light;
		lit += max(soft - 0.55, 0.0) * 1.4 * bloom;
		lit += lamp_colour * halo * 0.5 * bloom;
	}
	if (fog > 0.0) {
		vec2 w = (p / zoom + cam) / 420.0;
		float mist = fbm(w + vec2(clock * 0.035, clock * 0.012));
		mist = smoothstep(0.25, 0.85, mist + 0.25 * fog);
		float amount = clamp(fog * (0.22 + 0.6 * mist), 0.0, 0.75);
		float grey = dot(ambient, vec3(0.333));
		vec3 mist_colour = mix(vec3(grey), ambient, 0.45) * 1.5 + (light - ambient) * 0.32 + lamp_colour * halo * 0.12;
		lit = mix(lit, mist_colour, amount);
	}
	if (rain > 0.0) {
		vec2 s = vec2(p.x + p.y * 0.18, p.y) / zoom;
		float col = floor(s.x / 3.0);
		float speed = 900.0 + 500.0 * hash(vec2(col, 1.0));
		float y = fract((s.y + clock * speed) / (260.0 + 240.0 * hash(vec2(col, 2.0))) + hash(vec2(col, 3.0)));
		float streak = step(0.9, hash(vec2(col, 4.0))) * smoothstep(0.0, 0.08, y) * smoothstep(0.2, 0.08, y);
		lit += vec3(0.6, 0.66, 0.78) * streak * 0.3 * rain * (0.35 + length(light) * 0.6);
	}
	COLOR = vec4(mix(c, lit, night), 1.0);
}
