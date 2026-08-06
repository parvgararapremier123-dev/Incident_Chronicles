import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;
import 'package:incident_chronicles/core/database/database_provider.dart';

/// Reproduces the on-device conditions the fresh-seed test can't: an EXISTING
/// v6 database that must migrate to v7, with foreign-key enforcement on (as the
/// real app configures it). This is the most likely source of a runtime
/// "database error" after a schema bump, so it is exercised explicitly.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late String dbPath;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ic_migration_');
    dbPath = p.join(tempDir.path, 'incident_chronicles.db');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> seedLegacyV6() async {
    // A realistic pre-upgrade database: POPULATED parent/child tables with a
    // real foreign-key relationship (seasons <- incidents). This reproduces the
    // device condition where dropping a referenced parent under FK enforcement
    // would trip "FOREIGN KEY constraint failed". Tagged version 6.
    final legacy = await databaseFactoryFfi.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 6,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, v) async {
          await db.execute('''
            CREATE TABLE seasons (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE incidents (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              description TEXT NOT NULL,
              severity TEXT NOT NULL,
              seasonId TEXT NOT NULL,
              status TEXT DEFAULT 'open',
              FOREIGN KEY (seasonId) REFERENCES seasons(id)
            )
          ''');
          await db.insert('seasons', {'id': 's1', 'title': 'Legacy Season'});
          await db.insert('incidents', {
            'id': 'legacy_1',
            'title': 'Legacy Incident',
            'description': 'From an old install',
            'severity': 'LOW',
            'seasonId': 's1',
          });
        },
      ),
    );
    await legacy.close();
  }

  test('migrates a v6 database to v7 and re-seeds cleanly (FK enforced)', () async {
    await seedLegacyV6();

    // Re-open through the REAL production callbacks at v7 -> triggers onUpgrade.
    final db = await DatabaseProvider.instance.openForTest(
      factory: databaseFactoryFfi,
      path: dbPath,
      version: DatabaseProvider.dbVersion,
    );

    // Foreign keys must be enforced after configure.
    final fk = await db.rawQuery('PRAGMA foreign_keys');
    expect(fk.first.values.first, 1);

    // The legacy row is gone; the full content set is seeded.
    final incidents = await db.query('incidents');
    expect(incidents.length, 100);
    expect(incidents.any((r) => r['id'] == 'legacy_1'), isFalse);

    // The new structured columns exist and are populated.
    final i1 = await db.query('incidents', where: 'id = ?', whereArgs: ['i1']);
    expect(i1, isNotEmpty);
    expect(i1.first.containsKey('configs'), isTrue);
    expect((i1.first['configs'] as String).isNotEmpty, isTrue);
    expect(i1.first['isBoss'], anyOf(0, isNull));

    // Referential integrity holds under FK enforcement (would have thrown on
    // seed otherwise): every hypothesis/fix chains back to a real incident.
    final orphanHyp = await db.rawQuery('''
      SELECT COUNT(*) c FROM hypotheses h
      LEFT JOIN incidents i ON h.incidentId = i.id WHERE i.id IS NULL
    ''');
    expect(orphanHyp.first['c'], 0);

    await db.close();
  });

  test('a fresh v7 install seeds without foreign-key violations', () async {
    // No pre-existing file -> onCreate path, with FK enforcement on.
    final db = await DatabaseProvider.instance.openForTest(
      factory: databaseFactoryFfi,
      path: dbPath,
      version: DatabaseProvider.dbVersion,
    );

    final count = await db.rawQuery('SELECT COUNT(*) c FROM incidents');
    expect(count.first['c'], 100);

    // Every incident_tags row references a real tag (the FK that would most
    // likely break if a scenario used an undeclared tag).
    final badTags = await db.rawQuery('''
      SELECT COUNT(*) c FROM incident_tags it
      LEFT JOIN tags t ON it.tagId = t.id WHERE t.id IS NULL
    ''');
    expect(badTags.first['c'], 0);

    await db.close();
  });
}
