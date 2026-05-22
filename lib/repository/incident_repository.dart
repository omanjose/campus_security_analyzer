import 'package:hive/hive.dart';
import '../models/incident.dart';
import '../models/incident_model.dart';
import '../utils/failures.dart';


class IncidentRepository {
  final Box _incidentBox = Hive.box('incidentBox');
  static const String _incidentsKey = 'incidents';

  Future<List<IncidentModel>> getAllIncidents() async {
    try {
      final incidentsData = _incidentBox.get(_incidentsKey, defaultValue: []);
      return (incidentsData as List)
          .map((i) => IncidentModel.fromJson(Map<String, dynamic>.from(i)))
          .toList();
    } catch (e) {
      throw StorageFailure('Failed to load incidents: \$e');
    }
  }

  Future<IncidentModel> addIncident(IncidentModel incident) async {
    try {
      final incidents = await getAllIncidents();
      incidents.add(incident);
      await _incidentBox.put(
        _incidentsKey,
        incidents.map((i) => i.toJson()).toList(),
      );
      return incident;
    } catch (e) {
      throw StorageFailure('Failed to add incident: \$e');
    }
  }

  Future<void> updateIncident(IncidentModel incident) async {
    try {
      final incidents = await getAllIncidents();
      final index = incidents.indexWhere((i) => i.id == incident.id);

      if (index == -1) {
        throw const StorageFailure('Incident not found');
      }

      incidents[index] = incident;
      await _incidentBox.put(
        _incidentsKey,
        incidents.map((i) => i.toJson()).toList(),
      );
    } catch (e) {
      if (e is StorageFailure) rethrow;
      throw StorageFailure('Failed to update incident: \$e');
    }
  }

  Future<void> deleteIncident(String id) async {
    try {
      final incidents = await getAllIncidents();
      incidents.removeWhere((i) => i.id == id);
      await _incidentBox.put(
        _incidentsKey,
        incidents.map((i) => i.toJson()).toList(),
      );
    } catch (e) {
      throw StorageFailure('Failed to delete incident: \$e');
    }
  }
}