import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';

import '../bloc/incident_bloc/incident_bloc.dart';
import '../bloc/incident_bloc/incident_state.dart';
import '../models/incident.dart';
import '../utils/app_colors.dart';
import '../widgets/stat_card.dart';


class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Map<String, int> _getIncidentsByType(List<IncidentModel> incidents) {
    final Map<String, int> typeCount = {};
    for (var incident in incidents) {
      typeCount[incident.type] = (typeCount[incident.type] ?? 0) + 1;
    }
    return typeCount;
  }

  Map<String, int> _getIncidentsBySeverity(List<IncidentModel> incidents) {
    final Map<String, int> severityCount = {};
    for (var incident in incidents) {
      severityCount[incident.severity] = (severityCount[incident.severity] ?? 0) + 1;
    }
    return severityCount;
  }

  int _getIncidentsThisMonth(List<IncidentModel> incidents) {
    final now = DateTime.now();
    return incidents.where((i) =>
    i.dateTime.year == now.year && i.dateTime.month == now.month
    ).length;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IncidentBloc, IncidentState>(
      builder: (context, state) {
        if (state is IncidentLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is IncidentError) {
          return Center(child: Text(state.message));
        }

        if (state is IncidentLoaded) {
          final incidents = state.incidents;
          final byType = _getIncidentsByType(incidents);
          final bySeverity = _getIncidentsBySeverity(incidents);
          final thisMonth = _getIncidentsThisMonth(incidents);
          final resolved = incidents.where((i) => i.status == 'Resolved').length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Total Incidents',
                        value: incidents.length.toString(),
                        icon: Icons.report,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'This Month',
                        value: thisMonth.toString(),
                        icon: Icons.calendar_today,
                        color: AppColors.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Resolved',
                        value: resolved.toString(),
                        icon: Icons.check_circle,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Pending',
                        value: (incidents.length - resolved).toString(),
                        icon: Icons.pending,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Incidents by Type',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 250,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: byType.isEmpty
                      ? const Center(child: Text('No data available'))
                      : PieChart(
                    PieChartData(
                      sections: byType.entries.map((entry) {
                        final colors = [
                          AppColors.primary,
                          AppColors.secondary,
                          AppColors.accent,
                          AppColors.success,
                          AppColors.warning,
                        ];
                        final index = byType.keys.toList().indexOf(entry.key);
                        return PieChartSectionData(
                          value: entry.value.toDouble(),
                          title: entry.key,
                          color: colors[index % colors.length],
                          radius: 100,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Severity Distribution',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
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
                    children: bySeverity.entries.map((entry) {
                      final total = incidents.length;
                      final percentage = (entry.value / total * 100).toStringAsFixed(1);
                      Color color;
                      switch (entry.key) {
                        case 'Low':
                          color = AppColors.severityLow;
                          break;
                        case 'Medium':
                          color = AppColors.severityMedium;
                          break;
                        case 'High':
                          color = AppColors.severityHigh;
                          break;
                        case 'Critical':
                          color = AppColors.severityCritical;
                          break;
                        default:
                          color = AppColors.textSecondary;
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '${entry.value} ($percentage%)',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        }

        return const Center(child: Text('No incidents found'));
      },
    );
  }
}