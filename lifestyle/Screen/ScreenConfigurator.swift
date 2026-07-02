//
//  ScreenConfigurator.swift
//  lifestyle
//

import UIKit

enum ScreenConfigurator {

    @MainActor
    static func build(headerBehavior: HeaderBehavior = .loads) -> UIViewController {
        let viewController = ScreenViewController()

        let headerWorker = HeaderWorker(behavior: headerBehavior)
        let structureWorker = ScreenStructureWorker()
        let contentWorker = WidgetContentWorker()

        let interactor = ScreenInteractor(
            headerProvider: headerWorker,
            structureProvider: structureWorker,
            contentProvider: contentWorker
        )
        let presenter = ScreenPresenter()

        viewController.interactor = interactor
        interactor.presenter = presenter
        presenter.viewController = viewController

        // Запуск Combine-источника (имитация подписки извне).
        headerWorker.start()

        return viewController
    }
}
