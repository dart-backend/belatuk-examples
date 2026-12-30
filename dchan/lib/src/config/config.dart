library dchan.src.config;

import 'package:angel3_configuration/angel3_configuration.dart';
import 'package:angel3_framework/angel3_framework.dart';
import 'package:angel3_jael/angel3_jael.dart';
import 'package:file/file.dart';

import 'members.dart';
import 'plugins/plugins.dart' as plugins;

/// This is a perfect place to include configuration and load plug-ins.
AngelConfigurer configureServer(FileSystem fileSystem) {
  return (Angel app) async {
    // Load configuration from the `config/` directory.
    //
    // See: https://github.com/angel-dart/configuration
    //
    // The file of the environment that the app runs in is loaded: production
    // with `bin/prod.dart`, unless `ANGEL_ENV` is set.
    // `ANGEL_ENV` must be a variable of the process: one in `config/.env` does
    // not choose the environment, as the app has already been created in it.
    await app.configure(
      configuration(fileSystem, overrideEnvironmentName: app.environment.value),
    );

    // Configure our application to render Jael templates from the `views/` directory.
    //
    // See: https://github.com/angel-dart/jael
    await app.configure(
      jael(fileSystem.directory('views'), memberResolver: readModelMember),
    );

    // Apply another plug-ins, i.e. ones that *you* have written.
    //
    // Typically, the plugins in `lib/src/config/plugins/plugins.dart` are plug-ins
    // that add functionality specific to your application.
    //
    // If you write a plug-in that you plan to use again, or are
    // using one created by the community, include it in
    // `lib/src/config/config.dart`.
    await plugins.configureServer(app);
  };
}
