# 自定义主题与多 App 扩展指南

除了内置的「橄榄苔藓」「薰衣草暮色」「暖沙晨光」，任何接入 `SoulCanvasTheme` 的 App 都可以用几行代码扩展专属品牌主题。

---

## 1. 定义自定义 `SoulCanvasThemeSpec`

```swift
import SoulCanvasCore

extension SoulCanvasThemeSpec {
    static let oceanMist = SoulCanvasThemeSpec(
        id: "oceanMist",
        displayTitle: "海雾微蓝",
        subtitle: "清晨海平面的清透蓝灰",
        baseColor: SoulCanvasColorToken(hex: 0x1E3A4C),
        deepColor: SoulCanvasColorToken(hex: 0x132633),
        overlayColor: SoulCanvasColorToken(hex: 0x2B4D63, alpha: 0.40),
        glassTintColor: SoulCanvasColorToken(hex: 0xFFFFFF, alpha: 0.16),
        blobColors: [
            SoulCanvasColorToken(hex: 0x5B92AD, alpha: 0.60),
            SoulCanvasColorToken(hex: 0xA8CCD9, alpha: 0.38),
            SoulCanvasColorToken(hex: 0x132633, alpha: 0.75)
        ],
        swatchColor: SoulCanvasColorToken(hex: 0x5B92AD)
    )
}
```

---

## 2. 注册并在 UIKit / SwiftUI 中使用

### 使用内置 `SoulCanvasThemeManager`

```swift
// App 启动时注册额外主题
SoulCanvasThemeManager.shared.registerTheme(.oceanMist)

// 切换并自动持久化 + 发送 .soulCanvasThemeDidChange 通知
SoulCanvasThemeManager.shared.select(theme: .oceanMist)
```

### 在 UIKit 中转换为 `SoulCanvasPalette`

```swift
import SoulCanvasTheme

let palette = SoulCanvasPalette(spec: .oceanMist) // 自动包装为 .custom(spec)
backgroundView.applyPalette(palette, animated: true)
card.applyPalette(palette)
```

### 在 `SoulCanvasThemePickerView` 中同时展示内置 + 自定义主题

```swift
let allThemes = SoulCanvasThemeSpec.builtInPresets + [.oceanMist]
let picker = SoulCanvasThemePickerView(
    themes: allThemes,
    selectedThemeID: SoulCanvasThemeManager.shared.currentTheme.id,
    palette: SoulCanvasPalette(spec: SoulCanvasThemeManager.shared.currentTheme)
) { spec in
    SoulCanvasThemeManager.shared.select(theme: spec)
}
```

---

## 3. 桥接宿主 App 已有偏好系统

如果你的 App 已经有自己的 `UserPreferences`（Codable 结构体）用来统一管理所有设置项，不需要强行拆出两套存储，可以直接把 `SoulCanvasPreset` 作为属性嵌入你的偏好模型：

```swift
import SoulCanvasCore

struct MyAppPreferences: Codable, Equatable, Sendable {
    var theme: SoulCanvasPreset = .oliveMoss
    var soundEnabled: Bool = true
}
```

这样既能完整复用 SDK 的全部视觉组件和配色 Token，又能保持宿主 App 数据模型单一事实来源（Single Source of Truth）。

---

## 4. 自制主题配色自查清单

为确保自制主题在玻璃卡片与白色文字下观感高级、不刺眼，建议遵循以下参数区间：

- `baseColor` 明度（HSB Brightness）控制在 **25%–45%**，饱和度 **20%–48%**；
- `deepColor` 比 `baseColor` 明度再低 **8%–12%**；
- `blobColors` 始终提供 **3 个颜色**：第 1 个中亮提气、第 2 个柔和点缀（Alpha `0.38–0.45`）、第 3 个与 `deepColor` 一致用于压底；
- `glassTintColor` 使用白色（Alpha `0.16–0.20`）或同色系偏亮色（Alpha `0.22–0.28`），避免过高不透明度削弱磨砂通透感；
- 验证白色文字（`#FFFFFF`）与次级文字（`#FFFFFF` @ `0.68`）在卡片与背景上的对比度，确保无局部泛白导致文字发虚。
