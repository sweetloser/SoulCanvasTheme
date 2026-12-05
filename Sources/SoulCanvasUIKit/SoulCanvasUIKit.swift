import SoulCanvasCore
import UIKit

public extension SoulCanvasColorToken {
    var uiColor: UIColor {
        UIColor(hex: hex, alpha: CGFloat(alpha))
    }
}

public extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}

// MARK: - Protocol-Oriented UIKit Themeable Contract

/// Conforming UIKit views can respond uniformly to live theme switches without rebuilding view controllers.
@MainActor
public protocol SoulCanvasThemeable: AnyObject {
    func applyTheme(_ theme: any SoulCanvasThemeProtocol, animated: Bool)
}

public extension SoulCanvasThemeable {
    func applyTheme(_ theme: any SoulCanvasThemeProtocol) {
        applyTheme(theme, animated: true)
    }
}

public extension SoulCanvasThemeProtocol {
    var uiBaseColor: UIColor { baseColor.uiColor }
    var uiDeepColor: UIColor { deepColor.uiColor }
    var uiOverlayColor: UIColor { overlayColor.uiColor }
    var uiGlassTintColor: UIColor { glassTintColor.uiColor }
    var uiBlobColors: [UIColor] { blobColors.map(\.uiColor) }
    var uiSwatchColor: UIColor { swatchColor.uiColor }
    var uiPrimaryText: UIColor { primaryText.uiColor }
    var uiSecondaryText: UIColor { secondaryText.uiColor }
    var uiMutedText: UIColor { mutedText.uiColor }
    var uiGlassBorder: UIColor { glassBorder.uiColor }
    var uiPositiveAccent: UIColor { positiveAccent.uiColor }
    var uiDestructiveAccent: UIColor { destructiveAccent.uiColor }
    var uiControlTint: UIColor { controlTint.uiColor }
    var uiDarkInk: UIColor { darkInk.uiColor }
}

/// UIKit palette convenience enum backed by `SoulCanvasThemeProtocol` (supports built-in presets and custom conforming themes).
public enum SoulCanvasPalette: Equatable, Sendable {
    case oliveMoss
    case lavenderDusk
    case warmSand
    case custom(SoulCanvasThemeSpec)

    public init(preset: SoulCanvasPreset) {
        switch preset {
        case .oliveMoss:
            self = .oliveMoss
        case .lavenderDusk:
            self = .lavenderDusk
        case .warmSand:
            self = .warmSand
        }
    }

    public init(theme: any SoulCanvasThemeProtocol) {
        self.init(spec: theme.themeSpec)
    }

    public init(spec: SoulCanvasThemeSpec) {
        if let preset = SoulCanvasPreset(rawValue: spec.id), preset.spec == spec {
            self.init(preset: preset)
        } else {
            self = .custom(spec)
        }
    }

    public var spec: SoulCanvasThemeSpec {
        switch self {
        case .oliveMoss:
            return .oliveMoss
        case .lavenderDusk:
            return .lavenderDusk
        case .warmSand:
            return .warmSand
        case .custom(let customSpec):
            return customSpec
        }
    }

    public var baseColor: UIColor { spec.uiBaseColor }
    public var deepColor: UIColor { spec.uiDeepColor }
    public var overlayColor: UIColor { spec.uiOverlayColor }
    public var glassTintColor: UIColor { spec.uiGlassTintColor }
    public var blobColors: [UIColor] { spec.uiBlobColors }
    public var swatchColor: UIColor { spec.uiSwatchColor }

    public static let positiveSage = SoulCanvasThemeSpec.defaultPositiveAccent.uiColor
    public static let drainRose = SoulCanvasThemeSpec.defaultDestructiveAccent.uiColor
    public static let sandControl = SoulCanvasThemeSpec.defaultControlTint.uiColor
    public static let darkInk = SoulCanvasThemeSpec.defaultDarkInk.uiColor
}

// MARK: - Ambient Canvas Background

