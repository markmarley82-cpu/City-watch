shader_type canvas_item;
// A room's front layer: the parts of the painting you can walk behind (cut-down front walls, door
// frames, arches, bars, pillars). It is drawn over everybody, except that where somebody is standing
// in front of a piece, that piece lets them show.
// depth_map says, for every pixel of the layer, how far down the picture its foot stands
// (16 bits in red and green; all white = always in front).
uniform sampler2D depth_map : filter_nearest;
uniform vec4 body0 = vec4(-1.0);   // left, top, right, bottom of the player, as fractions of the picture
uniform float feet0 = -1.0;        // how far down the picture the player's feet are
uniform vec4 body1 = vec4(-1.0);   // the same for the keeper
uniform float feet1 = -1.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec4 d = texture(depth_map, UV);
	float foot = (d.r * 255.0 * 256.0 + d.g * 255.0) / 65535.0;
	if (UV.x > body0.x && UV.x < body0.z && UV.y > body0.y && UV.y < body0.w && foot < feet0 - 0.003) {
		c.a = 0.0;
	}
	if (UV.x > body1.x && UV.x < body1.z && UV.y > body1.y && UV.y < body1.w && foot < feet1 - 0.003) {
		c.a = 0.0;
	}
	COLOR = c;
}
