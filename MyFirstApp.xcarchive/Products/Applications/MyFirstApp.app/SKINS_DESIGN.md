# 主题皮肤设计方案

本文档为小游戏合集App设计3套具有高级感和科技感的主题皮肤方案。

---

## 1. 赛博朋克风格 (Cyberpunk)

### 色彩规范

| 色彩类型 | 颜色名称 | 十六进制 | 用途 |
|---------|---------|---------|------|
| 主色 | 霓虹粉 | `#FF00FF` | 主要按钮、高亮元素 |
| 辅色 | 电子蓝 | `#00FFFF` | 边框、次要按钮 |
| 强调色 | 荧光紫 | `#BF00FF` | 悬停效果、重要状态 |
| 背景色 | 深空黑 | `#0A0A0F` | 主背景 |
| 次级背景 | 暗紫灰 | `#1A1A2E` | 卡片背景、容器 |
| 文字色 | 亮白 | `#FFFFFF` | 主文字 |
| 次级文字 | 灰蓝 | `#8892B0` | 辅助文字 |

### 按钮样式

- 背景: 渐变 `#FF00FF` → `#BF00FF`
- 圆角: 12px
- 边框: 2px solid `#00FFFF`
- 发光效果: shadow with `#FF00FF` (radius: 10px)
- 按下效果: 缩小至 95%

### 卡片样式

- 背景: `#1A1A2E`
- 边框: 1px 渐变边框（粉到青）
- 圆角: 12px
- 发光阴影: `0 0 10px rgba(0, 255, 255, 0.2)`

### 动画效果建议

| 动画类型 | 效果描述 | 参数 |
|---------|---------|------|
| 按钮悬停 | 外发光脉冲动画 | 0.3s 循环 |
| 卡片出现 | 渐入 + 轻微上浮 | 0.4s ease-out |
| 数字合并 | 霓虹闪光效果 | 0.2s 闪烁 |
| 页面切换 | 滑动 + 辉光轨迹 | 0.5s ease-in-out |
| 得分增加 | 霓虹数字放大 | 0.3s 弹性 |

---

## 2. 极简科技风格 (Minimal Tech)

### 色彩规范

| 色彩类型 | 颜色名称 | 十六进制 | 用途 |
|---------|---------|---------|------|
| 主色 | 钛银灰 | `#C0C0C0` | 主按钮、图标 |
| 辅色 | 深空灰 | `#2D2D2D` | 边框、分割线 |
| 强调色 | 纯黑 | `#000000` | 强调文字、重要元素 |
| 背景色 | 哑光白 | `#F5F5F7` | 主背景（浅色模式） |
| 深色背景 | 碳黑 | `#1A1A1A` | 主背景（深色模式） |
| 文字色 | 石墨灰 | `#1D1D1F` | 主文字 |
| 次级文字 | 灰 | `#86868B` | 辅助文字 |
| 卡片背景 | 纯白 | `#FFFFFF` | 卡片背景 |

### 按钮样式

- 背景: 纯色 `#007AFF`（Apple蓝）或 `#E8E8E8`（浅色）
- 圆角: 10px (iOS风格)
- 边框: 1px solid `#C0C0C0`
- 无发光效果，简洁扁平
- 按下效果: 缩小至 98%

### 卡片样式

- 背景: 白色
- 阴影: `0 2px 8px rgba(0,0,0,0.1)`
- 边框: 1px solid `rgba(192, 192, 192, 0.3)`
- 圆角: 8px
- 极简风格

### 动画效果建议

| 动画类型 | 效果描述 | 参数 |
|---------|---------|------|
| 按钮悬停 | 边框亮度增加 | 0.2s 线性 |
| 卡片出现 | 淡入 | 0.3s ease-out |
| 数字合并 | 快速缩放 | 0.15s ease-in |
| 页面切换 | 快速滑动 | 0.25s ease-out |
| 得分增加 | 数字跳动 | 0.2s |

