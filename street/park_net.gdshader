shader_type spatial;
render_mode cull_disabled;
uniform vec3 tint : source_color;
uniform float pitch = .054;
uniform bool diamond = false;
varying vec2 grid;
void vertex() {
	grid = (UV-.5)*vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz))/pitch;
}
void fragment() {
	vec2 p = grid;
	if (diamond) { p = mat2(vec2(.707,.707),vec2(-.707,.707))*p; }
	vec2 width = fwidth(p);
	vec2 thread = 1.-smoothstep(vec2(.02),.055+width*.38,abs(fract(p)-.5));
	ALPHA = max(thread.x,thread.y)*clamp(.16/(max(width.x,width.y)+.04),.14,1.);
	ALBEDO = tint;
	ROUGHNESS = .84;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
