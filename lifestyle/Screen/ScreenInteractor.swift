//
//  ScreenInteractor.swift
//  lifestyle
//

import Foundation
import Combine

@MainActor
protocol ScreenBusinessLogic: AnyObject {
    func setup(request: Screen.Setup.Request)
    func hideWidget(request: Screen.HideWidget.Request)
    func reloadContent(request: Screen.ReloadContent.Request)
}

@MainActor
final class ScreenInteractor: ScreenBusinessLogic {

    var presenter: ScreenPresentationLogic?

    private let headerProvider: HeaderProviding
    private let structureProvider: ScreenStructureProviding
    private let contentProvider: WidgetContentProviding

    // Единое состояние экрана — источник правды.
    private var header: HeaderState = .collapsed
    private var structure: [WidgetPlaceholder] = []
    private var widgetStates: [WidgetKey: WidgetState] = [:]

    private var headerCancellable: AnyCancellable?

    init(headerProvider: HeaderProviding,
         structureProvider: ScreenStructureProviding,
         contentProvider: WidgetContentProviding) {
        self.headerProvider = headerProvider
        self.structureProvider = structureProvider
        self.contentProvider = contentProvider
    }

    func setup(request: Screen.Setup.Request) {
        presenter?.presentSetup(response: makeSetupResponse())
        subscribeToHeader()
        loadStructure()
    }

    func hideWidget(request: Screen.HideWidget.Request) {
        widgetStates[request.key] = .hidden
        presenter?.presentWidgetUpdate(response: makeWidgetResponse())
    }

    func reloadContent(request: Screen.ReloadContent.Request) {
        // Сбрасываем состояние всех виджетов кроме самой кнопки reload —
        // шапку не трогаем, у неё свой источник.
        for placeholder in structure {
            if case .reloadButton = placeholder.type { continue }
            widgetStates[placeholder.key] = .loading
        }
        presenter?.presentWidgetUpdate(response: makeWidgetResponse())

        // Новый цикл контент-воркера — на этот раз данные будут другие.
        contentProvider.startNewCycle()
        loadAllWidgets()
    }

    // MARK: - Subscriptions

    private func subscribeToHeader() {
        headerCancellable = headerProvider.statePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                self.header = state
                self.presenter?.presentHeaderUpdate(response: self.makeHeaderResponse())
            }
    }

    private func loadStructure() {
        structureProvider.fetch { [weak self] placeholders in
            guard let self else { return }
            self.structure = placeholders
            for placeholder in placeholders {
                self.widgetStates[placeholder.key] = .loading
            }
            self.presenter?.presentWidgetUpdate(response: self.makeWidgetResponse())
            self.loadAllWidgets()
        }
    }

    private func loadAllWidgets() {
        // Сначала синхронно применяем sectionTitle'ы и reloadButton — они не
        // требуют сети, батчатся в один presentWidgetUpdate.
        for placeholder in structure {
            switch placeholder.type {
            case .sectionTitle(let title):
                widgetStates[placeholder.key] = .loaded(.sectionTitle(title))
            case .reloadButton(let label):
                widgetStates[placeholder.key] = .loaded(.reloadButton(label))
            default:
                break
            }
        }
        presenter?.presentWidgetUpdate(response: makeWidgetResponse())

        // Затем — асинхронные виджеты; каждый при завершении дёргает presenter.
        for placeholder in structure {
            switch placeholder.type {
            case .sectionTitle, .reloadButton:
                continue
            default:
                break
            }

            contentProvider.fetch(for: placeholder) { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let content):
                    self.widgetStates[placeholder.key] = .loaded(content)
                case .failure:
                    self.widgetStates[placeholder.key] = .failed
                }
                self.presenter?.presentWidgetUpdate(response: self.makeWidgetResponse())
            }
        }
    }

    // MARK: - Response factories

    private func makeSetupResponse() -> Screen.Setup.Response {
        Screen.Setup.Response(header: header,
                              structure: structure,
                              widgetStates: widgetStates)
    }

    private func makeHeaderResponse() -> Screen.HeaderUpdate.Response {
        Screen.HeaderUpdate.Response(header: header,
                                     structure: structure,
                                     widgetStates: widgetStates)
    }

    private func makeWidgetResponse() -> Screen.WidgetUpdate.Response {
        Screen.WidgetUpdate.Response(header: header,
                                     structure: structure,
                                     widgetStates: widgetStates)
    }
}
