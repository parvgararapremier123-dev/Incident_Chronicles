import 'package:sqflite/sqflite.dart';
import '../models/season.dart';
import '../models/incident.dart';
import '../models/tag.dart';

class SeasonRepository {
  final Database db;

  SeasonRepository(this.db);

  Future<List<Season>> getSeasonsWithIncidents() async {
    final seasonsData = await db.query('seasons');
    final incidentsData = await db.query('incidents');
    final tagsData = await db.query('tags');
    final incidentTagsData = await db.query('incident_tags');
    
    final allTags = tagsData.map((e) => Tag.fromJson(e)).toList();
    
    final List<Incident> allIncidents = [];
    for (final incData in incidentsData) {
      final incidentId = incData['id'] as String;
      final tagIds = incidentTagsData
          .where((it) => it['incidentId'] == incidentId)
          .map((it) => it['tagId'] as String)
          .toSet();
      
      final incidentTags = allTags.where((t) => tagIds.contains(t.id)).toList();
      allIncidents.add(Incident.fromJson(incData, tags: incidentTags));
    }

    // Sort all incidents by sequenceOrder
    allIncidents.sort((a, b) => a.sequenceOrder.compareTo(b.sequenceOrder));
    
    final List<Season> seasons = [];
    
    for (final seasonRow in seasonsData) {
      final season = Season.fromJson(seasonRow);
      final seasonIncidents = allIncidents.where((i) => i.seasonId == season.id).toList();
      seasons.add(season.copyWith(incidents: seasonIncidents));
    }
    
    return seasons;
  }

  Future<List<Tag>> getAllTags() async {
    final tagsData = await db.query('tags');
    return tagsData.map((e) => Tag.fromJson(e)).toList();
  }
}
