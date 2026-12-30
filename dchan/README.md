# dchan

A simple, anonymous text/multimedia board build with Angel3 framework

![screenshot](screenshots/screenshot.png)

Supports:

* Markdown
* Uploads
* Audio/video playback
* Image embedding
* User hashes instead of username/password

## Setup

### Build

1. Open a terminal and run:

    ```bash
    dart pub get
    ```

### Database (Postgresql)

PostgreSQL 16 or later is required.

1. Open `psql` terminal and run the following command:

    ```sql
        CREATE USER dchan PASSWORD 'Dchan@1970';
        CREATE DATABASE dchan_db OWNER dchan ENCODING 'UTF-8';
        GRANT ALL ON DATABASE  dchan_db TO dchan; 
    ```

2. To use different database, username or password, update `config/default.yaml` file

3. Run `dart bin/migrate.dart up` to generate the required tables in the database.

    Like `bin/prod.dart`, it uses `config/production.yaml` over `config/default.yaml`, unless the `ANGEL_ENV` environment variable is set. If `config/development.yaml` has a database of its own, create the tables that `bin/dev.dart` uses with `ANGEL_ENV=development dart bin/migrate.dart up`. Set `ANGEL_ENV` in the environment of the process, as one in `config/.env` does not choose the environment.

    The commands that delete data, `refresh`, `reset` and `rollback`, only run when `ANGEL_ENV` is set.

    When upgrading an existing board, run `dart bin/migrate.dart up` again: it lets posts be longer than 255 characters.

## For Development and Production

1. Open a terminal and run the following command

    ```bash
        dart bin/prod.dart
    ```

2. Open `http://localhost:3000` in a browser
