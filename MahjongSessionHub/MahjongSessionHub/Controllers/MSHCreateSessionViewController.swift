//
//  MSHCreateSessionViewController.swift
//  MahjongSessionHub
//
//  03 Create Session — name, location, date, player selection, notes.
//

import UIKit
import CoreData

final class MSHCreateSessionViewController: MSHBaseViewController {

    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let service = MSHDataService.shared

    private let nameField = MSHTextField(placeholder: "e.g. Friday Night Table")
    private let locationField = MSHTextField(placeholder: "e.g. Downtown Loft")
    private let datePicker = UIDatePicker()
    private let notesView = UITextView()

    private var allPlayers: [MSHPlayer] = []
    private var selectedPlayers: Set<NSManagedObjectID> = []
    private let playersContainer = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Create Session"
        allPlayers = service.mshAllPlayers()
        mshBuildLayout()
    }

    private func mshBuildLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -40),
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: MSHTheme.sidePadding),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -MSHTheme.sidePadding)
        ])

        stack.addArrangedSubview(mshField(title: "Session Name", control: nameField))
        stack.addArrangedSubview(mshField(title: "Location", control: locationField))
        stack.addArrangedSubview(mshDateField())
        stack.addArrangedSubview(mshPlayersField())
        stack.addArrangedSubview(mshNotesField())

        let startButton = MSHPrimaryButton(title: "Start Session")
        startButton.addTarget(self, action: #selector(mshStartSession), for: .touchUpInside)
        startButton.translatesAutoresizingMaskIntoConstraints = false
        startButton.heightAnchor.constraint(equalToConstant: 54).isActive = true
        stack.addArrangedSubview(startButton)
        stack.setCustomSpacing(30, after: notesViewWrapper)
    }

    private var notesViewWrapper = UIView()

    // MARK: - Field builders

    private func mshField(title: String, control: UIView) -> UIView {
        let wrapper = UIStackView()
        wrapper.axis = .vertical
        wrapper.spacing = 8
        wrapper.addArrangedSubview(mshFieldLabel(title))
        wrapper.addArrangedSubview(control)
        return wrapper
    }

    private func mshFieldLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text.uppercased()
        label.font = MSHTheme.mediumFont(12)
        label.textColor = MSHTheme.brassLight
        return label
    }

    private func mshDateField() -> UIView {
        datePicker.datePickerMode = .dateAndTime
        datePicker.preferredDatePickerStyle = .compact
        datePicker.tintColor = MSHTheme.brass
        datePicker.overrideUserInterfaceStyle = .dark
        datePicker.date = Date()
        let wrapper = mshField(title: "Date", control: datePicker)
        (wrapper as? UIStackView)?.alignment = .leading
        return wrapper
    }

    private func mshNotesField() -> UIView {
        notesView.backgroundColor = MSHTheme.cardFill.withAlphaComponent(0.3)
        notesView.textColor = MSHTheme.textPrimary
        notesView.font = MSHTheme.bodyFont(15)
        notesView.layer.cornerRadius = 14
        notesView.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        notesView.translatesAutoresizingMaskIntoConstraints = false
        notesView.heightAnchor.constraint(equalToConstant: 90).isActive = true
        notesViewWrapper = mshField(title: "Notes", control: notesView)
        return notesViewWrapper
    }

    private func mshPlayersField() -> UIView {
        playersContainer.axis = .vertical
        playersContainer.spacing = 10

        let header = UIStackView()
        header.axis = .horizontal
        header.alignment = .center
        let label = mshFieldLabel("Players")
        let addBtn = UIButton(type: .system)
        addBtn.setTitle("+ Add", for: .normal)
        addBtn.titleLabel?.font = MSHTheme.titleFont(14)
        addBtn.tintColor = MSHTheme.jade
        addBtn.addTarget(self, action: #selector(mshAddPlayerInline), for: .touchUpInside)
        header.addArrangedSubview(label)
        header.addArrangedSubview(UIView())
        header.addArrangedSubview(addBtn)

        let wrapper = UIStackView()
        wrapper.axis = .vertical
        wrapper.spacing = 10
        wrapper.addArrangedSubview(header)
        wrapper.addArrangedSubview(playersContainer)
        mshRebuildPlayerChips()
        return wrapper
    }

    private func mshRebuildPlayerChips() {
        playersContainer.arrangedSubviews.forEach { $0.removeFromSuperview() }
        if allPlayers.isEmpty {
            let hint = UILabel()
            hint.text = "No players yet. Tap + Add to create one."
            hint.font = MSHTheme.bodyFont(13)
            hint.textColor = MSHTheme.textMuted
            playersContainer.addArrangedSubview(hint)
            return
        }
        for player in allPlayers {
            playersContainer.addArrangedSubview(mshPlayerChip(player))
        }
    }

    private func mshPlayerChip(_ player: MSHPlayer) -> UIView {
        let chip = UIControl()
        let isSelected = selectedPlayers.contains(player.objectID)
        chip.backgroundColor = isSelected
            ? MSHTheme.jade.withAlphaComponent(0.28)
            : MSHTheme.cardFill.withAlphaComponent(0.25)
        chip.layer.cornerRadius = 14
        chip.layer.borderWidth = 1.5
        chip.layer.borderColor = (isSelected ? MSHTheme.jade : UIColor.white.withAlphaComponent(0.12)).cgColor
        chip.tag = allPlayers.firstIndex(where: { $0.objectID == player.objectID }) ?? 0
        chip.addTarget(self, action: #selector(mshTogglePlayer(_:)), for: .touchUpInside)
        chip.translatesAutoresizingMaskIntoConstraints = false
        chip.heightAnchor.constraint(equalToConstant: 56).isActive = true

        let avatar = MSHAvatarView()
        avatar.mshConfigure(name: player.name, colorKey: player.avatarColor)
        avatar.translatesAutoresizingMaskIntoConstraints = false

        let nameLabel = UILabel()
        nameLabel.text = player.name
        nameLabel.font = MSHTheme.titleFont(16)
        nameLabel.textColor = MSHTheme.textPrimary
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        let check = UIImageView(image: UIImage(systemName: isSelected ? "checkmark.circle.fill" : "circle"))
        check.tintColor = isSelected ? MSHTheme.jade : MSHTheme.textMuted
        check.translatesAutoresizingMaskIntoConstraints = false

        chip.addSubview(avatar)
        chip.addSubview(nameLabel)
        chip.addSubview(check)
        NSLayoutConstraint.activate([
            avatar.leadingAnchor.constraint(equalTo: chip.leadingAnchor, constant: 10),
            avatar.centerYAnchor.constraint(equalTo: chip.centerYAnchor),
            avatar.widthAnchor.constraint(equalToConstant: 38),
            avatar.heightAnchor.constraint(equalToConstant: 38),

            nameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 12),
            nameLabel.centerYAnchor.constraint(equalTo: chip.centerYAnchor),

            check.trailingAnchor.constraint(equalTo: chip.trailingAnchor, constant: -14),
            check.centerYAnchor.constraint(equalTo: chip.centerYAnchor),
            check.widthAnchor.constraint(equalToConstant: 24),
            check.heightAnchor.constraint(equalToConstant: 24)
        ])
        return chip
    }

    // MARK: - Actions

    @objc private func mshTogglePlayer(_ sender: UIControl) {
        guard sender.tag < allPlayers.count else { return }
        let player = allPlayers[sender.tag]
        if selectedPlayers.contains(player.objectID) {
            selectedPlayers.remove(player.objectID)
        } else {
            selectedPlayers.insert(player.objectID)
        }
        mshRebuildPlayerChips()
    }

    @objc private func mshAddPlayerInline() {
        let alert = UIAlertController(title: "New Player", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Player name" }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            guard let self = self,
                  let name = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
                  !name.isEmpty else { return }
            let player = self.service.mshCreatePlayer(name: name)
            self.allPlayers = self.service.mshAllPlayers()
            self.selectedPlayers.insert(player.objectID)
            self.mshRebuildPlayerChips()
        })
        present(alert, animated: true)
    }

    @objc private func mshStartSession() {
        let name = nameField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        guard !name.isEmpty else {
            mshShowAlert("Missing Name", "Please enter a session name.")
            return
        }
        let players = allPlayers.filter { selectedPlayers.contains($0.objectID) }
        service.mshCreateSession(title: name,
                                 location: locationField.text ?? "",
                                 date: datePicker.date,
                                 notes: notesView.text ?? "",
                                 players: players)
        navigationController?.popViewController(animated: true)
    }

    private func mshShowAlert(_ title: String, _ message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - Styled Text Field

final class MSHTextField: UITextField {

    init(placeholder: String) {
        super.init(frame: .zero)
        attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: MSHTheme.textMuted])
        textColor = MSHTheme.textPrimary
        font = MSHTheme.bodyFont(16)
        backgroundColor = MSHTheme.cardFill.withAlphaComponent(0.3)
        layer.cornerRadius = 14
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: 50).isActive = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        bounds.insetBy(dx: 14, dy: 0)
    }
    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        bounds.insetBy(dx: 14, dy: 0)
    }
}
