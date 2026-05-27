import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_provider.dart';
import '../models/note.dart';

class NoteRepository {
  final DatabaseProvider _dbProvider;

  NoteRepository({DatabaseProvider? dbProvider})
      : _dbProvider = dbProvider ?? DatabaseProvider.instance;

  Future<Note?> getNoteForIncident(String userId, String incidentId) async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      where: 'userId = ? AND incidentId = ?',
      whereArgs: [userId, incidentId],
    );

    if (maps.isNotEmpty) {
      return Note.fromMap(maps.first);
    }
    return null;
  }

  Future<void> saveNote(Note note) async {
    final db = await _dbProvider.database;
    await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<String>> getPastFailedHypotheses(String userId, String incidentId) async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT h.title
      FROM attempts a
      JOIN hypotheses h ON a.selectedHypothesisId = h.id
      WHERE a.userId = ? AND a.incidentId = ? AND a.stars < 3
    ''', [userId, incidentId]);

    return maps.map((row) => row['title'] as String).toList();
  }
}
