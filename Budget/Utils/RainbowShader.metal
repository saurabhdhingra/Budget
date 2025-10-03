//
//  ShaderLibrary.metal
//  Budget
//
//  Created by Saurabh Dhingra on 03/10/25.
//

#include <metal_stdlib>
using namespace metal;


[[ stichable ]] half4 colorRainbow(float2 pos, half4 color){
    half r = half(sin(pos.x * 2.0h) * 0.5h + 0.5h);
    half g = half(sin(pos.x * 2.0h + 2.094h) * 0.5h + 0.5h);
    half b = half(sin(pos.x * 2.0h + 4.188h) * 0.5h + 0.5h);
    
    return half4(color.r * r, color.g * g, color.b * b, color.a);
}
