# SoulCanvasTheme

一套轻量、零第三方依赖的 iOS 动态氛围渐变与磨砂玻璃主题 SDK（Swift Package），同时支持 **UIKit**、**SwiftUI** 与 **WidgetKit**（iOS 16+ / Swift 6）。

## 模块划分

| Product | 适用场景 | 核心能力 |
| :--- | :--- | :--- |
| `SoulCanvasCore` | 纯数据层、跨进程扩展 | `SoulCanvasColorToken`、`SoulCanvasThemeSpec`、三套内置预设（`oliveMoss` / `lavenderDusk` / `warmSand`）、自定义主题扩展与 `SoulCanvasThemeManager` |
| `SoulCanvasUIKit` | UIKit App | `AmbientCanvasView`（漂浮有机光斑背景）、`FrostedGlassView`、`GlassCircleButton`、`GlassPillSegmentControl`、`WhiteCTAButton`、`WhiteCircleActionButton`、`UserProfilePillView`、`SoulCanvasThemePickerView`、`SoulCanvasMotion` |
| `SoulCanvasSwiftUI` | SwiftUI App / WidgetKit | `SoulCanvasAmbientBackground`、`.soulCanvasGlass(spec:)` 与 `Color` 扩展 |
| `SoulCanvasTheme` | 一站式引入 | 同时导出 `SoulCanvasCore` + `SoulCanvasUIKit` + `SoulCanvasSwiftUI` |

---

## 安装接入

### Swift Package Manager（Xcode）
**File → Add Package Dependencies…** 输入仓库地址：

```text
https://github.com/sweetloser/SoulCanvasTheme.git
```

版本选择 `Up to Next Major Version`（`1.0.0` 起）。

### XcodeGen（`project.yml`）

```yaml
packages:
  SoulCanvasTheme:
    url: https://github.com/sweetloser/SoulCanvasTheme.git
    from: 1.0.0
```

在 App Target 中引入 `SoulCanvasTheme`，在 Widget Extension Target 中按需仅引入 `SoulCanvasSwiftUI`（零 UIKit 负担）：

```yaml
dependencies:
  - package: SoulCanvasTheme
    product: SoulCanvasTheme      # 主 App
  # - package: SoulCanvasTheme
  #   product: SoulCanvasSwiftUI  # WidgetKit / 纯 SwiftUI App
```

---

## 快速上手

### UIKit 页面

```swift
import SoulCanvasTheme

final class HomeViewController: UIViewController {
    private let backgroundView = AmbientCanvasView(palette: .oliveMoss)
    private let card = FrostedGlassView(palette: .oliveMoss, cornerRadius: 24)

    // 实时换肤（无需重建页面）
    func switchToLavender() {
        backgroundView.applyPalette(.lavenderDusk, animated: true)
        card.applyPalette(.lavenderDusk)
    }
}
```

### 设置页直接嵌入主题切换卡片

```swift
let picker = SoulCanvasThemePickerView(
    selectedThemeID: currentPreset.rawValue,
    palette: .oliveMoss
) { spec in
    SoulCanvasThemeManager.shared.select(theme: spec)
}
```

### SwiftUI / WidgetKit

```swift
import SoulCanvasSwiftUI
import SwiftUI

struct FocusWidgetView: View {
    let preset: SoulCanvasPreset = .lavenderDusk

    var body: some View {
        VStack(alignment: .leading) {
            Text("下一条提醒")
                .foregroundStyle(preset.spec.swiftUIPositiveAccent)
        }
        .padding()
        .soulCanvasGlass(preset: preset)
        .background(SoulCanvasAmbientBackground(preset: preset))
    }
}
```

### 扩展自定义主题配色

```swift
import SoulCanvasCore

let oceanMist = SoulCanvasThemeSpec(
    id: "oceanMist",
    displayTitle: "海雾微蓝",
    subtitle: "清晨海平面的清透蓝灰",
    baseColor: .init(hex: 0x1E3A4C),
    deepColor: .init(hex: 0x132633),
    overlayColor: .init(hex: 0x2B4D63, alpha: 0.40),
    glassTintColor: .init(hex: 0xFFFFFF, alpha: 0.16),
    blobColors: [
        .init(hex: 0x5B92AD, alpha: 0.60),
        .init(hex: 0xA8CCD9, alpha: 0.38),
        .init(hex: 0x132633, alpha: 0.75)
    ],
    swatchColor: .init(hex: 0x5B92AD)
)

SoulCanvasThemeManager.shared.select(theme: oceanMist)
```

## License

MIT
