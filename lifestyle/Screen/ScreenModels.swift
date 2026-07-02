//
//  ScreenModels.swift
//  lifestyle
//

import Foundation
import UIKit

enum Screen {

    enum Setup {
        struct Request {}
        struct Response {
            let header: HeaderState
            let structure: [WidgetPlaceholder]
            let widgetStates: [WidgetKey: WidgetState]
        }
        struct ViewModel {
            let header: HeaderViewModel
            let items: [CellItem]
        }
    }

    enum HeaderUpdate {
        struct Response {
            let header: HeaderState
            let structure: [WidgetPlaceholder]
            let widgetStates: [WidgetKey: WidgetState]
        }
        struct ViewModel {
            let header: HeaderViewModel
            let items: [CellItem]
            let animated: Bool
        }
    }

    enum WidgetUpdate {
        struct Response {
            let header: HeaderState
            let structure: [WidgetPlaceholder]
            let widgetStates: [WidgetKey: WidgetState]
        }
        struct ViewModel {
            let header: HeaderViewModel
            let items: [CellItem]
            let animated: Bool
        }
    }

    enum HideWidget {
        struct Request {
            let key: WidgetKey
        }
    }

    enum ReloadContent {
        struct Request {}
    }
}

// MARK: - Domain

struct WidgetKey: Hashable {
    let raw: String
}

enum WidgetType {
    case banner
    case quickActions
    case sectionTitle(String)
    case topOffers
    case products
    case delivery
    case benefits
    case reloadButton(String)
}

struct WidgetPlaceholder {
    let key: WidgetKey
    let type: WidgetType
    let source: WidgetSource
}

struct WidgetSource {
    let endpoint: String
}

enum WidgetState {
    case loading
    case loaded(WidgetContent)
    case failed
    case hidden
}

enum WidgetContent {
    case banner(BannerModel)
    case quickActions([QuickAction])
    case sectionTitle(String)
    case tiles([TileModel])
    case reloadButton(String)
}

struct BannerModel {
    let title: String
    let subtitle: String
    let accent: UIColor
    let actionTitle: String
}

struct QuickAction {
    let title: String
    let color: UIColor
}

struct TileModel {
    let title: String
    let subtitle: String
    let color: UIColor
}

// MARK: - Header

enum HeaderState {
    case collapsed
    case loaded(HeaderModel)
}

struct HeaderModel {
    let balance: String
    let actions: [QuickAction]
}

enum HeaderViewModel {
    case collapsed
    case expanded(balance: String, actions: [QuickAction])
}

// MARK: - Cell Items

protocol CellItem {
    var id: String { get }
    var contentHash: Int { get }
}

struct SkeletonCellItem: CellItem {
    let id: String
    let height: CGFloat
    var contentHash: Int { height.hashValue }
}

struct BannerCellItem: CellItem {
    let id: String
    let widgetKey: WidgetKey
    let title: String
    let subtitle: String
    let accent: UIColor
    let actionTitle: String
    var contentHash: Int {
        var hasher = Hasher()
        hasher.combine(title)
        hasher.combine(subtitle)
        hasher.combine(actionTitle)
        return hasher.finalize()
    }
}

struct QuickActionsCellItem: CellItem {
    let id: String
    let actions: [QuickAction]
    var contentHash: Int { actions.map(\.title).hashValue }
}

struct SectionTitleCellItem: CellItem {
    let id: String
    let title: String
    var contentHash: Int { title.hashValue }
}

struct TilesCellItem: CellItem {
    let id: String
    let tiles: [TileModel]
    var contentHash: Int {
        // subtitle входит в hash — иначе перезагрузка с обновлёнными ценами
        // не триггерит reloadRows (title остаётся тем же).
        var hasher = Hasher()
        for tile in tiles {
            hasher.combine(tile.title)
            hasher.combine(tile.subtitle)
        }
        return hasher.finalize()
    }
}

struct ReloadButtonCellItem: CellItem {
    let id: String
    let title: String
    var contentHash: Int { title.hashValue }
}
