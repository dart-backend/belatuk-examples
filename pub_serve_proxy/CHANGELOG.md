# Change Log

## 6.1.0

### Breaking changes in 6.1.0

* **Breaking:** The proxy to the development server needs `ANGEL_ENV=development`, as `angel3_production` 10.3 runs in production mode by default

### New in 6.1.0

* Requires Dart 3.14 or later, and the latest versions of its packages
* The example has tests, run with `dart test`

### Fixes in 6.1.0

* **README:** The commands use `dart run`, as the SDK no longer has a `pub` command
* **Proxy:** The query of a request is sent to the development server, and one that is not running is a 502, as of `angel3_proxy` 10.2

## 6.0.0

### Breaking changes in 6.0.0

* **Breaking:** Requires Dart 3.13 or later, and uses Angel3 10 (`angel3_*` ^10.0.0)

## 5.1.0

* Required Dart >= 3.9.x
* Updated lints to 6.x.x

## 5.0.0

* Upgrade to Angel3 8.x.x
* Required Dart >= 3.x.x

## 4.0.0

* Upgrade to Angel3 7.x.x
* Required Dart >= 2.18.x

## 3.0.0

* Updated to Angel3 6.x.x
* Updated to SDK 2.16.x

## 2.1.0

* Upgraded from `pedantic` to `lints` linter
* Updated README

## 2.0.0

* Migrated to `angel3` packages

## 1.0.0

* Initial version for Dart SDK 2.10.x and below
