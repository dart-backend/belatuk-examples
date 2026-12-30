import 'dart:io';

import 'package:dchan/src/config/plugins/orm.dart';
import 'package:dchan/models.dart';
import 'package:angel3_configuration/angel3_configuration.dart';
import 'package:angel3_migration_runner/angel3_migration_runner.dart';
import 'package:angel3_migration_runner/postgres.dart';
import 'package:angel3_production/angel3_production.dart';
import 'package:file/local.dart';

/// The commands that drop tables, and the posts in them.
const destructiveCommands = {'refresh', 'reset', 'rollback'};

void main(List<String> args) async {
  // Never drop the tables of the production database only because no
  // environment was given.
  var isEnvironmentSet = Platform.environment['ANGEL_ENV']?.isNotEmpty ?? false;
  if (args.any(destructiveCommands.contains) && !isEnvironmentSet) {
    stderr.writeln(
      'This command deletes data. Set the ANGEL_ENV environment variable to '
      'choose the database, e.g. ANGEL_ENV=development.',
    );
    exitCode = 64; // Wrong usage of the command.
    return;
  }

  var fs = LocalFileSystem();

  // Migrate the database that `bin/prod.dart` uses: that of the production
  // configuration, unless `ANGEL_ENV` is set.
  var environment = Runner.environment.value;
  print('Migrating with the "$environment" configuration.');
  var configuration = await loadStandaloneConfiguration(
    fs,
    overrideEnvironmentName: environment,
    // A variable that is not set may not be needed here.
    onWarning: stderr.writeln,
  );
  var connection = await postgresConnection(configuration);
  var migrationRunner = PostgresMigrationRunner(
    connection,
    migrations: [PostMigration(), AttachmentMigration(), PostTextMigration()],
  );
  await runMigrations(migrationRunner, args);
}
