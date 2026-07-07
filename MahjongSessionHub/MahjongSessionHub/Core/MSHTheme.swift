//
//  MSHTheme.swift
//  MahjongSessionHub
//
//  Central design system: dark mahjong-table palette, typography, spacing.
//

import UIKit

enum MSHTheme {

    // MARK: - Palette (Dark Table Theme)

    /// Deepest background — the felt shadow around the table.
    static let backgroundDark = UIColor(red: 0.043, green: 0.098, blue: 0.078, alpha: 1.0)   // #0B1914
    /// Primary felt green.
    static let tableGreen = UIColor(red: 0.086, green: 0.203, blue: 0.156, alpha: 1.0)       // #163428
    /// Lighter felt used for gradients / raised areas.
    static let tableGreenLight = UIColor(red: 0.129, green: 0.278, blue: 0.211, alpha: 1.0)  // #214736
    /// Glass card fill (used with low alpha).
    static let cardFill = UIColor(red: 0.180, green: 0.352, blue: 0.278, alpha: 1.0)         // #2D5A47

    /// Warm brass accent — used for highlights, ranks, primary buttons.
    static let brass = UIColor(red: 0.803, green: 0.647, blue: 0.372, alpha: 1.0)            // #CDA55F
    static let brassLight = UIColor(red: 0.921, green: 0.815, blue: 0.588, alpha: 1.0)       // #EBD096
    /// Jade accent — secondary highlight.
    static let jade = UIColor(red: 0.376, green: 0.788, blue: 0.588, alpha: 1.0)             // #60C996
    /// Classic mahjong red (used sparingly on tiles / winners).
    static let vermilion = UIColor(red: 0.807, green: 0.254, blue: 0.227, alpha: 1.0)        // #CE413A

    static let textPrimary = UIColor(white: 0.97, alpha: 1.0)
    static let textSecondary = UIColor(white: 0.72, alpha: 1.0)
    static let textMuted = UIColor(white: 0.52, alpha: 1.0)

    /// Tile ceramic body colors.
    static let tileFace = UIColor(red: 0.976, green: 0.968, blue: 0.945, alpha: 1.0)         // #F9F7F1
    static let tileFaceShadow = UIColor(red: 0.878, green: 0.862, blue: 0.815, alpha: 1.0)
    static let tileSide = UIColor(red: 0.686, green: 0.741, blue: 0.635, alpha: 1.0)         // jade-ivory side
    static let tileSideDark = UIColor(red: 0.529, green: 0.596, blue: 0.494, alpha: 1.0)

    // MARK: - Typography

    static func displayFont(_ size: CGFloat) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .heavy)
    }
    static func titleFont(_ size: CGFloat) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .bold)
    }
    static func bodyFont(_ size: CGFloat) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .regular)
    }
    static func mediumFont(_ size: CGFloat) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .medium)
    }
    static func monoFont(_ size: CGFloat, weight: UIFont.Weight = .bold) -> UIFont {
        UIFont.monospacedDigitSystemFont(ofSize: size, weight: weight)
    }

    // MARK: - Metrics

    static let cornerRadius: CGFloat = 20
    static let cardCornerRadius: CGFloat = 22
    static let tileCornerRadius: CGFloat = 8
    static let spacing: CGFloat = 16
    static let sidePadding: CGFloat = 20

    // MARK: - Gradients

    /// Applies the table felt gradient to a view's layer (inserted at index 0).
    static func applyTableBackground(to view: UIView) {
        view.backgroundColor = backgroundDark
        let gradient = CAGradientLayer()
        gradient.colors = [
            tableGreenLight.cgColor,
            tableGreen.cgColor,
            backgroundDark.cgColor
        ]
        gradient.locations = [0.0, 0.55, 1.0]
        gradient.startPoint = CGPoint(x: 0.1, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.9, y: 1.0)
        gradient.frame = view.bounds
        gradient.name = "mshTableGradient"
        view.layer.insertSublayer(gradient, at: 0)
    }
}

extension UIView {

    /// Styles a view as a frosted glass card.
    func mshApplyGlassCard(cornerRadius: CGFloat = MSHTheme.cardCornerRadius,
                           fillAlpha: CGFloat = 0.32) {
        backgroundColor = MSHTheme.cardFill.withAlphaComponent(fillAlpha)
        layer.cornerRadius = cornerRadius
        layer.cornerCurve = .continuous
        layer.borderWidth = 1.0
        layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.35
        layer.shadowRadius = 14
        layer.shadowOffset = CGSize(width: 0, height: 8)
    }

    /// Adds a subtle top highlight line to sell the glass look.
    func mshAddGlassHighlight() {
        let highlight = CAGradientLayer()
        highlight.colors = [
            UIColor.white.withAlphaComponent(0.18).cgColor,
            UIColor.white.withAlphaComponent(0.0).cgColor
        ]
        highlight.locations = [0.0, 1.0]
        highlight.name = "mshGlassHighlight"
        layer.addSublayer(highlight)
    }

    /// Quick press-scale bounce for cards / buttons.
    func mshBounce(scale: CGFloat = 0.96, completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.09, animations: {
            self.transform = CGAffineTransform(scaleX: scale, y: scale)
        }, completion: { _ in
            UIView.animate(withDuration: 0.12, animations: {
                self.transform = .identity
            }, completion: { _ in completion?() })
        })
    }
}

extension UIColor {

    /// Deterministic vivid color from a stored palette key (used for player avatars).
    static func mshAvatarColor(for key: String?) -> UIColor {
        let palette: [UIColor] = [
            UIColor(red: 0.90, green: 0.42, blue: 0.38, alpha: 1),
            UIColor(red: 0.36, green: 0.72, blue: 0.90, alpha: 1),
            UIColor(red: 0.98, green: 0.72, blue: 0.31, alpha: 1),
            UIColor(red: 0.51, green: 0.78, blue: 0.52, alpha: 1),
            UIColor(red: 0.68, green: 0.55, blue: 0.90, alpha: 1),
            UIColor(red: 0.95, green: 0.55, blue: 0.66, alpha: 1),
            UIColor(red: 0.40, green: 0.80, blue: 0.74, alpha: 1),
            UIColor(red: 0.83, green: 0.65, blue: 0.37, alpha: 1)
        ]
        guard let key = key, !key.isEmpty else { return palette[0] }
        let hash = abs(key.hashValue)
        return palette[hash % palette.count]
    }
}
