import 'dart:async';

import 'package:angel3_configuration/angel3_configuration.dart';
import 'package:angel3_file_service/angel3_file_service.dart';
import 'package:angel3_framework/angel3_framework.dart';
import 'package:angel3_jael/angel3_jael.dart';
import 'package:angel3_static/angel3_static.dart';
import 'package:angel3_validate/server.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:file/file.dart';
import 'package:file/local.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import 'video.dart';

/// The types of video that can be uploaded, and the extensions of their files.
///
/// The client chooses the content type it sends, and files are served by their
/// extension: were it taken from the content type, a `video/html` would be
/// served as a page, whose scripts run on this site.
///
/// Browsers take the content type from the operating system, so a format may
/// have more than one.
const Map<String, String> videoExtensions = {
  'video/avi': '.avi',
  'video/matroska': '.mkv',
  'video/mp4': '.mp4',
  'video/mpeg': '.mpeg',
  'video/ogg': '.ogv',
  'video/quicktime': '.mov',
  'video/vnd.avi': '.avi',
  'video/webm': '.webm',
  'video/x-m4v': '.m4v',
  'video/x-matroska': '.mkv',
  'video/x-msvideo': '.avi',
};

/// The largest video that can be uploaded: 100 MB, as the framework only allows
/// 10 MB by default. An upload is held in memory while it is handled, so mind
/// the memory of the server before raising it.
const int maxUploadSize = 100 * 1024 * 1024;

/// Serves the uploaded videos.
///
/// Uploads of before version 6.1.0 may be of any type: browsers download those
/// that are not videos, rather than open them.
class _VideoDirectory extends VirtualDirectory {
  _VideoDirectory(super.app, super.fileSystem, {super.source});

  @override
  Future<bool> serveFile(
    File file,
    FileStat stat,
    RequestContext req,
    ResponseContext res,
  ) {
    if (!videoExtensions.containsValue(p.extension(file.path))) {
      res.headers['content-disposition'] = 'attachment';
    }
    return super.serveFile(file, stat, req, res);
  }
}

Future<void> configureServer(Angel app) async {
  // Load app configuration
  var fs = LocalFileSystem();
  await app.configure(configuration(fs));

  // Find our upload dir.
  var uploadPath = app.configuration['upload_dir'] as String?;
  var uploadDir = fs.directory(uploadPath);

  // We'll use this to name files.
  var uuid = Uuid();

  // Enable Jael templates
  await app.configure(jael(fs.directory('views')));

  // Create a service that reads a JSON file @ db.json,
  // and map it to the Video class
  Service<String?, Video> service = JsonFileService(fs.file('db.json'))
      .map(VideoSerializer.fromMap, VideoSerializer.toMap);

  // The index page just lists videos
  app.get('/', (req, res) async {
    var videos = await service.index();
    await res.render('index', {'title': 'Videos', 'videos': videos});
  });

  // This page allows a user to watch a video.
  app.get('/watch/:id', (req, res) async {
    // Find the corresponding video.
    var id = req.params['id'] as String?;
    var video = await service.read(id);

    // Resolve the public path to the video file.
    var publicPath = p.relative(
      p.join(uploadPath!, video.filePath),
      from: 'web',
    );

    // Render the page.
    await res.render('watch', {
      'title': video.title,
      'video': video,
      'publicPath': '/$publicPath',
    });
  });

  // Upload form + backend
  app.get('/upload', (req, res) => res.render('upload', {'title': 'Upload'}));

  // Use a validator to ensure there's a title, etc.
  app.post(
    '/upload',
    chain([
      // Before the validator, which reads the body.
      (req, res) {
        req.maxBodySize = maxUploadSize;
        return true;
      },
      validate(
        Validator({
          requireFields(['title', 'description']): isNonEmptyString,
        }),
      ),
      (req, res) async {
        // Find the first file the user uploaded.
        var file = req.uploadedFiles!.firstWhereOrNull(
          (v) => v.contentType.type == 'video',
        );

        if (file == null) {
          throw AngelHttpException.badRequest(message: 'Missing video file.');
        }

        var extension = videoExtensions[file.contentType.mimeType];

        if (extension == null) {
          throw AngelHttpException.badRequest(
            message: 'Unsupported type of video: ${file.contentType.mimeType}.',
          );
        }

        // Fetch the validated data from the body
        var title = req.bodyAsMap['title'] as String?;
        var description = req.bodyAsMap['description'] as String?;

        var filePath = '${uuid.v4()}$extension';

        var videoFile = uploadDir.childFile(filePath);

        // Create a new video.
        var stamp = DateTime.now();
        var video = Video(
          title: title,
          description: description,
          filePath: filePath,
          mimeType: file.contentType.mimeType,
          createdAt: stamp,
          updatedAt: stamp,
        );

        try {
          await file.data.pipe(videoFile.openWrite());

          // Insert it into the "database"
          video = await service.create(video);
        } catch (_) {
          // Do not keep a file that no video refers to.
          if (await videoFile.exists()) await videoFile.delete();
          rethrow;
        }

        // Redirect to the watch page
        await res.redirect('/watch/${video.id}');
      },
    ]),
  );

  var oldErrorHandler = app.errorHandler;
  app.errorHandler = (e, req, res) {
    if (req.accepts('text/html', strict: true)) {
      return res.render('error', {
        'title': 'Error ${e.statusCode}',
        'error': e.message,
      });
    } else {
      return oldErrorHandler(e, req, res);
    }
  };

  // Static file server
  var vDir = _VideoDirectory(app, fs, source: fs.directory('web'));
  app.fallback(vDir.handleRequest);

  // Throw a 404 when page is not found
  app.fallback((req, res) => throw AngelHttpException.notFound());
}