/// Animated organic ambient background with serene drifting radial light blobs.
@MainActor
public final class AmbientCanvasView: UIView, SoulCanvasThemeable {
    private let baseGradient = CAGradientLayer()
    private var blobLayers: [CAGradientLayer] = []
    private let overlayView = UIView()
    private var hasStartedAnimations = false

    public init(theme: any SoulCanvasThemeProtocol) {
        super.init(frame: .zero)
        isUserInteractionEnabled = false

        baseGradient.startPoint = CGPoint(x: 0.2, y: 0.0)
        baseGradient.endPoint = CGPoint(x: 0.8, y: 1.0)
        layer.addSublayer(baseGradient)

        for _ in 0..<3 {
            let blob = CAGradientLayer()
            blob.type = .radial
            blob.startPoint = CGPoint(x: 0.5, y: 0.5)
            blob.endPoint = CGPoint(x: 1.0, y: 1.0)
            layer.addSublayer(blob)
            blobLayers.append(blob)
        }

        overlayView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(overlayView)
        NSLayoutConstraint.activate([
            overlayView.topAnchor.constraint(equalTo: topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        applyTheme(theme, animated: false)
    }

    public convenience init(palette: SoulCanvasPalette) {
        self.init(theme: palette.spec)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func applyTheme(_ theme: any SoulCanvasThemeProtocol, animated: Bool = true) {
        let baseUI = theme.uiBaseColor
        let overlayUI = theme.uiOverlayColor
        let blobsUI = theme.uiBlobColors
        let tailUI = blobsUI.last ?? theme.uiDeepColor

        let applyColors = {
            self.backgroundColor = baseUI
            self.overlayView.backgroundColor = overlayUI
            self.baseGradient.colors = [baseUI.cgColor, tailUI.cgColor]
            for (index, blob) in self.blobLayers.enumerated() where index < blobsUI.count {
                let color = blobsUI[index]
                blob.colors = [
                    color.cgColor,
                    color.withAlphaComponent(0).cgColor
                ]
            }
        }

        if animated {
            CATransaction.begin()
            CATransaction.setAnimationDuration(0.35)
            UIView.animate(withDuration: 0.35, animations: applyColors)
            CATransaction.commit()
        } else {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            applyColors()
            CATransaction.commit()
        }
    }

    public func applyPalette(_ newPalette: SoulCanvasPalette, animated: Bool = true) {
        applyTheme(newPalette.spec, animated: animated)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        let w = bounds.width
        let h = bounds.height
        guard w > 0, h > 0 else { return }

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        baseGradient.frame = bounds

        let frames = [
            CGRect(x: -w * 0.25, y: -h * 0.12, width: w * 1.15, height: w * 1.15),
            CGRect(x: w * 0.22, y: h * 0.24, width: w * 1.05, height: w * 1.05),
            CGRect(x: -w * 0.15, y: h * 0.52, width: w * 1.25, height: w * 1.1)
        ]

        for (index, blob) in blobLayers.enumerated() where index < frames.count {
            blob.frame = frames[index]
        }
        CATransaction.commit()

        if !hasStartedAnimations {
            hasStartedAnimations = true
            startAmbientDrift()
        }
    }

    private func startAmbientDrift() {
        let offsets: [(CGPoint, CFTimeInterval)] = [
            (CGPoint(x: 28, y: 36), 9.5),
            (CGPoint(x: -32, y: 26), 11.5),
            (CGPoint(x: 24, y: -30), 13.0)
        ]

        for (index, blob) in blobLayers.enumerated() where index < offsets.count {
            let (delta, duration) = offsets[index]
            let animation = CABasicAnimation(keyPath: "transform")
            animation.fromValue = CATransform3DIdentity
            animation.toValue = CATransform3DTranslate(
                CATransform3DMakeScale(1.12, 1.12, 1),
                delta.x,
                delta.y,
                0
            )
            animation.duration = duration
            animation.autoreverses = true
            animation.repeatCount = .infinity
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            animation.isRemovedOnCompletion = false
            blob.add(animation, forKey: "ambientDrift")
        }
    }
}

// MARK: - Frosted Glass Container

/// Frosted glass container with continuous rounded corners and subtle luminous border.
@MainActor
public final class FrostedGlassView: UIView, SoulCanvasThemeable {
    private let blurView: UIVisualEffectView
    private let tintOverlay = UIView()
    private let borderAlpha: CGFloat
    public let contentView = UIView()

    public init(
        theme: any SoulCanvasThemeProtocol,
        cornerRadius: CGFloat = 24,
        borderAlpha: CGFloat = 0.22,
        blurStyle: UIBlurEffect.Style = .systemUltraThinMaterialDark
    ) {
        self.blurView = UIVisualEffectView(effect: UIBlurEffect(style: blurStyle))
        self.borderAlpha = borderAlpha
        super.init(frame: .zero)

        layer.cornerRadius = cornerRadius
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        clipsToBounds = true

        blurView.translatesAutoresizingMaskIntoConstraints = false
        tintOverlay.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false

        addSubview(blurView)
        addSubview(tintOverlay)
        addSubview(contentView)

        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),

            tintOverlay.topAnchor.constraint(equalTo: topAnchor),
            tintOverlay.leadingAnchor.constraint(equalTo: leadingAnchor),
            tintOverlay.trailingAnchor.constraint(equalTo: trailingAnchor),
            tintOverlay.bottomAnchor.constraint(equalTo: bottomAnchor),

            contentView.topAnchor.constraint(equalTo: topAnchor),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        applyTheme(theme, animated: false)
    }

    public convenience init(
        palette: SoulCanvasPalette,
        cornerRadius: CGFloat = 24,
        borderAlpha: CGFloat = 0.22,
        blurStyle: UIBlurEffect.Style = .systemUltraThinMaterialDark
    ) {
        self.init(theme: palette.spec, cornerRadius: cornerRadius, borderAlpha: borderAlpha, blurStyle: blurStyle)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func applyTheme(_ theme: any SoulCanvasThemeProtocol, animated: Bool = false) {
        let apply = {
            self.tintOverlay.backgroundColor = theme.uiGlassTintColor
            self.layer.borderColor = theme.glassBorder.withAlpha(Double(self.borderAlpha)).uiColor.cgColor
        }
        if animated {
            UIView.animate(withDuration: 0.25, animations: apply)
        } else {
            apply()
        }
    }

    public func applyPalette(_ palette: SoulCanvasPalette) {
        applyTheme(palette.spec, animated: false)
    }
}

// MARK: - Profile Pill & Controls

/// Frosted pill showing avatar initial + title.
@MainActor
public final class UserProfilePillView: UIView, SoulCanvasThemeable {
    private let glassView: FrostedGlassView
    private let avatarView = UIView()
    private let avatarLabel = UILabel()
    private let nameLabel = UILabel()

    public init(theme: any SoulCanvasThemeProtocol, avatarOnTrailing: Bool = false) {
        glassView = FrostedGlassView(theme: theme, cornerRadius: 20, borderAlpha: 0.24)
        super.init(frame: .zero)

        glassView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(glassView)
        NSLayoutConstraint.activate([
            glassView.topAnchor.constraint(equalTo: topAnchor),
            glassView.leadingAnchor.constraint(equalTo: leadingAnchor),
            glassView.trailingAnchor.constraint(equalTo: trailingAnchor),
            glassView.bottomAnchor.constraint(equalTo: bottomAnchor),
            heightAnchor.constraint(equalToConstant: 40)
        ])

        avatarView.translatesAutoresizingMaskIntoConstraints = false
        avatarView.backgroundColor = UIColor.white.withAlphaComponent(0.28)
        avatarView.layer.cornerRadius = 17
        avatarView.layer.borderWidth = 1
        avatarView.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor

        avatarLabel.translatesAutoresizingMaskIntoConstraints = false
        avatarLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        avatarLabel.textColor = theme.uiPrimaryText
        avatarLabel.textAlignment = .center
        avatarView.addSubview(avatarLabel)

        nameLabel.font = .systemFont(ofSize: 14, weight: .medium)
        nameLabel.textColor = theme.uiPrimaryText
        nameLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let stack = UIStackView(
            arrangedSubviews: avatarOnTrailing ? [nameLabel, avatarView] : [avatarView, nameLabel]
        )
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 10
        glassView.contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            avatarView.widthAnchor.constraint(equalToConstant: 34),
            avatarView.heightAnchor.constraint(equalToConstant: 34),
            avatarLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            avatarLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),

            stack.topAnchor.constraint(equalTo: glassView.contentView.topAnchor, constant: 3),
            stack.bottomAnchor.constraint(equalTo: glassView.contentView.bottomAnchor, constant: -3),
            stack.leadingAnchor.constraint(
                equalTo: glassView.contentView.leadingAnchor,
                constant: avatarOnTrailing ? 16 : 3
            ),
            stack.trailingAnchor.constraint(
                equalTo: glassView.contentView.trailingAnchor,
                constant: avatarOnTrailing ? -3 : -16
            )
        ])
    }

    public convenience init(palette: SoulCanvasPalette, avatarOnTrailing: Bool = false) {
        self.init(theme: palette.spec, avatarOnTrailing: avatarOnTrailing)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func update(displayName: String) {
        nameLabel.text = displayName
        let initial = displayName.trimmingCharacters(in: .whitespacesAndNewlines).first.map(String.init) ?? "S"
        avatarLabel.text = initial.uppercased()
    }

    public func applyTheme(_ theme: any SoulCanvasThemeProtocol, animated: Bool = false) {
        glassView.applyTheme(theme, animated: animated)
        avatarLabel.textColor = theme.uiPrimaryText
        nameLabel.textColor = theme.uiPrimaryText
    }

    public func applyPalette(_ palette: SoulCanvasPalette) {
        applyTheme(palette.spec, animated: false)
    }
}

/// Circular frosted icon button (default 40x40).
@MainActor
public final class GlassCircleButton: UIControl, SoulCanvasThemeable {
    private let glassView: FrostedGlassView
    private let iconView = UIImageView()

    public init(
        systemName: String,
        theme: any SoulCanvasThemeProtocol,
        diameter: CGFloat = 40,
        iconPointSize: CGFloat = 17
    ) {
        glassView = FrostedGlassView(theme: theme, cornerRadius: diameter / 2, borderAlpha: 0.24)
        super.init(frame: .zero)

        glassView.isUserInteractionEnabled = false
        glassView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(glassView)

        iconView.translatesAutoresizingMaskIntoConstraints = false
        let config = UIImage.SymbolConfiguration(pointSize: iconPointSize, weight: .medium)
        iconView.image = UIImage(systemName: systemName, withConfiguration: config)
        iconView.tintColor = theme.uiPrimaryText
        iconView.contentMode = .scaleAspectFit
        glassView.contentView.addSubview(iconView)

        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: diameter),
            heightAnchor.constraint(equalToConstant: diameter),
            glassView.topAnchor.constraint(equalTo: topAnchor),
            glassView.leadingAnchor.constraint(equalTo: leadingAnchor),
            glassView.trailingAnchor.constraint(equalTo: trailingAnchor),
            glassView.bottomAnchor.constraint(equalTo: bottomAnchor),
            iconView.centerXAnchor.constraint(equalTo: glassView.contentView.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: glassView.contentView.centerYAnchor)
        ])
    }

    public convenience init(
        systemName: String,
        palette: SoulCanvasPalette,
        diameter: CGFloat = 40,
        iconPointSize: CGFloat = 17
    ) {
        self.init(systemName: systemName, theme: palette.spec, diameter: diameter, iconPointSize: iconPointSize)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.15) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.94, y: 0.94) : .identity
                self.alpha = self.isHighlighted ? 0.8 : 1.0
            }
        }
    }

    public func applyTheme(_ theme: any SoulCanvasThemeProtocol, animated: Bool = false) {
        glassView.applyTheme(theme, animated: animated)
        iconView.tintColor = theme.uiPrimaryText
    }

    public func applyPalette(_ palette: SoulCanvasPalette) {
        applyTheme(palette.spec, animated: false)
    }
}

