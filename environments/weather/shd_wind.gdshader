shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float strength = 0.018;
uniform float scale = 6.0;
uniform vec2 flow = vec2(-1.5, 0.0);
uniform float gust_rate = 0.4;


float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}


float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}


float fbm(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 4; i++) {
		value += noise(p) * amplitude;
		p *= 2.0;
		amplitude *= 0.5;
	}
	return value;
}


void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 p = vec2(SCREEN_UV.x * aspect, SCREEN_UV.y) * scale;
	vec2 drift = -flow * TIME;

	vec2 offset = vec2(
		fbm(p + drift),
		fbm(p + drift + vec2(5.2, 1.3))
	) - 0.5;

	float gust = 0.75 + 0.25 * sin(TIME * gust_rate);

	COLOR = textureLod(screen_texture, SCREEN_UV + offset * strength * 2.0 * gust, 0.0);
}
