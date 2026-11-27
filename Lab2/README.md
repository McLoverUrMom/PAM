# Лабораторная работа № 2 — задания 1 и 2

## Цель

Подготовить основу Flutter-приложения EventHub и настроить тему Material 3.

## Условие задания

Задание 1: создать Flutter-проект по теме, выбранной в первой лабораторной работе; организовать исходный код в `lib/screens/`, `lib/widgets/` и `lib/data/`; сохранить результат в Git.

Задание 2: задать тему Material 3 через `ThemeData` и `ColorScheme.fromSeed`, подобрав основной цвет под тему приложения. Следующие задания методички (экраны, формы и навигация) здесь не реализуются.

## Реализация

Проект находится в `eventhub/`. `lib/main.dart` запускает приложение и задаёт тему с фиолетовым seed-цветом `#6750A4`. `screens/home_screen.dart` содержит стартовый экран, `widgets/app_intro.dart` — отдельный виджет приветствия, использующий цвета из `Theme.of(context).colorScheme`, а `data/app_info.dart` — общие текстовые данные. Тест проверяет запуск экрана и применение темы.

## Запуск

Требуется установленный Flutter SDK. Из папки `Lab2/eventhub`:

```powershell
flutter pub get
flutter devices
flutter run -d chrome
```

Если подключён телефон или запущен эмулятор, вместо `chrome` укажите идентификатор устройства из `flutter devices`. Для проверки кода:

```powershell
flutter analyze
flutter test
```
