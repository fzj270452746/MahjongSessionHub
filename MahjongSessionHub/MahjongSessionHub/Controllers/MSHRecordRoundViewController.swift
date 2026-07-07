//
//  MSHRecordRoundViewController.swift
//  MahjongSessionHub
//
//  05 Record Round — the app's most important screen.
//  Segments: winner selection, score input, and a large mahjong tile selector.
//

import UIKit
import CoreData

final class MSHRecordRoundViewController: MSHBaseViewController {

    private let session: MSHSession
    private let service = MSHDataService.shared

    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    private var players: [MSHPlayer] = []
    private var selectedWinner: MSHPlayer?
    private let winnerRow = UIStackView()

    private let scoreField = MSHTextField(placeholder: "Score, e.g. 24")

    // Tile selector state.
    private var selectedTiles: [MSHTile] = []
    private let selectedStrip = MSHTileStripView()
    private let selectedPlaceholder = UILabel()
    private var suit: MSHTileSuit = .wan
    private let pickerGrid = UIStackView()
    private let suitSegment = UISegmentedControl(items: ["萬", "筒", "索", "字"])

    init(session: MSHSession) {
        self.session = session
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Record Round"
        players = (session.players as? Set<MSHPlayer>)?.sorted { ($0.name ?? "") < ($1.name ?? "") } ?? []
        if players.isEmpty { players = service.mshAllPlayers() }
        selectedWinner = players.first
        mshBuildLayout()
        mshRebuildTileGrid()
    }

    // MARK: - Layout

    private func mshBuildLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.keyboardDismissMode = .interactive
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

        stack.addArrangedSubview(mshSectionLabel("① Winner"))
        stack.addArrangedSubview(mshBuildWinnerRow())
        stack.addArrangedSubview(mshSectionLabel("② Score"))
        stack.addArrangedSubview(scoreField)
        stack.addArrangedSubview(mshSectionLabel("③ Winning Tiles"))
        stack.addArrangedSubview(mshBuildSelectedPreview())
        stack.addArrangedSubview(mshBuildSuitPicker())
        stack.addArrangedSubview(mshBuildTileGridCard())

        let saveButton = MSHPrimaryButton(title: "Save Round")
        saveButton.addTarget(self, action: #selector(mshSaveRound), for: .touchUpInside)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.heightAnchor.constraint(equalToConstant: 54).isActive = true
        stack.addArrangedSubview(saveButton)
        stack.setCustomSpacing(30, after: saveButton)
    }

