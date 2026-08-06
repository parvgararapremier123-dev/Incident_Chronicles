import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'schema.dart';
import 'content_loader.dart';

class DatabaseProvider {
  static final DatabaseProvider instance = DatabaseProvider._init();
  static Database? _database;

  /// Current schema version. Bumped whenever [AppSchema] or the seeded content
  /// changes so existing installs re-create via [_onUpgrade]. v8 re-seeds the
  /// distinct (non-repetitive) scenario set.
  static const int dbVersion = 8;

  DatabaseProvider._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('incident_chronicles.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await databaseFactory.getDatabasesPath();
    final path = join(dbPath, filePath);

    try {
      return await _open(databaseFactory, path, dbVersion);
    } catch (e) {
      // Self-heal: a corrupt or un-migratable database should never brick the
      // app. Delete it and rebuild from the seed (the fresh-create path is the
      // well-tested one). If that still fails, surface the error.
      try {
        await databaseFactory.deleteDatabase(path);
      } catch (_) {}
      return await _open(databaseFactory, path, dbVersion);
    }
  }

  Future<Database> _open(DatabaseFactory factory, String path, int version) {
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
        onConfigure: _onConfigure,
        onOpen: _onOpen,
      ),
    );
  }

  /// Opens a database using the real create/upgrade/configure callbacks against
  /// an arbitrary [factory]/[path]/[version]. Used by migration tests to
  /// exercise the exact production code paths (including the v6 -> v8 upgrade).
  Future<Database> openForTest({
    required DatabaseFactory factory,
    required String path,
    int version = dbVersion,
  }) {
    return _open(factory, path, version);
  }

  Future _onConfigure(Database db) async {
    // WAL improves read/write concurrency but is an optimization, not a
    // correctness requirement — never let it block startup. journal_mode
    // returns a row, so it must be queried, not executed.
    try {
      await db.rawQuery('PRAGMA journal_mode = WAL');
    } catch (_) {
      // Some filesystems (e.g. certain network/emulator mounts) reject WAL;
      // fall back silently to the default rollback journal.
    }
    // NOTE: foreign keys are intentionally NOT enabled here. onCreate/onUpgrade
    // run inside a transaction where `PRAGMA foreign_keys = OFF` is a no-op, so
    // if FK were on, the drop-and-reseed migration would trip a constraint
    // failure (DROP TABLE does an implicit DELETE on populated parent tables).
    // FK enforcement is enabled per-connection in [_onOpen] instead, which runs
    // after migrations complete.
  }

  Future _onOpen(Database db) async {
    // Enforce foreign keys for the live session (runs after create/upgrade).
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      // Foreign keys are off during this transaction (see [_onConfigure]), so a
      // full drop-and-recreate is safe regardless of table order.
      final tables = await db.query('sqlite_master', where: 'type = ?', whereArgs: ['table']);
      for (final table in tables) {
        final tableName = table['name'] as String;
        if (!tableName.startsWith('sqlite_') && tableName != 'android_metadata') {
          await db.execute('DROP TABLE IF EXISTS $tableName');
        }
      }
      await _createDB(db, newVersion);
    }
  }

  Future _createDB(Database db, int version) async {
    for (final table in AppSchema.allTables) {
      await db.execute(table);
    }
    
    await ContentLoader.seedDatabase(db);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}

final databaseProvider = FutureProvider<Database>((ref) async {
  return DatabaseProvider.instance.database;
});

