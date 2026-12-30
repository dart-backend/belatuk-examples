# Change Log

## 6.1.0

### New in 6.1.0

* Requires Dart 3.14 or later, and the latest versions of its packages
* The server, and the models of `common`, have tests, run with `dart test`

### Fixes in 6.1.0

* **Server:** A `sign_in` or `message` with a value of the wrong type, such as a number as the name, is answered with an error event, where it stopped the server
* **Server:** A `message` whose `image_bytes` is not base64 text is answered with an error event, where it was sent without its image

## 6.0.0

### Breaking changes in 6.0.0

* **Breaking:** Requires Dart 3.13 or later, and uses Angel3 10 (`angel3_*` ^10.0.0)

### Fixes in 6.0.0

* **Server:** A `sign_in` or `message` of data that is not valid is answered with an error event, where it stopped the server
