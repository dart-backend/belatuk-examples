# Star Wars Application

A graphQL application build with Angel 3 framework.

## Installation and Configuration

1. Open a terminal and go to `backend` directory
2. Run:

    ```bash
    dart pub get
    ```

3. Run:
   * For development with hot reloading enabled:
  
    ```bash
    dart --enable-vm-service bin/dev.dart
    ```

    * For production:

    ```bash
    dart bin/prod.dart -j 1
    ```

    `-j 1` runs one instance of the server, rather than one for each processor. The data is in the memory of an instance, so with more of them a change would only be seen by some requests.

    This runs in production, unless the `ANGEL_ENV` environment variable is set. GraphiQL and the static files of `web/` are not served in production: use `bin/dev.dart`, or run `ANGEL_ENV=development dart bin/prod.dart -j 1`, to have them. Set `ANGEL_ENV` in the environment of the process, as one in `config/.env` does not choose the environment.

4. Open `http://localhost:3000` in a browser
