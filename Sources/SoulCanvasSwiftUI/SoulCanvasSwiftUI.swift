import SoulCanvasCore
import SwiftUI

public extension SoulCanvasColorToken {
    /// 转换为 SwiftUI `Color`。
    var swiftUIColor: Color {
        Color(red: red, green: green, blue: blue, opacity: alpha)
    }
}

public extension SoulCanvasThemeProtocol {
    var swiftUIBaseColor: Color { baseColor.swiftUIColor }
    var swiftUIDeepColor: Color { deepColor.swiftUIColor }
    var swiftUIOverlayColor: Color { overlayColor.swiftUIColor }
    var swiftUIGlassTint: Color { glassTintColor.swiftUIColor }
    var swiftUISwatchColor: Color { swatchColor.swiftUIColor }
    var swiftUIPrimaryText: Color { primaryText.swiftUIColor }
    var swiftUISecondaryText: Color { secondaryText.swiftUIColor }
    var swiftUIMutedText: Color { mutedText.swiftUIColor }
    var swiftUIGlassBorder: Color { glassBorder.swiftUIColor }
    var swiftUIPositiveAccent: Color { positiveAccent.swiftUIColor }
    var swiftUIDestructiveAccent: Color { destructiveAccent.swiftUIColor }
    var swiftUIControlTint: Color { controlTint.swiftUIColor }
    var swiftUIDarkInk: Color { darkInk.swiftUIColor }
}

// MARK: - SwiftUI 环境值注入

private struct SoulCanvasThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue: SoulCanvasThemeSpec = .oliveMoss
}

public extension EnvironmentValues {
    /// 在 SwiftUI 视图树中向下传递的当前 Soul Canvas 主题。
    var soulCanvasTheme: SoulCanvasThemeSpec {
        get { self[SoulCanvasThemeEnvironmentKey.self] }
        set { self[SoulCanvasThemeEnvironmentKey.self] = newValue }
    }
}

public extension View {
    /// 将任意遵循 `SoulCanvasThemeProtocol` 的主题注入当前 SwiftUI 环境。
    func soulCanvasTheme(_ theme: any SoulCanvasThemeProtocol) -> some View {
        environment(\.soulCanvasTheme, theme.themeSpec)
    }
}

// MARK: - 氛围渐变背景与磨砂玻璃修饰符

/// 适用于 SwiftUI 页面与 WidgetKit 小组件的氛围渐变及径向微光背景。
public struct SoulCanvasAmbientBackground: View {
    public let spec: SoulCanvasThemeSpec
    public let glowRadius: CGFloat

    public init(theme: any SoulCanvasThemeProtocol, glowRadius: CGFloat = 220) {
        self.spec = theme.themeSpec
        self.glowRadius = glowRadius
    }

    public init(spec: SoulCanvasThemeSpec, glowRadius: CGFloat = 220) {
        self.spec = spec
        self.glowRadius = glowRadius
    }

    public init(preset: SoulCanvasPreset, glowRadius: CGFloat = 220) {
        self.init(spec: preset.spec, glowRadius: glowRadius)
    }

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [spec.swiftUIBaseColor, spec.swiftUIDeepColor],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            if let primaryGlow = spec.blobColors.first {
                RadialGradient(
                    colors: [primaryGlow.withAlpha(0.45).swiftUIColor, .clear],
                    center: .topTrailing,
                    startRadius: 8,
                    endRadius: glowRadius
                )
            }

            if spec.blobColors.count > 1 {
                RadialGradient(
                    colors: [spec.blobColors[1].withAlpha(0.24).swiftUIColor, .clear],
                    center: .bottomLeading,
                    startRadius: 12,
                    endRadius: glowRadius
                )
            }
        }
    }
}

/// SwiftUI 磨砂玻璃卡片视图修饰符（叠加系统材质、玻璃着色层与连续圆角微光描边）。
public struct SoulCanvasGlassModifier: ViewModifier {
    public let spec: SoulCanvasThemeSpec
    public let cornerRadius: CGFloat
    public let borderOpacity: Double

    public init(theme: any SoulCanvasThemeProtocol, cornerRadius: CGFloat = 22, borderOpacity: Double = 0.22) {
        self.spec = theme.themeSpec
        self.cornerRadius = cornerRadius
        self.borderOpacity = borderOpacity
    }

    public init(spec: SoulCanvasThemeSpec, cornerRadius: CGFloat = 22, borderOpacity: Double = 0.22) {
        self.spec = spec
        self.cornerRadius = cornerRadius
        self.borderOpacity = borderOpacity
    }

    public func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(spec.swiftUIGlassTint)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(spec.glassBorder.withAlpha(borderOpacity).swiftUIColor, lineWidth: 1)
                    }
            }
    }
}

public extension View {
    func soulCanvasGlass(
        theme: any SoulCanvasThemeProtocol,
        cornerRadius: CGFloat = 22,
        borderOpacity: Double = 0.22
    ) -> some View {
        modifier(SoulCanvasGlassModifier(theme: theme, cornerRadius: cornerRadius, borderOpacity: borderOpacity))
    }

    func soulCanvasGlass(
        spec: SoulCanvasThemeSpec,
        cornerRadius: CGFloat = 22,
        borderOpacity: Double = 0.22
    ) -> some View {
        modifier(SoulCanvasGlassModifier(spec: spec, cornerRadius: cornerRadius, borderOpacity: borderOpacity))
    }

    func soulCanvasGlass(
        preset: SoulCanvasPreset,
        cornerRadius: CGFloat = 22,
        borderOpacity: Double = 0.22
    ) -> some View {
        modifier(SoulCanvasGlassModifier(spec: preset.spec, cornerRadius: cornerRadius, borderOpacity: borderOpacity))
    }
}
