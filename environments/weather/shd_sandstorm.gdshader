shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform vec4 sand_color : source_color = vec4(0.84, 0.69, 0.43, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.58, 0.42, 0.24, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 1.0;
uniform float base_density : hint_range(0.0, 1.0) = 0.3;
uniform float cloud_density : hint_range(0.0, 1.0) = 0.4;
uniform float streak_density : hint_range(0.0, 1.0) = 0.15;
uniform float tint : hint_range(0.0, 1.0) = 0.45;
uniform float scale = 3.0;
uniform vec2 flow = vec2(-2.5, 0.1);
uniform float distortion = 0.008;
uniform float gust_rate = 0.35;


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
	for (int i = 0; i < 5; i++) {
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

	float gust = 0.75 + 0.25 * sin(TIME * gust_rate) * sin(TIME * gust_rate * 2.3 + 1.0);

	vec2 warp = vec2(
		fbm(p * 0.5 + drift * 0.5),
		fbm(p * 0.5 + drift * 0.5 + vec2(3.1, 7.4))
	);
	float clouds = fbm(p + drift + warp * 1.5);
	float streaks = fbm(vec2(p.x * 0.25, p.y * 6.0) + drift * vec2(1.6, 0.0));

	float density = base_density;
	density += cloud_density * smoothstep(0.3, 0.8, clouds);
	density += streak_density * smoothstep(0.5, 0.9, streaks);
	density *= mix(0.75, 1.15, SCREEN_UV.y) * gust * intensity;
	density = clamp(density, 0.0, 0.9);

	vec2 offset = (warp - 0.5) * distortion * intensity * gust;
	vec3 scene = textureLod(screen_texture, SCREEN_UV + offset, 0.0).rgb;
	float luma = dot(scene, vec3(0.299, 0.587, 0.114));
	vec3 tinted = mix(scene, luma * sand_color.rgb * 1.4, tint * intensity);
	vec3 dust = mix(shadow_color.rgb, sand_color.rgb, clouds);

	COLOR = vec4(mix(tinted, dust, density), 1.0);
}
