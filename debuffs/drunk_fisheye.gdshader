shader_type canvas_item;
// Sarhoş: soft fish-eye. The middle of the screen bulges out, the corners stay put,
// and the bulge slowly breathes so it feels woozy.

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float strength : hint_range(0.0, 0.5) = 0.12;   // how much the middle bulges
uniform float wobble : hint_range(0.0, 0.2) = 0.04;     // how much the bulge breathes
uniform float wobble_speed = 1.3;

void fragment() {
	vec2 d = SCREEN_UV - vec2(0.5);
	float r2 = clamp(dot(d, d) * 2.0, 0.0, 1.0);   // 0 = center, 1 = corner
	float k = strength + sin(TIME * wobble_speed) * wobble;
	vec2 uv = vec2(0.5) + d * mix(1.0 - k, 1.0, r2);
	COLOR = texture(screen_texture, clamp(uv, vec2(0.0), vec2(1.0)));
}
