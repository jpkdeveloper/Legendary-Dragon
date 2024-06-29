shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable;
uniform sampler2D noise_texture: repeat_enable;
uniform float speed : hint_range(0.01, 0.1) = 0.01f;
uniform float strength : hint_range(0.001, 0.03) = 0.02f;
uniform vec2 direction;

void fragment()
{
	float noise = texture(noise_texture, SCREEN_UV + TIME * speed).r * strength;
	vec2 distortion = vec2(noise) * direction;
	COLOR = texture(screen_texture, SCREEN_UV + distortion - direction * strength / 2.0);
}

	//vec2 uv = SCREEN_UV.xy / SCREEN_PIXEL_SIZE;
	//float noise = texture(noise_texture, uv + TIME * speed).r * strength;
	//vec2 distortion = vec2(noise) * direction;
	//COLOR = texture(screen_texture, SCREEN_UV + distortion - strength / 2.0);

	//vec3 noise_color = texture(noise_texture, SCREEN_UV + (TIME / 10.0)).rgb;
	//vec3 color = texture(screen_texture, SCREEN_UV + (noise_color.b / 20.0)).rgb;
	//COLOR.rgb = noise_color;