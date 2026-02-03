shader_type canvas_item;

uniform float fade_top : hint_range(0.0, 1.0) = 0.3;
uniform float fade_bottom : hint_range(0.0, 1.0) = 0.3;
uniform vec4 rect_color : source_color = vec4(1.0, 1.0, 1.0, 1.0); 

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	// 获取当前像素在 ColorRect 局部空间中的 y 坐标 (0 = 顶部, 1 = 底部)
    float y = UV.y;
    
    // 计算顶部渐隐：靠近 0 时 alpha 减小
    float top_alpha = smoothstep(0.0, fade_top, y);
    
    // 计算底部渐隐：靠近 1 时 alpha 减小
    float bottom_alpha = smoothstep(1.0 - fade_bottom, 1.0, y);
    bottom_alpha = 1.0 - bottom_alpha;
    
    // 合并两个渐隐（取最小值，确保两端都淡出）
    float final_alpha = min(top_alpha, bottom_alpha);
    
    // 输出颜色（保留 RGB，alpha 由渐隐控制）
    COLOR = vec4(rect_color.rgb, rect_color.a * final_alpha);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
