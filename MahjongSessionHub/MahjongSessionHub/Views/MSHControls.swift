//
//  MSHControls.swift
//  MahjongSessionHub
//
//  Shared styled controls: brass gradient button, section header, stat card, avatar.
//

import UIKit

// MARK: - Primary Button

final class MSHPrimaryButton: UIButton {

    private let gradient = CAGradientLayer()

    init(title: String) {
        super.init(frame: .zero)
        setTitle(title, for: .normal)
        mshSetup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        mshSetup()
    }

    private func mshSetup() {
        titleLabel?.font = MSHTheme.titleFont(17)
        setTitleColor(MSHTheme.backgroundDark, for: .normal)
        gradient.colors = [MSHTheme.brassLight.cgColor, MSHTheme.brass.cgColor]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.cornerRadius = MSHTheme.cornerRadius
        layer.insertSublayer(gradient, at: 0)
        layer.cornerRadius = MSHTheme.cornerRadius
        layer.cornerCurve = .continuous
        layer.shadowColor = MSHTheme.brass.cgColor
        layer.shadowOpacity = 0.5
        layer.shadowRadius = 12
        layer.shadowOffset = CGSize(width: 0, height: 6)
        contentEdgeInsets = UIEdgeInsets(top: 14, left: 20, bottom: 14, right: 20)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradient.frame = bounds
    }

    override var isHighlighted: Bool {
        didSet {
            transform = isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
        }
    }
}

// MARK: - Section Header

final class MSHSectionHeader: UIView {

    private let titleLabel = UILabel()
    private let accent = UIView()

    init(title: String) {
        super.init(frame: .zero)
        accent.backgroundColor = MSHTheme.brass
        accent.layer.cornerRadius = 2
        addSubview(accent)

        titleLabel.text = title
        titleLabel.font = MSHTheme.titleFont(20)
        titleLabel.textColor = MSHTheme.textPrimary
        addSubview(titleLabel)

        accent.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            accent.leadingAnchor.constraint(equalTo: leadingAnchor),
            accent.centerYAnchor.constraint(equalTo: centerYAnchor),
            accent.widthAnchor.constraint(equalToConstant: 4),
            accent.heightAnchor.constraint(equalToConstant: 22),

            titleLabel.leadingAnchor.constraint(equalTo: accent.trailingAnchor, constant: 10),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor),
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

// MARK: - Stat Card

final class MSHStatCard: UIView {

    private let valueLabel = UILabel()
    private let titleLabel = UILabel()
    private let iconTile = MSHTileView()

    init(title: String, value: String, tile: MSHTile) {
        super.init(frame: .zero)
        mshApplyGlassCard()

        iconTile.tile = tile
        iconTile.translatesAutoresizingMaskIntoConstraints = false
        addSubview(iconTile)

        valueLabel.text = value
        valueLabel.font = MSHTheme.monoFont(26)
        valueLabel.textColor = MSHTheme.brassLight
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.6
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(valueLabel)

        titleLabel.text = title.uppercased()
        titleLabel.font = MSHTheme.mediumFont(11)
        titleLabel.textColor = MSHTheme.textSecondary
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            iconTile.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            iconTile.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            iconTile.widthAnchor.constraint(equalToConstant: 30),
            iconTile.heightAnchor.constraint(equalToConstant: 40),

            valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            valueLabel.topAnchor.constraint(equalTo: iconTile.bottomAnchor, constant: 8),

            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 2),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -12)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func mshUpdate(value: String) { valueLabel.text = value }
}

// MARK: - Player Avatar

final class MSHAvatarView: UIView {

    private let initialLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        mshSetup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        mshSetup()
    }

    private func mshSetup() {
        initialLabel.textColor = .white
        initialLabel.font = MSHTheme.titleFont(18)
        initialLabel.textAlignment = .center
        initialLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(initialLabel)
        NSLayoutConstraint.activate([
            initialLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            initialLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        layer.borderWidth = 2
        layer.borderColor = UIColor.white.withAlphaComponent(0.25).cgColor
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.width / 2
    }

    func mshConfigure(name: String?, colorKey: String?) {
        backgroundColor = UIColor.mshAvatarColor(for: colorKey ?? name)
        let trimmed = (name ?? "?").trimmingCharacters(in: .whitespaces)
        initialLabel.text = trimmed.isEmpty ? "?" : String(trimmed.prefix(1)).uppercased()
    }
}
