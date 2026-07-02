//
//  ScreenViewController.swift
//  lifestyle
//

import UIKit

final class ScreenViewController: UIViewController {

    var interactor: ScreenBusinessLogic?

    private let tableView = ContentTableView(frame: .zero, style: .plain)
    private let headerView = HeaderContainerView()

    private var headerTopConstraint: NSLayoutConstraint!
    /// Актуальная высота шапки. Обновляется ПОСЛЕ окончания анимации,
    /// чтобы во время роста контент шёл вниз, а шапка не «прыгала» из-за
    /// пересчёта формулы позиции.
    private var currentHeaderHeight: CGFloat = 0
    private var lastAppliedWidth: CGFloat = 0
    /// Флаг «мы сами двигаем скролл» — открывает окно приёма scrollViewDidScroll
    /// для программных изменений (relayoutHeader). Иначе — только user drag.
    private var isProgrammaticScroll = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupTable()
        setupHeader()

        interactor?.setup(request: Screen.Setup.Request())
    }

    // MARK: - Setup

    private func setupTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.delegate = self
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        tableView.onBannerClose = { [weak self] key in
            self?.interactor?.hideWidget(request: Screen.HideWidget.Request(key: key))
        }
        tableView.onReloadTap = { [weak self] in
            self?.interactor?.reloadContent(request: Screen.ReloadContent.Request())
        }
    }

    private func setupHeader() {
        // Шапка — sibling таблицы. Высота — внутренним layout'ом, позицию по вертикали
        // мы двигаем сами через headerTopConstraint по scrollViewDidScroll.
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)

        headerTopConstraint = headerView.topAnchor.constraint(equalTo: view.topAnchor)

        NSLayoutConstraint.activate([
            headerTopConstraint,
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        view.bringSubviewToFront(headerView)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if view.bounds.width != lastAppliedWidth {
            lastAppliedWidth = view.bounds.width
            relayoutHeader(animated: false)
        }
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        headerView.setTopInset(view.safeAreaInsets.top)
        relayoutHeader(animated: false)
    }

    /// Пересчитывает целевую высоту шапки и синхронно двигает контент таблицы.
    private func relayoutHeader(animated: Bool) {
        let width = view.bounds.width
        guard width > 0 else { return }

        let target = headerView.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        let newHeight = target.height

        let oldInset = tableView.contentInset.top
        let delta = newHeight - oldInset

        let apply = {
            self.tableView.contentInset.top = newHeight
            self.tableView.verticalScrollIndicatorInsets.top = newHeight
            // Смещаем contentOffset на дельту — контент едет вниз синхронно с ростом шапки.
            // Во время анимации currentHeaderHeight ещё == старому значению,
            // поэтому scrollViewDidScroll даёт header top = 0 всё время.
            self.tableView.contentOffset.y -= delta
            self.view.layoutIfNeeded()
        }

        let finalize = {
            self.currentHeaderHeight = newHeight
            self.updateHeaderPosition()
            self.isProgrammaticScroll = false
        }

        isProgrammaticScroll = true

        guard animated else {
            UIView.performWithoutAnimation(apply)
            finalize()
            return
        }

        UIView.animate(withDuration: 0.35,
                       delay: 0,
                       options: [.curveEaseInOut, .beginFromCurrentState],
                       animations: apply,
                       completion: { _ in finalize() })
    }

    /// Вычисляет вертикальную позицию шапки от текущего contentOffset.
    /// - scroll deeper (offset > -headerHeight): шапка едет вверх с контентом
    /// - overscroll pull-down (offset < -headerHeight): шапка залипает сверху
    private func updateHeaderPosition() {
        let progress = tableView.contentOffset.y + currentHeaderHeight
        headerTopConstraint.constant = -max(0, progress)
    }
}

// MARK: - Scroll

extension ScreenViewController: UITableViewDelegate {

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Реагируем только на реальный пользовательский скролл и на наши
        // собственные программные изменения. Отсекаем транзиентные события
        // от performBatchUpdates — иначе шапка «моргает» на reload'е.
        guard isProgrammaticScroll
                || scrollView.isTracking
                || scrollView.isDragging
                || scrollView.isDecelerating else {
            return
        }
        updateHeaderPosition()
    }
}

// MARK: - Display

extension ScreenViewController: ScreenDisplayLogic {

    func displaySetup(viewModel: Screen.Setup.ViewModel) {
        headerView.apply(viewModel.header)
        relayoutHeader(animated: false)
        tableView.setItems(viewModel.items, animated: false)
    }

    func displayHeaderUpdate(viewModel: Screen.HeaderUpdate.ViewModel) {
        headerView.apply(viewModel.header)
        relayoutHeader(animated: viewModel.animated)
        tableView.setItems(viewModel.items, animated: viewModel.animated) { [weak self] in
            self?.updateHeaderPosition()
        }
    }

    func displayWidgetUpdate(viewModel: Screen.WidgetUpdate.ViewModel) {
        tableView.setItems(viewModel.items, animated: viewModel.animated) { [weak self] in
            // После завершения batch'а UIKit мог подкорректировать contentOffset —
            // синхронно пересчитываем позицию шапки, иначе она осталась бы
            // в устаревшей точке до первого свайпа.
            self?.updateHeaderPosition()
        }
    }
}
