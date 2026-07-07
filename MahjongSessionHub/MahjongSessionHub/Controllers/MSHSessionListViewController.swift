//
//  MSHSessionListViewController.swift
//  MahjongSessionHub
//
//  02 Session List — all mahjong gatherings, each cell rich with tile thumbnails.
//

import UIKit

final class MSHSessionListViewController: MSHBaseViewController {

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let service = MSHDataService.shared
    private var sessions: [MSHSession] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Sessions"
        navigationController?.navigationBar.prefersLargeTitles = true

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add, target: self, action: #selector(mshAddSession))

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.showsVerticalScrollIndicator = false
        tableView.contentInset = UIEdgeInsets(top: 12, left: 0, bottom: 32, right: 0)
        tableView.register(MSHSessionCell.self, forCellReuseIdentifier: MSHSessionCell.reuseID)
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
        sessions = service.mshAllSessions()
        tableView.reloadData()
    }

    @objc private func mshAddSession() {
        let vc = MSHCreateSessionViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension MSHSessionListViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sessions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: MSHSessionCell.reuseID, for: indexPath) as! MSHSessionCell
        cell.mshConfigure(with: sessions[indexPath.row], service: service)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let vc = MSHSessionDetailViewController(session: sessions[indexPath.row])
        navigationController?.pushViewController(vc, animated: true)
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self else { done(false); return }
            self.service.mshDeleteSession(self.sessions[indexPath.row])
            self.mshReloadData()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