---

## 3. 霓虹炫彩风格 (Neon)

### 色彩规范

| 色彩类型 | 颜色名称 | 十六进制 | 用途 |
|---------|---------|---------|------|
| 主色 | 霓虹绿 | `#00FF88` | 主按钮、成功状态 |
| 辅色 | 霓虹蓝 | `#00D4FF` | 边框、次要元素 |
| 强调色 | 霓虹红 | `#FF3366` | 警告、错误状态 |
| 第四色 | 金色 | `#FFD700` | 金币、得分高亮 |
| 背景色 | 纯黑 | `#000000` | 主背景 |
| 次级背景 | 深灰 | `#121212` | 卡片背景 |
| 文字色 | 亮白 | `#FFFFFF` | 主文字 |
| 次级文字 | 灰 | `#CCCCCC` | 辅助文字 |

### 按钮样式

- 背景: `#00FF88`
- 圆角: 16px（胶囊形）
- 边框: 2px solid 对应主题色
- 发光: `0 0 20px #00FF88`
- 按下效果: 缩小至 92%，弹性动画

### 卡片样式

- 背景: `#121212`
- 边框: 2px solid `#00FF88`
- 发光边框效果: `0 0 15px rgba(0, 255, 136, 0.3)`
- 圆角: 16px
- 可选四角装饰发光点

### 动画效果建议

| 动画类型 | 效果描述 | 参数 |
|---------|---------|------|
| 按钮悬停 | 脉冲发光增强 | 0.5s 循环 |
| 卡片出现 | 边框顺时针点亮 | 0.6s |
| 数字合并 | 强光爆炸效果 | 0.3s |
| 页面切换 | 霓虹拖尾效果 | 0.4s ease-out |
| 得分增加 | 数字彩虹渐变 | 0.4s |
| 成功状态 | 边框呼吸灯 | 1.5s 循环 |
| 错误状态 | 红色闪烁 | 0.3s 快速 |

---

## 4. SwiftUI 实现代码示例

### 4.1 赛博朋克按钮样式

```swift
// 赛博朋克按钮
struct CyberpunkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [Color(hex: "#FF00FF"), Color(hex: "#BF00FF")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "#00FFFF"), lineWidth: 2)
            )
            .shadow(color: Color(hex: "#FF00FF").opacity(0.5), radius: configuration.isPressed ? 2 : 10)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
```

### 4.2 霓虹炫彩按钮样式

```swift
// 霓虹炫彩按钮
struct NeonButtonStyle: ButtonStyle {
    var color: Color = Color(hex: "#00FF88")

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .foregroundColor(color)
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .clipShape(RoundedRectangle(cornerRadius: 25))
            .overlay(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(color, lineWidth: 2)
                    .blur(radius: configuration.isPressed ? 2 : 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(color, lineWidth: 2)
            )
            .shadow(color: color.opacity(0.8), radius: configuration.isPressed ? 5 : 15)
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
```

### 4.3 皮肤切换枚举

```swift
enum ThemeSkin: String, CaseIterable, Identifiable {
    case cyberpunk = "赛博朋克"
    case minimalTech = "极简科技"
    case neon = "霓虹炫彩"

    var id: String { rawValue }
}
```

---

## 5. 设计总结

| 特性 | 赛博朋克 | 极简科技 | 霓虹炫彩 |
|-----|---------|---------|---------|
| 视觉复杂度 | 高 | 低 | 中 |
| 色彩丰富度 | 中 | 低 | 高 |
| 动画效果 | 丰富 | 简洁 | 炫酷 |
| 适合人群 | 科幻爱好者 | 商务人士 | 潮流玩家 |
| 性能消耗 | 中 | 低 | 高 |

建议默认使用「极简科技」风格，保留「赛博朋克」和「霓虹炫彩」作为可解锁主题，增加用户探索乐趣。
