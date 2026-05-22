import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repository/incident_repository.dart';
import '../../utils/failures.dart';
import 'incident_event.dart';
import 'incident_state.dart';

class IncidentBloc extends Bloc<IncidentEvent, IncidentState> {
  final IncidentRepository incidentRepository;

  IncidentBloc({required this.incidentRepository}) : super(IncidentInitial()) {
    on<LoadIncidents>(_onLoadIncidents);
    on<AddIncident>(_onAddIncident);
    on<UpdateIncident>(_onUpdateIncident);
    on<DeleteIncident>(_onDeleteIncident);
  }

  Future<void> _onLoadIncidents(
      LoadIncidents event,
      Emitter<IncidentState> emit,
      ) async {
    emit(IncidentLoading());
    try {
      final incidents = await incidentRepository.getAllIncidents();
      emit(IncidentLoaded(incidents));
    } on StorageFailure catch (e) {
      emit(IncidentError(e.message));
    } catch (e) {
      emit(IncidentError('Failed to load incidents'));
    }
  }

  Future<void> _onAddIncident(
      AddIncident event,
      Emitter<IncidentState> emit,
      ) async {
    try {
      await incidentRepository.addIncident(event.incident);
      final incidents = await incidentRepository.getAllIncidents();
      emit(const IncidentOperationSuccess('Incident added successfully'));
      emit(IncidentLoaded(incidents));
    } on StorageFailure catch (e) {
      emit(IncidentError(e.message));
    } catch (e) {
      emit(IncidentError('Failed to add incident'));
    }
  }

  Future<void> _onUpdateIncident(
      UpdateIncident event,
      Emitter<IncidentState> emit,
      ) async {
    try {
      await incidentRepository.updateIncident(event.incident);
      final incidents = await incidentRepository.getAllIncidents();
      emit(const IncidentOperationSuccess('Incident updated successfully'));
      emit(IncidentLoaded(incidents));
    } on StorageFailure catch (e) {
      emit(IncidentError(e.message));
    } catch (e) {
      emit(IncidentError('Failed to update incident'));
    }
  }

  Future<void> _onDeleteIncident(
      DeleteIncident event,
      Emitter<IncidentState> emit,
      ) async {
    try {
      await incidentRepository.deleteIncident(event.id);
      final incidents = await incidentRepository.getAllIncidents();
      emit(const IncidentOperationSuccess('Incident deleted successfully'));
      emit(IncidentLoaded(incidents));
    } on StorageFailure catch (e) {
      emit(IncidentError(e.message));
    } catch (e) {
      emit(IncidentError('Failed to delete incident'));
    }
  }
}