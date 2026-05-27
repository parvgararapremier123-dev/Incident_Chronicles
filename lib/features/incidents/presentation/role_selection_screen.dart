import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../shared/theme/app_theme.dart';
import '../providers/role_provider.dart';

class RoleSelectionScreen extends ConsumerWidget {
  final String incidentId;

  const RoleSelectionScreen({super.key, required this.incidentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SELECT YOUR ROLE'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Before you begin the investigation, choose your perspective.',
                textAlign: TextAlign.center,
                style: AppTheme.darkTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.textMuted,
                ),
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 48),
              _buildRoleCard(
                context,
                ref,
                role: Role.backend,
                icon: Icons.code,
                description: 'Focuses on application logs, exceptions, and code-level issues. Best for debugging logic errors.',
                color: Colors.blueAccent,
                delay: 200,
              ),
              const SizedBox(height: 24),
              _buildRoleCard(
                context,
                ref,
                role: Role.sre,
                icon: Icons.speed,
                description: 'Focuses on system metrics, latencies, and infrastructure health. Best for identifying bottlenecks.',
                color: Colors.greenAccent,
                delay: 300,
              ),
              const SizedBox(height: 24),
              _buildRoleCard(
                context,
                ref,
                role: Role.security,
                icon: Icons.security,
                description: 'Focuses on access patterns, authentication logs, and threat indicators. Best for investigating breaches.',
                color: Colors.redAccent,
                delay: 400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context,
    WidgetRef ref, {
    required Role role,
    required IconData icon,
    required String description,
    required Color color,
    required int delay,
  }) {
    return InkWell(
      onTap: () {
        ref.read(currentRoleProvider.notifier).state = role;
        context.pushReplacement('/incident/$incidentId');
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role.displayName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppTheme.textMuted),
          ],
        ),
      ),
    ).animate().fadeIn(delay: delay.ms).slideY(begin: 0.1, end: 0);
  }
}
