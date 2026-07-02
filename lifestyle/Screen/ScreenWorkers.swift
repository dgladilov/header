//
//  ScreenWorkers.swift
//  lifestyle
//

import Foundation
import UIKit
import Combine

// MARK: - Header source (внешняя Combine-подписка)

@MainActor
protocol HeaderProviding {
    var statePublisher: AnyPublisher<HeaderState, Never> { get }
}

enum HeaderBehavior {
    /// Через задержку приходит загруженное состояние.
    case loads
    /// Источник молчит — header остаётся `.collapsed`. Контент таблицы независимо рисуется.
    case staysCollapsed
}

@MainActor
final class HeaderWorker: HeaderProviding {

    private let subject = CurrentValueSubject<HeaderState, Never>(.collapsed)
    private let behavior: HeaderBehavior

    init(behavior: HeaderBehavior = .loads) {
        self.behavior = behavior
    }

    var statePublisher: AnyPublisher<HeaderState, Never> {
        subject.eraseToAnyPublisher()
    }

    func start() {
        switch behavior {
        case .staysCollapsed:
            // Ничего не эмитим. У подписчиков уже есть начальное `.collapsed`
            // из CurrentValueSubject — экран останется в свёрнутом виде.
            return
        case .loads:
            // Первичная загрузка с ощутимой задержкой — контент таблицы за это
            // время успевает подгрузиться независимо.
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [subject] in
                subject.send(.loaded(HeaderModel(
                    balance: "12 480 ₽",
                    actions: [
                        QuickAction(title: "Оплатить", color: .systemBlue),
                        QuickAction(title: "QR", color: .systemPurple),
                        QuickAction(title: "Авто", color: .systemOrange),
                        QuickAction(title: "Поездка", color: .systemTeal)
                    ]
                )))

                // Асинхронное дообновление: баланс уточнился, экшены расширились.
                // Демонстрирует, что подписчик получает несколько эмишенов подряд.
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [subject] in
                    subject.send(.loaded(HeaderModel(
                        balance: "12 743 ₽",
                        actions: [
                            QuickAction(title: "Оплатить", color: .systemBlue),
                            QuickAction(title: "QR", color: .systemPurple),
                            QuickAction(title: "Авто", color: .systemOrange),
                            QuickAction(title: "Поездка", color: .systemTeal),
                            QuickAction(title: "Инвест", color: .systemGreen)
                        ]
                    )))
                }
            }
        }
    }
}

// MARK: - Структура экрана

@MainActor
protocol ScreenStructureProviding {
    func fetch(completion: @escaping @MainActor ([WidgetPlaceholder]) -> Void)
}

@MainActor
final class ScreenStructureWorker: ScreenStructureProviding {

