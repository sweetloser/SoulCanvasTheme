# 设计规范与色彩 Token（Design Tokens）

`SoulCanvasTheme` 的视觉核心是**低饱和有机深色氛围背景 + 轻薄磨砂玻璃层次 + 高对比纯白核心动作**，适合希望降低压迫感、保持阅读清晰度与情绪克制的工具及生活类 iOS App。

---

## 1. 色彩分层模型

每一套主题由 `SoulCanvasThemeSpec` 定义，包含 4 个层次的 Token：

| 层级 | 属性 | 作用说明 |
| :--- | :--- | :--- |
| 背景基底 | `baseColor` / `deepColor` | 主背景左上至右下线性渐变起止色，需保持低明度（建议亮度 20%–45%）以托起白色文字 |
| 氛围光斑 | `blobColors`（3 组） | 径向渐变漂浮光斑：索引 0 为主光晕、索引 1 为柔和高亮、索引 2 为深色压底 |
| 氛围覆层 | `overlayColor` | 铺在光斑之上的半透明柔光层（Alpha 约 `0.40–0.42`），用于统一画面色调与对比度 |
| 磨砂玻璃 | `glassTintColor` | 叠加在 `UIVisualEffectView(.systemUltraThinMaterialDark)` 或 `.ultraThinMaterial` 上的微弱着色层 |
| 语义辅助 | `positiveAccent` / `destructiveAccent` / `controlTint` / `darkInk` | 正向状态、警示/删除、次级控件以及纯白按钮上的深色文字 |

---

## 2. 三套内置主题完整色表

### 2.1 橄榄苔藓（`oliveMoss`）
> 松柏与晨雾的静谧绿意，默认主题。

| Token | Hex | Alpha | 用途 |
| :--- | :--- | :--- | :--- |
| `baseColor` | `#3A4524` | `1.00` | 背景顶部主色 |
| `deepColor` | `#263117` | `1.00` | 背景底部深色 |
| `overlayColor` | `#4C5930` | `0.42` | 氛围统一覆层 |
| `glassTintColor` | `#FFFFFF` | `0.18` | 磨砂玻璃叠加色 |
| `blobColors[0]` | `#8BA259` | `0.65` | 左上暖绿主光斑 |
| `blobColors[1]` | `#C9D89C` | `0.42` | 中右柔亮光斑 |
| `blobColors[2]` | `#263117` | `0.75` | 下方深影光斑 |
| `swatchColor` | `#8BA259` | `1.00` | 主题选择圆点色 |

### 2.2 薰衣草暮色（`lavenderDusk`）
> 日落后温柔沉静的微光，适合夜间阅读与专注场景。

| Token | Hex | Alpha | 用途 |
| :--- | :--- | :--- | :--- |
| `baseColor` | `#392B52` | `1.00` | 背景顶部主色 |
| `deepColor` | `#291D3D` | `1.00` | 背景底部深色 |
| `overlayColor` | `#4A3968` | `0.42` | 氛围统一覆层 |
| `glassTintColor` | `#4A3968` | `0.28` | 磨砂玻璃叠加色 |
| `blobColors[0]` | `#8F72B8` | `0.60` | 左上薰衣草光斑 |
| `blobColors[1]` | `#D2A6C7` | `0.40` | 中右暮粉色柔光 |
| `blobColors[2]` | `#291D3D` | `0.75` | 下方深紫压底 |
| `swatchColor` | `#8F72B8` | `1.00` | 主题选择圆点色 |

### 2.3 暖沙晨光（`warmSand`）
> 柔和低饱和的温润大地色，温暖自然不刺眼。

| Token | Hex | Alpha | 用途 |
| :--- | :--- | :--- | :--- |
| `baseColor` | `#6F6151` | `1.00` | 背景顶部主色 |
| `deepColor` | `#5A4C3E` | `1.00` | 背景底部深色 |
| `overlayColor` | `#7F7160` | `0.40` | 氛围统一覆层 |
| `glassTintColor` | `#7F7160` | `0.24` | 磨砂玻璃叠加色 |
| `blobColors[0]` | `#C8B7A2` | `0.62` | 左上暖沙主光斑 |
| `blobColors[1]` | `#E2D3BE` | `0.42` | 中右晨光高光 |
| `blobColors[2]` | `#5A4C3E` | `0.75` | 下方深褐压底 |
| `swatchColor` | `#C8B7A2` | `1.00` | 主题选择圆点色 |

---

## 3. 全局语义辅助色

以下辅助色在三套内置主题下均具备高可读性（也可在自定义 `SoulCanvasThemeSpec` 中按需覆写）：

| Token | UIKit 常量 | Hex | 推荐使用场景 |
| :--- | :--- | :--- | :--- |
| `defaultPositiveAccent` | `SoulCanvasPalette.positiveSage` | `#CBD89E` | 已开启、正常/即将到来状态标签、勾选按钮底色 |
| `defaultDestructiveAccent` | `SoulCanvasPalette.drainRose` | `#F5B5B6` | 逾期提示、删除/清理动作、错误横幅 |
| `defaultControlTint` | `SoulCanvasPalette.sandControl` | `#C5B9AA` | 次级辅助控件着色 |
| `defaultDarkInk` | `SoulCanvasPalette.darkInk` | `#262626` | 纯白按钮（`WhiteCTAButton` / 选中分段项）上的深墨文字 |

---

## 4. 视觉与交互规范建议

1. **状态栏**：所有使用 `AmbientCanvasView` 的页面建议覆写 `preferredStatusBarStyle` 返回 `.lightContent`。
2. **圆角曲线**：统一使用连续曲率圆角（`layer.cornerCurve = .continuous` / `RoundedRectangle(..., style: .continuous)`）：
   - 主焦点卡片：`26pt`
   - 普通列表/分组卡片：`22–24pt`
   - 按钮与分段器：`15–20pt`
3. **文字层级**：
   - 主标题与核心文字：`#FFFFFF`（100%）
   - 次级说明与元信息：`#FFFFFF`（`0.65–0.75`）
   - 占位符与页脚提示：`#FFFFFF`（`0.48–0.55`）
4. **边框微光**：玻璃卡片使用 `1pt` 白色描边，普通卡片 Alpha `0.22`，输入/焦点卡片 Alpha `0.26–0.30`。
