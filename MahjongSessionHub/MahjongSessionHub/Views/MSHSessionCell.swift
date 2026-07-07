//
//  MSHSessionCell.swift
//  MahjongSessionHub
//
//  Rich glass cell for the Session List — title, date, players, rounds, tile thumbnails.
//

import UIKit

final class MSHSessionCell: UITableViewCell {

    static let reuseID = "MSHSessionCell"

    private let card = UIView()
    private let titleLabel = UILabel()
    private let dateLabel = UILabel()
    private let metaLabel = UILabel()
    private let strip = MSHTileStripView()
    private let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        mshSetup()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func mshSetup() {
        card.mshApplyGlassCard()
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(card)

        titleLabel.font = MSHTheme.titleFont(18)
        titleLabel.textColor = MSHTheme.textPrimary
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        dateLabel.font = MSHTheme.mediumFont(12)
        dateLabel.textColor = MSHTheme.brassLight
        dateLabel.translatesAutoresizingMaskIntoConstraints = false

        metaLabel.font = MSHTheme.bodyFont(13)
        metaLabel.textColor = MSHTheme.textSecondary
        metaLabel.translatesAutoresizingMaskIntoConstraints = false

        strip.tileHeight = 40
        strip.tileSpacing = 4
        strip.translatesAutoresizingMaskIntoConstraints = false

        chevron.tintColor = MSHTheme.textMuted
        chevron.contentMode = .scaleAspectFit
        chevron.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(titleLabel)
        card.addSubview(dateLabel)
        card.addSubview(metaLabel)
        card.addSubview(strip)
        card.addSubview(chevron)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: MSHTheme.sidePadding),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -MSHTheme.sidePadding),

            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: chevron.leadingAnchor, constant: -8),

            dateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            dateLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),

            metaLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 6),
            metaLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            metaLabel.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -16),

            strip.topAnchor.constraint(equalTo: metaLabel.bottomAnchor, constant: 12),
            strip.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            strip.heightAnchor.constraint(equalToConstant: 40),
            strip.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),

            chevron.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            chevron.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            chevron.widthAnchor.constraint(equalToConstant: 12),
            chevron.heightAnchor.constraint(equalToConstant: 18)
        ])
    }

    func mshConfigure(with session: MSHSession, service: MSHDataService) {
        titleLabel.text = session.title ?? "Untitled Session"
        dateLabel.text = Self.dateFormatter.string(from: session.date ?? Date())
        let players = (session.players as? Set<MSHPlayer>)?.count ?? 0
        let rounds = service.mshRounds(for: session)
        metaLabel.text = "\(players) players  ·  \(rounds.count) rounds"

        // Thumbnail: winning tiles from the latest round, else a sample combo.
        if let latest = rounds.first, let tiles = latest.winningTiles, !tiles.isEmpty {
            strip.tiles = MSHTile.decode(tiles)
        } else {
            strip.tiles = MSHTile.randomWinningCombo()
        }
    }
}
