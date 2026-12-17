# Журнал курьера

Личный журнал курьера, который развозит французские хот-доги и другие товары по продуктовым магазинам Талдыкоргана.
Курьер отмечает, какой товар и сколько штук он **продал** и сколько **заменил** (старые на свежие) в каждом магазине,
а приложение считает прибыль и строит отчёты за день, неделю, месяц или любой период.

Swift + UIKit, интерфейс полностью в Storyboard (Auto Layout), без SwiftUI.

**Автор:** Нурали Муратов (индивидуальный проект).

## Скриншоты

Сняты на iPhone 16e (самый маленький iPhone из доступных симуляторов).

| Вход | Регистрация | Загрузка | Ошибка сети |
|---|---|---|---|
| ![Вход](screenshots/login.png) | ![Регистрация](screenshots/signup.png) | ![Загрузка](screenshots/loading.png) | ![Ошибка](screenshots/error.png) |

| Магазины (из API) | Нет сети, свои магазины | Магазин | Новая запись |
|---|---|---|---|
| ![Магазины](screenshots/stores.png) | ![Нет сети](screenshots/offline.png) | ![Магазин](screenshots/store_detail.png) | ![Новая запись](screenshots/entry.png) |

| Новый магазин | Отчёт | Настройки | Товары |
|---|---|---|---|
| ![Новый магазин](screenshots/add_store.png) | ![Отчёт](screenshots/report.png) | ![Настройки](screenshots/settings.png) | ![Товары](screenshots/products.png) |

| Новый товар |
|---|
| ![Новый товар](screenshots/product_form.png) |

## Публичный API

