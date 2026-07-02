//
//  ContentTableView.swift
//  lifestyle
//
//  UITableView с API `setItems(_:animated:)`. При animated=false — reloadData,
//  при animated=true — считает простой diff по id и применяет батчем.
//

import UIKit

@MainActor
final class ContentTableView: UITableView {

    private(set) var items: [CellItem] = []

    var onBannerClose: ((WidgetKey) -> Void)?
    var onReloadTap: (() -> Void)?

    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        dataSource = self
        registerCells()
    }

    required init?(coder: NSCoder) { fatalError() }

    func setItems(_ newItems: [CellItem],
                  animated: Bool,
                  completion: (@MainActor () -> Void)? = nil) {

        guard animated, !items.isEmpty else {
            items = newItems
            reloadData()
            completion?()
            return
        }

        let diff = computeDiff(old: items, new: newItems)

        items = newItems
        performBatchUpdates({
            if !diff.deletes.isEmpty {
                self.deleteRows(at: diff.deletes, with: .fade)
            }
            if !diff.inserts.isEmpty {
                self.insertRows(at: diff.inserts, with: .fade)
            }
            if !diff.reloads.isEmpty {
                // .none — при смене типа ячейки (skeleton → real content) fade
                // даёт заметный «мигающий» кадр пустоты между delete/insert.
                self.reloadRows(at: diff.reloads, with: .none)
            }
        }, completion: { _ in
            completion?()
        })
    }

    // MARK: - Diff

    private struct Diff {
        var deletes: [IndexPath] = []
        var inserts: [IndexPath] = []
        var reloads: [IndexPath] = []
    }

    private func computeDiff(old: [CellItem], new: [CellItem]) -> Diff {
        var diff = Diff()
        let oldIDs = old.map(\.id)
        let newIDs = new.map(\.id)
        let oldIndex = Dictionary(uniqueKeysWithValues: oldIDs.enumerated().map { ($1, $0) })
        let newIndex = Dictionary(uniqueKeysWithValues: newIDs.enumerated().map { ($1, $0) })

        for (idx, item) in old.enumerated() where newIndex[item.id] == nil {
            diff.deletes.append(IndexPath(row: idx, section: 0))
        }
        for (idx, item) in new.enumerated() where oldIndex[item.id] == nil {
            diff.inserts.append(IndexPath(row: idx, section: 0))
        }
        for (idx, item) in new.enumerated() {
            if let oldIdx = oldIndex[item.id], old[oldIdx].contentHash != item.contentHash {
                diff.reloads.append(IndexPath(row: idx, section: 0))
            }
        }
        return diff
    }

    // MARK: - Cells

    private func registerCells() {
        register(SkeletonCell.self, forCellReuseIdentifier: SkeletonCell.reuseID)
        register(BannerCell.self, forCellReuseIdentifier: BannerCell.reuseID)
        register(QuickActionsCell.self, forCellReuseIdentifier: QuickActionsCell.reuseID)
        register(SectionTitleCell.self, forCellReuseIdentifier: SectionTitleCell.reuseID)
        register(TilesCell.self, forCellReuseIdentifier: TilesCell.reuseID)
        register(ReloadButtonCell.self, forCellReuseIdentifier: ReloadButtonCell.reuseID)
    }
}

extension ContentTableView: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = items[indexPath.row]

        switch item {
        case let skeleton as SkeletonCellItem:
            let cell = tableView.dequeueReusableCell(withIdentifier: SkeletonCell.reuseID,
                                                     for: indexPath) as! SkeletonCell
            cell.configure(skeleton)
            return cell

        case let banner as BannerCellItem:
            let cell = tableView.dequeueReusableCell(withIdentifier: BannerCell.reuseID,
                                                     for: indexPath) as! BannerCell
            cell.configure(banner)
            cell.onClose = { [weak self] key in self?.onBannerClose?(key) }
            return cell

        case let actions as QuickActionsCellItem:
            let cell = tableView.dequeueReusableCell(withIdentifier: QuickActionsCell.reuseID,
                                                     for: indexPath) as! QuickActionsCell
            cell.configure(actions)
            return cell

        case let title as SectionTitleCellItem:
            let cell = tableView.dequeueReusableCell(withIdentifier: SectionTitleCell.reuseID,
                                                     for: indexPath) as! SectionTitleCell
            cell.configure(title)
            return cell

        case let tiles as TilesCellItem:
            let cell = tableView.dequeueReusableCell(withIdentifier: TilesCell.reuseID,
                                                     for: indexPath) as! TilesCell
            cell.configure(tiles)
            return cell

        case let reload as ReloadButtonCellItem:
            let cell = tableView.dequeueReusableCell(withIdentifier: ReloadButtonCell.reuseID,
                                                     for: indexPath) as! ReloadButtonCell
            cell.configure(reload)
            cell.onTap = { [weak self] in self?.onReloadTap?() }
            return cell

        default:
            return UITableViewCell()
        }
    }
}
