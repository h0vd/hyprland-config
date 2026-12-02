#version 300 es
precision mediump float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 pixColor = texture(tex, v_texcoord);
    
    // Force the left half of the screen to be pink and the right half to be blue
    if (v_texcoord.x < 0.5) {
        fragColor = vec4(1.0, 0.2, 0.53, 1.0); // Pink
    } else {
        fragColor = vec4(0.0, 0.66, 1.0, 1.0); // Blue
    }
}
