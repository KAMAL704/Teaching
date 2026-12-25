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

class AdminTeachersScreen extends ConsumerStatefulWidget {
  const AdminTeachersScreen({super.key});

  @override
  ConsumerState<AdminTeachersScreen> createState() =>
      _AdminTeachersScreenState();
}

class _AdminTeachersScreenState extends ConsumerState<AdminTeachersScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(adminUsersProvider(UserRole.teacher));
    ref.invalidate(adminDirectoryStatsProvider);
  }

  Future<void> _openCreateDialog() async {
    final created = await CreateUserDialog.show(context, role: UserRole.teacher);
    if (created) _refresh();
  }

  Future<void> _toggleStatus(AdminUserEntry entry) async {
    final nextActive = !entry.isActive;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(nextActive ? 'Reactivate teacher?' : 'Suspend teacher?'),
        content: Text(
          nextActive
              ? 'Allow ${entry.fullName} (${entry.email}) to sign in again?'
              : '${entry.fullName} will be signed out and blocked from protected content.',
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

  @override
  Widget build(BuildContext context) {
    final teachersAsync = ref.watch(adminUsersProvider(UserRole.teacher));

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
                              'Teacher Management',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Create teacher login IDs and manage faculty access.',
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
                            backgroundColor: AppColors.teacherAccent,
                          ),
                          onPressed: _openCreateDialog,
                          icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                          label: const Text('Create Teacher Login'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                      decoration: InputDecoration(
                        hintText: 'Search teachers by name, email, or employee code...',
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
                    teachersAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(40),
                        child: LoadingStateView(message: 'Loading teachers...'),
                      ),
                      error: (err, _) => ErrorStateView(
                        title: 'Could Not Load Teachers',
                        message: err.toString(),
                        onRetry: _refresh,
                      ),
                      data: (teachers) {
                        final filtered = teachers.where((t) {
                          if (_query.isEmpty) return true;
                          return t.fullName.toLowerCase().contains(_query) ||
                              t.email.toLowerCase().contains(_query) ||
                              (t.code?.toLowerCase().contains(_query) ?? false) ||
                              (t.specialization?.toLowerCase().contains(_query) ??
                                  false);
                        }).toList();

                        if (filtered.isEmpty) {
                          return EmptyStateView(
                            icon: Icons.co_present_outlined,
                            title: teachers.isEmpty
                                ? 'No teachers yet'
                                : 'No matching teachers',
                            message: teachers.isEmpty
                                ? 'Create your first teacher login ID so faculty can '
                                      'sign in from the Teacher tab.'
                                : 'Try adjusting your search query.',
                            action: teachers.isEmpty
                                ? FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.teacherAccent,
                                    ),
                                    onPressed: _openCreateDialog,
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text('Create Teacher Login'),
                                  )
                                : null,
                          );
                        }

                        return Column(
                          children: [
                            for (final t in filtered)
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
                                              .teacherAccent
                                              .withValues(alpha: 0.14),
                                          child: Text(
                                            t.initials,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.teacherAccent,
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
                                                    t.fullName,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  if (t.code != null)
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
                                                        t.code!,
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
                                                      color: (t.isActive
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
                                                      t.isActive
                                                          ? 'Active'
                                                          : 'Suspended',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: t.isActive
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
                                                  t.email,
                                                  if (t.phone != null) t.phone!,
                                                  if (t.specialization != null)
                                                    t.specialization!,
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
                                                ClipboardData(text: t.email),
                                              );
                                              if (!context.mounted) return;
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Email copied.'),
                                                ),
                                              );
                                            } else if (value == 'toggle') {
                                              await _toggleStatus(t);
                                            }
                                          },
                                          itemBuilder: (_) => [
                                            const PopupMenuItem(
                                              value: 'copy_email',
                                              child: Text('Copy Email ID'),
                                            ),
                                            PopupMenuItem(
                                              value: 'toggle',
                                              child: Text(
                                                t.isActive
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

