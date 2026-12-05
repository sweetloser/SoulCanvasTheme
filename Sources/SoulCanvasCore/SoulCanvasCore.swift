import Foundation

// MARK: - 原子色值 Token

/// 跨平台 RGBA 颜色 Token，由 24 位 RGB 十六进制值与透明度组成。
public struct SoulCanvasColorToken: Codable, Equatable, Hashable, Sendable {
    public let hex: UInt32
    public let alpha: Double

    public init(hex: UInt32, alpha: Double = 1.0) {
        self.hex = hex & 0xFFFFFF
        self.alpha = min(1.0, max(0.0, alpha))
    }

    public var red: Double { Double((hex >> 16) & 0xFF) / 255.0 }
    public var green: Double { Double((hex >> 8) & 0xFF) / 255.0 }
    public var blue: Double { Double(hex & 0xFF) / 255.0 }

    /// 返回修改透明度后的新颜色 Token。
    public func withAlpha(_ newAlpha: Double) -> SoulCanvasColorToken {
        SoulCanvasColorToken(hex: hex, alpha: newAlpha)
    }
}

// MARK: - 面向协议的 Token 契约

/// 渲染 Soul Canvas 氛围背景与磨砂玻璃表面所需的最小必要 Token 协议。
public protocol SoulCanvasSurfaceTokens: Sendable {
    /// 主背景左上角基底色。
    var baseColor: SoulCanvasColorToken { get }
    /// 主背景右下角压底深色。
    var deepColor: SoulCanvasColorToken { get }
    /// 覆盖在氛围光斑之上的半透明柔光统一层。
    var overlayColor: SoulCanvasColorToken { get }
    /// 叠加在系统磨砂玻璃材质上的微弱着色层。
    var glassTintColor: SoulCanvasColorToken { get }
    /// 漂浮有机径向光斑色组（建议提供 3 个：主光晕、柔高亮、深压底）。
    var blobColors: [SoulCanvasColorToken] { get }
    /// 主题选择器中展示的代表圆点色。
    var swatchColor: SoulCanvasColorToken { get }
}

/// 语义前景、边框与状态强调色 Token 协议。
/// 已通过协议扩展提供高可读性默认值，自定义主题仅需按需覆写。
public protocol SoulCanvasSemanticTokens: Sendable {
    /// 主标题与正文文字颜色。
    var primaryText: SoulCanvasColorToken { get }
    /// 次级说明与元信息文字颜色。
    var secondaryText: SoulCanvasColorToken { get }
    /// 占位符与页脚弱提示文字颜色。
    var mutedText: SoulCanvasColorToken { get }
    /// 磨砂玻璃卡片的描边微光色。
    var glassBorder: SoulCanvasColorToken { get }
    /// 正向状态、已开启或勾选强调色。
    var positiveAccent: SoulCanvasColorToken { get }
    /// 警示、逾期或删除操作强调色。
    var destructiveAccent: SoulCanvasColorToken { get }
    /// 次级辅助控件着色。
    var controlTint: SoulCanvasColorToken { get }
    /// 纯白按钮与选中胶囊上的深墨文字颜色。
    var darkInk: SoulCanvasColorToken { get }
}

public extension SoulCanvasSemanticTokens {
    var primaryText: SoulCanvasColorToken { SoulCanvasThemeSpec.defaultPrimaryText }
    var secondaryText: SoulCanvasColorToken { SoulCanvasThemeSpec.defaultSecondaryText }
    var mutedText: SoulCanvasColorToken { SoulCanvasThemeSpec.defaultMutedText }
    var glassBorder: SoulCanvasColorToken { SoulCanvasThemeSpec.defaultGlassBorder }
    var positiveAccent: SoulCanvasColorToken { SoulCanvasThemeSpec.defaultPositiveAccent }
    var destructiveAccent: SoulCanvasColorToken { SoulCanvasThemeSpec.defaultDestructiveAccent }
    var controlTint: SoulCanvasColorToken { SoulCanvasThemeSpec.defaultControlTint }
    var darkInk: SoulCanvasColorToken { SoulCanvasThemeSpec.defaultDarkInk }
}

/// Soul Canvas 主题核心协议。
/// 宿主 App 可让自己的 `enum` 或 `struct` 直接遵循此协议，即可无缝接入全部 UIKit / SwiftUI / WidgetKit 组件。
public protocol SoulCanvasThemeProtocol: SoulCanvasSurfaceTokens, SoulCanvasSemanticTokens, Sendable {
    /// 主题唯一标识（用于持久化与选中态匹配）。
    var id: String { get }
    /// 面向用户展示的主题名称。
    var displayTitle: String { get }
    /// 主题简短氛围描述（可选，默认空字符串）。
    var subtitle: String { get }
}

