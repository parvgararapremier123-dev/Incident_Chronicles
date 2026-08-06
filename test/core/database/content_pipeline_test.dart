import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:incident_chronicles/core/database/schema.dart';
import 'package:incident_chronicles/core/database/content_loader.dart';
import 'package:incident_chronicles/features/seasons/data/repositories/season_repository.dart';
import 'package:incident_chronicles/features/hypothesis/data/models/fix.dart';
import 'package:incident_chronicles/features/hypothesis/domain/outcome_engine.dart';

/// Deterministic integration coverage for the content pipeline:
/// asset JSON -> ContentLoader seeding -> SeasonRepository rehydration.
///
/// This exercises the same code path the app boots through (schema creation,
/// seeding from `assets/incidents.json`, and reconstruction of the rich
/// `Incident` model) without pulling in google_fonts / networking, so it runs
/// offline and without flakiness.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    for (final table in AppSchema.allTables) {
      await db.execute(table);
    }
    await ContentLoader.seedDatabase(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds seasons and incidents from the asset bundle', () async {
    final seasons = await SeasonRepository(db).getSeasonsWithIncidents();
    expect(seasons, isNotEmpty);

    final incidents = seasons.expand((s) => s.incidents).toList();
    expect(incidents.length, greaterThanOrEqualTo(5));

    // Every incident must reference an existing season.
    final seasonIds = seasons.map((s) => s.id).toSet();
    for (final inc in incidents) {
      expect(seasonIds.contains(inc.seasonId), isTrue,
          reason: 'Incident ${inc.id} references unknown season ${inc.seasonId}');
    }
  });

  test('rehydrates structured columns (configs / criticalLogIds / affectedServices)', () async {
    final seasons = await SeasonRepository(db).getSeasonsWithIncidents();
    final incidents = seasons.expand((s) => s.incidents).toList();

    // The seed data includes at least one incident with each structured field
    // populated. Before the pipeline fix these were silently dropped.
    expect(incidents.any((i) => i.configs.isNotEmpty), isTrue,
        reason: 'At least one incident should expose tunable infra configs');
    expect(incidents.any((i) => i.criticalLogIds.isNotEmpty), isTrue,
        reason: 'At least one incident should define critical evidence logs');
    expect(incidents.any((i) => i.affectedServices.isNotEmpty), isTrue,
        reason: 'At least one incident should list affected services');

    // Spot-check the canonical first incident round-trips faithfully.
    final i1 = incidents.firstWhere((i) => i.id == 'i1');
    expect(i1.configs.map((c) => c.id), contains('db_pool_size'));
    expect(i1.criticalLogIds, containsAll(<String>['i1_log_4', 'i1_log_5']));
    expect(i1.affectedServices, contains('cart-service'));
  });

  test('every incident offers a real choice (>= 2 hypotheses)', () async {
    // Regression guard for the "any option is marked correct" bug: an incident
    // with a single hypothesis and single fix cannot be answered wrongly.
    final seasons = await SeasonRepository(db).getSeasonsWithIncidents();
    final incidents = seasons.expand((s) => s.incidents).toList();

    for (final inc in incidents) {
      final hyps = await db.query('hypotheses', where: 'incidentId = ?', whereArgs: [inc.id]);
      expect(hyps.length, greaterThanOrEqualTo(2),
          reason: 'Incident ${inc.id} has only one hypothesis — nothing to get wrong');
    }
  });

  test('engine + seeded data: correct choice succeeds, wrong hypothesis fails', () async {
    // End-to-end proof that scoring discriminates using REAL seeded content.
    final seasons = await SeasonRepository(db).getSeasonsWithIncidents();
    final incident = seasons
        .expand((s) => s.incidents)
        .firstWhere((i) => i.id == 'i1');

    final engine = OutcomeEngine();

    // Load the optimal fix and a wrong (distractor) hypothesis from the DB.
    final optimalFixRow = (await db.query('fixes', where: 'id = ?', whereArgs: [incident.correctFixId])).first;
    final optimalFix = Fix.fromMap(optimalFixRow);

    final allHyps = await db.query('hypotheses', where: 'incidentId = ?', whereArgs: [incident.id]);
    final wrongHyp = allHyps.firstWhere((h) => h['id'] != incident.correctHypothesisId);
    final wrongFixRow = (await db.query('fixes', where: 'hypothesisId = ?', whereArgs: [wrongHyp['id']])).first;
    final wrongFix = Fix.fromMap(wrongFixRow);

    // Correct hypothesis + optimal fix -> Success.
    final good = engine.calculateOutcome(
      incident: incident,
      timeSpentSeconds: 120,
      detectionTimeSeconds: 15,
      pinnedLogIds: incident.criticalLogIds,
      userConfigs: {for (final c in incident.configs) c.id: (c.optimalMin + c.optimalMax) / 2},
      selectedHypothesisId: incident.correctHypothesisId!,
      selectedFix: optimalFix,
      logsExaminedCount: 40,
    );
    expect(good.status, 'Success');
    expect(good.score, 100);

    // Wrong hypothesis -> Failure (the bug the user reported).
    final bad = engine.calculateOutcome(
      incident: incident,
      timeSpentSeconds: 120,
      detectionTimeSeconds: 15,
      pinnedLogIds: const [],
      userConfigs: const {},
      selectedHypothesisId: wrongHyp['id'] as String,
      selectedFix: wrongFix,
      logsExaminedCount: 40,
    );
    expect(bad.status, 'Failure');
    expect(bad.score, lessThan(good.score));
  });

  test('every incident referencing a correct fix has that fix in the DB', () async {
    // Guards against authoring typos across all 100 scenarios: the
    // correctFixId/correctHypothesisId must resolve to real rows.
    final incidentRows = await db.query('incidents');
    for (final row in incidentRows) {
      final correctFixId = row['correctFixId'] as String?;
      final correctHypId = row['correctHypothesisId'] as String?;
      final id = row['id'];

      if (correctHypId != null) {
        final hyp = await db.query('hypotheses', where: 'id = ?', whereArgs: [correctHypId]);
        expect(hyp, isNotEmpty, reason: 'Incident $id: missing hypothesis $correctHypId');
      }
      if (correctFixId != null) {
        final fix = await db.query('fixes', where: 'id = ?', whereArgs: [correctFixId]);
        expect(fix, isNotEmpty, reason: 'Incident $id: missing fix $correctFixId');
      }
    }
  });
}
