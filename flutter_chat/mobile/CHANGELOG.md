# Change Log

## 6.1.0

### New in 6.1.0

* Requires Dart 3.14 or later (Flutter 3.50 or later), and the latest versions of its packages
* The states of the connection have a widget test

### Fixes in 6.1.0

* **App:** Leaving the chat screen no longer fails with `Tried to modify a provider while the widget tree was building`, and a connection that is made or fails after that is ignored

## 6.0.0

### Breaking changes in 6.0.0

* **Breaking:** Requires Dart 3.13 or later, and uses Angel3 10 (`angel3_*` ^10.0.0)

### Fixes in 6.0.0

* **App:** Starts, where it failed with `No ProviderScope found`, and its connection state is a Riverpod 3 `Notifier`
* **Tests:** The widget test tests the app, where it was Flutter's counter template

## 5.1.0

* Required Dart >= 3.9.x

## 5.0.0

* Required Dart >= 3.0.x
* Updated to Angel3 8.x.x

## 4.0.0

* Required Dart >= 2.18.x
* Updated to Angel3 7.x.x
* Replaced `statemachine` with `flutter_riverpod` package

## 3.0.0

* Updated to Angel3 6.x.x
* Updated to SDK 2.16.x

## 2.0.0

* Migrated to `angel3_` packages
* Migrated to Dart 2.12.x with NNBD support
* Replaced `state_machine` with `statemachine` package

## 1.0.0

* Initial version for Dart SDK 2.10.x and below
