import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/domain/auth_state.dart';
import '../../auth/presentation/controllers/auth_controller.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth is! AuthAuthenticated) return const SizedBox.shrink();

    final profile = auth.profile;
    final sp = auth.studentProfile;

    final modules = [
      (
        'Live Classes',
        'Join scheduled classes & chat',
        Icons.live_tv_rounded,
        '/student/live-classes',
        'Phase 3',
      ),
      (
        'Recorded Classes',
        'Resume lectures & track progress',
        Icons.play_circle_outline_rounded,
        '/student/recordings',
        'Phase 3',
      ),
      (
        'Tests & Exams',
        'Live tests, offline papers & PYQs',
        Icons.quiz_outlined,
        '/student/tests',
        'Phase 5',
      ),
      (
        'Offline Practice',
        'Download & sync MCQ sets',
        Icons.offline_pin_outlined,
        '/student/practice',
        'Phase 6',
      ),
      (
        'Study Materials',
        'Protected PDFs, notes & images',
        Icons.folder_copy_outlined,
        '/student/materials',
        'Phase 4',
      ),
      (
        'Results & Analytics',
        'Scores, batch rank & weak topics',
        Icons.analytics_outlined,
        '/student/results',
        'Phase 5',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WelcomeBanner(
                name: profile.fullName,
                badge: sp?.studentCode ?? 'Student Account',
                subtitle: sp?.academicSession != null
                    ? 'Academic Session ${sp!.academicSession} • Verified Supabase session'
                    : 'Your student account is active and protected by Row Level Security.',
                accentColor: AppColors.studentAccent,
                onProfileTap: () => context.go('/student/profile'),
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (ctx, constraints) {
                  final cols = constraints.maxWidth >= 900
                      ? 3
                      : (constraints.maxWidth >= 560 ? 2 : 1);
                  const spacing = 16.0;
                  final itemWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      SizedBox(
                        width: itemWidth,
                        child: _StatusTile(
                          label: 'Student ID',
                          value: sp?.studentCode ?? 'Pending',
                          icon: Icons.badge_outlined,
                          color: AppColors.studentAccent,
                        ),
                      ),
                      SizedBox(
                        width: itemWidth,
                        child: _StatusTile(
                          label: 'Account Status',
                          value: profile.isActive ? 'Active' : 'Suspended',
                          icon: Icons.verified_user_outlined,
                          color: AppColors.success,
                        ),
                      ),
                      SizedBox(
                        width: itemWidth,
                        child: _StatusTile(
                          label: 'Academic Session',
                          value: sp?.academicSession ?? 'Not Assigned',
                          icon: Icons.calendar_today_outlined,
                          color: AppColors.violet,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Text(
                'Learning Modules',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (ctx, constraints) {
                  final cols = constraints.maxWidth >= 900
                      ? 3
                      : (constraints.maxWidth >= 560 ? 2 : 1);
                  const spacing = 16.0;
                  final itemWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final m in modules)
                        SizedBox(
                          width: itemWidth,
                          child: _ModuleCard(
                            title: m.$1,
                            subtitle: m.$2,
                            icon: m.$3,
                            phase: m.$5,
                            accent: AppColors.studentAccent,
                            onTap: () => context.go(m.$4),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({
    required this.name,
    required this.badge,
    required this.subtitle,
    required this.accentColor,
    required this.onProfileTap,
  });

  final String name;
  final String badge;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.navy, accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Welcome back, $name',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
            ),
            onPressed: onProfileTap,
            icon: const Icon(Icons.manage_accounts_outlined, size: 18),
            label: const Text('Manage Profile'),
          ),
        ],
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.phase,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String phase;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accent, size: 22),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      phase,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

