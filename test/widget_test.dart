import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:incident_chronicles/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:incident_chronicles/features/hypothesis/domain/outcome_engine.dart';
import 'package:incident_chronicles/features/hypothesis/data/models/fix.dart';
import 'package:incident_chronicles/features/seasons/data/models/incident.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Widget Tests', () {
    testWidgets('App loads to Season Selector screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: IncidentChroniclesApp(),
        ),
      );
      // Wait for the asynchronous database initialization and UI transition
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(seconds: 1));
        if (find.text('INCIDENT CHRONICLES').evaluate().isNotEmpty) break;
      }

      if (find.text('DATABASE ERROR').evaluate().isNotEmpty) {
        fail('Database initialization failed in test');
      }

      // Verify that the title of the app appears
      expect(find.text('INCIDENT CHRONICLES'), findsOneWidget);
    });
  });

  group('OutcomeEngine Unit Tests', () {
    late OutcomeEngine engine;
    late Incident mockIncident;

    setUp(() {
      engine = OutcomeEngine();
      
      mockIncident = Incident(
        id: 'i1',
        title: 'Test Incident',
        description: 'Testing the engine',
        severity: 'HIGH',
        seasonId: 's1',
        status: 'open',
        correctHypothesisId: 'h1',
        correctFixId: 'f1',
        criticalLogIds: ['log_1', 'log_2'],
        configs: [
          InfraConfig(
            id: 'db_pool',
            name: 'DB Pool',
            currentValue: 10.0,
            min: 5.0,
            max: 50.0,
            optimalMin: 20.0,
            optimalMax: 30.0,
          )
        ],
      );
    });

    test('calculateOutcome returns Success when fix is stabilizing and optimal', () {
      final fix = Fix(
        id: 'f1',
        hypothesisId: 'h1',
        description: 'Optimal Fix',
        stabilizes: true,
        isOptimal: true,
      );

      final result = engine.calculateOutcome(
        incident: mockIncident,
        timeSpentSeconds: 120,
        detectionTimeSeconds: 10,
        pinnedLogIds: ['log_1', 'log_2'], // 100% evidence
        userConfigs: {'db_pool': 25.0}, // Optimal config
        selectedHypothesisId: 'h1',
        selectedFix: fix,
        logsExaminedCount: 20,
      );

      expect(result.status, 'Success');
      expect(result.isOptimal, isTrue);
      expect(result.score, 100);
      expect(result.evidenceScore, 100.0);
      expect(result.infraOptimalityScore, 100.0);
      expect(result.xpEarned, greaterThan(100));
    });

    test('calculateOutcome returns Partial when fix stabilizes but is sub-optimal', () {
      final fix = Fix(
        id: 'f2',
        hypothesisId: 'h1',
        description: 'Sub-optimal Fix',
        stabilizes: true,
        isOptimal: false,
      );

      final result = engine.calculateOutcome(
        incident: mockIncident,
        timeSpentSeconds: 120,
        detectionTimeSeconds: 10,
        pinnedLogIds: ['log_1'], // 50% evidence
        userConfigs: {'db_pool': 25.0}, // Optimal config
        selectedHypothesisId: 'h1',
        selectedFix: fix,
        logsExaminedCount: 20,
      );

      expect(result.status, 'Partial');
      expect(result.isOptimal, isFalse);
      expect(result.score, 66);
      expect(result.evidenceScore, 50.0);
    });

    test('calculateOutcome applies infra config penalty', () {
      final fix = Fix(
        id: 'f1',
        hypothesisId: 'h1',
        description: 'Optimal Fix',
        stabilizes: true,
        isOptimal: true,
      );

      final result = engine.calculateOutcome(
        incident: mockIncident,
        timeSpentSeconds: 120,
        detectionTimeSeconds: 10,
        pinnedLogIds: ['log_1', 'log_2'], // 100% evidence
        userConfigs: {'db_pool': 10.0}, // Sub-optimal config!
        selectedHypothesisId: 'h1',
        selectedFix: fix,
        logsExaminedCount: 20,
      );

      expect(result.status, 'Success');
      expect(result.isOptimal, isFalse);
      expect(result.infraOptimalityScore, 0.0);
      expect(result.score, 80);
    });

    test('calculateOutcome returns Failure on incorrect hypothesis', () {
      final fix = Fix(
        id: 'f3',
        hypothesisId: 'h2',
        description: 'Irrelevant Fix',
        stabilizes: true,
        isOptimal: true,
      );

      final result = engine.calculateOutcome(
        incident: mockIncident,
        timeSpentSeconds: 120,
        detectionTimeSeconds: 10,
        pinnedLogIds: [], 
        userConfigs: {'db_pool': 25.0},
        selectedHypothesisId: 'h2', // Wrong hypothesis
        selectedFix: fix,
        logsExaminedCount: 20,
      );

      expect(result.status, 'Failure');
      expect(result.score, 33);
      expect(result.isOptimal, isFalse);
    });
  });
}