    private func mshSectionLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = MSHTheme.titleFont(18)
        label.textColor = MSHTheme.brassLight
        return label
    }

    // MARK: - Winner selection

    private func mshBuildWinnerRow() -> UIView {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false

        winnerRow.axis = .horizontal
        winnerRow.spacing = 10
        winnerRow.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(winnerRow)

        NSLayoutConstraint.activate([
            winnerRow.topAnchor.constraint(equalTo: scroll.topAnchor),
            winnerRow.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            winnerRow.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            winnerRow.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            winnerRow.heightAnchor.constraint(equalTo: scroll.heightAnchor),
            scroll.heightAnchor.constraint(equalToConstant: 76)
        ])
        mshRebuildWinnerChips()
        return scroll
    }

    private func mshRebuildWinnerChips() {
        winnerRow.arrangedSubviews.forEach { $0.removeFromSuperview() }
        if players.isEmpty {
            let hint = UILabel()
            hint.text = "No players in this session."
            hint.font = MSHTheme.bodyFont(14)
            hint.textColor = MSHTheme.textMuted
            winnerRow.addArrangedSubview(hint)
            return
        }
        for (idx, player) in players.enumerated() {
            winnerRow.addArrangedSubview(mshWinnerChip(player, tag: idx))
        }
    }

    private func mshWinnerChip(_ player: MSHPlayer, tag: Int) -> UIView {
        let isSelected = player.objectID == selectedWinner?.objectID
        let chip = UIControl()
        chip.tag = tag
        chip.addTarget(self, action: #selector(mshSelectWinner(_:)), for: .touchUpInside)
        chip.backgroundColor = isSelected
            ? MSHTheme.brass.withAlphaComponent(0.9)
            : MSHTheme.cardFill.withAlphaComponent(0.3)
        chip.layer.cornerRadius = 16
        chip.layer.borderWidth = isSelected ? 0 : 1
        chip.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        chip.translatesAutoresizingMaskIntoConstraints = false

        let avatar = MSHAvatarView()
        avatar.mshConfigure(name: player.name, colorKey: player.avatarColor)
        avatar.isUserInteractionEnabled = false
        avatar.translatesAutoresizingMaskIntoConstraints = false

        let name = UILabel()
        name.text = player.name
        name.font = MSHTheme.titleFont(15)
        name.textColor = isSelected ? MSHTheme.backgroundDark : MSHTheme.textPrimary
        name.isUserInteractionEnabled = false
        name.translatesAutoresizingMaskIntoConstraints = false

        chip.addSubview(avatar)
        chip.addSubview(name)
        NSLayoutConstraint.activate([
            chip.heightAnchor.constraint(equalToConstant: 56),
            avatar.leadingAnchor.constraint(equalTo: chip.leadingAnchor, constant: 8),
            avatar.centerYAnchor.constraint(equalTo: chip.centerYAnchor),
            avatar.widthAnchor.constraint(equalToConstant: 40),
            avatar.heightAnchor.constraint(equalToConstant: 40),
            name.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 8),
            name.trailingAnchor.constraint(equalTo: chip.trailingAnchor, constant: -16),
            name.centerYAnchor.constraint(equalTo: chip.centerYAnchor)
        ])
        return chip
    }

    @objc private func mshSelectWinner(_ sender: UIControl) {
        guard sender.tag < players.count else { return }
        selectedWinner = players[sender.tag]
        mshRebuildWinnerChips()
    }

    // MARK: - Selected tiles preview

    private func mshBuildSelectedPreview() -> UIView {
        let card = UIView()
        card.mshApplyGlassCard(fillAlpha: 0.3)
        card.translatesAutoresizingMaskIntoConstraints = false

        selectedPlaceholder.text = "Tap tiles below to build the winning hand."
        selectedPlaceholder.font = MSHTheme.bodyFont(13)
        selectedPlaceholder.textColor = MSHTheme.textMuted
        selectedPlaceholder.translatesAutoresizingMaskIntoConstraints = false

        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        selectedStrip.tileHeight = 56
        selectedStrip.tileSpacing = 5
        selectedStrip.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(selectedStrip)

        let clearBtn = UIButton(type: .system)
        clearBtn.setTitle("Clear", for: .normal)
        clearBtn.titleLabel?.font = MSHTheme.mediumFont(13)
        clearBtn.tintColor = MSHTheme.vermilion
        clearBtn.addTarget(self, action: #selector(mshClearTiles), for: .touchUpInside)
        clearBtn.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(selectedPlaceholder)
        card.addSubview(scroll)
        card.addSubview(clearBtn)

        NSLayoutConstraint.activate([
            card.heightAnchor.constraint(equalToConstant: 96),

            selectedPlaceholder.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            selectedPlaceholder.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            selectedPlaceholder.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            scroll.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            scroll.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            scroll.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            scroll.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14),

            selectedStrip.topAnchor.constraint(equalTo: scroll.topAnchor),
            selectedStrip.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            selectedStrip.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            selectedStrip.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            selectedStrip.heightAnchor.constraint(equalTo: scroll.heightAnchor),

            clearBtn.topAnchor.constraint(equalTo: card.topAnchor, constant: 6),
            clearBtn.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12)
        ])
        return card
    }

    // MARK: - Suit picker

    private func mshBuildSuitPicker() -> UIView {
        suitSegment.selectedSegmentIndex = 0
        suitSegment.selectedSegmentTintColor = MSHTheme.brass
        suitSegment.backgroundColor = MSHTheme.cardFill.withAlphaComponent(0.3)
        suitSegment.setTitleTextAttributes([.foregroundColor: MSHTheme.textPrimary,
                                            .font: MSHTheme.titleFont(17)], for: .normal)
        suitSegment.setTitleTextAttributes([.foregroundColor: MSHTheme.backgroundDark,
                                            .font: MSHTheme.titleFont(17)], for: .selected)
        suitSegment.addTarget(self, action: #selector(mshSuitChanged), for: .valueChanged)
        suitSegment.translatesAutoresizingMaskIntoConstraints = false
        suitSegment.heightAnchor.constraint(equalToConstant: 44).isActive = true
        return suitSegment
    }

    private func mshBuildTileGridCard() -> UIView {
        let card = UIView()
        card.mshApplyGlassCard(fillAlpha: 0.22)
        card.translatesAutoresizingMaskIntoConstraints = false

        pickerGrid.axis = .vertical
        pickerGrid.spacing = 10
        pickerGrid.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(pickerGrid)

        NSLayoutConstraint.activate([
            pickerGrid.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            pickerGrid.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            pickerGrid.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            pickerGrid.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16)
        ])
        return card
    }

    @objc private func mshSuitChanged() {
        suit = [.wan, .tong, .suo, .honor][suitSegment.selectedSegmentIndex]
        mshRebuildTileGrid()
    }

    /// Builds the grid of tappable tiles for the current suit.
    private func mshRebuildTileGrid() {
        pickerGrid.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let options = mshTileOptions(for: suit)
        let perRow = 5
        var row: UIStackView?
        for (idx, tile) in options.enumerated() {
            if idx % perRow == 0 {
                let r = UIStackView()
                r.axis = .horizontal
                r.distribution = .fillEqually
                r.spacing = 8
                pickerGrid.addArrangedSubview(r)
                row = r
            }
            row?.addArrangedSubview(mshPickerTile(tile))
        }
        // Pad the last row so tiles keep a consistent width.
        if let row = row {
            let remainder = options.count % perRow
            if remainder != 0 {
                for _ in 0..<(perRow - remainder) { row.addArrangedSubview(UIView()) }
            }
        }
    }

    private func mshTileOptions(for suit: MSHTileSuit) -> [MSHTile] {
        switch suit {
        case .wan:  return (1...9).map { MSHTile(suit: .wan, value: $0) }
        case .tong: return (1...9).map { MSHTile(suit: .tong, value: $0) }
        case .suo:  return (1...9).map { MSHTile(suit: .suo, value: $0) }
        case .honor: return MSHHonor.allCases.map { MSHTile(honor: $0) }
        }
    }

    private func mshPickerTile(_ tile: MSHTile) -> UIView {
        let container = UIControl()
        container.translatesAutoresizingMaskIntoConstraints = false

        let tileView = MSHTileView(tile: tile)
        tileView.isUserInteractionEnabled = false
        tileView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(tileView)

        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 66),
            tileView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            tileView.topAnchor.constraint(equalTo: container.topAnchor),
            tileView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            tileView.widthAnchor.constraint(equalTo: tileView.heightAnchor, multiplier: MSHTileView.aspectRatio)
        ])

        container.mshStoreTile(tile)
        container.addTarget(self, action: #selector(mshAddTile(_:)), for: .touchUpInside)
        return container
    }

    @objc private func mshAddTile(_ sender: UIControl) {
        guard let tile = sender.mshStoredTile() else { return }
        guard selectedTiles.count < 14 else { return }
        selectedTiles.append(tile)
        sender.mshBounce()
        mshRefreshSelected()
    }

    @objc private func mshClearTiles() {
        selectedTiles.removeAll()
        mshRefreshSelected()
    }

    private func mshRefreshSelected() {
        selectedStrip.tiles = selectedTiles
        selectedPlaceholder.isHidden = !selectedTiles.isEmpty
    }

    // MARK: - Save

    @objc private func mshSaveRound() {
        guard let winner = selectedWinner else {
            mshShowAlert("No Winner", "Please select the winning player.")
            return
        }
        let scoreText = scoreField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        guard let score = Int(scoreText), score > 0 else {
            mshShowAlert("Invalid Score", "Please enter a positive score.")
            return
        }
        service.mshRecordRound(in: session, winner: winner, score: score, tiles: selectedTiles)
        navigationController?.popViewController(animated: true)
    }

    private func mshShowAlert(_ title: String, _ message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
