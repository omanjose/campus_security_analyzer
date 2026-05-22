import 'package:hive/hive.dart';

import 'incident_model.dart';


@HiveType(typeId: 1)
class IncidentModel extends Incident {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String type;

  @HiveField(4)
  final String severity;

  @HiveField(5)
  final String location;

  @HiveField(6)
  final DateTime dateTime;

  @HiveField(7)
  final String reportedBy;

  @HiveField(8)
  final String status;

  @HiveField(9)
  final List<String>? witnesses;

  const IncidentModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.severity,
    required this.location,
    required this.dateTime,
    required this.reportedBy,
    required this.status,
    this.witnesses,
  }) : super(
    id: id,
    title: title,
    description: description,
    type: type,
    severity: severity,
    location: location,
    dateTime: dateTime,
    reportedBy: reportedBy,
    status: status,
    witnesses: witnesses,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'type': type,
    'severity': severity,
    'location': location,
    'dateTime': dateTime.toIso8601String(),
    'reportedBy': reportedBy,
    'status': status,
    'witnesses': witnesses,
  };

  factory IncidentModel.fromJson(Map<String, dynamic> json) => IncidentModel(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    type: json['type'] as String,
    severity: json['severity'] as String,
    location: json['location'] as String,
    dateTime: DateTime.parse(json['dateTime'] as String),
    reportedBy: json['reportedBy'] as String,
    status: json['status'] as String,
    witnesses: (json['witnesses'] as List<dynamic>?)?.cast<String>(),
  );
}