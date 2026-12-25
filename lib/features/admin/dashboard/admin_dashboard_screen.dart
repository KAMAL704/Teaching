import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/domain/auth_state.dart';
import '../../auth/presentation/controllers/auth_controller.dart';

class AdminDirectoryStats {
  const AdminDirectoryStats({
    required this.totalUsers,
    required this.activeUsers,
    required this.students,
    required this.teachers,
    required this.admins,
    required this.suspended,
  });

  final int totalUsers;
  final int activeUsers;
  final int students;
  final int teachers;
  final int admins;
  final int suspended;
}

/// Real database-backed user directory summary fetched under Admin RLS.
final adminDirectoryStatsProvider = FutureProvider<AdminDirectoryStats>((
  ref,
) async {
  final client = ref.watch(supabaseClientProvider);
  final rows = await client
      .from(AppConstants.profilesTable)
      .select('role, is_active, deleted_at');

  var students = 0;
  var teachers = 0;
  var admins = 0;
  var active = 0;
  var suspended = 0;

  for (final row in rows) {
    final role = row['role'] as String?;
    final isActive = (row['is_active'] as bool? ?? false) &&
        row['deleted_at'] == null;
    if (isActive) {
      active++;
    } else {
      suspended++;
    }
    switch (role) {
      case 'student':
        students++;
      case 'teacher':
        teachers++;
      case 'admin':
        admins++;
    }
  }

  return AdminDirectoryStats(
    totalUsers: rows.length,
    activeUsers: active,
    students: students,
    teachers: teachers,
    admins: admins,
    suspended: suspended,
  );
});

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth is! AuthAuthenticated) return const SizedBox.shrink();

    final statsAsync = ref.watch(adminDirectoryStatsProvider);

    final modules = [
      (
        'Students',
        'Create, suspend & manage students',
        Icons.school_outlined,
        '/admin/students',
        'Live',
      ),
      (
        'Teachers',
        'Create teacher logins & manage access',
        Icons.co_present_outlined,
        '/admin/teachers',
        'Live',
      ),
      (
        'Courses & Syllabus',
        'Courses, subjects, chapters & fees',
        Icons.menu_book_outlined,
        '/admin/courses',
        'Phase 2',
      ),
      (
        'Batches',
        'Schedules, capacity & rosters',
        Icons.groups_2_outlined,
        '/admin/batches',
        'Phase 2',
      ),
      (
        'Payments',
        'Fee plans, Razorpay & receipts',
        Icons.account_balance_wallet_outlined,
        '/admin/payments',
        'Phase 7',
      ),
      (
        'Reports & Audit',
        'Institute metrics & security logs',
        Icons.analytics_outlined,
        '/admin/reports',
        'Phase 7',
      ),
    ];

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(adminDirectoryStatsProvider),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.navyDark, AppColors.navyLight],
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
                              child: const Text(
                                'Super Admin Control Plane',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Hello, ${auth.profile.fullName}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Live user counts below are fetched directly from '
                              'PostgreSQL under Admin Row Level Security.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.teacherAccent,
                            ),
                            onPressed: () => context.go('/admin/teachers'),
                            icon: const Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 18,
                            ),
                            label: const Text('Create Teacher Login'),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                            ),
                            onPressed: () =>
                                ref.invalidate(adminDirectoryStatsProvider),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Refresh Counts'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                statsAsync.when(
                  loading: () => const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  error: (err, _) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Unable to load directory statistics: ${err is PostgrestException ? err.message : err}',
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ),
                  ),
                  data: (stats) => LayoutBuilder(
                    builder: (ctx, constraints) {
                      final cols = constraints.maxWidth >= 960
                          ? 4
                          : (constraints.maxWidth >= 560 ? 2 : 1);
                      const spacing = 16.0;
                      final itemWidth =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      final cards = [
                        (
                          'Total Users',
                          '${stats.totalUsers}',
                          Icons.people_outline_rounded,
                          AppColors.navy,
                        ),
                        (
                          'Students',
                          '${stats.students}',
                          Icons.school_outlined,
                          AppColors.studentAccent,
                        ),
                        (
                          'Teachers',
                          '${stats.teachers}',
                          Icons.co_present_outlined,
                          AppColors.teacherAccent,
                        ),
                        (
                          'Active / Suspended',
                          '${stats.activeUsers} / ${stats.suspended}',
                          Icons.verified_user_outlined,
                          AppColors.success,
                        ),
                      ];
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final c in cards)
                            SizedBox(
                              width: itemWidth,
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: c.$4.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          c.$3,
                                          color: c.$4,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              c.$1,
                                              style: Theme.of(ctx)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: Theme.of(ctx)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              c.$2,
                                              style: Theme.of(ctx)
                                                  .textTheme
                                                  .headlineSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Administration Modules',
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
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => context.go(m.$4),
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: AppColors.navy.withValues(
                                                alpha: 0.1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              m.$3,
                                              color: Theme.of(
                                                ctx,
                                              ).colorScheme.primary,
                                              size: 22,
                                            ),
                                          ),
                                          const Spacer(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Theme.of(ctx)
                                                  .colorScheme
                                                  .surfaceContainerHighest,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              m.$5,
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
                                        m.$1,
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        m.$2,
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(ctx)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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
      ),
    );
  }
}