public extension SoulCanvasThemeProtocol {
    var subtitle: String { "" }

    /// 将任意遵循 `SoulCanvasThemeProtocol` 的主题转换为可编码、可判等的值类型快照。
    var themeSpec: SoulCanvasThemeSpec {
        SoulCanvasThemeSpec(theme: self)
    }
}

// MARK: - 持久化与提供者协议

/// 主题选中标识的持久化抽象协议，可按需替换为 App Group、iCloud、Keychain 或测试内存存储。
@MainActor
public protocol SoulCanvasThemeStorage: AnyObject {
    func loadSelectedThemeID() -> String?
    func saveSelectedThemeID(_ themeID: String)
}

/// 默认基于 `UserDefaults` 的主题持久化实现（支持标准存储或 App Group 共享套件）。
@MainActor
public final class UserDefaultsThemeStorage: SoulCanvasThemeStorage {
    private let userDefaults: UserDefaults
    private let storageKey: String

    public init(
        userDefaults: UserDefaults = .standard,
        storageKey: String = "com.soulcanvas.theme.selectedThemeID"
    ) {
        self.userDefaults = userDefaults
        self.storageKey = storageKey
    }

    public func loadSelectedThemeID() -> String? {
        userDefaults.string(forKey: storageKey)
    }

    public func saveSelectedThemeID(_ themeID: String) {
        userDefaults.set(themeID, forKey: storageKey)
    }
}

/// 宿主 App 管理与切换主题的提供者协议。
@MainActor
public protocol SoulCanvasThemeProviding: AnyObject {
    var availableThemes: [SoulCanvasThemeSpec] { get }
    var currentTheme: SoulCanvasThemeSpec { get }
    func registerTheme(_ theme: any SoulCanvasThemeProtocol)
    func select(themeID: String)
}

// MARK: - 主题值快照与内置预设

