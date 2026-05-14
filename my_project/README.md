# IoT Flutter Lab 5

## Що реалізовано

- Підключено API через пакет `http`.
- Дані пристроїв завантажуються з API і показуються через `FutureBuilder`.
- Додано офлайн-фолбек: якщо API недоступне, аплікація показує локальний кеш.
- Дані користувача та пристроїв зберігаються локально.
- Логіка автологіну працює через збережену сесію.
- Додано токен-сховище в secure storage (Bearer token для API-запитів).

## Архітектура

- `RemoteUserRepository` і `RemoteDeviceRepository`: робота з API.
- `SyncUserRepository` і `SyncDeviceRepository`: online-first + fallback на local.
- `LocalUserRepository` і `LocalDeviceRepository`: локальне збереження.
- `TokenStorage`: локальне збереження токена.

## Запуск

1. Встановити залежності:

    flutter pub get

2. Створити локальний env файл:
    - скопіювати `.env.example` в `.env`
    - заповнити `API_BASE_URL` та `API_TOKEN`

3. Запуск (без `--dart-define`):

    flutter run

4. Або, за потреби, запуск через dart-define:

    flutter run --dart-define=API_BASE_URL=https://dummyjson.com

## Де вставляти токени

В цьому проєкті токен можна задати у `.env` (`API_TOKEN`) або зберігати після входу через `TokenStorage`.

Якщо у вашого бекенда є фіксований токен, можна передати його 3 способами:

1. У `.env` файлі (рекомендовано для локальної розробки).

2. Через `--dart-define`, наприклад:

    flutter run --dart-define=API_BASE_URL=https://your-api.com --dart-define=API_TOKEN=your_token_here

3. Або зберігати токен після логіну (вже реалізовано через `TokenStorage`).

Якщо хочете використовувати `API_TOKEN` з dart-define, додайте в `ApiClient`:

- `static const String _apiToken = String.fromEnvironment('API_TOKEN');`
- в `_headers(...)` підставляйте `_apiToken`, якщо переданий runtime-токен відсутній.

## Firebase: як створити і підключити

### 1) Створення проєкту

1. Відкрити Firebase Console.
2. Створити новий проект.
3. Увімкнути потрібні сервіси:
    - Authentication (Email/Password)
    - Cloud Firestore

### 2) Підключення Flutter app через FlutterFire

1. Встановити CLI:

    dart pub global activate flutterfire_cli

2. В корені Flutter-проєкту виконати:

    flutterfire configure

3. Команда згенерує `lib/firebase_options.dart` і налаштує платформи.

### 3) Android

1. У Firebase додати Android app з package name з `android/app/build.gradle.kts`.
2. Завантажити `google-services.json` в `android/app/`.
3. Переконатись, що google-services plugin підключений.

### 4) iOS

1. У Firebase додати iOS app з Bundle ID з Xcode.
2. Завантажити `GoogleService-Info.plist` в `ios/Runner/`.
3. Відкрити `ios/Runner.xcworkspace` і перевірити, що plist доданий в таргет.

### 5) Ініціалізація в коді

У `main.dart` перед `runApp`:

- `WidgetsFlutterBinding.ensureInitialized();`
- `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);`

### 6) Де брати firebase токени

- Після входу через Firebase Auth:
    - `final token = await FirebaseAuth.instance.currentUser?.getIdToken();`
- Цей токен використовуйте як Bearer у вашому API.

## Перевірка офлайн режиму

1. Запустити застосунок онлайн і дочекатися завантаження списків.
2. Вимкнути інтернет на девайсі/емуляторі.
3. Перезапустити аплікацію.
4. Має відобразитися локально збережений профіль і список пристроїв.
