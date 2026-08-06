import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../seasons/data/models/incident.dart';
import '../../providers/role_provider.dart';

class IncidentHeaderCard extends StatelessWidget {
  final Incident incident;
  final Role role;
  final List<String> affectedServices;
  final Color severityColor;

  const IncidentHeaderCard({
    super.key,
    required this.incident,
    required this.role,
    required this.affectedServices,
    required this.severityColor,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      borderRadius: 12,
      accent: severityColor,
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: severityColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'SEVERITY: ${incident.severity.toUpperCase()}',
                    style: TextStyle(color: severityColor, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
              Text(
                role.displayName.toUpperCase(),
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            incident.description,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8.0,
            runSpacing: 4.0,
            children: affectedServices.map((service) {
              return Chip(
                label: Text(service, style: const TextStyle(fontSize: 11, color: AppTheme.textPrimary)),
                backgroundColor: AppTheme.surfaceElevated,
                padding: EdgeInsets.zero,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}