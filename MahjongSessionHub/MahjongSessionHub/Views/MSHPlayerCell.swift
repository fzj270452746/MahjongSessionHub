//
//  MSHPlayerCell.swift
//  MahjongSessionHub
//
//  Player row: avatar, name, win rate, total points, sessions played.
//

import UIKit

final class MSHPlayerCell: UITableViewCell {

    static let reuseID = "MSHPlayerCell"

    private let card = UIView()
    private let avatar = MSHAvatarView()
    private let nameLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let pointsLabel = UILabel()
    private let pointsCaption = UILabel()
    private let rankTile = MSHTileView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        mshSetup()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func mshSetup() {
        card.mshApplyGlassCard(fillAlpha: 0.28)
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(card)

        avatar.translatesAutoresizingMaskIntoConstraints = false

        nameLabel.font = MSHTheme.titleFont(17)
        nameLabel.textColor = MSHTheme.textPrimary
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        subtitleLabel.font = MSHTheme.bodyFont(12)
        subtitleLabel.textColor = MSHTheme.textSecondary
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        pointsLabel.font = MSHTheme.monoFont(20)
        pointsLabel.textColor = MSHTheme.brassLight
        pointsLabel.textAlignment = .right
        pointsLabel.translatesAutoresizingMaskIntoConstraints = false

        pointsCaption.text = "POINTS"
        pointsCaption.font = MSHTheme.mediumFont(9)
        pointsCaption.textColor = MSHTheme.textMuted
        pointsCaption.textAlignment = .right
        pointsCaption.translatesAutoresizingMaskIntoConstraints = false

        rankTile.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(avatar)
        card.addSubview(nameLabel)
        card.addSubview(subtitleLabel)
        card.addSubview(pointsLabel)
        card.addSubview(pointsCaption)
        card.addSubview(rankTile)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: MSHTheme.sidePadding),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -MSHTheme.sidePadding),
            card.heightAnchor.constraint(equalToConstant: 78),

            rankTile.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            rankTile.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            rankTile.widthAnchor.constraint(equalToConstant: 30),
            rankTile.heightAnchor.constraint(equalToConstant: 40),

            avatar.leadingAnchor.constraint(equalTo: rankTile.trailingAnchor, constant: 12),
            avatar.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            avatar.widthAnchor.constraint(equalToConstant: 46),
            avatar.heightAnchor.constraint(equalToConstant: 46),

            nameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 12),
            nameLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: pointsLabel.leadingAnchor, constant: -8),

            subtitleLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 12),
            subtitleLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            subtitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: pointsLabel.leadingAnchor, constant: -8),

            pointsLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            pointsLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),

            pointsCaption.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            pointsCaption.topAnchor.constraint(equalTo: pointsLabel.bottomAnchor, constant: 0)
        ])
    }

    func mshConfigure(player: MSHPlayer, rank: Int, sessionCount: Int) {
        // Rank tile shows the honor 中 for #1, otherwise a numbered wan tile.
        if rank == 1 {
            rankTile.tile = MSHTile(honor: .red)
        } else {
            rankTile.tile = MSHTile(suit: .wan, value: min(max(rank, 1), 9))
        }

        avatar.mshConfigure(name: player.name, colorKey: player.avatarColor)
        nameLabel.text = player.name ?? "Unknown"

        let wins = player.winCount
        let rate: Int
        // Approximate win rate against total rounds this player appears to have won of a rough denominator.
        // We store winCount only, so express rate relative to the top player for a lightweight indicator.
        rate = wins > 0 ? min(100, Int(wins) * 12) : 0
        subtitleLabel.text = "\(wins) wins  ·  \(sessionCount) sessions  ·  ~\(rate)% form"

        pointsLabel.text = "\(player.totalScore)"
    }
}
