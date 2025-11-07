//
//  SettingsViewController.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI
import UIKit

class SettingsViewController: UIViewController {
    
    // MARK: - Properties
    
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var items: [SettingsItem] = []
    
    // Callbacks for SwiftUI integration
    var onMicrophoneSettingsTapped: (() -> Void)?
    var onNotificationSettingsTapped: (() -> Void)?
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTableView()
        buildItems()
    }
    
    // MARK: - Setup
    
    private func setupTableView() {
        view.backgroundColor = .clear
        
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.isScrollEnabled = false
        tableView.register(SettingsItemCell.self, forCellReuseIdentifier: "SettingsItemCell")
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func buildItems() {
        items = [
            .header(title: "Settings"),
            .action(
                title: "Microphone Settings",
                icon: "mic.fill",
                iconColor: .systemRed,
                action: { [weak self] in
                    self?.onMicrophoneSettingsTapped?()
                }
            ),
            .action(
                title: "Practice Reminders",
                icon: "bell.fill",
                iconColor: .systemPurple,
                action: { [weak self] in
                    self?.onNotificationSettingsTapped?()
                }
            )
        ]
    }
}

// MARK: - UITableViewDataSource

extension SettingsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = items[indexPath.row]
        
        switch item {
        case .header(let title):
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.textLabel?.text = title
            cell.textLabel?.font = .preferredFont(forTextStyle: .headline)
            cell.textLabel?.textColor = UIColor(Color.noctuneOnSurface)
            cell.backgroundColor = .clear
            cell.selectionStyle = .none
            cell.isUserInteractionEnabled = false
            return cell
            
        case .action(let title, let icon, let iconColor, _):
            let cell = tableView.dequeueReusableCell(withIdentifier: "SettingsItemCell", for: indexPath) as! SettingsItemCell
            cell.configure(title: title, icon: icon, iconColor: iconColor)
            return cell
        }
    }
}

// MARK: - UITableViewDelegate

extension SettingsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let item = items[indexPath.row]
        if case .action(_, _, _, let action) = item {
            action()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let item = items[indexPath.row]
        
        switch item {
        case .header:
            return 44  // Header height
        case .action:
            return 56  // Action row height
        }
    }
}

// MARK: - Custom Cell

class SettingsItemCell: UITableViewCell {
    
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let chevronImageView = UIImageView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        backgroundColor = .clear
        selectionStyle = .none
        
        // Icon
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = UIColor(Color.noctuneOnLanding)
        contentView.addSubview(iconImageView)
        
        // Title
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .preferredFont(forTextStyle: .body)
        titleLabel.textColor = UIColor(Color.noctuneOnSurface)
        contentView.addSubview(titleLabel)
        
        // Chevron
        chevronImageView.translatesAutoresizingMaskIntoConstraints = false
        chevronImageView.image = UIImage(systemName: "chevron.right")
        chevronImageView.tintColor = .secondaryLabel
        chevronImageView.contentMode = .scaleAspectFit
        contentView.addSubview(chevronImageView)
        
        NSLayoutConstraint.activate([
            // Icon
            iconImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            // Title
            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: chevronImageView.leadingAnchor, constant: -12),
            
            // Chevron
            chevronImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            chevronImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            chevronImageView.widthAnchor.constraint(equalToConstant: 14),
            chevronImageView.heightAnchor.constraint(equalToConstant: 14)
        ])
    }
    
    func configure(title: String, icon: String, iconColor: UIColor) {
        titleLabel.text = title
        iconImageView.image = UIImage(systemName: icon)
        // Icons now use noctuneOnLanding color (set in setupViews)
    }
    
    // Highlight effect on tap
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        
        UIView.animate(withDuration: 0.2) {
            self.contentView.alpha = highlighted ? 0.6 : 1.0
        }
    }
}

// MARK: - Supporting Types

enum SettingsItem {
    case header(title: String)
    case action(title: String, icon: String, iconColor: UIColor, action: () -> Void)
}