/// 遵循 `SoulCanvasThemeProtocol` 的具体值类型快照（支持 `Codable`、`Equatable`、`Hashable`）。
public struct SoulCanvasThemeSpec: SoulCanvasThemeProtocol, Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public let displayTitle: String
    public let subtitle: String

    public let baseColor: SoulCanvasColorToken
    public let deepColor: SoulCanvasColorToken
    public let overlayColor: SoulCanvasColorToken
    public let glassTintColor: SoulCanvasColorToken
    public let blobColors: [SoulCanvasColorToken]
    public let swatchColor: SoulCanvasColorToken

    public let primaryText: SoulCanvasColorToken
    public let secondaryText: SoulCanvasColorToken
    public let mutedText: SoulCanvasColorToken
    public let glassBorder: SoulCanvasColorToken
    public let positiveAccent: SoulCanvasColorToken
    public let destructiveAccent: SoulCanvasColorToken
    public let controlTint: SoulCanvasColorToken
    public let darkInk: SoulCanvasColorToken

    public init(
        id: String,
        displayTitle: String,
        subtitle: String = "",
        baseColor: SoulCanvasColorToken,
        deepColor: SoulCanvasColorToken,
        overlayColor: SoulCanvasColorToken,
        glassTintColor: SoulCanvasColorToken,
        blobColors: [SoulCanvasColorToken],
        swatchColor: SoulCanvasColorToken,
        primaryText: SoulCanvasColorToken = Self.defaultPrimaryText,
        secondaryText: SoulCanvasColorToken = Self.defaultSecondaryText,
        mutedText: SoulCanvasColorToken = Self.defaultMutedText,
        glassBorder: SoulCanvasColorToken = Self.defaultGlassBorder,
        positiveAccent: SoulCanvasColorToken = Self.defaultPositiveAccent,
        destructiveAccent: SoulCanvasColorToken = Self.defaultDestructiveAccent,
        controlTint: SoulCanvasColorToken = Self.defaultControlTint,
        darkInk: SoulCanvasColorToken = Self.defaultDarkInk
    ) {
        self.id = id
        self.displayTitle = displayTitle
        self.subtitle = subtitle
        self.baseColor = baseColor
        self.deepColor = deepColor
        self.overlayColor = overlayColor
        self.glassTintColor = glassTintColor
        self.blobColors = blobColors
        self.swatchColor = swatchColor
        self.primaryText = primaryText
        self.secondaryText = secondaryText
        self.mutedText = mutedText
        self.glassBorder = glassBorder
        self.positiveAccent = positiveAccent
        self.destructiveAccent = destructiveAccent
        self.controlTint = controlTint
        self.darkInk = darkInk
    }

    public init(theme: any SoulCanvasThemeProtocol) {
        self.init(
            id: theme.id,
            displayTitle: theme.displayTitle,
            subtitle: theme.subtitle,
            baseColor: theme.baseColor,
            deepColor: theme.deepColor,
            overlayColor: theme.overlayColor,
            glassTintColor: theme.glassTintColor,
            blobColors: theme.blobColors,
            swatchColor: theme.swatchColor,
            primaryText: theme.primaryText,
            secondaryText: theme.secondaryText,
            mutedText: theme.mutedText,
            glassBorder: theme.glassBorder,
            positiveAccent: theme.positiveAccent,
            destructiveAccent: theme.destructiveAccent,
            controlTint: theme.controlTint,
            darkInk: theme.darkInk
        )
    }

    public static let defaultPrimaryText = SoulCanvasColorToken(hex: 0xFFFFFF, alpha: 1.0)
    public static let defaultSecondaryText = SoulCanvasColorToken(hex: 0xFFFFFF, alpha: 0.72)
    public static let defaultMutedText = SoulCanvasColorToken(hex: 0xFFFFFF, alpha: 0.50)
    public static let defaultGlassBorder = SoulCanvasColorToken(hex: 0xFFFFFF, alpha: 0.22)
    public static let defaultPositiveAccent = SoulCanvasColorToken(hex: 0xCBD89E)
    public static let defaultDestructiveAccent = SoulCanvasColorToken(hex: 0xF5B5B6)
    public static let defaultControlTint = SoulCanvasColorToken(hex: 0xC5B9AA)
    public static let defaultDarkInk = SoulCanvasColorToken(hex: 0x262626)

    public static let oliveMoss = SoulCanvasThemeSpec(
        id: SoulCanvasPreset.oliveMoss.rawValue,
        displayTitle: "橄榄苔藓",
        subtitle: "松柏与晨雾的静谧绿意",
        baseColor: SoulCanvasColorToken(hex: 0x3A4524),
        deepColor: SoulCanvasColorToken(hex: 0x263117),
        overlayColor: SoulCanvasColorToken(hex: 0x4C5930, alpha: 0.42),
        glassTintColor: SoulCanvasColorToken(hex: 0xFFFFFF, alpha: 0.18),
        blobColors: [
            SoulCanvasColorToken(hex: 0x8BA259, alpha: 0.65),
            SoulCanvasColorToken(hex: 0xC9D89C, alpha: 0.42),
            SoulCanvasColorToken(hex: 0x263117, alpha: 0.75)
        ],
        swatchColor: SoulCanvasColorToken(hex: 0x8BA259)
    )

    public static let lavenderDusk = SoulCanvasThemeSpec(
        id: SoulCanvasPreset.lavenderDusk.rawValue,
        displayTitle: "薰衣草暮色",
        subtitle: "日落后温柔沉静的微光",
        baseColor: SoulCanvasColorToken(hex: 0x392B52),
        deepColor: SoulCanvasColorToken(hex: 0x291D3D),
        overlayColor: SoulCanvasColorToken(hex: 0x4A3968, alpha: 0.42),
        glassTintColor: SoulCanvasColorToken(hex: 0x4A3968, alpha: 0.28),
        blobColors: [
            SoulCanvasColorToken(hex: 0x8F72B8, alpha: 0.60),
            SoulCanvasColorToken(hex: 0xD2A6C7, alpha: 0.40),
            SoulCanvasColorToken(hex: 0x291D3D, alpha: 0.75)
        ],
        swatchColor: SoulCanvasColorToken(hex: 0x8F72B8)
    )

    public static let warmSand = SoulCanvasThemeSpec(
        id: SoulCanvasPreset.warmSand.rawValue,
        displayTitle: "暖沙晨光",
        subtitle: "柔和低饱和的温润大地色",
        baseColor: SoulCanvasColorToken(hex: 0x6F6151),
        deepColor: SoulCanvasColorToken(hex: 0x5A4C3E),
        overlayColor: SoulCanvasColorToken(hex: 0x7F7160, alpha: 0.40),
        glassTintColor: SoulCanvasColorToken(hex: 0x7F7160, alpha: 0.24),
        blobColors: [
            SoulCanvasColorToken(hex: 0xC8B7A2, alpha: 0.62),
            SoulCanvasColorToken(hex: 0xE2D3BE, alpha: 0.42),
            SoulCanvasColorToken(hex: 0x5A4C3E, alpha: 0.75)
        ],
        swatchColor: SoulCanvasColorToken(hex: 0xC8B7A2)
    )

    /// 全部内置预设主题列表。
    public static let builtInPresets: [SoulCanvasThemeSpec] = [
        .oliveMoss,
        .lavenderDusk,
        .warmSand
    ]
}

