# AGENTS.md

Контекст проекта для ИИ-ассистентов (Claude Code, Codex, Cursor и др.), которые помогают команде писать код. Файл ведём вместе: если меняются договорённости, правим его.

## Язык

- Всегда отвечай пользователю на русском языке.
- Контекст для ассистента (этот `AGENTS.md`, заметки, планы, описания) пиши на русском.

## Проект

**Starosta** — iOS/iPadOS-приложение на SwiftUI: расписание, посещаемость и инструменты старосты учебной группы. Один таргет `Starosta`, одна схема `Starosta`, bundle ID `VKed.Starosta`. Тестовых таргетов пока нет.

## Дизайн

Макеты приложения лежат в Figma: https://www.figma.com/design/2JaTyusqAAj9oonEhqEqZw/%D0%9F%D0%B5%D1%82-%D0%BF%D1%80%D0%BE%D0%B5%D0%BA%D1%82?node-id=73-203

- `fileKey`: `2JaTyusqAAj9oonEhqEqZw`, стартовый узел `73:203` (в API Figma `-` в `node-id` заменяется на `:`).
- **Правило: при любой задаче, связанной с дизайном или функциональностью приложения, первым делом читать страницу «📐 Спека для разработки» (узел `137:2323`, фрейм `138:2415`)** — до чтения отдельных экранов и до написания кода. Там: id экранов и компонентов, соответствие токенов системным цветам iOS, шрифты/отступы/скругления, SF Symbols, навигация, экраны, которых ещё нет, моковые данные, модель данных и правила для кода. Спека целиком большая — читать её через `get_screenshot` (крупно) или `get_metadata`/`get_design_context` по нужному разделу.
- Если спека расходится с экранами или с этим файлом — опираться на спеку и сообщить пользователю о расхождении.
- Страницы файла: `73:203` экраны, `73:204` компоненты и основы, `107:2153` user flow и карта экранов, `0:1` старые макеты (не срисовывать).
- Экраны по этому макету верстать на SwiftUI через Figma MCP: сначала навык `figma:figma-swiftui` / `figma:figma-design-to-code`, затем `get_design_context`.

## Команды

```sh
# Сборка под симулятор
xcodebuild -project Starosta.xcodeproj -scheme Starosta \
  -destination 'generic/platform=iOS Simulator' build

# Загрузка Swift-пакетов (Firebase)
xcodebuild -resolvePackageDependencies -project Starosta.xcodeproj
```

Линтер не настроен. Когда появится тестовый таргет: все тесты — `xcodebuild test -scheme Starosta -destination 'platform=iOS Simulator,name=<устройство>'`, один тест — добавить `-only-testing:<TestTarget>/<TestClass>/<testMethod>`.

## Архитектура и важные настройки сборки

- **Точка входа:** `StarostaApp` — `@main`-структура, подключает `final class AppDelegate` через `@UIApplicationDelegateAdaptor` (свойство `private`); он вызывает `FirebaseApp.configure()` при запуске.
- **Структура `Starosta/` (договорённость):** `App/` (точка входа, `AppSession`, `MainTabView`), `Models/` (простые `struct`/`enum` без импорта Firebase и SwiftUI), `Services/` (протоколы сервисов, `AppServices`, `Mock/` с моками и `MockData`), `DesignSystem/` (`Spacing`, `Radius`, `Components/`), `Features/<Экран>/`.
- **Правило: Firebase отделён от остального кода** (требование курса — чтобы базу можно было заменить своей). Экраны и модели не импортируют Firebase и работают только через протоколы `AuthService`, `ScheduleService`, `GroupService`, `AttendanceService` из `Services/Services.swift`. Реализации на Firestore класть в `Services/Firebase/` — только там `import FirebaseFirestore`/`FirebaseAuth`. Источник данных выбирается в одном месте: `.environment(\.services, .firebase)` в `StarostaApp` (для работы без сети — `.mock`). В `AppServices.firebase` все сервисы работают с Firestore. Документ Firestore переводится в модель через DTO и маппер, ошибки Firebase — в `ServiceError` с текстом для пользователя. Схема коллекций, правила Firestore и настройка консоли — в `docs/Firebase.md`; при изменении схемы обновлять и его. Экран получает сервисы через `@Environment(\.services)`, текущего пользователя — через `@Environment(AppSession.self)`. Какой корневой экран показать (вход, «Добро пожаловать», ожидание заявки, вкладки), решает `AppSession.stage` в `RootView`. 
- **Моки совпадают с макетами** (раздел 9 спеки): моковая неделя — 7–13 декабря 2026, `MockData.now` — 7 декабря, 11:15. Экраны берут время из `session.now` (сейчас это настоящее время), а не из `Date.now` напрямую.
- **Firebase** подключён через Swift Package Manager (`firebase-ios-sdk` 13.x, версии зафиксированы в `Package.resolved`). Подключённые продукты: `FirebaseAuth`, `FirebaseFirestore`. Новые продукты Firebase добавлять через ссылку на пакет в проекте Xcode, а не через отдельный `Package.swift`.
- **`GoogleService-Info.plist`** лежит в `Starosta/`, но внесён в `.gitignore`. Он нужен для `FirebaseApp.configure()`; не коммитить. После свежего клона его нужно скачать из консоли Firebase.
- **Синхронизируемые с файловой системой группы** (`PBXFileSystemSynchronizedRootGroup`): любой файл в `Starosta/` автоматически входит в таргет — править `project.pbxproj` для добавления исходников не нужно.
- **Изоляция акторов по умолчанию — `MainActor`** (`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`): типы и функции неявно `@MainActor`, если не помечены `nonisolated`. Учитывать это для фоновой работы и колбэков Firestore.
- Режим языка Swift 5.0; минимальная версия iOS 26.5; устройства — iPhone и iPad.

## Код и pull request

- **Один PR — одна фича** (расписание, журнал, онбординг…) **или одно архитектурное решение** (модели, сервисы, каркас приложения). Каждый PR собирается сам по себе. Большие PR не делать.
- **Комментарии — только для неочевидного поведения или документации** (например, ссылка на экран в Figma). Не пересказывать код.
- **Недоделки помечать `// TODO: ...`.**
- Код в рамках курса: `struct`/`enum`/`protocol`, `@State`/`@Binding`/`@Observable`/`@Environment`, `NavigationStack`, `async`/`await`. UIKit — только там, где без него никак.
- Сообщения коммитов на русском с префиксом `feat`, `fix`, `refactor`, `docs`, `chore`; без строк о соавторстве.
