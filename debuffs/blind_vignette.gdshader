shader_type canvas_item;
// Darkens everything outside a circle around `center` (screen UV, 0..1).

uniform vec2 center = vec2(0.5, 0.5);
uniform float radius = 0.16;    // in screen-height units
uniform float softness = 0.1;
uniform float darkness = 0.96;
uniform float aspect = 1.7778;  // screen width / height

void fragment() {
	vec2 d = SCREEN_UV - center;
	d.x *= aspect;
	float a = smoothstep(radius, radius + softness, length(d));
	COLOR = vec4(0.0, 0.0, 0.0, a * darkness);
}
