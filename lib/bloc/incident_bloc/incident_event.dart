import 'package:equatable/equatable.dart';
import '../../models/incident.dart';

abstract class IncidentEvent extends Equatable {
  const IncidentEvent();

  @override
  List<Object?> get props => [];
}

class LoadIncidents extends IncidentEvent {}

class AddIncident extends IncidentEvent {
  final IncidentModel incident;

  const AddIncident(this.incident);

  @override
  List<Object?> get props => [incident];
}

class UpdateIncident extends IncidentEvent {
  final IncidentModel incident;

  const UpdateIncident(this.incident);

  @override
  List<Object?> get props => [incident];
}

class DeleteIncident extends IncidentEvent {
  final String id;

  const DeleteIncident(this.id);

  @override
  List<Object?> get props => [id];
}