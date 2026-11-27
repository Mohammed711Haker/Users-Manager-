# Users Manager (Flutter + SQLite)

A small app that stores users (name and age) in a local SQLite database and supports the four basic operations: create, read, update and delete.

> **Status:** learning project for local databases in Flutter. The interface is in Arabic.

## Features

- List all saved users, with an empty-state message
- Add a user with a name and age
- Edit a user (pencil icon) and delete one (trash icon, with a confirmation dialog)
- Data persists on the device between launches

## Tech stack

Flutter, [`sqflite`](https://pub.dev/packages/sqflite), [`path`](https://pub.dev/packages/path)

## How the data is stored

`lib/db_helper.dart` opens a database file named `user_data.db` and creates one table:

```sql
CREATE TABLE users (id INTEGER PRIMARY KEY AUTOINCREMENT, nama TEXT, umur INTEGER)
```

`UserModel` converts between objects and database maps (`toMap` / `fromMap`).

## Run

```bash
flutter pub get
flutter run
```

On desktop, `sqflite` needs `sqflite_common_ffi`; the app is intended for Android and iOS.