    func fetch(completion: @escaping @MainActor ([WidgetPlaceholder]) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            completion([
                WidgetPlaceholder(key: WidgetKey(raw: "banner.summer"),
                                  type: .banner,
                                  source: WidgetSource(endpoint: "/banners/summer")),
                WidgetPlaceholder(key: WidgetKey(raw: "quickActions"),
                                  type: .quickActions,
                                  source: WidgetSource(endpoint: "/quick-actions")),
                WidgetPlaceholder(key: WidgetKey(raw: "title.top"),
                                  type: .sectionTitle("Топ-предложения"),
                                  source: WidgetSource(endpoint: "")),
                WidgetPlaceholder(key: WidgetKey(raw: "topOffers"),
                                  type: .topOffers,
                                  source: WidgetSource(endpoint: "/offers/top")),
                WidgetPlaceholder(key: WidgetKey(raw: "title.products"),
                                  type: .sectionTitle("Товары для вас"),
                                  source: WidgetSource(endpoint: "")),
                WidgetPlaceholder(key: WidgetKey(raw: "products"),
                                  type: .products,
                                  source: WidgetSource(endpoint: "/products/personal")),
                WidgetPlaceholder(key: WidgetKey(raw: "title.delivery"),
                                  type: .sectionTitle("Доставка от 15 минут"),
                                  source: WidgetSource(endpoint: "")),
                WidgetPlaceholder(key: WidgetKey(raw: "delivery"),
                                  type: .delivery,
                                  source: WidgetSource(endpoint: "/delivery/quick")),
                WidgetPlaceholder(key: WidgetKey(raw: "title.benefits"),
                                  type: .sectionTitle("Выгода от Купера"),
                                  source: WidgetSource(endpoint: "")),
                WidgetPlaceholder(key: WidgetKey(raw: "benefits"),
                                  type: .benefits,
                                  source: WidgetSource(endpoint: "/benefits")),
                WidgetPlaceholder(key: WidgetKey(raw: "reload.button"),
                                  type: .reloadButton("Обновить контент"),
                                  source: WidgetSource(endpoint: "")),
                WidgetPlaceholder(key: WidgetKey(raw: "title.services"),
                                  type: .sectionTitle("Сервисы Сбера"),
                                  source: WidgetSource(endpoint: "")),
                WidgetPlaceholder(key: WidgetKey(raw: "services"),
                                  type: .topOffers,
                                  source: WidgetSource(endpoint: "/services")),
                WidgetPlaceholder(key: WidgetKey(raw: "title.recommended"),
                                  type: .sectionTitle("Рекомендуем"),
                                  source: WidgetSource(endpoint: "")),
                WidgetPlaceholder(key: WidgetKey(raw: "recommended"),
                                  type: .products,
                                  source: WidgetSource(endpoint: "/recommended")),
                WidgetPlaceholder(key: WidgetKey(raw: "title.pharmacy"),
                                  type: .sectionTitle("Аптека"),
                                  source: WidgetSource(endpoint: "")),
                WidgetPlaceholder(key: WidgetKey(raw: "pharmacy"),
                                  type: .delivery,
                                  source: WidgetSource(endpoint: "/pharmacy")),
                WidgetPlaceholder(key: WidgetKey(raw: "title.travel"),
                                  type: .sectionTitle("Путешествия"),
                                  source: WidgetSource(endpoint: "")),
                WidgetPlaceholder(key: WidgetKey(raw: "travel"),
                                  type: .topOffers,
                                  source: WidgetSource(endpoint: "/travel")),
                WidgetPlaceholder(key: WidgetKey(raw: "banner.penultimate"),
                                  type: .banner,
                                  source: WidgetSource(endpoint: "/banners/penultimate")),
                WidgetPlaceholder(key: WidgetKey(raw: "banner.final"),
                                  type: .banner,
                                  source: WidgetSource(endpoint: "/banners/final"))
            ])
        }
    }
}

// MARK: - Контент виджетов

@MainActor
protocol WidgetContentProviding {
    func startNewCycle()
    func fetch(for placeholder: WidgetPlaceholder,
               completion: @escaping @MainActor (Result<WidgetContent, Error>) -> Void)
}

@MainActor
final class WidgetContentWorker: WidgetContentProviding {

    enum WorkerError: Error { case noContent }

    private var version = 0

    func startNewCycle() {
        version += 1
    }

