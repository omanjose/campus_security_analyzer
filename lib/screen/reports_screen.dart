import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../bloc/incident_bloc/incident_bloc.dart';
import '../bloc/incident_bloc/incident_state.dart';
import '../models/incident.dart';
import '../utils/app_colors.dart';
import '../utils/date_formatter.dart';


class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedFilter = 'All Time';
  final List<String> _filters = ['All Time', 'Last 7 Days', 'Last 30 Days', 'Last 90 Days'];

  List<IncidentModel> _filterIncidents(List<IncidentModel> incidents) {
    final now = DateTime.now();
    switch (_selectedFilter) {
      case 'Last 7 Days':
        return incidents.where((i) => now.difference(i.dateTime).inDays <= 7).toList();
      case 'Last 30 Days':
        return incidents.where((i) => now.difference(i.dateTime).inDays <= 30).toList();
      case 'Last 90 Days':
        return incidents.where((i) => now.difference(i.dateTime).inDays <= 90).toList();
      default:
        return incidents;
    }
  }

  Future<void> _generatePDFReport(List<IncidentModel> incidents) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Campus Security Incident Report',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Paragraph(
            text: 'Report Period: $_selectedFilter',
            style: const pw.TextStyle(fontSize: 14),
          ),
          pw.Paragraph(
            text: 'Total Incidents: ${incidents.length}',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Title', 'Type', 'Severity', 'Status'],
            data: incidents.map((i) => [
              DateFormatter.formatDate(i.dateTime),
              i.title,
              i.type,
              i.severity,
              i.status,
            ]).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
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
          final allIncidents = state.incidents;
          final filteredIncidents = _filterIncidents(allIncidents);

          final byType = <String, int>{};
          final bySeverity = <String, int>{};
          for (var incident in filteredIncidents) {
            byType[incident.type] = (byType[incident.type] ?? 0) + 1;
            bySeverity[incident.severity] = (bySeverity[incident.severity] ?? 0) + 1;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Generate Report',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DropdownButton<String>(
                      value: _selectedFilter,
                      items: _filters.map((filter) {
                        return DropdownMenuItem(
                          value: filter,
                          child: Text(filter),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedFilter = value!);
                      },
                    ),
                  ],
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
                        'Summary Statistics',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _StatRow(
                        label: 'Total Incidents',
                        value: filteredIncidents.length.toString(),
                      ),
                      _StatRow(
                        label: 'Resolved',
                        value: filteredIncidents
                            .where((i) => i.status == 'Resolved')
                            .length
                            .toString(),
                      ),
                      _StatRow(
                        label: 'Pending',
                        value: filteredIncidents
                            .where((i) => i.status == 'Pending')
                            .length
                            .toString(),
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
                        'By Type',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...byType.entries.map((entry) => _StatRow(
                        label: entry.key,
                        value: entry.value.toString(),
                      )),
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
                        'By Severity',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...bySeverity.entries.map((entry) => _StatRow(
                        label: entry.key,
                        value: entry.value.toString(),
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _generatePDFReport(filteredIncidents),
                    icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                    label: const Text(
                      'Download PDF Report',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return const Center(child: Text('No data available'));
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}