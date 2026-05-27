import '../../../../core/database/database_provider.dart';
import '../models/fix.dart';
import '../models/hypothesis.dart';

class HypothesisRepository {
  final DatabaseProvider _databaseProvider;

  HypothesisRepository({DatabaseProvider? databaseProvider})
      : _databaseProvider = databaseProvider ?? DatabaseProvider.instance;

  Future<List<Hypothesis>> getHypothesesForIncident(String incidentId) async {
    final db = await _databaseProvider.database;
    
    final hypothesisMaps = await db.query(
      'hypotheses',
      where: 'incidentId = ?',
      whereArgs: [incidentId],
    );

    final hypotheses = <Hypothesis>[];

    for (final hypMap in hypothesisMaps) {
      final hypothesisId = hypMap['id'] as String;
      
      final fixMaps = await db.query(
        'fixes',
        where: 'hypothesisId = ?',
        whereArgs: [hypothesisId],
      );
      
      final fixes = fixMaps.map((map) => Fix.fromMap(map)).toList();
      
      hypotheses.add(Hypothesis.fromMap(hypMap, fixes: fixes));
    }

    return hypotheses;
  }
}
