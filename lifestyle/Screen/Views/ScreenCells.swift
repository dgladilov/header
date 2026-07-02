//
//  ScreenCells.swift
//  lifestyle
//

import UIKit

// MARK: - Skeleton

final class SkeletonCell: UITableViewCell {

    static let reuseID = "SkeletonCell"

    private let bar = UIView()
    private var heightConstraint: NSLayoutConstraint!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear

        bar.backgroundColor = UIColor.systemGray5
        bar.layer.cornerRadius = 12
        bar.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(bar)

        heightConstraint = bar.heightAnchor.constraint(equalToConstant: 100)

        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            bar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            bar.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            bar.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            heightConstraint
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(_ item: SkeletonCellItem) {
        heightConstraint.constant = item.height
        bar.layer.removeAllAnimations()
        bar.alpha = 1
    }
}

// MARK: - Banner (с крестиком)

final class BannerCell: UITableViewCell {

    static let reuseID = "BannerCell"

    var onClose: ((WidgetKey) -> Void)?
    private var widgetKey: WidgetKey?

    private let card = UIView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let actionLabel = UILabel()
    private let closeButton = UIButton(type: .system)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear

        card.layer.cornerRadius = 16
        card.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        subtitleLabel.font = .systemFont(ofSize: 13)
        subtitleLabel.textColor = .white.withAlphaComponent(0.85)
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        actionLabel.font = .systemFont(ofSize: 13, weight: .medium)
        actionLabel.textColor = .white
        actionLabel.translatesAutoresizingMaskIntoConstraints = false

        closeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        closeButton.tintColor = .white.withAlphaComponent(0.7)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)

        card.addSubview(titleLabel)
        card.addSubview(subtitleLabel)
        card.addSubview(actionLabel)
        card.addSubview(closeButton)
        contentView.addSubview(card)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            card.heightAnchor.constraint(equalToConstant: 150),

            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -8),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            actionLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            actionLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),

            closeButton.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            closeButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            closeButton.widthAnchor.constraint(equalToConstant: 24),
            closeButton.heightAnchor.constraint(equalToConstant: 24)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(_ item: BannerCellItem) {
        widgetKey = item.widgetKey
        titleLabel.text = item.title
        subtitleLabel.text = item.subtitle
        actionLabel.text = item.actionTitle
        card.backgroundColor = item.accent
    }

    @objc private func closeTapped() {
        if let key = widgetKey { onClose?(key) }
    }
}

// MARK: - Quick actions row

final class QuickActionsCell: UITableViewCell {

    static let reuseID = "QuickActionsCell"

    private let stack = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear

        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            stack.heightAnchor.constraint(equalToConstant: 72)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(_ item: QuickActionsCellItem) {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for action in item.actions {
            let tile = UIView()
            tile.backgroundColor = action.color
            tile.layer.cornerRadius = 14

            let label = UILabel()
            label.text = action.title
            label.font = .systemFont(ofSize: 12, weight: .semibold)
            label.textColor = .white
            label.textAlignment = .center
            label.numberOfLines = 2
            label.translatesAutoresizingMaskIntoConstraints = false

            tile.addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: tile.leadingAnchor, constant: 4),
                label.trailingAnchor.constraint(equalTo: tile.trailingAnchor, constant: -4),
                label.centerYAnchor.constraint(equalTo: tile.centerYAnchor)
            ])
            stack.addArrangedSubview(tile)
        }
    }
}

// MARK: - Section title

final class SectionTitleCell: UITableViewCell {

    static let reuseID = "SectionTitleCell"

    private let titleLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear

        titleLabel.font = .systemFont(ofSize: 20, weight: .bold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(_ item: SectionTitleCellItem) {
        titleLabel.text = item.title
    }
}

// MARK: - Tiles row

final class TilesCell: UITableViewCell {

    static let reuseID = "TilesCell"

    private let stack = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear

        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            stack.heightAnchor.constraint(equalToConstant: 120)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(_ item: TilesCellItem) {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for tile in item.tiles {
            let view = makeTile(model: tile)
            stack.addArrangedSubview(view)
        }
    }

    private func makeTile(model: TileModel) -> UIView {
        let view = UIView()
        view.backgroundColor = model.color
        view.layer.cornerRadius = 14

        let title = UILabel()
        title.text = model.title
        title.font = .systemFont(ofSize: 14, weight: .semibold)
        title.textColor = .white
        title.numberOfLines = 2
        title.translatesAutoresizingMaskIntoConstraints = false

        let subtitle = UILabel()
        subtitle.text = model.subtitle
        subtitle.font = .systemFont(ofSize: 12)
        subtitle.textColor = .white.withAlphaComponent(0.9)
        subtitle.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(title)
        view.addSubview(subtitle)

        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 12),
            title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            title.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),

            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 2),
            subtitle.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            subtitle.trailingAnchor.constraint(equalTo: title.trailingAnchor)
        ])

        return view
    }
}

// MARK: - Reload button

final class ReloadButtonCell: UITableViewCell {

    static let reuseID = "ReloadButtonCell"

    var onTap: (() -> Void)?

    private let button = UIButton(type: .system)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear

        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.layer.cornerRadius = 14
        button.addTarget(self, action: #selector(tapped), for: .touchUpInside)
        contentView.addSubview(button)

        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            button.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            button.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            button.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            button.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(_ item: ReloadButtonCellItem) {
        button.setTitle(item.title, for: .normal)
    }

    @objc private func tapped() {
        onTap?()
    }
}
