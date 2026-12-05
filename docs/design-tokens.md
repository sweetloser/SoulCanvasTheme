# 设计规范与 Token 协议体系（Design Tokens）

`SoulCanvasTheme` 通过**面向协议的最小必要 Token 契约**统一 UIKit、SwiftUI 与 WidgetKit 的视觉语言，核心原则是：**只强制定义表达视觉风格所必需的表面 Token，语义 Token 全部提供合理默认值并允许按需覆写**。

---

## 1. Token 协议分层

```swift
public protocol SoulCanvasThemeProtocol: SoulCanvasSurfaceTokens, SoulCanvasSemanticTokens, Sendable {
    var id: String { get }
    var displayTitle: String { get }
    var subtitle: String { get } // 默认 ""
}
```

### 1.1 必要表面 Token（`SoulCanvasSurfaceTokens` — 必选实现）

| Token | 类型 | 作用说明 |
| :--- | :--- | :--- |
| `baseColor` | `SoulCanvasColorToken` | 背景左上主基底色（建议明度 25%–45%） |
| `deepColor` | `SoulCanvasColorToken` | 背景右下压底深色（比 `baseColor` 低 8%–12% 明度） |
| `overlayColor` | `SoulCanvasColorToken` | 铺在光斑之上的柔光统一覆层（Alpha 约 `0.40–0.42`） |
| `glassTintColor` | `SoulCanvasColorToken` | 叠加在磨砂玻璃材质上的微弱着色层 |
| `blobColors` | `[SoulCanvasColorToken]` | 三层漂浮径向光斑：`[主光晕, 柔和高亮, 深色压底]` |
| `swatchColor` | `SoulCanvasColorToken` | 主题选择器中展示的代表色圆点 |

### 1.2 语义与对比度 Token（`SoulCanvasSemanticTokens` — 协议自带默认值，按需覆写）

| Token | 默认 Hex / Alpha | UIKit 扩展 | SwiftUI 扩展 | 使用场景 |
| :--- | :--- | :--- | :--- | :--- |
| `primaryText` | `#FFFFFF` / `1.00` | `.uiPrimaryText` | `.swiftUIPrimaryText` | 主标题与正文 |
| `secondaryText` | `#FFFFFF` / `0.72` | `.uiSecondaryText` | `.swiftUISecondaryText` | 副标题与元信息 |
| `mutedText` | `#FFFFFF` / `0.50` | `.uiMutedText` | `.swiftUIMutedText` | 占位符与页脚说明 |
| `glassBorder` | `#FFFFFF` / `0.22` | `.uiGlassBorder` | `.swiftUIGlassBorder` | 1pt 玻璃描边 |
| `positiveAccent` | `#CBD89E` / `1.00` | `.uiPositiveAccent` | `.swiftUIPositiveAccent` | 已开启、正向状态、完成勾选底色 |
| `destructiveAccent` | `#F5B5B6` / `1.00` | `.uiDestructiveAccent` | `.swiftUIDestructiveAccent` | 逾期、警示、删除操作 |
| `controlTint` | `#C5B9AA` / `1.00` | `.uiControlTint` | `.swiftUIControlTint` | 次级辅助控件 |
| `darkInk` | `#262626` / `1.00` | `.uiDarkInk` | `.swiftUIDarkInk` | 纯白 CTA / 选中态深墨文字 |

---

## 2. 三套内置预设色表（`SoulCanvasPreset`）

### 橄榄苔藓（`.oliveMoss`）
| Token | Hex | Alpha |
| :--- | :--- | :--- |
| `baseColor` / `deepColor` | `#3A4524` / `#263117` | `1.00` / `1.00` |
| `overlayColor` / `glassTintColor` | `#4C5930` / `#FFFFFF` | `0.42` / `0.18` |
| `blobColors` | `#8BA259` / `#C9D89C` / `#263117` | `0.65` / `0.42` / `0.75` |
| `swatchColor` | `#8BA259` | `1.00` |

### 薰衣草暮色（`.lavenderDusk`）
| Token | Hex | Alpha |
| :--- | :--- | :--- |
| `baseColor` / `deepColor` | `#392B52` / `#291D3D` | `1.00` / `1.00` |
| `overlayColor` / `glassTintColor` | `#4A3968` / `#4A3968` | `0.42` / `0.28` |
| `blobColors` | `#8F72B8` / `#D2A6C7` / `#291D3D` | `0.60` / `0.40` / `0.75` |
| `swatchColor` | `#8F72B8` | `1.00` |

### 暖沙晨光（`.warmSand`）
| Token | Hex | Alpha |
| :--- | :--- | :--- |
| `baseColor` / `deepColor` | `#6F6151` / `#5A4C3E` | `1.00` / `1.00` |
| `overlayColor` / `glassTintColor` | `#7F7160` / `#7F7160` | `0.40` / `0.24` |
| `blobColors` | `#C8B7A2` / `#E2D3BE` / `#5A4C3E` | `0.62` / `0.42` / `0.75` |
| `swatchColor` | `#C8B7A2` | `1.00` |

---

## 3. 排版与圆角约定

- **状态栏**：`preferredStatusBarStyle` 统一返回 `.lightContent`。
- **连续曲率圆角**（`cornerCurve = .continuous`）：焦点卡片 `26pt`、常规卡片 `22–24pt`、按钮/分段器 `15–20pt`。
- **玻璃描边**：普通卡片 `borderAlpha: 0.22`，焦点或输入卡片 `0.26–0.30`。
