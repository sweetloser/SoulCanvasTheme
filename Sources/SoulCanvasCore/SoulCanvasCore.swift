import Foundation

// MARK: - Primitive Token

/// Platform-agnostic RGBA color token represented by 24-bit RGB hex and alpha.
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

    public func withAlpha(_ newAlpha: Double) -> SoulCanvasColorToken {
        SoulCanvasColorToken(hex: hex, alpha: newAlpha)
    }
}

// MARK: - Protocol-Oriented Token Contracts

/// Minimum backdrop & glass surface tokens required to render a Soul Canvas ambient theme.
public protocol SoulCanvasSurfaceTokens: Sendable {
    /// Primary top-leading background color.
    var baseColor: SoulCanvasColorToken { get }
    /// Secondary bottom-trailing background depth color.
    var deepColor: SoulCanvasColorToken { get }
    /// Translucent unifying veil rendered above ambient light blobs.
    var overlayColor: SoulCanvasColorToken { get }
    /// Subtle color tint layered over system blur material inside frosted glass cards.
    var glassTintColor: SoulCanvasColorToken { get }
    /// Organic radial glow blobs (recommended: 3 colors — primary glow, soft highlight, deep anchor).
    var blobColors: [SoulCanvasColorToken] { get }
    /// Representative solid swatch color used in theme pickers.
    var swatchColor: SoulCanvasColorToken { get }
}

/// Semantic foreground, border, and state accent tokens.
/// Default values are provided via protocol extension so custom themes only override what they need.
public protocol SoulCanvasSemanticTokens: Sendable {
    var primaryText: SoulCanvasColorToken { get }
    var secondaryText: SoulCanvasColorToken { get }
    var mutedText: SoulCanvasColorToken { get }
    var glassBorder: SoulCanvasColorToken { get }
    var positiveAccent: SoulCanvasColorToken { get }
    var destructiveAccent: SoulCanvasColorToken { get }
    var controlTint: SoulCanvasColorToken { get }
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

/// Core protocol representing any Soul Canvas theme.
/// Conform your own app-specific `enum` or `struct` directly to this protocol to plug into all UIKit/SwiftUI/WidgetKit components.
public protocol SoulCanvasThemeProtocol: SoulCanvasSurfaceTokens, SoulCanvasSemanticTokens, Sendable {
    var id: String { get }
    var displayTitle: String { get }
    var subtitle: String { get }
}

public extension SoulCanvasThemeProtocol {
    var subtitle: String { "" }

    /// Captures a concrete, `Codable` & `Equatable` value snapshot of any conforming theme.
    var themeSpec: SoulCanvasThemeSpec {
        SoulCanvasThemeSpec(theme: self)
    }
}

// MARK: - Storage & Provider Protocols

/// Persistence abstraction for storing and restoring the active theme identifier.
@MainActor
public protocol SoulCanvasThemeStorage: AnyObject {
    func loadSelectedThemeID() -> String?
    func saveSelectedThemeID(_ themeID: String)
}

/// Default `UserDefaults`-backed theme storage (supports standard or App Group suites).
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

/// Provider contract for managing and switching themes inside a host application.
@MainActor
public protocol SoulCanvasThemeProviding: AnyObject {
    var availableThemes: [SoulCanvasThemeSpec] { get }
    var currentTheme: SoulCanvasThemeSpec { get }
    func registerTheme(_ theme: any SoulCanvasThemeProtocol)
    func select(themeID: String)
}

// MARK: - Concrete Value Snapshot & Built-In Presets

/// Concrete `Codable`, `Equatable`, `Hashable` snapshot of a `SoulCanvasThemeProtocol`.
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

    public static let builtInPresets: [SoulCanvasThemeSpec] = [
        .oliveMoss,
        .lavenderDusk,
        .warmSand
    ]
}

/// Built-in preset identifiers directly conforming to `SoulCanvasThemeProtocol`.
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

// MARK: - Default Theme Manager

public extension Notification.Name {
    static let soulCanvasThemeDidChange = Notification.Name("SoulCanvasTheme.themeDidChange")
}

/// Turnkey `SoulCanvasThemeProviding` implementation with injectable `SoulCanvasThemeStorage`.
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

    public func registerTheme(_ theme: any SoulCanvasThemeProtocol) {
        let spec = theme.themeSpec
        if let index = availableThemes.firstIndex(where: { $0.id == spec.id }) {
            availableThemes[index] = spec
        } else {
            availableThemes.append(spec)
        }
    }

    public func select(preset: SoulCanvasPreset) {
        select(themeID: preset.rawValue)
    }

    public func select(themeID: String) {
        guard let matched = availableThemes.first(where: { $0.id == themeID }),
              matched != currentTheme else {
            return
        }
        currentTheme = matched
        storage.saveSelectedThemeID(matched.id)
        NotificationCenter.default.post(name: .soulCanvasThemeDidChange, object: matched)
    }

    public func select(theme: any SoulCanvasThemeProtocol) {
        registerTheme(theme)
        select(themeID: theme.id)
    }
}
