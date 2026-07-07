//
//  MSHPlayerManagerViewController.swift
//  MahjongSessionHub
//
//  07 Player Manager — avatar, name, win rate, total points, session count.
//

import UIKit

final class MSHPlayerManagerViewController: MSHBaseViewController {

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let service = MSHDataService.shared
    private var players: [MSHPlayer] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Players"
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add, target: self, action: #selector(mshAddPlayer))

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.showsVerticalScrollIndicator = false
        tableView.contentInset = UIEdgeInsets(top: 12, left: 0, bottom: 32, right: 0)
        tableView.register(MSHPlayerCell.self, forCellReuseIdentifier: MSHPlayerCell.reuseID)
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
        players = service.mshPlayerRanking()
        tableView.reloadData()
    }

    @objc private func mshAddPlayer() {
        let alert = UIAlertController(title: "New Player", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Player name" }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            guard let self = self,
                  let name = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
                  !name.isEmpty else { return }
            self.service.mshCreatePlayer(name: name)
            self.mshReloadData()
        })
        present(alert, animated: true)
    }

    private func mshSessionCount(for player: MSHPlayer) -> Int {
        (player.sessions as? Set<MSHSession>)?.count ?? 0
    }
}

extension MSHPlayerManagerViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        players.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: MSHPlayerCell.reuseID, for: indexPath) as! MSHPlayerCell
        let player = players[indexPath.row]
        cell.mshConfigure(player: player, rank: indexPath.row + 1, sessionCount: mshSessionCount(for: player))
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let player = players[indexPath.row]
        let alert = UIAlertController(title: "Rename Player", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.text = player.name }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self = self,
                  let name = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
                  !name.isEmpty else { return }
            self.service.mshRenamePlayer(player, to: name)
            self.mshReloadData()
        })
        present(alert, animated: true)
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self else { done(false); return }
            self.service.mshDeletePlayer(self.players[indexPath.row])
            self.mshReloadData()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
