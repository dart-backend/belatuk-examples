# Change Log

## 6.1.0

### Breaking changes in 6.1.0

* **Breaking:** `bin/prod.dart` runs in production when `ANGEL_ENV` is not set, as `angel3_production` 10.3 does, so it does not serve GraphiQL or the files of `web/`. Use `bin/dev.dart`, or set `ANGEL_ENV=development`, to have them
* **Breaking:** `ANGEL_ENV` must be set in the environment of the process. One in `config/.env` no longer chooses the configuration file

### New in 6.1.0

* Requires Dart 3.14 or later, and the latest versions of its packages, with version 9 of the GraphQL packages
* The routes have tests, run with `dart test`

### Fixes in 6.1.0

* **Server:** `bin/prod.dart` uses `config/production.yaml` when `ANGEL_ENV` is not set. With `angel3_production` 10.3 it runs in production mode by default, but the configuration was the development one
* **Home page:** The link to GraphiQL is only shown when GraphiQL is served
* **Server:** The README and the comments tell to run `bin/prod.dart` with `-j 1`, as each instance of the server has its own data in memory
* **GraphQL:** The `hero` query works when the `appears_in` of a character is missing or not a list, where it failed for everyone
* **GraphQL:** The `hero` query can return a droid, where it failed as it could not tell it from a human
* **GraphQL:** The `hero` query with an `ep` of `null` returns any hero, as without it, where it returned none
* **Configuration:** Removed the `jwt_secret` keys, which nothing used. Do not use them in an app, as they are public

## 6.0.0

### Breaking changes in 6.0.0

* **Breaking:** Requires Dart 3.13 or later, and uses Angel3 10 (`angel3_*` ^10.0.0)

### Fixes in 6.0.0

* **Server:** Runs without `dart:mirrors`, so `bin/prod.dart` can be compiled with `dart compile exe`, as it needs no reflector

## 5.1.0

* Required Dart >= 3.9.x
* Updated lints to 6.x.x

## 5.0.0

* Required Dart >= 3.x.x
* Upgrade to Angel3 8.x.x

## 4.0.0

* Required Dart >= 2.18.x
* Upgrade to Angel3 7.x.x

## 3.0.0

* Updated to Angel3 version 6
* Updated to SDK 2.16.x

## 2.1.0

* Upgraded from `pedantic` to `lints` linter
* Fixed NNBD issues
* Refactored the code into recommended project structure

## 2.0.0

* Migrated to support Dart SDK 2.12.x NNBD

## 1.0.0

* Initial version
