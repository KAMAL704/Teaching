import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/app_branding.dart';
import '../../../../core/widgets/responsive_layout.dart';

class AuthScaffold extends ConsumerWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final themeToggle = IconButton(
      tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: () => ref.read(themeModeProvider.notifier).toggleLightDark(),
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );

    final formCard = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isDesktop) ...[
            const Center(
              child: AppBrandMark(
                size: 46,
                subtitle: 'Online Learning Platform',
              ),
            ),
            const SizedBox(height: 28),
          ],
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          child,
        ],
      ),
    );

    if (!isDesktop) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [themeToggle, const SizedBox(width: 8)],
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: formCard,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.navyDark, AppColors.navy, Color(0xFF2B246D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppBrandMark(
                    size: 44,
                    onDark: true,
                    subtitle: 'EdTech Management Platform',
                  ),
                  const Spacer(),
                  const Text(
                    'Empowering modern coaching institutes with one unified platform.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    AppConstants.instituteTagline,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const _FeatureHighlight(
                    icon: Icons.verified_user_outlined,
                    title: 'Role-Based Security',
                    text: 'Server-enforced RLS across Student, Teacher, and Admin panels.',
                  ),
                  const SizedBox(height: 16),
                  const _FeatureHighlight(
                    icon: Icons.devices_rounded,
                    title: 'Android, iOS & Web',
                    text: 'One responsive codebase synced in real time with Supabase.',
                  ),
                  const SizedBox(height: 16),
                  const _FeatureHighlight(
                    icon: Icons.shield_outlined,
                    title: 'Protected Learning Content',
                    text: 'Private storage, short-lived signed access, and audit logging.',
                  ),
                  const Spacer(),
                  Text(
                    '© ${DateTime.now().year} ${AppConstants.instituteName}. All rights reserved.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Stack(
              children: [
                Positioned(top: 16, right: 20, child: themeToggle),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(40),
                    child: formCard,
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

class _FeatureHighlight extends StatelessWidget {
  const _FeatureHighlight({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                text,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