/// 内置三套氛围主题枚举，直接遵循 `SoulCanvasThemeProtocol`。
public enum SoulCanvasPreset: String, SoulCanvasThemeProtocol, Codable, CaseIterable, Sendable {
    case oliveMoss
    case lavenderDusk
    case warmSand

    public var spec: SoulCanvasThemeSpec {
        switch self {
        case .oliveMoss:
            return .oliveMoss
        case .lavenderDusk:
            return .lavenderDusk
        case .warmSand:
            return .warmSand
        }
    }

    public var id: String { rawValue }
    public var displayTitle: String { spec.displayTitle }
    public var subtitle: String { spec.subtitle }
    public var baseColor: SoulCanvasColorToken { spec.baseColor }
    public var deepColor: SoulCanvasColorToken { spec.deepColor }
    public var overlayColor: SoulCanvasColorToken { spec.overlayColor }
    public var glassTintColor: SoulCanvasColorToken { spec.glassTintColor }
    public var blobColors: [SoulCanvasColorToken] { spec.blobColors }
    public var swatchColor: SoulCanvasColorToken { spec.swatchColor }
}

// MARK: - 默认主题管理器

public extension Notification.Name {
    /// 当前主题切换完成后派发的广播通知，`object` 为最新的 `SoulCanvasThemeSpec`。
    static let soulCanvasThemeDidChange = Notification.Name("SoulCanvasTheme.themeDidChange")
}

/// 开箱即用的 `SoulCanvasThemeProviding` 默认实现，支持注入自定义 `SoulCanvasThemeStorage`。
@MainActor
public final class SoulCanvasThemeManager: SoulCanvasThemeProviding {
    public static let shared = SoulCanvasThemeManager()

    private let storage: any SoulCanvasThemeStorage

    public private(set) var availableThemes: [SoulCanvasThemeSpec]
    public private(set) var currentTheme: SoulCanvasThemeSpec

    public init(
        themes: [any SoulCanvasThemeProtocol] = SoulCanvasThemeSpec.builtInPresets,
        defaultTheme: any SoulCanvasThemeProtocol = SoulCanvasThemeSpec.oliveMoss,
        storage: any SoulCanvasThemeStorage
    ) {
        let specs = themes.map(\.themeSpec)
        let defaultSpec = defaultTheme.themeSpec
        self.availableThemes = specs.isEmpty ? [defaultSpec] : specs
        self.storage = storage

        if let savedID = storage.loadSelectedThemeID(),
           let matched = self.availableThemes.first(where: { $0.id == savedID }) {
            self.currentTheme = matched
        } else {
            self.currentTheme = defaultSpec
        }
    }

    public convenience init(
        themes: [any SoulCanvasThemeProtocol] = SoulCanvasThemeSpec.builtInPresets,
        defaultTheme: any SoulCanvasThemeProtocol = SoulCanvasThemeSpec.oliveMoss,
        userDefaults: UserDefaults = .standard,
        storageKey: String = "com.soulcanvas.theme.selectedThemeID"
    ) {
        self.init(
            themes: themes,
            defaultTheme: defaultTheme,
            storage: UserDefaultsThemeStorage(userDefaults: userDefaults, storageKey: storageKey)
        )
    }

    /// 注册或更新一个主题（同 `id` 会覆盖原有配置）。
    public func registerTheme(_ theme: any SoulCanvasThemeProtocol) {
        let spec = theme.themeSpec
        if let index = availableThemes.firstIndex(where: { $0.id == spec.id }) {
            availableThemes[index] = spec
        } else {
            availableThemes.append(spec)
        }
    }

    /// 切换到指定内置预设主题。
    public func select(preset: SoulCanvasPreset) {
        select(themeID: preset.rawValue)
    }

    /// 按主题 `id` 切换当前主题，并持久化与派发广播。
    public func select(themeID: String) {
        guard let matched = availableThemes.first(where: { $0.id == themeID }),
              matched != currentTheme else {
            return
        }
        currentTheme = matched
        storage.saveSelectedThemeID(matched.id)
        NotificationCenter.default.post(name: .soulCanvasThemeDidChange, object: matched)
    }

    /// 注册（若尚未注册）并立即切换到指定主题。
    public func select(theme: any SoulCanvasThemeProtocol) {
        registerTheme(theme)
        select(themeID: theme.id)
    }
}
