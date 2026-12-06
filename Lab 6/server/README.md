# EventHub API

Dart/Shelf-сервер итогового проекта. Общая инструкция запуска и демонстрации находится в [README лабораторной № 6](../README.md).

## Запуск

```powershell
dart pub get
$env:PORT = '8096'
dart run bin/server.dart
```

Сервер создаёт SQLite-базу `app.db` при первом запуске. Проверка доступности: `GET http://127.0.0.1:8096/health` возвращает `{"status":"ok"}`. Для демонстрационного наполнения при работающем сервере выполните:

```powershell
dart run bin/seed_demo.dart http://127.0.0.1:8096
```

## Основные маршруты

- `POST /auth/register`, `POST /auth/login`, `GET /me` — учётная запись и JWT.
- `GET/POST /events`, `GET/PUT/DELETE /events/{id}` — события.
- `GET/POST /tickets`, `GET/PUT/DELETE /tickets/{id}` — билеты.
- `POST /files`, `GET /files/{id}` — загрузка и получение изображений.
- `GET/POST /notes` — пример сущности из учебного backend.

Маршруты данных требуют заголовок `Authorization: Bearer <token>`. Списки возвращают `items`, `page`, `limit`, `total` и поддерживают `search`. Данные пользователя изолированы по его ID. Билеты включают сведения о связанном событии, чтобы клиент мог показать их независимо от страницы афиши.

Настройки `JWT_SECRET` по умолчанию и CORS подходят только для локальной учебной демонстрации. При переносе приложения в публичную сеть их нужно изменить.