/// Crisp white floating circle action button.
@MainActor
public final class WhiteCircleActionButton: UIButton {
    public init(systemName: String, diameter: CGFloat = 46, iconPointSize: CGFloat = 18) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .white
        layer.cornerRadius = diameter / 2
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.18
        layer.shadowRadius = 12
        layer.shadowOffset = CGSize(width: 0, height: 6)

        let config = UIImage.SymbolConfiguration(pointSize: iconPointSize, weight: .medium)
        setImage(UIImage(systemName: systemName, withConfiguration: config), for: .normal)
        tintColor = SoulCanvasPalette.darkInk

        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: diameter),
            heightAnchor.constraint(equalToConstant: diameter)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.15) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.92, y: 0.92) : .identity
            }
        }
    }
}

/// Full-width crisp white rounded CTA button with trailing SF Symbol icon.
@MainActor
public final class WhiteCTAButton: UIControl {
    private let titleLabel = UILabel()
    private let arrowView = UIImageView()

    public var title: String = "" {
        didSet { titleLabel.text = title }
    }

    public init(title: String, systemIconName: String = "arrow.right") {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .white
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.16
        layer.shadowRadius = 14
        layer.shadowOffset = CGSize(width: 0, height: 6)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = SoulCanvasPalette.darkInk

        arrowView.translatesAutoresizingMaskIntoConstraints = false
        let config = UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)
        arrowView.image = UIImage(systemName: systemIconName, withConfiguration: config)
        arrowView.tintColor = SoulCanvasPalette.darkInk

