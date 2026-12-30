FROM dart:latest

# Copy all the source code
COPY ./config /app/config
COPY ./lib /app/lib
COPY ./bin /app/bin
COPY ./views /app/views
COPY ./web /app/web
COPY ./*.yaml /app/

WORKDIR /app

# The example is part of a pub workspace, whose root is not in the image, so
# resolve it alone.
RUN sed -i '/^resolution: workspace/d' pubspec.yaml && dart pub get

# Optionally build generated sources.
# RUN dart run build_runner build

# Start server in JIT mode. It runs in production, as `ANGEL_ENV` is not set.
EXPOSE 3000
CMD dart ./bin/prod.dart -p 3000 -a 0.0.0.0

# Use -j flag to set higher number of isolates
#CMD dart ./bin/prod.dart -p 3000 -a 0.0.0.0 -j 50