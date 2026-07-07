//
//  MSHSessionDetailViewController.swift
//  MahjongSessionHub
//
//  04 Session Detail — header info, round list, footer stats.
//

import UIKit

final class MSHSessionDetailViewController: MSHBaseViewController {

    private let session: MSHSession
    private let service = MSHDataService.shared
    private let tableView = UITableView(frame: .zero, style: .grouped)
    private var rounds: [MSHRound] = []

    init(session: MSHSession) {
        self.session = session
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = session.title ?? "Session"

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus.circle.fill"),
            style: .plain, target: self, action: #selector(mshRecordRound))

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.showsVerticalScrollIndicator = false
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 32, right: 0)
        tableView.register(MSHRoundCell.self, forCellReuseIdentifier: MSHRoundCell.reuseID)
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        mshReloadData()
    }

    private func mshReloadData() {
        rounds = service.mshRounds(for: session)
        tableView.reloadData()
    }

    @objc private func mshRecordRound() {
        let vc = MSHRecordRoundViewController(session: session)
        navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - Header

    private func mshBuildHeader() -> UIView {
        let container = UIView()
        let card = UIView()
        card.mshApplyGlassCard(fillAlpha: 0.4)
        card.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(card)

        let info = UILabel()
        info.numberOfLines = 0
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .short
        let players = (session.players as? Set<MSHPlayer>)?.compactMap { $0.name }.joined(separator: ", ") ?? ""
        let text = NSMutableAttributedString()
        text.append(NSAttributedString(string: "\(session.location ?? "—")\n",
            attributes: [.font: MSHTheme.titleFont(17), .foregroundColor: MSHTheme.textPrimary]))
        text.append(NSAttributedString(string: "\(df.string(from: session.date ?? Date()))\n",
            attributes: [.font: MSHTheme.bodyFont(13), .foregroundColor: MSHTheme.brassLight]))
        text.append(NSAttributedString(string: players.isEmpty ? "No players" : players,
            attributes: [.font: MSHTheme.bodyFont(13), .foregroundColor: MSHTheme.textSecondary]))
        info.attributedText = text
        info.translatesAutoresizingMaskIntoConstraints = false

        // Scroll-wrapped, interactive hand so it never overflows the card.
        // clipsToBounds must stay true so off-screen tiles clip + scroll rather than
        // spilling past the card edge. The 10pt top inset leaves room for the lift.
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.clipsToBounds = true
        scroll.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 0, right: 16)
        scroll.translatesAutoresizingMaskIntoConstraints = false

        let strip = MSHTileStripView()
        strip.tileHeight = 52
        strip.overlaps = true
        strip.isInteractive = true
        strip.tiles = MSHTile.sampleHand
        strip.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(strip)

        card.addSubview(info)
        card.addSubview(scroll)

        let notes = session.notes ?? ""
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            card.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: MSHTheme.sidePadding),
            card.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -MSHTheme.sidePadding),
            card.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8),

            info.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            info.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            info.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            scroll.topAnchor.constraint(equalTo: info.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            scroll.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            scroll.heightAnchor.constraint(equalToConstant: 64),
            scroll.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14),

            strip.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            strip.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            strip.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            strip.heightAnchor.constraint(equalToConstant: 52)
        ])
        _ = notes
        return container
    }

    private func mshBuildFooterStats() -> UIView {
        let container = UIView()
        let scores = rounds.map { Int($0.score) }
        let total = scores.reduce(0, +)
        let top = rounds.max { $0.score < $1.score }

        let card = UIView()
        card.mshApplyGlassCard(fillAlpha: 0.28)
        card.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(card)

        let row = UIStackView()
        row.axis = .horizontal
        row.distribution = .fillEqually
        row.translatesAutoresizingMaskIntoConstraints = false
        row.addArrangedSubview(mshFooterMetric(value: "\(rounds.count)", label: "Rounds"))
        row.addArrangedSubview(mshFooterMetric(value: "\(total)", label: "Total Points"))
        row.addArrangedSubview(mshFooterMetric(value: top?.winner ?? "—", label: "Top Winner"))
        card.addSubview(row)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            card.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: MSHTheme.sidePadding),
            card.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -MSHTheme.sidePadding),
            card.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12),

            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        return container
    }

    private func mshFooterMetric(value: String, label: String) -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .center
        let v = UILabel()
        v.text = value
        v.font = MSHTheme.monoFont(20)
        v.textColor = MSHTheme.brassLight
        v.adjustsFontSizeToFitWidth = true
        v.minimumScaleFactor = 0.6
        let l = UILabel()
        l.text = label.uppercased()
        l.font = MSHTheme.mediumFont(10)
        l.textColor = MSHTheme.textSecondary
        stack.addArrangedSubview(v)
        stack.addArrangedSubview(l)
        return stack
    }

    private func mshEmptyRoundsView() -> UIView {
        let container = UIView()
        let label = UILabel()
        label.text = "No rounds yet — tap + to record the first win."
        label.font = MSHTheme.bodyFont(14)
        label.textColor = MSHTheme.textMuted
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 24),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -24),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 32),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -32)
        ])
        return container
    }
}

extension MSHSessionDetailViewController: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int { 1 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rounds.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: MSHRoundCell.reuseID, for: indexPath) as! MSHRoundCell
        cell.mshConfigure(with: rounds[indexPath.row], index: rounds.count - indexPath.row)
        return cell
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        mshBuildHeader()
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        rounds.isEmpty ? mshEmptyRoundsView() : mshBuildFooterStats()
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
        180
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForFooterInSection section: Int) -> CGFloat {
        90
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self else { done(false); return }
            self.service.mshDeleteRound(self.rounds[indexPath.row])
            self.mshReloadData()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
