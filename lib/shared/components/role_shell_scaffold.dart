import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/app_branding.dart';
import '../../core/widgets/responsive_layout.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../models/user_profile.dart';
import '../models/user_role.dart';

class RoleNavDestination {
  const RoleNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
    this.showInBottomNav = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
  final bool showInBottomNav;
}

class RoleShellScaffold extends ConsumerWidget {
  const RoleShellScaffold({
    super.key,
    required this.role,
    required this.profile,
    this.avatarUrl,
    required this.destinations,
    required this.currentLocation,
    required this.child,
  });

  final UserRole role;
  final UserProfile profile;
  final String? avatarUrl;
  final List<RoleNavDestination> destinations;
  final String currentLocation;
  final Widget child;

  int get _selectedIndex {
    final idx = destinations.indexWhere(
      (d) =>
          currentLocation == d.route ||
          (d.route != role.homeRoute && currentLocation.startsWith(d.route)),
    );
    return idx >= 0 ? idx : 0;
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You will need to enter your credentials to access your account again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedIdx = _selectedIndex;
    final activeDest = destinations[selectedIdx];
    final scheme = Theme.of(context).colorScheme;

    final avatar = CircleAvatar(
      radius: 17,
      backgroundColor: role.accentColor.withValues(alpha: 0.16),
      backgroundImage: (avatarUrl != null && avatarUrl!.isNotEmpty)
          ? NetworkImage(avatarUrl!)
          : null,
      child: (avatarUrl == null || avatarUrl!.isEmpty)
          ? Text(
              profile.initials,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: role.accentColor,
              ),
            )
          : null,
    );

    final topBarActions = <Widget>[
      IconButton(
        tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
        onPressed: () => ref.read(themeModeProvider.notifier).toggleLightDark(),
        icon: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        ),
      ),
      const SizedBox(width: 4),
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: PopupMenuButton<String>(
          tooltip: 'Account menu',
          onSelected: (value) {
            if (value == 'profile') {
              context.go('${role.homeRoute}/profile');
            } else if (value == 'signout') {
              _confirmSignOut(context, ref);
            }
          },
          itemBuilder: (ctx) => [
            PopupMenuItem(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.fullName,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    profile.email,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'profile',
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.person_outline_rounded),
                title: Text('My Profile'),
              ),
            ),
            const PopupMenuItem(
              value: 'signout',
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.logout_rounded),
                title: Text('Sign Out'),
              ),
            ),
          ],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              avatar,
              if (isDesktop) ...[
                const SizedBox(width: 10),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      role.label,
                      style: TextStyle(
                        fontSize: 11,
                        color: role.accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
              ],
            ],
          ),
        ),
      ),
    ];

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            _Sidebar(
              role: role,
              destinations: destinations,
              selectedIndex: selectedIdx,
              onSelect: (d) => context.go(d.route),
              onSignOut: () => _confirmSignOut(context, ref),
            ),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 68,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      border: Border(
                        bottom: BorderSide(color: Theme.of(context).dividerColor),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          activeDest.label,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: role.accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            role.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: role.accentColor,
                            ),
                          ),
                        ),
                        const Spacer(),
                        ...topBarActions,
                      ],
                    ),
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final bottomDests = destinations
        .where((d) => d.showInBottomNav)
        .take(5)
        .toList();
    final bottomIndex = bottomDests.indexWhere(
      (d) => d.route == activeDest.route,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          activeDest.label,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: topBarActions,
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: AppBrandMark(
                  subtitle: '${role.label} Panel',
                  accentColor: role.accentColor,
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  itemCount: destinations.length,
                  itemBuilder: (ctx, i) {
                    final d = destinations[i];
                    final isSelected = i == selectedIdx;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      selected: isSelected,
                      selectedTileColor: role.accentColor.withValues(
                        alpha: 0.12,
                      ),
                      selectedColor: role.accentColor,
                      leading: Icon(isSelected ? d.selectedIcon : d.icon),
                      title: Text(
                        d.label,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        context.go(d.route);
                      },
                    );
                  },
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Sign Out'),
                onTap: () {
                  Navigator.of(context).pop();
                  _confirmSignOut(context, ref);
                },
              ),
            ],
          ),
        ),
      ),
      body: child,
      bottomNavigationBar: bottomDests.length >= 2
          ? NavigationBar(
              selectedIndex: bottomIndex >= 0 ? bottomIndex : 0,
              indicatorColor: role.accentColor.withValues(alpha: 0.16),
              onDestinationSelected: (idx) => context.go(bottomDests[idx].route),
              destinations: [
                for (final d in bottomDests)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon, color: role.accentColor),
                    label: d.label,
                  ),
              ],
            )
          : null,
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.role,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.onSignOut,
  });

  final UserRole role;
  final List<RoleNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<RoleNavDestination> onSelect;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          right: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppBrandMark(
                size: 40,
                subtitle: '${role.label} Panel',
                accentColor: role.accentColor,
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              itemCount: destinations.length,
              itemBuilder: (ctx, i) {
                final d = destinations[i];
                final isSelected = i == selectedIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    color: isSelected
                        ? role.accentColor.withValues(alpha: 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onSelect(d),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? d.selectedIcon : d.icon,
                              size: 20,
                              color: isSelected
                                  ? role.accentColor
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                d.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? role.accentColor
                                      : scheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onSignOut,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Sign Out',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

