//
//  MSHSettingsViewController.swift
//  MahjongSessionHub
//
//  08 Settings — theme, data, export, about, version.
//

import UIKit
import CoreData

final class MSHSettingsViewController: MSHBaseViewController {

    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let service = MSHDataService.shared

    private enum MSHSettingKey {
        static let accentJade = "msh.accentJade"
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        navigationController?.navigationBar.prefersLargeTitles = false
        mshBuildLayout()
    }

    private func mshBuildLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        stack.axis = .vertical
        stack.spacing = 22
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

        // Theme
        stack.addArrangedSubview(MSHSectionHeader(title: "Theme"))
        let themeToggle = mshToggleRow(title: "Jade accent highlights",
                                       isOn: UserDefaults.standard.bool(forKey: MSHSettingKey.accentJade),
                                       action: #selector(mshToggleAccent(_:)))
        stack.addArrangedSubview(themeToggle)

        // Data
        stack.addArrangedSubview(MSHSectionHeader(title: "Data"))
        stack.addArrangedSubview(mshActionRow(title: "Reset Demo Data", tint: MSHTheme.jade,
                                              action: #selector(mshResetDemo)))
        stack.addArrangedSubview(mshActionRow(title: "Delete All Data", tint: MSHTheme.vermilion,
                                              action: #selector(mshDeleteAll)))

        // Export
        stack.addArrangedSubview(MSHSectionHeader(title: "Export"))
        stack.addArrangedSubview(mshActionRow(title: "Export Sessions (Text)", tint: MSHTheme.brassLight,
                                              action: #selector(mshExport)))

        // About
        stack.addArrangedSubview(MSHSectionHeader(title: "About"))
        stack.addArrangedSubview(mshAboutCard())
    }

    // MARK: - Row builders

    private func mshRowContainer() -> UIView {
        let v = UIView()
        v.mshApplyGlassCard(cornerRadius: 16, fillAlpha: 0.24)
        v.heightAnchor.constraint(equalToConstant: 56).isActive = true
        return v
    }

    private func mshToggleRow(title: String, isOn: Bool, action: Selector) -> UIView {
        let row = mshRowContainer()
        let label = UILabel()
        label.text = title
        label.font = MSHTheme.mediumFont(16)
        label.textColor = MSHTheme.textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false

        let toggle = UISwitch()
        toggle.isOn = isOn
        toggle.onTintColor = MSHTheme.jade
        toggle.addTarget(self, action: action, for: .valueChanged)
        toggle.translatesAutoresizingMaskIntoConstraints = false

        row.addSubview(label)
        row.addSubview(toggle)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
            label.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            toggle.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16),
            toggle.centerYAnchor.constraint(equalTo: row.centerYAnchor)
        ])
        return row
    }

    private func mshActionRow(title: String, tint: UIColor, action: Selector) -> UIView {
        let row = UIControl()
        row.mshApplyGlassCard(cornerRadius: 16, fillAlpha: 0.24)
        row.heightAnchor.constraint(equalToConstant: 56).isActive = true
        row.addTarget(self, action: action, for: .touchUpInside)

        let label = UILabel()
        label.text = title
        label.font = MSHTheme.titleFont(16)
        label.textColor = tint
        label.translatesAutoresizingMaskIntoConstraints = false

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = MSHTheme.textMuted
        chevron.translatesAutoresizingMaskIntoConstraints = false

        row.addSubview(label)
        row.addSubview(chevron)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
            label.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            chevron.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16),
            chevron.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            chevron.widthAnchor.constraint(equalToConstant: 12),
            chevron.heightAnchor.constraint(equalToConstant: 18)
        ])
        return row
    }

    private func mshAboutCard() -> UIView {
        let card = UIView()
        card.mshApplyGlassCard(fillAlpha: 0.26)

        let tile = MSHTileView(tile: MSHTile(honor: .green))
        tile.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = "Mahjong Session Hub"
        titleLabel.font = MSHTheme.titleFont(17)
        titleLabel.textColor = MSHTheme.textPrimary
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let bodyLabel = UILabel()
        bodyLabel.text = "Manage your whole mahjong gathering — sessions, rounds, players and stats. Fully offline."
        bodyLabel.font = MSHTheme.bodyFont(13)
        bodyLabel.textColor = MSHTheme.textSecondary
        bodyLabel.numberOfLines = 0
        bodyLabel.translatesAutoresizingMaskIntoConstraints = false

        let versionLabel = UILabel()
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        versionLabel.text = "Version \(version)"
        versionLabel.font = MSHTheme.monoFont(12, weight: .medium)
        versionLabel.textColor = MSHTheme.textMuted
        versionLabel.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(tile)
        card.addSubview(titleLabel)
        card.addSubview(bodyLabel)
        card.addSubview(versionLabel)

        NSLayoutConstraint.activate([
            tile.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            tile.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            tile.widthAnchor.constraint(equalToConstant: 36),
            tile.heightAnchor.constraint(equalToConstant: 48),

            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: tile.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            bodyLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            bodyLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            bodyLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            versionLabel.topAnchor.constraint(equalTo: bodyLabel.bottomAnchor, constant: 12),
            versionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            versionLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])
        return card
    }

    // MARK: - Actions

    @objc private func mshToggleAccent(_ sender: UISwitch) {
        UserDefaults.standard.set(sender.isOn, forKey: MSHSettingKey.accentJade)
    }

    @objc private func mshResetDemo() {
        let alert = UIAlertController(title: "Reset Demo Data",
                                      message: "This clears all data and reseeds demo sessions.",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { [weak self] _ in
            self?.mshWipeAllData()
            self?.service.mshSeedDemoDataIfNeeded()
            self?.mshToast("Demo data restored.")
        })
        present(alert, animated: true)
    }

    @objc private func mshDeleteAll() {
        let alert = UIAlertController(title: "Delete All Data",
                                      message: "This permanently removes all sessions, rounds and players. This cannot be undone.",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.mshWipeAllData()
            self?.mshToast("All data deleted.")
        })
        present(alert, animated: true)
    }

    private func mshWipeAllData() {
        service.mshAllRounds().forEach { MSHPersistence.shared.context.delete($0) }
        service.mshAllSessions().forEach { MSHPersistence.shared.context.delete($0) }
        service.mshAllPlayers().forEach { MSHPersistence.shared.context.delete($0) }
        MSHPersistence.shared.save()
    }

    @objc private func mshExport() {
        var lines: [String] = ["Mahjong Session Hub — Export", ""]
        for session in service.mshAllSessions() {
            lines.append("Session: \(session.title ?? "Untitled")")
            lines.append("  Location: \(session.location ?? "—")")
            let rounds = service.mshRounds(for: session)
            lines.append("  Rounds: \(rounds.count)")
            for r in rounds {
                lines.append("    · \(r.winner ?? "?")  +\(r.score)")
            }
            lines.append("")
        }
        let text = lines.joined(separator: "\n")
        let activity = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        activity.popoverPresentationController?.sourceView = view
        activity.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        present(activity, animated: true)
    }

    private func mshToast(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            alert.dismiss(animated: true)
        }
    }
}
