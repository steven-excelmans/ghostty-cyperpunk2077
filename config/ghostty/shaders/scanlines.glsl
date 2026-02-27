// Subtle CRT scanlines + animated sweep for Ghostty
// Cyberpunk 2077 aesthetic — very subtle, no barrel distortion

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord.xy / iResolution.xy;
    vec4 color = texture(iChannel0, uv);

    // Scanlines: subtle darkening every other pixel row
    float scanline = 0.96 + 0.04 * sin(fragCoord.y * 3.14159);

    // Animated sweep line (slow, top to bottom, 4-second period)
    float sweep = 1.0 - 0.06 * smoothstep(0.0, 0.02, abs(uv.y - fract(iTime * 0.25)));

    fragColor = vec4(color.rgb * scanline * sweep, color.a);
}
