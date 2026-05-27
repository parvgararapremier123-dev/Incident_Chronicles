import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'schema.dart';
import 'content_loader.dart';

class DatabaseProvider {
  static final DatabaseProvider instance = DatabaseProvider._init();
  static Database? _database;

  DatabaseProvider._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('incident_chronicles.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await databaseFactory.getDatabasesPath();
    final path = join(dbPath, filePath);

    return await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 6,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
        onConfigure: _onConfigure,
      ),
    );
  }

  Future _onConfigure(Database db) async {
    // Enable WAL mode for better concurrency and performance
    await db.execute('PRAGMA journal_mode = WAL');
    // Enable Foreign Key support
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      // Disable foreign keys to allow dropping tables with dependencies
      await db.execute('PRAGMA foreign_keys = OFF');

      // In a real app, you'd migrate data. For the MVP, we drop and recreate.
      final tables = await db.query('sqlite_master', where: 'type = ?', whereArgs: ['table']);
      for (final table in tables) {
        final tableName = table['name'] as String;
        if (!tableName.startsWith('sqlite_')) {
          await db.execute('DROP TABLE IF EXISTS $tableName');
        }
      }
      await _createDB(db, newVersion);

      // Re-enable foreign keys
      await db.execute('PRAGMA foreign_keys = ON');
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

