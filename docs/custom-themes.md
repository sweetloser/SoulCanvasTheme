# 自定义主题与存储协议扩展指南

借助面向协议设计，其他 App 无需修改 SDK 源码，即可自由扩展**新主题配色**、**自定义持久化层**以及**自定义主题提供者**。

---

## 1. 遵循 `SoulCanvasThemeProtocol` 扩展品牌主题

只需提供 `id`、`displayTitle` 和 6 个必要表面 Token（`SoulCanvasSurfaceTokens`），语义 Token（文字/边框/强调色）自动沿用协议默认实现，也可按需覆写：

```swift
import SoulCanvasCore

enum BrandTheme: String, SoulCanvasThemeProtocol, CaseIterable {
    case oceanMist
    case midnightPine

    var id: String { rawValue }

    var displayTitle: String {
        switch self {
        case .oceanMist: return "海雾微蓝"
        case .midnightPine: return "午夜松林"
        }
    }

    var baseColor: SoulCanvasColorToken {
        switch self {
        case .oceanMist: return .init(hex: 0x1E3A4C)
        case .midnightPine: return .init(hex: 0x192E28)
        }
    }

    var deepColor: SoulCanvasColorToken {
        switch self {
        case .oceanMist: return .init(hex: 0x132633)
        case .midnightPine: return .init(hex: 0x0F1F1B)
        }
    }

    var overlayColor: SoulCanvasColorToken {
        switch self {
        case .oceanMist: return .init(hex: 0x2B4D63, alpha: 0.40)
        case .midnightPine: return .init(hex: 0x234038, alpha: 0.42)
        }
    }

    var glassTintColor: SoulCanvasColorToken {
        .init(hex: 0xFFFFFF, alpha: 0.16)
    }

    var blobColors: [SoulCanvasColorToken] {
        switch self {
        case .oceanMist:
            return [.init(hex: 0x5B92AD, alpha: 0.60), .init(hex: 0xA8CCD9, alpha: 0.38), .init(hex: 0x132633, alpha: 0.75)]
        case .midnightPine:
            return [.init(hex: 0x4E8A78, alpha: 0.58), .init(hex: 0x99C7B7, alpha: 0.36), .init(hex: 0x0F1F1B, alpha: 0.75)]
        }
    }

    var swatchColor: SoulCanvasColorToken {
        switch self {
        case .oceanMist: return .init(hex: 0x5B92AD)
        case .midnightPine: return .init(hex: 0x4E8A78)
        }
    }

    // 可选：覆写语义强调色
    var positiveAccent: SoulCanvasColorToken {
        .init(hex: 0xA8E0D4)
    }
}
```

然后直接交给 `SoulCanvasThemeManager` 或任意组件使用：

```swift
let manager = SoulCanvasThemeManager(
    themes: SoulCanvasPreset.allCases + BrandTheme.allCases,
    defaultTheme: BrandTheme.oceanMist
)
```

---

## 2. 自定义持久化协议（`SoulCanvasThemeStorage`）

若你的 App 想把主题同步到 **iCloud KV Store**、**App Group**、**数据库** 或在单测中使用 **内存 Mock**，只需实现 `SoulCanvasThemeStorage`：

```swift
import Foundation
import SoulCanvasCore

@MainActor
final class ICloudThemeStorage: SoulCanvasThemeStorage {
    private let store = NSUbiquitousKeyValueStore.default
    private let key = "app.selectedThemeID"

    func loadSelectedThemeID() -> String? {
        store.string(forKey: key)
    }

    func saveSelectedThemeID(_ themeID: String) {
        store.set(themeID, forKey: key)
        store.synchronize()
    }
}

let themeManager = SoulCanvasThemeManager(storage: ICloudThemeStorage())
```

---

## 3. 配色自查清单

- `baseColor` 亮度建议 **25%–45%**、饱和度 **20%–48%**，保证白色正文对比度清晰；
- `deepColor` 亮度比 `baseColor` 再低 **8%–12%**；
- `blobColors` 始终保持 3 个色值（主光晕 / 柔高亮 / 深压底）；
- `glassTintColor` Alpha 建议在 **0.16–0.28**，保持玻璃通透感。