        addSubview(titleLabel)
        addSubview(arrowView)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 56),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 22),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            arrowView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -22),
            arrowView.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: arrowView.leadingAnchor, constant: -12)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.15) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.98, y: 0.98) : .identity
                self.alpha = self.isHighlighted ? 0.9 : 1.0
            }
        }
    }

    public override var isEnabled: Bool {
        didSet {
            alpha = isEnabled ? 1.0 : 0.55
        }
    }
}

/// Custom frosted pill segmented toggle.
@MainActor
public final class GlassPillSegmentControl: UIView, SoulCanvasThemeable {
    private let glassView: FrostedGlassView
    private let stackView = UIStackView()
    private var buttons: [UIButton] = []

    public var selectedIndex: Int = 0 {
        didSet { updateSelection(animated: true) }
    }

    public var onSelectionChanged: ((Int) -> Void)?

    public init(titles: [String], theme: any SoulCanvasThemeProtocol) {
        glassView = FrostedGlassView(theme: theme, cornerRadius: 20, borderAlpha: 0.22)
        super.init(frame: .zero)

        glassView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(glassView)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.spacing = 4
        stackView.distribution = .fillProportionally
        glassView.contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            glassView.topAnchor.constraint(equalTo: topAnchor),
            glassView.leadingAnchor.constraint(equalTo: leadingAnchor),
            glassView.trailingAnchor.constraint(equalTo: trailingAnchor),
            glassView.bottomAnchor.constraint(equalTo: bottomAnchor),
            heightAnchor.constraint(equalToConstant: 40),

            stackView.topAnchor.constraint(equalTo: glassView.contentView.topAnchor, constant: 4),
            stackView.bottomAnchor.constraint(equalTo: glassView.contentView.bottomAnchor, constant: -4),
            stackView.leadingAnchor.constraint(equalTo: glassView.contentView.leadingAnchor, constant: 4),
            stackView.trailingAnchor.constraint(equalTo: glassView.contentView.trailingAnchor, constant: -4)
        ])

        setTitles(titles)
    }

    public convenience init(titles: [String], palette: SoulCanvasPalette) {
        self.init(titles: titles, theme: palette.spec)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func setTitles(_ titles: [String]) {
        if buttons.count != titles.count {
            buttons.forEach { $0.removeFromSuperview() }
            buttons = titles.enumerated().map { index, title in
                var config = UIButton.Configuration.plain()
                config.title = title
                config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
                config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                    var outgoing = incoming
                    outgoing.font = .systemFont(ofSize: 13, weight: .medium)
                    return outgoing
                }
                let button = UIButton(configuration: config)
                button.tag = index
                button.layer.cornerRadius = 16
                button.layer.cornerCurve = .continuous
                button.addTarget(self, action: #selector(segmentTapped(_:)), for: .touchUpInside)
                stackView.addArrangedSubview(button)
                return button
            }
        } else {
            for (index, title) in titles.enumerated() {
                buttons[index].configuration?.title = title
            }
        }
        updateSelection(animated: false)
    }

    public func applyTheme(_ theme: any SoulCanvasThemeProtocol, animated: Bool = false) {
        glassView.applyTheme(theme, animated: animated)
    }

    public func applyPalette(_ palette: SoulCanvasPalette) {
        applyTheme(palette.spec, animated: false)
    }

    private func updateSelection(animated: Bool) {
        let apply = {
            for (index, button) in self.buttons.enumerated() {
                let isSelected = index == self.selectedIndex
                button.backgroundColor = isSelected ? .white : .clear
                button.configuration?.baseForegroundColor = isSelected
                    ? SoulCanvasPalette.darkInk
                    : UIColor.white.withAlphaComponent(0.82)
            }
        }

        if animated {
            UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseOut], animations: apply)
        } else {
            apply()
        }
    }

    @objc
    private func segmentTapped(_ sender: UIButton) {
        guard sender.tag != selectedIndex else { return }
        selectedIndex = sender.tag
        onSelectionChanged?(selectedIndex)
    }
}

