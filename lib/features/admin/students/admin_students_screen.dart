import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/models/user_role.dart';
import '../dashboard/admin_dashboard_screen.dart';
import '../users/admin_user_repository.dart';
import '../users/create_user_dialog.dart';

class AdminStudentsScreen extends ConsumerStatefulWidget {
  const AdminStudentsScreen({super.key});

  @override
  ConsumerState<AdminStudentsScreen> createState() =>
      _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends ConsumerState<AdminStudentsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(adminUsersProvider(UserRole.student));
    ref.invalidate(adminUsersProvider(UserRole.teacher));
    ref.invalidate(adminDirectoryStatsProvider);
  }

  Future<void> _openCreateDialog() async {
    final created = await CreateUserDialog.show(context, role: UserRole.student);
    if (created) _refresh();
  }

  Future<void> _toggleStatus(AdminUserEntry entry) async {
    final nextActive = !entry.isActive;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(nextActive ? 'Reactivate student?' : 'Suspend student?'),
        content: Text(
          nextActive
              ? 'Allow ${entry.fullName} to sign in again?'
              : '${entry.fullName} will be blocked from accessing courses and materials.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: nextActive ? AppColors.success : AppColors.danger,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(nextActive ? 'Reactivate' : 'Suspend'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref
          .read(adminUserRepositoryProvider)
          .setUserActiveStatus(userId: entry.id, isActive: nextActive);
      _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextActive
                ? '${entry.fullName} reactivated.'
                : '${entry.fullName} suspended.',
          ),
        ),
      );
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.danger),
      );
    }
  }

  Future<void> _promoteToTeacher(AdminUserEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change role to Teacher?'),
        content: Text(
          'Promote ${entry.fullName} (${entry.email}) to Teacher via the '
          'server-side update-user-role Edge Function?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.teacherAccent,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Promote to Teacher'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref
          .read(adminUserRepositoryProvider)
          .updateUserRole(userId: entry.id, role: UserRole.teacher);
      _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${entry.fullName} is now a Teacher.')),
      );
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(adminUsersProvider(UserRole.student));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Student Management',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Create, manage, suspend, or promote student accounts.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.studentAccent,
                          ),
                          onPressed: _openCreateDialog,
                          icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                          label: const Text('Create Student Login'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                      decoration: InputDecoration(
                        hintText: 'Search students by name, email, or student code...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.clear_rounded),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 18),
                    studentsAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(40),
                        child: LoadingStateView(message: 'Loading students...'),
                      ),
                      error: (err, _) => ErrorStateView(
                        title: 'Could Not Load Students',
                        message: err.toString(),
                        onRetry: _refresh,
                      ),
                      data: (students) {
                        final filtered = students.where((s) {
                          if (_query.isEmpty) return true;
                          return s.fullName.toLowerCase().contains(_query) ||
                              s.email.toLowerCase().contains(_query) ||
                              (s.code?.toLowerCase().contains(_query) ?? false);
                        }).toList();

                        if (filtered.isEmpty) {
                          return EmptyStateView(
                            icon: Icons.school_outlined,
                            title: students.isEmpty
                                ? 'No students yet'
                                : 'No matching students',
                            message: students.isEmpty
                                ? 'Students can self-register or you can create login IDs here.'
                                : 'Try adjusting your search query.',
                          );
                        }

                        return Column(
                          children: [
                            for (final s in filtered)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 22,
                                          backgroundColor: AppColors
                                              .studentAccent
                                              .withValues(alpha: 0.14),
                                          child: Text(
                                            s.initials,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.studentAccent,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 4,
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                children: [
                                                  Text(
                                                    s.fullName,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  if (s.code != null)
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .surfaceContainerHighest,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        s.code!,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: (s.isActive
                                                              ? AppColors.success
                                                              : AppColors.danger)
                                                          .withValues(
                                                            alpha: 0.12,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            999,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      s.isActive
                                                          ? 'Active'
                                                          : 'Suspended',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: s.isActive
                                                            ? AppColors.success
                                                            : AppColors.danger,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                [
                                                  s.email,
                                                  if (s.academicSession != null)
                                                    'Session ${s.academicSession}',
                                                  if (s.phone != null) s.phone!,
                                                ].join(' • '),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (value) async {
                                            if (value == 'copy_email') {
                                              await Clipboard.setData(
                                                ClipboardData(text: s.email),
                                              );
                                              if (!context.mounted) return;
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Email copied.'),
                                                ),
                                              );
                                            } else if (value == 'promote') {
                                              await _promoteToTeacher(s);
                                            } else if (value == 'toggle') {
                                              await _toggleStatus(s);
                                            }
                                          },
                                          itemBuilder: (_) => [
                                            const PopupMenuItem(
                                              value: 'copy_email',
                                              child: Text('Copy Email ID'),
                                            ),
                                            const PopupMenuItem(
                                              value: 'promote',
                                              child: Text('Change Role to Teacher'),
                                            ),
                                            PopupMenuItem(
                                              value: 'toggle',
                                              child: Text(
                                                s.isActive
                                                    ? 'Suspend Account'
                                                    : 'Reactivate Account',
                                              ),
                                            ),
                                          ],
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

