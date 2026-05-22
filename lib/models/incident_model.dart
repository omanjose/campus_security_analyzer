import 'package:equatable/equatable.dart';

class Incident extends Equatable {
  final String id;
  final String title;
  final String description;
  final String type;
  final String severity;
  final String location;
  final DateTime dateTime;
  final String reportedBy;
  final String status;
  final List<String>? witnesses;

  const Incident({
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
  });

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    type,
    severity,
    location,
    dateTime,
    reportedBy,
    status,
    witnesses,
  ];
}