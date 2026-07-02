//
//  HeaderContainerView.swift
//  lifestyle
//

import UIKit

final class HeaderContainerView: UIView {

    private let searchBar = UIView()
    private let searchLabel = UILabel()
    private let balanceCard = UIView()
    private let balanceLabel = UILabel()
    private let actionsStack = UIStackView()
    private let expandableContainer = UIView()
    private var expandableHeight: NSLayoutConstraint!
    private var searchBarTop: NSLayoutConstraint!
    private var topInset: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(red: 0.07, green: 0.13, blue: 0.30, alpha: 1)
        setup()
        apply(.collapsed)
    }

    required init?(coder: NSCoder) { fatalError() }

    /// Задаёт верхний отступ внутреннего layout'а (status bar) от VC.
    /// Не зависит от safeArea самого view — иначе при скролле сжимается.
    func setTopInset(_ inset: CGFloat) {
        topInset = inset
        searchBarTop?.constant = inset + 8
        setNeedsLayout()
    }

    /// Конфигурирует состояние, БЕЗ собственной анимации.
    /// Анимирует пусть тот, кто меняет высоту самого view (VC).
    func apply(_ state: HeaderViewModel) {
        switch state {
        case .collapsed:
            expandableHeight.constant = 0
            expandableContainer.alpha = 0
        case .expanded(let balance, let actions):
            balanceLabel.text = balance
            rebuildActions(actions)
            // Синхронно раскладываем только что добавленные action-тайлы
            // на их финальных позициях в стеке. Без этого outer view.layoutIfNeeded
            // внутри UIView.animate у VC анимирует их фреймы из (0,0) — визуально
            // тайлы «приезжают сбоку». Frame стека не зависит от expandableHeight,
            // поэтому его layout можно сделать заранее.
            actionsStack.setNeedsLayout()
            actionsStack.layoutIfNeeded()
            expandableHeight.constant = 180
            expandableContainer.alpha = 1
        }
        setNeedsLayout()
    }

    // MARK: - Layout

    private func setup() {
        autoresizingMask = [.flexibleWidth]

        // Searchbar (видна всегда)
        searchBar.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        searchBar.layer.cornerRadius = 12
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchLabel.text = "Поиск"
        searchLabel.textColor = .white.withAlphaComponent(0.8)
        searchLabel.font = .systemFont(ofSize: 15)
        searchLabel.translatesAutoresizingMaskIntoConstraints = false
        searchBar.addSubview(searchLabel)

        // Expandable container (балланс + actions)
        expandableContainer.translatesAutoresizingMaskIntoConstraints = false
        expandableContainer.clipsToBounds = true

        balanceCard.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        balanceCard.layer.cornerRadius = 14
        balanceCard.translatesAutoresizingMaskIntoConstraints = false
        balanceLabel.textColor = .white
        balanceLabel.font = .systemFont(ofSize: 26, weight: .bold)
        balanceLabel.translatesAutoresizingMaskIntoConstraints = false
        balanceCard.addSubview(balanceLabel)

        actionsStack.axis = .horizontal
        actionsStack.distribution = .fillEqually
        actionsStack.spacing = 8
        actionsStack.translatesAutoresizingMaskIntoConstraints = false

        expandableContainer.addSubview(balanceCard)
        expandableContainer.addSubview(actionsStack)

        addSubview(searchBar)
        addSubview(expandableContainer)

        expandableHeight = expandableContainer.heightAnchor.constraint(equalToConstant: 0)
        searchBarTop = searchBar.topAnchor.constraint(equalTo: topAnchor, constant: 8)

        NSLayoutConstraint.activate([
            searchBarTop,
            searchBar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            searchBar.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            searchBar.heightAnchor.constraint(equalToConstant: 36),

            searchLabel.leadingAnchor.constraint(equalTo: searchBar.leadingAnchor, constant: 12),
            searchLabel.centerYAnchor.constraint(equalTo: searchBar.centerYAnchor),

            expandableContainer.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 12),
            expandableContainer.leadingAnchor.constraint(equalTo: leadingAnchor),
            expandableContainer.trailingAnchor.constraint(equalTo: trailingAnchor),
            expandableContainer.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            expandableHeight,

            balanceCard.topAnchor.constraint(equalTo: expandableContainer.topAnchor),
            balanceCard.leadingAnchor.constraint(equalTo: expandableContainer.leadingAnchor, constant: 16),
            balanceCard.trailingAnchor.constraint(equalTo: expandableContainer.trailingAnchor, constant: -16),
            balanceCard.heightAnchor.constraint(equalToConstant: 88),

            balanceLabel.leadingAnchor.constraint(equalTo: balanceCard.leadingAnchor, constant: 16),
            balanceLabel.centerYAnchor.constraint(equalTo: balanceCard.centerYAnchor),

            actionsStack.topAnchor.constraint(equalTo: balanceCard.bottomAnchor, constant: 12),
            actionsStack.leadingAnchor.constraint(equalTo: expandableContainer.leadingAnchor, constant: 16),
            actionsStack.trailingAnchor.constraint(equalTo: expandableContainer.trailingAnchor, constant: -16),
            actionsStack.heightAnchor.constraint(equalToConstant: 64)
        ])
    }

    private func rebuildActions(_ actions: [QuickAction]) {
        actionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for action in actions {
            let view = UIView()
            view.backgroundColor = action.color
            view.layer.cornerRadius = 12

            let label = UILabel()
            label.text = action.title
            label.textColor = .white
            label.font = .systemFont(ofSize: 11, weight: .semibold)
            label.textAlignment = .center
            label.numberOfLines = 2
            label.translatesAutoresizingMaskIntoConstraints = false

            view.addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
                label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
                label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
            ])

            actionsStack.addArrangedSubview(view)
        }
    }
}
