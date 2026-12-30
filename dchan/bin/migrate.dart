import 'package:dchan/src/config/plugins/orm.dart';
import 'package:dchan/models.dart';
import 'package:angel3_configuration/angel3_configuration.dart';
import 'package:angel3_migration_runner/angel3_migration_runner.dart';
import 'package:angel3_migration_runner/postgres.dart';
import 'package:angel3_production/angel3_production.dart';
import 'package:file/local.dart';

void main(List<String> args) async {
  var fs = LocalFileSystem();

  // Migrate the database that `bin/prod.dart` uses: that of the production
  // configuration, unless `ANGEL_ENV` is set.
  var environment = Runner.environment.value;
  print('Migrating with the "$environment" configuration.');
  var configuration = await loadStandaloneConfiguration(
    fs,
    overrideEnvironmentName: environment,
  );
  var connection = await postgresConnection(configuration);
  var migrationRunner = PostgresMigrationRunner(
    connection,
    migrations: [PostMigration(), AttachmentMigration()],
  );
  await runMigrations(migrationRunner, args);
}
