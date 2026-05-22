import 'package:equatable/equatable.dart';

import '../../models/incident.dart';

abstract class IncidentState extends Equatable {
  const IncidentState();

  @override
  List<Object?> get props => [];
}

class IncidentInitial extends IncidentState {}

class IncidentLoading extends IncidentState {}

class IncidentLoaded extends IncidentState {
  final List<IncidentModel> incidents;

  const IncidentLoaded(this.incidents);

  @override
  List<Object?> get props => [incidents];
}

class IncidentError extends IncidentState {
  final String message;

  const IncidentError(this.message);

  @override
  List<Object?> get props => [message];
}

class IncidentOperationSuccess extends IncidentState {
  final String message;

  const IncidentOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}