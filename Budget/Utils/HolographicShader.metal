//
//  HolographicShader.metal
//  Budget
//
//  Holographic rainbow sheen effect for credit/debit cards
//

#include <metal_stdlib>
using namespace metal;

// Holographic rainbow sheen — static at rest, moves only with device motion.
// Tilt shifts the gradient position (±50%) and rotates the hue
// (±120° on X, ±80° on Y); intensity also rises with tilt.
// Parameters:
// - position: pixel position
// - color: current color
// - size: view size
// - tiltX: device tilt on X axis (-1 to 1), smoothed ~0.25s
// - tiltY: device tilt on Y axis (-1 to 1), smoothed ~0.25s

[[ stitchable ]] half4 holographicSheen(
    float2 position,
    half4 color,
    float2 size,
    float tiltX,
    float tiltY
) {
    // Normalize position to 0-1 UV space
    half2 uv = half2(position / size);

    // Tilt shifts the gradient position by up to ±50%
    half2 shifted = uv + half2(half(tiltX), half(tiltY)) * 0.5h;
    half angle = shifted.x * 2.0h + shifted.y * 1.5h;

    // Tilt rotates the hue: ±120° on X (2.094 rad), ±80° on Y (1.396 rad)
    angle += half(tiltX) * 2.094h + half(tiltY) * 1.396h;

    // Create rainbow colors using hue rotation
    half hue = fract(angle / 6.283185h); // Normalize to 0-1

    // HSV to RGB conversion for smooth rainbow
    half3 rainbow;
    half h = hue * 6.0h;
    half i = floor(h);
    half f = h - i;
    half q = 1.0h - f;

    int sector = int(i) % 6;
    switch (sector) {
        case 0: rainbow = half3(1.0h, f, 0.0h); break;
        case 1: rainbow = half3(q, 1.0h, 0.0h); break;
        case 2: rainbow = half3(0.0h, 1.0h, f); break;
        case 3: rainbow = half3(0.0h, q, 1.0h); break;
        case 4: rainbow = half3(f, 0.0h, 1.0h); break;
        default: rainbow = half3(1.0h, 0.0h, q); break;
    }

    // Calculate tilt-reactive intensity (0.28 base + tilt boost)
    half tiltMagnitude = sqrt(half(tiltX * tiltX + tiltY * tiltY));
    half intensity = 0.28h + tiltMagnitude * 0.12h;

    // Add subtle position-based variation for depth
    half posVariation = sin(uv.x * 3.14159h) * sin(uv.y * 3.14159h);
    intensity += posVariation * 0.05h;

    // Clamp intensity
    intensity = clamp(intensity, 0.2h, 0.45h);

    // Apply color-dodge blend mode simulation
    // color-dodge: result = base / (1 - blend) clamped
    half3 baseColor = color.rgb;
    half3 blendColor = rainbow * intensity;

    // Soft light blend for more subtle effect
    half3 result = baseColor + blendColor * (1.0h - baseColor * 0.3h);

    return half4(result, color.a);
}

// Leather texture shader for cash wallet
// Creates a subtle grain + directional lighting effect
[[ stitchable ]] half4 leatherTexture(
    float2 position,
    half4 color,
    float2 size,
    float tiltX,
    float tiltY
) {
    // Normalize UV
    half2 uv = half2(position / size);

    // Create noise-like grain using trigonometric functions
    // (simulating Perlin noise without actual noise functions)
    half grain = 0.0h;

    // Multi-octave pseudo-noise for leather grain
    half freq = 30.0h;
    grain += sin(uv.x * freq + uv.y * freq * 0.7h) * 0.5h;
    grain += sin(uv.x * freq * 2.1h - uv.y * freq * 1.3h) * 0.25h;
    grain += sin(uv.x * freq * 4.3h + uv.y * freq * 3.7h) * 0.125h;

    // Normalize grain to 0-1 range
    grain = grain * 0.3h + 0.5h;

    // Add low-frequency mottle for leather variation
    half mottle = sin(uv.x * 5.0h) * sin(uv.y * 4.0h) * 0.1h;

    // Directional lighting based on tilt
    half lightX = half(tiltX) * 0.15h;
    half lightY = half(tiltY) * 0.1h;
    half lighting = 1.0h + (uv.x - 0.5h) * lightX + (uv.y - 0.5h) * lightY;

    // Worn edges (darker at edges)
    half edgeDist = min(min(uv.x, 1.0h - uv.x), min(uv.y, 1.0h - uv.y));
    half edgeDarken = smoothstep(0.0h, 0.15h, edgeDist);

    // Combine effects
    half3 baseColor = color.rgb;
    half3 result = baseColor * (0.85h + grain * 0.15h + mottle) * lighting * (0.7h + edgeDarken * 0.3h);

    return half4(result, color.a);
}
