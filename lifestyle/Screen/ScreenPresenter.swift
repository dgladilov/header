//
//  ScreenPresenter.swift
//  lifestyle
//

import Foundation
import UIKit

@MainActor
protocol ScreenPresentationLogic: AnyObject {
    func presentSetup(response: Screen.Setup.Response)
    func presentHeaderUpdate(response: Screen.HeaderUpdate.Response)
    func presentWidgetUpdate(response: Screen.WidgetUpdate.Response)
}

@MainActor
protocol ScreenDisplayLogic: AnyObject {
    func displaySetup(viewModel: Screen.Setup.ViewModel)
    func displayHeaderUpdate(viewModel: Screen.HeaderUpdate.ViewModel)
    func displayWidgetUpdate(viewModel: Screen.WidgetUpdate.ViewModel)
}

@MainActor
final class ScreenPresenter: ScreenPresentationLogic {

    weak var viewController: ScreenDisplayLogic?

    func presentSetup(response: Screen.Setup.Response) {
        viewController?.displaySetup(viewModel: Screen.Setup.ViewModel(
            header: makeHeader(from: response.header),
            items: makeItems(structure: response.structure, states: response.widgetStates)
        ))
    }

    func presentHeaderUpdate(response: Screen.HeaderUpdate.Response) {
        viewController?.displayHeaderUpdate(viewModel: Screen.HeaderUpdate.ViewModel(
            header: makeHeader(from: response.header),
            items: makeItems(structure: response.structure, states: response.widgetStates),
            animated: true
        ))
    }

    func presentWidgetUpdate(response: Screen.WidgetUpdate.Response) {
        viewController?.displayWidgetUpdate(viewModel: Screen.WidgetUpdate.ViewModel(
            header: makeHeader(from: response.header),
            items: makeItems(structure: response.structure, states: response.widgetStates),
            animated: true
        ))
    }

    // MARK: - Header

    private func makeHeader(from state: HeaderState) -> HeaderViewModel {
        switch state {
        case .collapsed:
            return .collapsed
        case .loaded(let model):
            return .expanded(balance: model.balance, actions: model.actions)
        }
    }

    // MARK: - Items

    private func makeItems(structure: [WidgetPlaceholder],
                           states: [WidgetKey: WidgetState]) -> [CellItem] {
        var items: [CellItem] = []
        for placeholder in structure {
            let state = states[placeholder.key] ?? .loading
            switch state {
            case .hidden:
                continue
            case .loading:
				continue
            case .failed:
                continue // в реале можно показать заглушку с retry
            case .loaded(let content):
                if let item = makeItem(content: content,
                                       widgetKey: placeholder.key) {
                    items.append(item)
                }
            }
        }
        return items
    }

    private func makeItem(content: WidgetContent, widgetKey: WidgetKey) -> CellItem? {
        switch content {
        case .banner(let model):
            return BannerCellItem(
                id: widgetKey.raw,
                widgetKey: widgetKey,
                title: model.title,
                subtitle: model.subtitle,
                accent: model.accent,
                actionTitle: model.actionTitle
            )
        case .quickActions(let actions):
            return QuickActionsCellItem(id: widgetKey.raw, actions: actions)
        case .sectionTitle(let title):
            return SectionTitleCellItem(id: widgetKey.raw, title: title)
        case .tiles(let tiles):
            return TilesCellItem(id: widgetKey.raw, tiles: tiles)
        case .reloadButton(let title):
            return ReloadButtonCellItem(id: widgetKey.raw, title: title)
        }
    }

    private func skeletonHeight(for type: WidgetType) -> CGFloat {
        switch type {
        case .banner: return 160
        case .quickActions: return 88
        case .sectionTitle: return 32
        case .reloadButton: return 60
        case .topOffers, .products, .delivery, .benefits: return 140
        }
    }
}
