# SwiftUI 与 WidgetKit 接入指南

`SoulCanvasSwiftUI` 仅依赖 `SoulCanvasCore` 与 Apple 原生 `SwiftUI`，**不包含任何 UIKit 代码**，因此既可直接用于纯 SwiftUI App，也非常适合嵌入 **WidgetKit 桌面/锁屏小组件** 与 **Live Activity**。

---

## 1. 核心 API

### 1.1 `SoulCanvasAmbientBackground`
渲染与 UIKit `AmbientCanvasView` 一致的双色基底渐变 + 双层径向微光背景：

```swift
import SoulCanvasSwiftUI
import SwiftUI

SoulCanvasAmbientBackground(preset: .oliveMoss)
// 或传入自定义 SoulCanvasThemeSpec 与光斑半径
SoulCanvasAmbientBackground(spec: myCustomSpec, glowRadius: 180)
```

### 1.2 `.soulCanvasGlass(...)` 磨砂卡片修饰符
快速为任意 SwiftUI 容器叠加 `.ultraThinMaterial` + 主题玻璃着色层 + 白色微光连续圆角描边：

```swift
VStack(alignment: .leading, spacing: 8) {
    Text("今日聚焦")
        .font(.headline)
        .foregroundStyle(.white)
    Text("轻盈而克制的卡片容器")
        .font(.subheadline)
        .foregroundStyle(.white.opacity(0.72))
}
.padding(18)
.soulCanvasGlass(preset: .lavenderDusk, cornerRadius: 22, borderOpacity: 0.24)
```

### 1.3 SwiftUI 颜色扩展
`SoulCanvasThemeSpec` 直接提供以下 `SwiftUI.Color` 便捷属性：
- `spec.swiftUIBaseColor` / `spec.swiftUIDeepColor`
- `spec.swiftUIGlassTint` / `spec.swiftUISwatchColor`
- `spec.swiftUIPositiveAccent` / `spec.swiftUIDestructiveAccent` / `spec.swiftUIDarkInk`

---

## 2. WidgetKit 最佳实践（兼容 iOS 16 与 iOS 17+）

iOS 17 起，WidgetKit 要求使用 `.containerBackground(for: .widget)` 提供小组件背景；若你的 App 最低支持 iOS 16，建议封装如下 `ViewModifier`：

```swift
import SoulCanvasCore
import SoulCanvasSwiftUI
import SwiftUI
import WidgetKit

struct SoulCanvasWidgetBackground: ViewModifier {
    let spec: SoulCanvasThemeSpec

    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.containerBackground(for: .widget) {
                SoulCanvasAmbientBackground(spec: spec, glowRadius: 180)
            }
        } else {
            content
                .padding()
                .background(SoulCanvasAmbientBackground(spec: spec, glowRadius: 180))
        }
    }
}
```

### 锁屏小组件注意点
对于 `.accessoryRectangular` / `.accessoryCircular` 等锁屏小组件，系统会自动接管渲染材质，**不要**套用 `SoulCanvasAmbientBackground`，仅对 `.systemSmall` / `.systemMedium` / `.systemLarge` 使用背景修饰符即可。

---

## 3. 主 App 与 Widget Extension 同步主题

若希望用户在主 App 设置页切换主题后，桌面小组件立即同步变色：

1. 为主 App 和 Widget Extension 配置相同的 **App Group**（例如 `group.com.yourcompany.yourapp`）。
2. 初始化 `SoulCanvasThemeManager` 时传入共享 `UserDefaults`：
   ```swift
   let sharedDefaults = UserDefaults(suiteName: "group.com.yourcompany.yourapp") ?? .standard
   let themeManager = SoulCanvasThemeManager(userDefaults: sharedDefaults)
   ```
3. 主 App 切换主题后调用 `WidgetCenter.shared.reloadAllTimelines()`。
4. 在 Widget 的 `TimelineProvider` 中从同一个 `UserDefaults(suiteName:)` 读取已保存的 `SoulCanvasPreset`（或 `themeID`），传入 `SoulCanvasAmbientBackground`。
