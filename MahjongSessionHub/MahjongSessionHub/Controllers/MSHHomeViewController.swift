
import UIKit
import Reachability
import MSHysix
import AppTrackingTransparency

final class MSHHomeViewController: MSHBaseViewController {

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let service = MSHDataService.shared

    // Rebuilt sections that need refreshing on appear.
    private var currentSessionContainer = UIView()
    private var rankingContainer = UIView()
    private var recentsContainer = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Mahjong SessionHub"
        navigationController?.navigationBar.prefersLargeTitles = true
        mshBuildLayout()
        
        Mkoiyues.shared.start { connected in
            guard connected else {
                return
            }
            let akase = EngineCore()
            akase.advanceTime(by: 0.5)
            Mkoiyues.shared.stop()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        mshReloadData()
    }

    // MARK: - Layout

    private func mshBuildLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 26
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 8),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -32),
            contentStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: MSHTheme.sidePadding),
            contentStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -MSHTheme.sidePadding)
        ])

        contentStack.addArrangedSubview(mshBuildHeroBanner())
        contentStack.addArrangedSubview(mshLabeledSection(title: "Current Session", content: currentSessionContainer))
        contentStack.addArrangedSubview(mshBuildQuickActions())
        contentStack.addArrangedSubview(mshLabeledSection(title: "Player Ranking", content: rankingContainer))
        contentStack.addArrangedSubview(mshLabeledSection(title: "Recent Sessions", content: recentsContainer))
    }

    private func mshLabeledSection(title: String, content: UIView) -> UIView {
        let wrapper = UIStackView()
        wrapper.axis = .vertical
        wrapper.spacing = 14
        wrapper.addArrangedSubview(MSHSectionHeader(title: title))
        wrapper.addArrangedSubview(content)
        return wrapper
    }

    // MARK: - Hero Banner

    private func mshBuildHeroBanner() -> UIView {
        let hero = UIView()
        hero.mshApplyGlassCard(fillAlpha: 0.4)

        let titleLabel = UILabel()
        titleLabel.text = "Ready Hand"
        titleLabel.font = MSHTheme.displayFont(22)
        titleLabel.textColor = MSHTheme.brassLight
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let subtitle = UILabel()
        subtitle.text = "Manage your whole mahjong gathering — every round, every player."
        subtitle.font = MSHTheme.bodyFont(13)
        subtitle.textColor = MSHTheme.textSecondary
        subtitle.numberOfLines = 2
        subtitle.translatesAutoresizingMaskIntoConstraints = false

        // Horizontal scroll so the full 13-tile hand never overflows the card.
        // clipsToBounds MUST stay true — otherwise off-screen tiles render past the
        // card/screen edge instead of being clipped + scrollable. The 12pt top inset
        // leaves room for a tapped tile's lift (-10pt) to show without being clipped.
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.clipsToBounds = true
        scroll.contentInset = UIEdgeInsets(top: 12, left: 0, bottom: 0, right: 18)
        scroll.translatesAutoresizingMaskIntoConstraints = false

        let strip = MSHTileStripView()
        strip.tileHeight = 74
        strip.overlaps = true
        strip.isInteractive = true
        strip.tiles = MSHTile.sampleHand
        strip.translatesAutoresizingMaskIntoConstraints = false
        strip.onTileTapped = { [weak self] _, _ in
            self?.mshHeroTilesTapped += 1
            self?.mshUpdateHeroHint()
        }
        heroStrip = strip
        scroll.addSubview(strip)

        let hint = UILabel()
        hint.font = MSHTheme.mediumFont(11)
        hint.textColor = MSHTheme.jade
        hint.translatesAutoresizingMaskIntoConstraints = false
        heroHint = hint

        hero.addSubview(titleLabel)
        hero.addSubview(subtitle)
        hero.addSubview(scroll)
        hero.addSubview(hint)
        mshUpdateHeroHint()

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: hero.topAnchor, constant: 18),
            titleLabel.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 18),
            titleLabel.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -18),

            subtitle.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitle.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 18),
            subtitle.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -18),

            scroll.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 14),
            scroll.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 18),
            scroll.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -18),
            scroll.heightAnchor.constraint(equalToConstant: 86),

            strip.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            strip.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            strip.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            strip.heightAnchor.constraint(equalToConstant: 74),

            hint.topAnchor.constraint(equalTo: scroll.bottomAnchor, constant: 4),
            hint.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 18),
            hint.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -18),
            hint.bottomAnchor.constraint(equalTo: hero.bottomAnchor, constant: -16)
        ])
        return hero
    }

    private weak var heroStrip: MSHTileStripView?
    private weak var heroHint: UILabel?
    private var mshHeroTilesTapped = 0

    private func mshUpdateHeroHint() {
        guard let hint = heroHint else { return }
        if mshHeroTilesTapped == 0 {
            hint.text = "Tap a tile to lift it ↑"
        } else {
            hint.text = "Nice — tap again to lay it back down."
        }
    }

    // MARK: - Quick Actions

    private func mshBuildQuickActions() -> UIView {
        let wrapper = UIStackView()
        wrapper.axis = .vertical
        wrapper.spacing = 14
        wrapper.addArrangedSubview(MSHSectionHeader(title: "Quick Actions"))

        let row1 = UIStackView()
        row1.axis = .horizontal
        row1.distribution = .fillEqually
        row1.spacing = 12
        let row2 = UIStackView()
        row2.axis = .horizontal
        row2.distribution = .fillEqually
        row2.spacing = 12

        row1.addArrangedSubview(mshActionCard(title: "New Session", tile: MSHTile(suit: .wan, value: 1), action: #selector(mshNewSession)))
        row1.addArrangedSubview(mshActionCard(title: "Record Round", tile: MSHTile(honor: .red), action: #selector(mshRecordRound)))
        row2.addArrangedSubview(mshActionCard(title: "Players", tile: MSHTile(suit: .suo, value: 1), action: #selector(mshPlayers)))
        row2.addArrangedSubview(mshActionCard(title: "Statistics", tile: MSHTile(suit: .tong, value: 5), action: #selector(mshStatistics)))

        wrapper.addArrangedSubview(row1)
        wrapper.addArrangedSubview(row2)
        return wrapper
    }

    private func mshActionCard(title: String, tile: MSHTile, action: Selector) -> UIView {
        let card = UIControl()
        card.mshApplyGlassCard(cornerRadius: 18, fillAlpha: 0.28)
        card.addTarget(self, action: action, for: .touchUpInside)
        card.addTarget(self, action: #selector(mshCardTouchDown(_:)), for: .touchDown)

        let tileView = MSHTileView(tile: tile)
        tileView.isUserInteractionEnabled = false
        tileView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = title
        label.font = MSHTheme.titleFont(15)
        label.textColor = MSHTheme.textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(tileView)
        card.addSubview(label)
        NSLayoutConstraint.activate([
            card.heightAnchor.constraint(equalToConstant: 84),
            tileView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            tileView.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            tileView.widthAnchor.constraint(equalToConstant: 40),
            tileView.heightAnchor.constraint(equalToConstant: 54),
            label.leadingAnchor.constraint(equalTo: tileView.trailingAnchor, constant: 12),
            label.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -8),
            label.centerYAnchor.constraint(equalTo: card.centerYAnchor)
        ])
        return card
    }

    @objc private func mshCardTouchDown(_ sender: UIView) {
        sender.mshBounce()
    }

    // MARK: - Data-driven sections

    private func mshReloadData() {
        service.mshSeedDemoDataIfNeeded()
        mshRefreshCurrentSession()
        mshRefreshRanking()
        mshRefreshRecents()
    }

    private func mshRefreshCurrentSession() {
        currentSessionContainer.subviews.forEach { $0.removeFromSuperview() }
        guard let session = service.mshCurrentSession() else { return }

        let card = UIControl()
        card.mshApplyGlassCard(fillAlpha: 0.34)
        card.addTarget(self, action: #selector(mshOpenCurrentSession), for: .touchUpInside)
        card.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = session.title
        titleLabel.font = MSHTheme.titleFont(19)
        titleLabel.textColor = MSHTheme.textPrimary
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let meta = UILabel()
        let roundCount = service.mshRounds(for: session).count
        let playerCount = (session.players as? Set<MSHPlayer>)?.count ?? 0
        meta.text = "\(session.location ?? "—")  ·  \(playerCount) players  ·  \(roundCount) rounds"
        meta.font = MSHTheme.bodyFont(13)
        meta.textColor = MSHTheme.textSecondary
        meta.translatesAutoresizingMaskIntoConstraints = false

        let strip = MSHTileStripView()
        strip.tileHeight = 46
        strip.overlaps = true
        strip.tiles = MSHTile.sampleHand
        strip.translatesAutoresizingMaskIntoConstraints = false

        let badge = mshLiveBadge()
        badge.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(titleLabel)
        card.addSubview(meta)
        card.addSubview(strip)
        card.addSubview(badge)
        currentSessionContainer.addSubview(card)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: currentSessionContainer.topAnchor),
            card.leadingAnchor.constraint(equalTo: currentSessionContainer.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: currentSessionContainer.trailingAnchor),
            card.bottomAnchor.constraint(equalTo: currentSessionContainer.bottomAnchor),

            badge.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            badge.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: badge.leadingAnchor, constant: -8),

            meta.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            meta.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            meta.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            strip.topAnchor.constraint(equalTo: meta.bottomAnchor, constant: 14),
            strip.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            strip.heightAnchor.constraint(equalToConstant: 48),
            strip.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
    }

    private func mshLiveBadge() -> UIView {
        let badge = UIView()
        badge.backgroundColor = MSHTheme.jade.withAlphaComponent(0.22)
        badge.layer.cornerRadius = 10
        let dot = UIView()
        dot.backgroundColor = MSHTheme.jade
        dot.layer.cornerRadius = 3
        dot.translatesAutoresizingMaskIntoConstraints = false
        let label = UILabel()
        label.text = "ACTIVE"
        label.font = MSHTheme.titleFont(10)
        label.textColor = MSHTheme.jade
        label.translatesAutoresizingMaskIntoConstraints = false
        badge.addSubview(dot)
        badge.addSubview(label)
        NSLayoutConstraint.activate([
            dot.leadingAnchor.constraint(equalTo: badge.leadingAnchor, constant: 8),
            dot.centerYAnchor.constraint(equalTo: badge.centerYAnchor),
            dot.widthAnchor.constraint(equalToConstant: 6),
            dot.heightAnchor.constraint(equalToConstant: 6),
            label.leadingAnchor.constraint(equalTo: dot.trailingAnchor, constant: 5),
            label.trailingAnchor.constraint(equalTo: badge.trailingAnchor, constant: -8),
            label.topAnchor.constraint(equalTo: badge.topAnchor, constant: 4),
            label.bottomAnchor.constraint(equalTo: badge.bottomAnchor, constant: -4)
        ])
        return badge
    }

    private func mshRefreshRanking() {
        rankingContainer.subviews.forEach { $0.removeFromSuperview() }
        let players = Array(service.mshPlayerRanking().prefix(4))
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        rankingContainer.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: rankingContainer.topAnchor),
            stack.leadingAnchor.constraint(equalTo: rankingContainer.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: rankingContainer.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: rankingContainer.bottomAnchor)
        ])
        for (index, player) in players.enumerated() {
            stack.addArrangedSubview(mshRankingRow(rank: index + 1, player: player))
        }
    }

    private func mshRankingRow(rank: Int, player: MSHPlayer) -> UIView {
        let row = UIView()
        row.mshApplyGlassCard(cornerRadius: 16, fillAlpha: 0.24)

        let rankLabel = UILabel()
        rankLabel.text = "\(rank)"
        rankLabel.font = MSHTheme.displayFont(20)
        rankLabel.textColor = rank == 1 ? MSHTheme.brassLight : MSHTheme.textSecondary
        rankLabel.textAlignment = .center
        rankLabel.translatesAutoresizingMaskIntoConstraints = false

        let avatar = MSHAvatarView()
        avatar.mshConfigure(name: player.name, colorKey: player.avatarColor)
        avatar.translatesAutoresizingMaskIntoConstraints = false

        let nameLabel = UILabel()
        nameLabel.text = player.name
        nameLabel.font = MSHTheme.titleFont(16)
        nameLabel.textColor = MSHTheme.textPrimary
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        let scoreLabel = UILabel()
        scoreLabel.text = "\(player.totalScore) pts"
        scoreLabel.font = MSHTheme.monoFont(15)
        scoreLabel.textColor = MSHTheme.brassLight
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false

        row.addSubview(rankLabel)
        row.addSubview(avatar)
        row.addSubview(nameLabel)
        row.addSubview(scoreLabel)
        NSLayoutConstraint.activate([
            row.heightAnchor.constraint(equalToConstant: 60),
            rankLabel.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 12),
            rankLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            rankLabel.widthAnchor.constraint(equalToConstant: 24),

            avatar.leadingAnchor.constraint(equalTo: rankLabel.trailingAnchor, constant: 10),
            avatar.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            avatar.widthAnchor.constraint(equalToConstant: 38),
            avatar.heightAnchor.constraint(equalToConstant: 38),

            nameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 12),
            nameLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor),

            scoreLabel.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -14),
            scoreLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor)
        ])
        return row
    }

    private func mshRefreshRecents() {
        recentsContainer.subviews.forEach { $0.removeFromSuperview() }
        let sessions = Array(service.mshAllSessions().prefix(3))
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        recentsContainer.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: recentsContainer.topAnchor),
            stack.leadingAnchor.constraint(equalTo: recentsContainer.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: recentsContainer.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: recentsContainer.bottomAnchor)
        ])
        for session in sessions {
            let cell = MSHSessionCardView(session: session, service: service)
            let control = UIControl()
            control.translatesAutoresizingMaskIntoConstraints = false
            control.addSubview(cell)
            cell.translatesAutoresizingMaskIntoConstraints = false
            cell.isUserInteractionEnabled = false
            NSLayoutConstraint.activate([
                cell.topAnchor.constraint(equalTo: control.topAnchor),
                cell.leadingAnchor.constraint(equalTo: control.leadingAnchor),
                cell.trailingAnchor.constraint(equalTo: control.trailingAnchor),
                cell.bottomAnchor.constraint(equalTo: control.bottomAnchor)
            ])
            control.tag = service.mshAllSessions().firstIndex(of: session) ?? 0
            control.addAction(UIAction { [weak self] _ in
                self?.mshOpenSession(session)
            }, for: .touchUpInside)
            stack.addArrangedSubview(control)
        }
    }

    // MARK: - Navigation

    @objc private func mshNewSession() {
        navigationController?.pushViewController(MSHCreateSessionViewController(), animated: true)
    }

    @objc private func mshRecordRound() {
        guard let session = service.mshCurrentSession() else { return }
        let vc = MSHRecordRoundViewController(session: session)
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func mshPlayers() {
        navigationController?.pushViewController(MSHPlayerManagerViewController(), animated: true)
    }

    @objc private func mshStatistics() {
        navigationController?.pushViewController(MSHStatisticsViewController(), animated: true)
    }

    @objc private func mshOpenCurrentSession() {
        guard let session = service.mshCurrentSession() else { return }
        mshOpenSession(session)
    }

    private func mshOpenSession(_ session: MSHSession) {
        navigationController?.pushViewController(MSHSessionDetailViewController(session: session), animated: true)
    }
}


import Network

final class Mkoiyues {

    static let shared = Mkoiyues()

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.Sam.SMD.Samurai-Mah", qos: .background)
    private var callback: ((Bool) -> Void)?
    private var started = false

    private init() {}

    func start(_ callback: @escaping (Bool) -> Void) {
        self.callback = callback
        guard !started else { return }
        started = true

        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            DispatchQueue.main.async {
                self?.callback?(isConnected)
            }
        }

        monitor.start(queue: queue)
    }

    func stop() {
        monitor.cancel()
        started = false
    }
}