Документация: [Overpass API](https://wiki.openstreetmap.org/wiki/Overpass_API), [язык запросов Overpass QL](https://wiki.openstreetmap.org/wiki/Overpass_API/Overpass_QL).

**Overpass API (OpenStreetMap)**: `https://overpass-api.de/api/interpreter`, запасной сервер `lz4.overpass-api.de`.
Ключ не нужен. Запрос ищет `shop=supermarket|convenience|grocery` в радиусе 7 км от центра Талдыкоргана:

```
[out:json][timeout:50];
(nwr["shop"~"supermarket|convenience|grocery"](around:7000,45.0156,78.3739););
out tags center;
```

Ответ декодируется через `Codable` (`OverpassResponse`), а теги с двоеточием (`addr:street`, `addr:housenumber`, `opening_hours`)
читаются через `CodingKeys`. Последний удачный ответ сохраняется в кэш, поэтому, если сервер не отвечает,
показываются магазины из кэша. Если магазина нет в OSM, курьер добавляет его сам. Такой магазин хранится на телефоне с меткой «добавлен вами».

## Swift-пакеты

| Пакет | Версия | Зачем |
|---|---|---|
| [DGCharts](https://github.com/ChartsOrg/Charts) | 5.1.0 | Столбчатый график продаж на экране «Отчёт». Это самая известная библиотека графиков для UIKit: работает с обычным `UIView` (в Storyboard это view с классом `BarChartView`), поддерживается через SPM и умеет подписи и анимацию. Встроенный Swift Charts работает только со SwiftUI, а он в проекте запрещён. |

## Экраны и навигация

- **Вход / Регистрация**: локальный аккаунт, по желанию вход по Face ID. Переход между экранами через push в `UINavigationController`.
- **UITabBarController** с тремя вкладками:
  1. **Магазины**: `UITableView` с кастомной ячейкой `StoreCell`, поиск (`UISearchBar`), фильтр (`UISegmentedControl`), сводка за сегодня.
     - push → **Магазин** (детальный экран): адрес, часы работы, итоги за месяц, история записей (`DeliveryCell`), кнопка «на карте».
       - модально → **Новая запись**: выбор товара (`UIButton` с `UIMenu`), `UIDatePicker`, два `UIStepper`, расчёт прибыли «на лету». **Возвращает данные через делегат** `DeliveryFormDelegate`.
     - модально «+» → **Новый магазин**: **возвращает данные через замыкание** `onSave`.
  2. **Отчёт**: период день/неделя/месяц/свой, итоги, график (DGCharts), лучшие магазины (`UIProgressView`).
  3. **Настройки**: `UISwitch` «вычитать замену», Face ID, выход.
     - push → **Товары**: список товаров (`ProductCell`), свайп влево удаляет товар.
       - модально «+» или нажатие на товар → **Новый товар / Изменить товар**: название, цена, себестоимость. **Возвращает данные через замыкание** `onSave`.

## Как выполнены требования

| Требование | Где |
|---|---|
| Реальные данные из публичного API | `Services/OverpassService.swift` |
| URLSession + Codable + CodingKeys | `OverpassService`, `Models/OverpassResponse.swift` |
| Обновление UI на главном потоке | `await MainActor.run { … }` в `StoresViewController.loadStores()` |
| Состояния загрузки и ошибки | `Models/LoadState.swift` (loading / loaded / offline / failed), `StoresViewController.render()`, кнопка «Повторить» |
| Сеть отделена от контроллеров | протокол `StoreService`, сервисы создаются в `AppEnvironment` |
| Список / детали / экран с возвратом данных | Магазины → Магазин → Новая запись (delegate) и Новый магазин (closure) |
| Push, TabBar, модальные окна | Storyboard-сегвеи `showStore` (show), `showEntry` и `showAddStore` (present modally) |
| SPM-пакет | [DGCharts](https://github.com/ChartsOrg/Charts) 5.1.0, `Package.resolved` в репозитории |
| ≥ 5 стандартных UI-компонентов | UITableView, UISearchBar, UISegmentedControl, UIStepper, UIDatePicker, UISwitch, UIProgressView, UIActivityIndicatorView, UITextField |
| Кастомная ячейка | `Views/StoreCell.swift`, `Views/DeliveryCell.swift`, `Views/ProductCell.swift` |
| Auto Layout только в Storyboard | `Base.lproj/Main.storyboard`, в коде констрейнтов нет |
| Иконка и экран запуска | `Assets.xcassets/AppIcon.appiconset`, `Base.lproj/LaunchScreen.storyboard` |
| Без force unwrap, struct по умолчанию | модели — `struct`; `class` только там, где нужен (контроллеры, сервисы) |
| Нет предупреждений | сборка проходит с 0 warnings |
| Нет ключей API в коде | Overpass открытый, пароль хранится как SHA-256 в Keychain |
| Контроллеры < 300 строк | самый большой — `StoresViewController` (~190 строк) |

## Архитектура

```
CourierJournal/
├── App/          AppDelegate, SceneDelegate (переключает экран входа ↔ основной экран)
├── Models/       Store, Product, Delivery, AppSettings, LoadState, ReportPeriod, OverpassResponse
├── Services/     OverpassService, DeliveryStorage (JSON в Documents), AuthService,
│                 KeychainHelper, BiometricService, ReportBuilder, AppEnvironment
├── Theme/        цвета из Assets, внешний вид навбара и таббара, форматтеры (₸, шт, даты)
├── Views/        StoreCell, DeliveryCell, ProductCell, PaddedTextField, PillLabel
└── Controllers/  10 экранов
```

- **Хранение**: записи, свои магазины и товары лежат в JSON-файлах в `Documents`, у каждого пользователя свои файлы.
- **Товары**: у каждого товара своя цена и себестоимость. В записи сохраняются название и цена на момент продажи,
  поэтому, если потом поменять цену или удалить товар, старые отчёты не изменятся.
- **Авторизация**: протокол `AuthService` с локальной реализацией `LocalAuthService`. Чтобы подключить Firebase,
  достаточно написать `FirebaseAuthService: AuthService` и поменять одну строку в `AppEnvironment`.
- **Отчёты**: чистая структура `ReportBuilder` без UIKit. Она группирует записи: день — по магазинам,
  неделя — по дням, месяц — по неделям.
- **Прибыль**: `продано × (цена − себестоимость) − замена × себестоимость` по цене товара из записи
  (вычитание замены отключается в настройках).

## Запуск

1. Открыть `CourierJournal.xcodeproj` в Xcode 16+ (Xcode сам скачает DGCharts через SPM).
2. Выбрать симулятор iPhone и нажать Run.
3. Зарегистрировать локальный аккаунт.

Экран ошибки можно показать без отключения интернета: в схеме (Edit Scheme → Run → Arguments)
добавить аргумент `-simulateOffline` (работает только в Debug-сборке).

> Overpass — бесплатный общий сервер. В часы нагрузки ответ может идти до минуты или прийти с ошибкой 502/504.
> Тогда приложение пробует запасной сервер, а если не отвечает и он, берёт магазины из кэша.
> Если кэша ещё нет, но есть магазины, добавленные вручную, они показываются с красной плашкой «OpenStreetMap не ответил»
> и кнопкой «Повторить». Полный экран ошибки появляется, только когда показать совсем нечего.
