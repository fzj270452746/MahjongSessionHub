//
//  MSHStatisticsViewController.swift
//  MahjongSessionHub
//
//  06 Statistics — dashboard of stat cards, player ranking, recent winners.
//

import UIKit

final class MSHStatisticsViewController: MSHBaseViewController {

    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let service = MSHDataService.shared

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Statistics"
        navigationController?.navigationBar.prefersLargeTitles = false
        mshBuildScaffold()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        mshReloadData()
    }

    private func mshBuildScaffold() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        stack.axis = .vertical
        stack.spacing = 24
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -40),
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: MSHTheme.sidePadding),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -MSHTheme.sidePadding)
        ])
    }

    private func mshReloadData() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let stats = service.mshComputeStats()

        // Row of primary metric cards.
        stack.addArrangedSubview(mshStatGrid(stats))
        // Player ranking.
        stack.addArrangedSubview(MSHSectionHeader(title: "Player Ranking"))
        stack.addArrangedSubview(mshRankingCard())
        // Recent winners.
        stack.addArrangedSubview(MSHSectionHeader(title: "Recent Winners"))
        stack.addArrangedSubview(mshRecentWinnersCard())
    }

    private func mshStatGrid(_ stats: MSHDataService.MSHStats) -> UIView {
        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = 12

        let cards: [(String, String, MSHTile)] = [
            ("Total Sessions", "\(stats.totalSessions)", MSHTile(suit: .wan, value: 1)),
            ("Total Rounds", "\(stats.totalRounds)", MSHTile(suit: .tong, value: 5)),
            ("Best Player", stats.bestPlayer, MSHTile(honor: .red)),
            ("Highest Score", "\(stats.highestScore)", MSHTile(suit: .suo, value: 9)),
            ("Average Score", "\(stats.averageScore)", MSHTile(honor: .green))
        ]

        var currentRow: UIStackView?
        for (idx, item) in cards.enumerated() {
            if idx % 2 == 0 {
                let row = UIStackView()
                row.axis = .horizontal
                row.distribution = .fillEqually
                row.spacing = 12
                grid.addArrangedSubview(row)
                currentRow = row
            }
            let card = MSHStatCard(title: item.0, value: item.1, tile: item.2)
            card.heightAnchor.constraint(equalToConstant: 116).isActive = true
            currentRow?.addArrangedSubview(card)
        }
        // Balance the last odd card.
        if cards.count % 2 != 0 {
            currentRow?.addArrangedSubview(UIView())
        }
        return grid
    }

    private func mshRankingCard() -> UIView {
        let card = UIView()
        card.mshApplyGlassCard(fillAlpha: 0.26)

        let inner = UIStackView()
        inner.axis = .vertical
        inner.spacing = 0
        inner.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(inner)
        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: card.topAnchor, constant: 8),
            inner.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -8),
            inner.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            inner.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14)
        ])

        let ranking = service.mshPlayerRanking()
        if ranking.isEmpty {
            inner.addArrangedSubview(mshMutedRow("No players yet."))
        } else {
            for (idx, player) in ranking.prefix(8).enumerated() {
                inner.addArrangedSubview(mshRankRow(rank: idx + 1, player: player))
                if idx < min(ranking.count, 8) - 1 {
                    inner.addArrangedSubview(mshDivider())
                }
            }
        }
        return card
    }

    private func mshRankRow(rank: Int, player: MSHPlayer) -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        row.heightAnchor.constraint(equalToConstant: 52).isActive = true

        let rankLabel = UILabel()
        rankLabel.text = "\(rank)"
        rankLabel.font = MSHTheme.monoFont(16)
        rankLabel.textColor = rank <= 3 ? MSHTheme.brassLight : MSHTheme.textMuted
        rankLabel.widthAnchor.constraint(equalToConstant: 22).isActive = true

        let avatar = MSHAvatarView()
        avatar.translatesAutoresizingMaskIntoConstraints = false
        avatar.widthAnchor.constraint(equalToConstant: 34).isActive = true
        avatar.heightAnchor.constraint(equalToConstant: 34).isActive = true
        avatar.mshConfigure(name: player.name, colorKey: player.avatarColor)

        let name = UILabel()
        name.text = player.name
        name.font = MSHTheme.mediumFont(15)
        name.textColor = MSHTheme.textPrimary

        let score = UILabel()
        score.text = "\(player.totalScore) pts"
        score.font = MSHTheme.monoFont(15)
        score.textColor = MSHTheme.jade

        row.addArrangedSubview(rankLabel)
        row.addArrangedSubview(avatar)
        row.addArrangedSubview(name)
        row.addArrangedSubview(UIView())
        row.addArrangedSubview(score)
        return row
    }

    private func mshRecentWinnersCard() -> UIView {
        let card = UIView()
        card.mshApplyGlassCard(fillAlpha: 0.26)
        let inner = UIStackView()
        inner.axis = .vertical
        inner.spacing = 10
        inner.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(inner)
        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            inner.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14),
            inner.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            inner.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14)
        ])

        let recent = service.mshAllRounds().prefix(5)
        if recent.isEmpty {
            inner.addArrangedSubview(mshMutedRow("No rounds recorded yet."))
        } else {
            for round in recent {
                inner.addArrangedSubview(mshWinnerRow(round))
            }
        }
        return card
    }

    private func mshWinnerRow(_ round: MSHRound) -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 10

        let strip = MSHTileStripView()
        strip.tileHeight = 34
        strip.tileSpacing = 3
        strip.tiles = MSHTile.decode(round.winningTiles)
        strip.setContentHuggingPriority(.required, for: .horizontal)

        let name = UILabel()
        name.text = round.winner
        name.font = MSHTheme.mediumFont(14)
        name.textColor = MSHTheme.textPrimary

        let score = UILabel()
        score.text = "+\(round.score)"
        score.font = MSHTheme.monoFont(15)
        score.textColor = MSHTheme.brassLight

        row.addArrangedSubview(strip)
        row.addArrangedSubview(name)
        row.addArrangedSubview(UIView())
        row.addArrangedSubview(score)
        return row
    }

    // MARK: - Small helpers

    private func mshDivider() -> UIView {
        let d = UIView()
        d.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        d.heightAnchor.constraint(equalToConstant: 1).isActive = true
        return d
    }

    private func mshMutedRow(_ text: String) -> UIView {
        let label = UILabel()
        label.text = text
        label.font = MSHTheme.bodyFont(14)
        label.textColor = MSHTheme.textMuted
        label.textAlignment = .center
        label.heightAnchor.constraint(equalToConstant: 44).isActive = true
        return label
    }
}
