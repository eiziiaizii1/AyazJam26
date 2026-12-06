shader_type canvas_item;
// Whole-screen "absurd" look: color split, wobbly tint, film grain, vignette,
// light scanlines and now and then a short glitch where the picture slips sideways.
// Every value is adjustable on the PostFX node's material (Inspector > Shader Parameters).

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
// 0 = effect off (normal picture), 1 = full effect. Faded in by the Ayarsız debuff.
uniform float amount : hint_range(0.0, 1.0) = 1.0;

group_uniforms Color;
// Red/blue split, in pixels.
uniform float aberration : hint_range(0.0, 6.0) = 1.5;
// 1 = normal, >1 = more colorful.
uniform float saturation : hint_range(0.0, 2.0) = 1.2;
// Slowly drifting colored tint (0 = off).
uniform float tint_wobble : hint_range(0.0, 0.3) = 0.06;
uniform float tint_speed = 0.35;

group_uniforms Film;
uniform float grain : hint_range(0.0, 0.3) = 0.06;
uniform float vignette : hint_range(0.0, 1.5) = 0.55;
uniform float scanlines : hint_range(0.0, 0.5) = 0.08;
// Pixels between scanlines.
uniform float scanline_spacing = 3.0;

group_uniforms Glitch;
// Chance per 1/10 second that a glitch happens (0 = never).
uniform float glitch_chance : hint_range(0.0, 1.0) = 0.04;
// How far the picture slips, in screen widths.
uniform float glitch_strength : hint_range(0.0, 0.1) = 0.025;

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;

	// Glitch: a few horizontal bands slide sideways for a moment.
	float tick = floor(TIME * 10.0);
	float glitching = step(1.0 - glitch_chance, hash(tick));
	float band = floor(uv.y * 14.0 + hash(tick + 3.1) * 14.0);
	float band_on = step(0.6, hash(band + tick * 7.0));
	uv.x += glitching * band_on * (hash(band * 3.3 + tick) - 0.5) * 2.0 * glitch_strength;
	float split = aberration + glitching * 4.0;

	// Color split: red and blue taken from slightly different spots.
	vec2 off = vec2(split * px.x, 0.0);
	vec3 col;
	col.r = texture(screen_texture, clamp(uv + off, 0.0, 1.0)).r;
	col.g = texture(screen_texture, clamp(uv, 0.0, 1.0)).g;
	col.b = texture(screen_texture, clamp(uv - off, 0.0, 1.0)).b;

	// Saturation.
	float grey = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(grey), col, saturation);

	// Drifting tint: slowly cycles through odd colors.
	vec3 tint = 0.5 + 0.5 * cos(TIME * tint_speed + vec3(0.0, 2.1, 4.2));
	col = mix(col, col * (0.6 + tint * 0.8), tint_wobble);

	// Scanlines.
	float line = step(0.5, fract(FRAGCOORD.y / scanline_spacing));
	col *= 1.0 - scanlines * line;

	// Film grain.
	col += (hash2(FRAGCOORD.xy + fract(TIME) * 100.0) - 0.5) * grain;

	// Vignette.
	vec2 d = SCREEN_UV - 0.5;
	col *= 1.0 - vignette * dot(d, d) * 1.6;

	vec3 original = texture(screen_texture, SCREEN_UV).rgb;
	COLOR = vec4(mix(original, col, amount), 1.0);
}
