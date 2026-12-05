# SwiftUI 与 WidgetKit 接入指南

`SoulCanvasSwiftUI` 仅依赖 `SoulCanvasCore` 与原生 `SwiftUI`，零 UIKit 依赖，适合纯 SwiftUI App、WidgetKit 桌面/锁屏小组件与 Live Activity。

---

## 1. Environment 注入（推荐用于 SwiftUI App）

根视图使用 `.soulCanvasTheme(_:)` 注入任意遵循 `SoulCanvasThemeProtocol` 的主题，任意子视图通过 `@Environment(\.soulCanvasTheme)` 读取全部 Token：

```swift
import SoulCanvasSwiftUI
import SwiftUI

struct RootView: View {
    @State private var currentTheme: any SoulCanvasThemeProtocol = SoulCanvasPreset.lavenderDusk

    var body: some View {
        HomeContentView()
            .soulCanvasTheme(currentTheme)
    }
}

struct HomeContentView: View {
    @Environment(\.soulCanvasTheme) private var theme

    var body: some View {
        ZStack {
            SoulCanvasAmbientBackground(theme: theme)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 6) {
                Text("下一条提醒")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.swiftUIPositiveAccent)
                Text("喝一杯温水")
                    .font(.headline)
                    .foregroundStyle(theme.swiftUIPrimaryText)
            }
            .padding(20)
            .soulCanvasGlass(theme: theme, cornerRadius: 22)
        }
    }
}
```

---

## 2. WidgetKit 兼容封装（iOS 16 & iOS 17+）

```swift
import SoulCanvasCore
import SoulCanvasSwiftUI
import SwiftUI
import WidgetKit

struct SoulCanvasWidgetBackground: ViewModifier {
    let theme: any SoulCanvasThemeProtocol

    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.containerBackground(for: .widget) {
                SoulCanvasAmbientBackground(theme: theme, glowRadius: 180)
            }
        } else {
            content
                .padding()
                .background(SoulCanvasAmbientBackground(theme: theme, glowRadius: 180))
        }
    }
}
```

- 锁屏小组件（`.accessoryRectangular` / `.accessoryCircular`）由系统接管渲染材质，无需套用背景修饰符。
- 主 App 与小组件共享主题时，给 `UserDefaultsThemeStorage` 传入同一个 App Group `UserDefaults(suiteName:)`，主 App 切换主题后调用 `WidgetCenter.shared.reloadAllTimelines()` 即可实时同步。
