
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/custom_button.dart';
import '../bloc/incident_bloc/incident_bloc.dart';
import '../bloc/incident_bloc/incident_event.dart';
import '../bloc/incident_bloc/incident_state.dart';
import '../models/incident.dart';
import '../utils/app_colors.dart';
import '../utils/date_formatter.dart';

class IncidentDetailScreen extends StatelessWidget {
  final IncidentModel incident;

  const IncidentDetailScreen({super.key, required this.incident});

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'Low':
        return AppColors.severityLow;
      case 'Medium':
        return AppColors.severityMedium;
      case 'High':
        return AppColors.severityHigh;
      case 'Critical':
        return AppColors.severityCritical;
      default:
        return AppColors.textSecondary;
    }
  }

  void _updateStatus(BuildContext context, String newStatus) {
    final updatedIncident = IncidentModel(
      id: incident.id,
      title: incident.title,
      description: incident.description,
      type: incident.type,
      severity: incident.severity,
      location: incident.location,
      dateTime: incident.dateTime,
      reportedBy: incident.reportedBy,
      status: newStatus,
      witnesses: incident.witnesses,
    );
    context.read<IncidentBloc>().add(UpdateIncident(updatedIncident));
  }

  void _deleteIncident(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Incident'),
        content: const Text('Are you sure you want to delete this incident?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<IncidentBloc>().add(DeleteIncident(incident.id));
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Incident Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteIncident(context),
          ),
        ],
      ),
      body: BlocListener<IncidentBloc, IncidentState>(
        listener: (context, state) {
          if (state is IncidentOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
              ),
            );
          } else if (state is IncidentError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            incident.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getSeverityColor(incident.severity),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            incident.severity,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      icon: Icons.category,
                      label: 'Type',
                      value: incident.type,
                    ),
                    _DetailRow(
                      icon: Icons.location_on,
                      label: 'Location',
                      value: incident.location,
                    ),
                    _DetailRow(
                      icon: Icons.calendar_today,
                      label: 'Date & Time',
                      value: DateFormatter.formatDateTime(incident.dateTime),
                    ),
                    _DetailRow(
                      icon: Icons.person,
                      label: 'Reported By',
                      value: incident.reportedBy,
                    ),
                    _DetailRow(
                      icon: Icons.info,
                      label: 'Status',
                      value: incident.status,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      incident.description,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (incident.witnesses != null && incident.witnesses!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Witnesses',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...incident.witnesses!.map((witness) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Text(witness),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              if (incident.status != 'Resolved')
                CustomButton(
                  text: 'Mark as Resolved',
                  onPressed: () => _updateStatus(context, 'Resolved'),
                  backgroundColor: AppColors.success,
                )
              else
                CustomButton(
                  text: 'Reopen Incident',
                  onPressed: () => _updateStatus(context, 'Pending'),
                  backgroundColor: AppColors.warning,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}