/// Drop-in visual swatch selector card for switching any `SoulCanvasThemeProtocol` themes inside a Settings screen.
@MainActor
public final class SoulCanvasThemePickerView: UIView, SoulCanvasThemeable {
    private let card: FrostedGlassView
    private let rowStack = UIStackView()
    private let themes: [SoulCanvasThemeSpec]
    private var selectedThemeID: String
    private let onSelect: (SoulCanvasThemeSpec) -> Void

    public init(
        themes: [any SoulCanvasThemeProtocol] = SoulCanvasThemeSpec.builtInPresets,
        selectedThemeID: String,
        theme: any SoulCanvasThemeProtocol,
        onSelect: @escaping (SoulCanvasThemeSpec) -> Void
    ) {
        self.themes = themes.map(\.themeSpec)
        self.selectedThemeID = selectedThemeID
        self.onSelect = onSelect
        self.card = FrostedGlassView(theme: theme, cornerRadius: 22)
        super.init(frame: .zero)

        card.translatesAutoresizingMaskIntoConstraints = false
        addSubview(card)

        rowStack.translatesAutoresizingMaskIntoConstraints = false
        rowStack.axis = .horizontal
        rowStack.spacing = 10
        rowStack.distribution = .fillEqually
        card.contentView.addSubview(rowStack)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: topAnchor),
            card.leadingAnchor.constraint(equalTo: leadingAnchor),
            card.trailingAnchor.constraint(equalTo: trailingAnchor),
            card.bottomAnchor.constraint(equalTo: bottomAnchor),

