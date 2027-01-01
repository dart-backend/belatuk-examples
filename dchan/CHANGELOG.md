# Change Log

## 6.1.0

### Breaking changes in 6.1.0

* **Breaking:** Requires PostgreSQL 16 or later, as `angel3_orm_postgres` 10.3 does
* **Breaking:** `bin/migrate.dart` uses `config/production.yaml` when `ANGEL_ENV` is not set, as `bin/prod.dart` does, where it used `config/development.yaml`. Set `ANGEL_ENV=development` to migrate a separate development database
* **Breaking:** `bin/migrate.dart` only runs `refresh`, `reset` and `rollback`, which delete data, when `ANGEL_ENV` is set
* **Breaking:** Run `dart bin/migrate.dart up` when upgrading an existing board, so that its posts can be longer than 255 characters
* **Breaking:** `ANGEL_ENV` must be set in the environment of the process. One in `config/.env` no longer chooses the configuration file
* **Breaking:** The password of the database is read from `DCHAN_DB_PASSWORD`, in the environment or `config/.env`, as the one in `config/default.yaml` was public. Change the password of a database that uses it
* **Breaking:** `DCHAN_HASH_SECRET` is required in production. The hashes of users are keyed with it, so that a password cannot be guessed from its hash. The hash of every user changes, and their earlier posts keep the former one
* **Breaking:** Each instance of the server opens 5 connections to the database at most, where it was 20. Set `max_connections` in `config/default.yaml` to change it

### New in 6.1.0

* Requires Dart 3.14 or later, and the latest versions of its packages
* `DCHAN_DB_HOST` sets the host of the database, as for a container. The README tells how to run the example with Docker
* The routes have tests, run with `dart test`

### Fixes in 6.1.0

* **Server:** `bin/prod.dart` uses `config/production.yaml` when `ANGEL_ENV` is not set. With `angel3_production` 10.3 it runs in production mode by default, but the configuration was the development one
* **Server:** `bin/prod.dart` is compiled to a native executable with `dart build cli`, as `dart compile exe` does not support the SQLite library that `angel3_migration_runner` depends on
* **Migrations:** `bin/migrate.dart` and `bin/prod.dart` use the same database, and the migration prints which configuration it uses
* **Posts:** HTML in a post is shown as text, and the links of its Markdown are sanitized, so a post can no longer run scripts in the browsers of its readers
* **Uploads:** Only known image, audio and video files keep their extension and are shown in a post. Any other file, such as an HTML page or an SVG image, is saved as `.bin` and can only be downloaded, so it cannot run scripts on the board. Those uploaded before are downloaded too, rather than opened
* **Uploads:** A post can have 100 MB of files, where it was 10 MB
* **Users:** The page of a user whose hash has a NUL character (`%00`) is a 404, where it was a 500
* **Posts:** A post is only saved if all of its files are, where one that failed left the post without them
* **Posts:** A form that is refused keeps its text, and the post it replies to, where the reply could become a new thread
* **Posts:** A reply to a comment is added to its thread, where it was not shown anywhere, and a reply to a post that does not exist is a 400
* **Posts:** The replies to comments that were posted before are shown in their thread, and on the page of the comment
* **Posts:** A text or a file name with a NUL character is a 400, as PostgreSQL cannot store it
* **Dependencies:** `crypto`, `http_parser` and `path`, which the example uses, are declared
* **Posts:** A form that cannot be read is a 400, where it was a server error
* **Uploads:** A file name longer than 255 characters is a 400, where the post was saved without its file
* **Posts:** A post can have 10,000 characters, where more than 255 was a server error, and the lists of posts show the first 200
* **Posts:** A reply to a post whose number is not valid is a 400, where it became a new thread
* **Server:** The board index no longer writes the posts to the log
* **Posts:** A post without text or a file is a 400, and a post of text only no longer gets an empty attachment
* **Pages:** Posts show their date, user, images, audio and video, and the links of the board and of a user's posts work. The templates could not read these without a reflector
* **Docker:** The image can be built with `docker build` in this directory, where it failed as the example is part of a pub workspace, and does not include `web/uploads`

## 6.0.0

### Breaking changes in 6.0.0

* **Breaking:** Requires Dart 3.13 or later, and uses Angel3 10 (`angel3_*` ^10.0.0)

### Fixes in 6.0.0

* **Server:** Runs without `dart:mirrors`, so `bin/prod.dart` can be compiled with `dart compile exe`, as it needs no reflector
* **Posts:** Posting works with Angel3 10, as the ORM runs through `PostgreSqlExecutor` over the pool of connections; `PostgreSqlPoolExecutor` of `angel3_orm_postgres` 10.0.1 fails to insert

## 5.1.0

* Required Dart >= 3.9.x
* Updated lints to 6.x.x

## 5.0.0

* Upgrade to Angel3 8.x.x
* Required Dart >= 3.x.x
* Updated to lints 4.x.x

## 4.0.0

* Upgrade to Angel3 7.x.x
* Required Dart >= 2.18.x

## 3.0.0

* Upgrade to Angel3 6.x.x
* Required Dart >= 2.16.x

## 2.1.0

* Upgraded to `package:lints` linter
* Updated to use `package:belatuk_pretty_logging`

## 2.0.1

* Updated `angel3` packages

## 2.0.0

* Migrated to `angel3` packages

## 1.0.0

* Initial version for Dart SDK 2.10.x and below
