shader_type canvas_item;
// Silhouette of a sprite: a 1 px outline around its opaque pixels and a fill
// inside (ordered dither, or solid at fill_density 1); the colors' alpha
// makes it translucent.
// With only_where_covered, it is drawn only where something else covers the
// sprite: the screen is compared with the sprite's own pixel (drawn with
// source_modulate); where they match, the sprite shows and nothing is drawn.

uniform vec4 outline_color : source_color = vec4(0.39, 0.864, 1.0, 1.0);
uniform vec4 fill_color : source_color = vec4(0.698, 1.0, 1.0, 0.541);
uniform float fill_density : hint_range(0.0, 1.0) = 1.0;
uniform bool only_where_covered = true;
uniform vec4 source_modulate = vec4(1.0);
uniform float match_tolerance = 0.02;
uniform sampler2D screen : hint_screen_texture, filter_nearest;

const int BAYER[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);

// Alpha of the texel at `uv`; 0 outside the texture.
float alpha_at(vec4 sampled, vec2 uv) {
	bool inside = uv.x >= 0.0 && uv.y >= 0.0 && uv.x <= 1.0 && uv.y <= 1.0;
	return inside ? sampled.a : 0.0;
}

// Whether the sprite's pixel `own` (opaque) is hidden by something drawn
// over it at `screen_uv`.
bool hidden(vec4 own, vec2 screen_uv) {
	vec3 expected = own.rgb * source_modulate.rgb;
	vec3 shown = texture(screen, screen_uv).rgb;
	return any(greaterThan(abs(shown - expected), vec3(match_tolerance)));
}

void fragment() {
	vec2 texel = TEXTURE_PIXEL_SIZE;
	// Screen UV of one texel to the right / down (the sprite is never rotated).
	vec2 screen_step = vec2(dFdx(SCREEN_UV).x / dFdx(UV).x * texel.x, dFdy(SCREEN_UV).y / dFdy(UV).y * texel.y);
	vec2 offsets[4] = vec2[](vec2(1.0, 0.0), vec2(-1.0, 0.0), vec2(0.0, 1.0), vec2(0.0, -1.0));
	vec4 own = texture(TEXTURE, UV);
	if (own.a > 0.5) {
		if (only_where_covered && !hidden(own, SCREEN_UV)) {
			discard;
		}
		ivec2 cell = ivec2(floor(UV / texel)) % 4;
		if (float(BAYER[cell.y * 4 + cell.x]) < fill_density * 16.0) {
			COLOR = fill_color;
		} else {
			discard;
		}
	} else {
		// Outline: next to an opaque pixel (that is covered, when only
		// where covered).
		bool edge = false;
		for (int k = 0; k < 4; k++) {
			vec2 uv = UV + offsets[k] * texel;
			vec4 near = texture(TEXTURE, uv);
			if (alpha_at(near, uv) > 0.5
					&& (!only_where_covered || hidden(near, SCREEN_UV + offsets[k] * screen_step))) {
				edge = true;
			}
		}
		if (edge) {
			COLOR = outline_color;
		} else {
			discard;
		}
	}
}
