// 2D Sprite Outline for Godot 4
// (c) 2026 assetsmithpixels — MIT License
shader_type canvas_item;
render_mode unshaded, blend_mix;

group_uniforms Outline;
uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_width : hint_range(0.0, 16.0) = 2.0;
uniform float alpha_threshold : hint_range(0.0, 1.0) = 0.1;
uniform bool eight_way = true;
uniform float softness : hint_range(0.0, 4.0) = 0.5;
uniform bool active = false;

void fragment() {
	vec4 sprite = texture(TEXTURE, UV) * COLOR;
	if (outline_width <= 0.001 || !active) {
		COLOR = sprite;
	} else {
		vec2 px = TEXTURE_PIXEL_SIZE * outline_width;
		float around = 0.0;
		around = max(around, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
		around = max(around, texture(TEXTURE, UV + vec2(-px.x, 0.0)).a);
		around = max(around, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
		around = max(around, texture(TEXTURE, UV + vec2(0.0, -px.y)).a);
		if (eight_way) {
			around = max(around, texture(TEXTURE, UV + vec2(px.x, px.y)).a);
			around = max(around, texture(TEXTURE, UV + vec2(-px.x, px.y)).a);
			around = max(around, texture(TEXTURE, UV + vec2(px.x, -px.y)).a);
			around = max(around, texture(TEXTURE, UV + vec2(-px.x, -px.y)).a);
		}
		float ring = smoothstep(alpha_threshold - softness * 0.05, alpha_threshold + softness * 0.05, around);
		float inside = smoothstep(alpha_threshold - softness * 0.05, alpha_threshold + softness * 0.05, sprite.a);
		float outline_a = clamp(ring * (1.0 - inside), 0.0, 1.0) * outline_color.a;
		vec3 rgb = mix(outline_color.rgb, sprite.rgb, inside);
		float a = max(sprite.a, outline_a);
		COLOR = vec4(rgb, a);
	}
}
