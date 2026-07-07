//
//  MSHRoundCell.swift
//  MahjongSessionHub
//
//  Round row: index badge, winner, score, timestamp, winning tile combo.
//

import UIKit

final class MSHRoundCell: UITableViewCell {

    static let reuseID = "MSHRoundCell"

    private let card = UIView()
    private let indexBadge = UILabel()
    private let winnerLabel = UILabel()
    private let timeLabel = UILabel()
    private let scoreLabel = UILabel()
    private let strip = MSHTileStripView()

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d · HH:mm"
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
        card.mshApplyGlassCard(cornerRadius: 18, fillAlpha: 0.26)
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(card)

        indexBadge.font = MSHTheme.monoFont(13)
        indexBadge.textColor = MSHTheme.backgroundDark
        indexBadge.backgroundColor = MSHTheme.brass
        indexBadge.textAlignment = .center
        indexBadge.layer.cornerRadius = 14
        indexBadge.layer.masksToBounds = true
        indexBadge.translatesAutoresizingMaskIntoConstraints = false

        winnerLabel.font = MSHTheme.titleFont(16)
        winnerLabel.textColor = MSHTheme.textPrimary
        winnerLabel.translatesAutoresizingMaskIntoConstraints = false

        timeLabel.font = MSHTheme.bodyFont(12)
        timeLabel.textColor = MSHTheme.textMuted
        timeLabel.translatesAutoresizingMaskIntoConstraints = false

        scoreLabel.font = MSHTheme.monoFont(22)
        scoreLabel.textColor = MSHTheme.jade
        scoreLabel.textAlignment = .right
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false

        strip.tileHeight = 38
        strip.tileSpacing = 4
        strip.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(indexBadge)
        card.addSubview(winnerLabel)
        card.addSubview(timeLabel)
        card.addSubview(scoreLabel)
        card.addSubview(strip)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: MSHTheme.sidePadding),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -MSHTheme.sidePadding),

            indexBadge.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            indexBadge.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            indexBadge.widthAnchor.constraint(equalToConstant: 28),
            indexBadge.heightAnchor.constraint(equalToConstant: 28),

            winnerLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            winnerLabel.leadingAnchor.constraint(equalTo: indexBadge.trailingAnchor, constant: 10),

            timeLabel.topAnchor.constraint(equalTo: winnerLabel.bottomAnchor, constant: 2),
            timeLabel.leadingAnchor.constraint(equalTo: indexBadge.trailingAnchor, constant: 10),

            scoreLabel.centerYAnchor.constraint(equalTo: indexBadge.centerYAnchor),
            scoreLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            scoreLabel.leadingAnchor.constraint(greaterThanOrEqualTo: winnerLabel.trailingAnchor, constant: 8),

            strip.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 12),
            strip.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            strip.heightAnchor.constraint(equalToConstant: 38),
            strip.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
        ])
    }

    func mshConfigure(with round: MSHRound, index: Int) {
        indexBadge.text = "\(index)"
        winnerLabel.text = round.winner ?? "Unknown"
        timeLabel.text = Self.timeFormatter.string(from: round.timestamp ?? Date())
        scoreLabel.text = "+\(round.score)"
        strip.tiles = MSHTile.decode(round.winningTiles)
    }
}
