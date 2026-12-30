# Star Wars

A graphQL application build with Angel 3 framework.

## Build

1. Open a terminal and run:

    ```bash
    dart pub get
    ```

## For Development

1. Open a terminal and run the following:

    ```bash
    dart --enable-vm-service bin/dev.dart
    ```

## For Production

1. Open a terminal and run the following:

    ```bash
    dart bin/prod.dart -j 1
    ```

    `-j 1` runs one instance of the server, rather than one for each processor. The data is in the memory of an instance, so with more of them a change would only be seen by some requests.

    This runs in production, unless the `ANGEL_ENV` environment variable is set. GraphiQL and the static files of `web/` are not served in production: use `bin/dev.dart`, or run `ANGEL_ENV=development dart bin/prod.dart -j 1`, to have them. Set `ANGEL_ENV` in the environment of the process, as one in `config/.env` does not choose the environment.