    func fetch(for placeholder: WidgetPlaceholder,
               completion: @escaping @MainActor (Result<WidgetContent, Error>) -> Void) {

        let delay = Double.random(in: 0.6...2.0)
        let v = version

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            // Суффикс делает видимой смену данных при reload.
            let suffix = v == 0 ? "" : " · v\(v)"

            switch placeholder.type {
            case .reloadButton:
                completion(.failure(WorkerError.noContent))

            case .banner where placeholder.key.raw == "banner.final":
                completion(.success(.banner(BannerModel(
                    title: "Оформи СберПрайм",
                    subtitle: "Бесплатная доставка и кешбэк" + suffix,
                    accent: .systemIndigo,
                    actionTitle: "Попробовать месяц"
                ))))

            case .banner where placeholder.key.raw == "banner.penultimate":
                completion(.success(.banner(BannerModel(
                    title: "Пригласи друга",
                    subtitle: "И получите по 500 бонусов" + suffix,
                    accent: .systemPink,
                    actionTitle: "Позвать друга"
                ))))

            case .banner:
                completion(.success(.banner(BannerModel(
                    title: "Летний сезон с мороженым",
                    subtitle: "«Коровка из Кореновки» в Самокате" + suffix,
                    accent: .systemBlue,
                    actionTitle: "Подробнее"
                ))))

            case .quickActions:
                completion(.success(.quickActions([
                    QuickAction(title: "Авто и Права", color: .systemRed),
                    QuickAction(title: "Здоровье", color: .systemGreen),
                    QuickAction(title: "Спорт", color: .systemPurple),
                    QuickAction(title: "Путешествия", color: .systemTeal)
                ])))

            case .sectionTitle(let text):
                completion(.success(.sectionTitle(text)))

            case .topOffers where placeholder.key.raw == "services":
                completion(.success(.tiles([
                    TileModel(title: "СберЗдоровье", subtitle: "Онлайн-врачи" + suffix, color: .systemGreen),
                    TileModel(title: "СберЛогистика", subtitle: "Доставка" + suffix, color: .systemBlue)
                ])))

            case .topOffers where placeholder.key.raw == "travel":
                completion(.success(.tiles([
                    TileModel(title: "Отели", subtitle: "От \(1500 + v * 300) ₽/ночь", color: .systemCyan),
                    TileModel(title: "Билеты", subtitle: "Кешбэк до \(10 + v * 2)%", color: .systemOrange)
                ])))

            case .topOffers:
                completion(.success(.tiles([
                    TileModel(title: "До \(35 + v * 5)% бонусами",
                              subtitle: "СберЗдоровье",
                              color: .systemTeal),
                    TileModel(title: "Спасибо",
                              subtitle: "за покупки" + suffix,
                              color: .systemGreen)
                ])))

            case .products where placeholder.key.raw == "recommended":
                completion(.success(.tiles([
                    TileModel(title: "Умная лампа", subtitle: "\(990 + v * 100) ₽", color: .systemYellow),
                    TileModel(title: "Робот-пылесос", subtitle: "\(17990 + v * 500) ₽", color: .systemGray2),
                    TileModel(title: "Кофемашина", subtitle: "\(24990 + v * 500) ₽", color: .systemBrown)
                ])))

            case .products:
                completion(.success(.tiles([
                    TileModel(title: "Внешний аккумулятор",
                              subtitle: "\(1290 + v * 100) ₽",
                              color: .systemGray5),
                    TileModel(title: "Наушники EARBOT",
                              subtitle: "\(2990 + v * 100) ₽",
                              color: .systemGray4),
                    TileModel(title: "Колонка Snap",
                              subtitle: "\(3490 + v * 100) ₽",
                              color: .systemGray3)
                ])))

            case .delivery where placeholder.key.raw == "pharmacy":
                completion(.success(.tiles([
                    TileModel(title: "Витамины", subtitle: "от 299 ₽", color: .systemMint),
                    TileModel(title: "Маски", subtitle: "от 99 ₽", color: .systemBlue)
                ])))

            case .delivery:
                completion(.success(.tiles([
                    TileModel(title: "Свежие фрукты",
                              subtitle: "от 199 ₽",
                              color: .systemPink),
                    TileModel(title: "Готовая еда",
                              subtitle: "от 249 ₽",
                              color: .systemOrange)
                ])))

            case .benefits:
                completion(.success(.tiles([
                    TileModel(title: "Кешбэк до 20%",
                              subtitle: "в Купере",
                              color: .systemIndigo)
                ])))
            }
        }
    }
}
