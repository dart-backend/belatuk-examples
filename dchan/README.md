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
        CREATE USER dchan PASSWORD '<a password of your own>';
        CREATE DATABASE dchan_db OWNER dchan ENCODING 'UTF-8';
        GRANT ALL ON DATABASE  dchan_db TO dchan; 
    ```

2. Set these environment variables, or write them to `config/.env`, which is not committed, as `NAME='value'` lines. Keep the single quotes: without them, a value is cut at a `#`, and a `$` in it is replaced. The value itself cannot have a single quote:

    * `DCHAN_DB_PASSWORD`: the password of the database user
    * `DCHAN_HASH_SECRET`: a long random text, e.g. of `openssl rand -base64 32`, that the hashes of users are made with. Keep it secret, and do not change it, or the hash of every user changes. It is required in production. In development, without it, each instance of the server makes a key of its own, so run a single one with `dart bin/prod.dart -j 1`, or `bin/dev.dart`

    To use a different database or username, or another number of connections, update `config/default.yaml` file. `DCHAN_DB_HOST`, in the environment only, sets the host of the database.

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

## With Docker

1. Build the image in this directory:

    ```bash
    docker build -t dchan .
    ```

2. Create the tables, and run the server. In a container, `localhost` is the container itself, so give the host of the database: `host.docker.internal` is the computer that runs Docker, whose PostgreSQL must accept connections from the container.

    `-e NAME` passes on a variable of the shell. `config/.env` is not in the image, so if the variables are only there, export them first with `set -a; . config/.env; set +a`.

    ```bash
    docker run --rm --add-host=host.docker.internal:host-gateway -e DCHAN_DB_HOST=host.docker.internal -e DCHAN_DB_PASSWORD dchan dart bin/migrate.dart up
    docker run -p 3000:3000 --add-host=host.docker.internal:host-gateway -e DCHAN_DB_HOST=host.docker.internal -e DCHAN_DB_PASSWORD -e DCHAN_HASH_SECRET -v dchan_uploads:/app/web/uploads dchan
    ```