            rowStack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 14),
            rowStack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 14),
            rowStack.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -14),
            rowStack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -14)
        ])

        renderOptions()
    }

    public convenience init(
        themes: [SoulCanvasThemeSpec] = SoulCanvasThemeSpec.builtInPresets,
        selectedThemeID: String,
        palette: SoulCanvasPalette,
        onSelect: @escaping (SoulCanvasThemeSpec) -> Void
    ) {
        self.init(themes: themes, selectedThemeID: selectedThemeID, theme: palette.spec, onSelect: onSelect)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func applyTheme(_ theme: any SoulCanvasThemeProtocol, animated: Bool = false) {
        selectedThemeID = theme.id
        card.applyTheme(theme, animated: animated)
        renderOptions()
    }

    public func updateSelection(themeID: String, palette: SoulCanvasPalette) {
        selectedThemeID = themeID
        card.applyTheme(palette.spec, animated: false)
        renderOptions()
    }

    private func renderOptions() {
        rowStack.arrangedSubviews.forEach {
            rowStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        for theme in themes {
            let isSelected = theme.id == selectedThemeID
            let option = UIControl()
            option.backgroundColor = isSelected
                ? UIColor.white.withAlphaComponent(0.24)
                : UIColor.white.withAlphaComponent(0.08)
            option.layer.cornerRadius = 16
            option.layer.cornerCurve = .continuous
            option.layer.borderWidth = isSelected ? 1.5 : 1
            option.layer.borderColor = isSelected
                ? UIColor.white.withAlphaComponent(0.85).cgColor
                : UIColor.white.withAlphaComponent(0.16).cgColor

            let swatch = UIView()
            swatch.translatesAutoresizingMaskIntoConstraints = false
            swatch.backgroundColor = theme.uiSwatchColor
            swatch.layer.cornerRadius = 14
            swatch.layer.borderWidth = 2
            swatch.layer.borderColor = UIColor.white.withAlphaComponent(0.75).cgColor
            swatch.isUserInteractionEnabled = false

            let nameLabel = UILabel()
            nameLabel.translatesAutoresizingMaskIntoConstraints = false
            nameLabel.text = theme.displayTitle
            nameLabel.font = .systemFont(ofSize: 12.5, weight: isSelected ? .semibold : .medium)
            nameLabel.textColor = theme.uiPrimaryText
            nameLabel.textAlignment = .center
            nameLabel.isUserInteractionEnabled = false

            option.addSubview(swatch)
            option.addSubview(nameLabel)

            NSLayoutConstraint.activate([
                swatch.topAnchor.constraint(equalTo: option.topAnchor, constant: 12),
                swatch.centerXAnchor.constraint(equalTo: option.centerXAnchor),
                swatch.widthAnchor.constraint(equalToConstant: 28),
                swatch.heightAnchor.constraint(equalToConstant: 28),

                nameLabel.topAnchor.constraint(equalTo: swatch.bottomAnchor, constant: 8),
                nameLabel.leadingAnchor.constraint(equalTo: option.leadingAnchor, constant: 4),
                nameLabel.trailingAnchor.constraint(equalTo: option.trailingAnchor, constant: -4),
                nameLabel.bottomAnchor.constraint(equalTo: option.bottomAnchor, constant: -12)
            ])

            option.addAction(
                UIAction { [weak self] _ in
                    self?.onSelect(theme)
                },
                for: .touchUpInside
            )

            rowStack.addArrangedSubview(option)
        }
    }
}

// MARK: - Staggered Motion & Hero Typography

/// Staggered spring entrance animation & hero typography helpers.
@MainActor
public enum SoulCanvasMotion {
    public static func prepareStaggered(_ views: [UIView]) {
        for view in views {
            view.alpha = 0
            view.transform = CGAffineTransform(translationX: 0, y: 14)
        }
    }

    public static func revealStaggered(_ views: [UIView]) {
        for (index, view) in views.enumerated() {
            UIView.animate(
                withDuration: 0.45,
                delay: 0.045 * Double(index),
                usingSpringWithDamping: 0.90,
                initialSpringVelocity: 0.15,
                options: [.allowUserInteraction, .curveEaseOut]
            ) {
                view.alpha = 1
                view.transform = .identity
            }
        }
    }

    public static func animateStaggered(_ views: [UIView]) {
        prepareStaggered(views)
        revealStaggered(views)
    }

    public static func heroAttributedText(_ text: String, fontSize: CGFloat = 36) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineHeightMultiple = 1.08
        return NSAttributedString(
            string: text,
            attributes: [
                .font: UIFont.systemFont(ofSize: fontSize, weight: .regular),
                .foregroundColor: UIColor.white,
                .kern: -1.0,
                .paragraphStyle: paragraph
            ]
        )
    }
}
