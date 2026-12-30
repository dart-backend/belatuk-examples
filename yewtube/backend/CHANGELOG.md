# Change Log

## 6.1.0

### New in 6.1.0

* Requires Dart 3.14 or later, and the latest versions of its packages
* The routes have tests, run with `dart test`

### Fixes in 6.1.0

* **Uploads:** Only MP4, M4V, MPEG, Ogg, QuickTime, WebM, Matroska and AVI videos can be uploaded, and any other type is a 400. A file sent as `video/html` was saved as an HTML page, which could run scripts on the site. Files uploaded before that are not of these types are downloaded, rather than opened
* **Uploads:** A video can be 100 MB, where it was 10 MB
* **Uploads:** An upload that fails no longer leaves its file in `web/uploads`
* **Home page:** The videos are shown, where their address was `/uploads/null`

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

## 2.0.0

* Migrated to `angel3` packages

## 1.0.0

* Initial version for Dart SDK 2.10.x and below
