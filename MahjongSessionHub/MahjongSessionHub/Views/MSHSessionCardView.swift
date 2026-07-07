//
//  MSHSessionCardView.swift
//  MahjongSessionHub
//
//  Standalone glass card summarizing a session — reused on the Home dashboard.
//

import UIKit

final class MSHSessionCardView: UIView {

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f
    }()

    init(session: MSHSession, service: MSHDataService) {
        super.init(frame: .zero)
        mshApplyGlassCard(cornerRadius: 16, fillAlpha: 0.24)

        let titleLabel = UILabel()
        titleLabel.text = session.title ?? "Untitled"
        titleLabel.font = MSHTheme.titleFont(16)
        titleLabel.textColor = MSHTheme.textPrimary
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let dateLabel = UILabel()
        dateLabel.text = Self.dateFormatter.string(from: session.date ?? Date())
        dateLabel.font = MSHTheme.mediumFont(12)
        dateLabel.textColor = MSHTheme.brassLight
        dateLabel.translatesAutoresizingMaskIntoConstraints = false

        let rounds = service.mshRounds(for: session)
        let strip = MSHTileStripView()
        strip.tileHeight = 34
        strip.tileSpacing = 3
        if let latest = rounds.first, let tiles = latest.winningTiles, !tiles.isEmpty {
            strip.tiles = MSHTile.decode(tiles)
        } else {
            strip.tiles = MSHTile.randomWinningCombo()
        }
        strip.translatesAutoresizingMaskIntoConstraints = false

        addSubview(titleLabel)
        addSubview(dateLabel)
        addSubview(strip)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 74),

            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: strip.leadingAnchor, constant: -8),

            dateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            dateLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),

            strip.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            strip.centerYAnchor.constraint(equalTo: centerYAnchor),
            strip.heightAnchor.constraint(equalToConstant: 34)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
