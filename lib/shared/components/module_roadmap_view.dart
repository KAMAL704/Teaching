import 'package:flutter/material.dart';
import '../../core/widgets/state_views.dart';

/// Displays an honest status card for modules scheduled in upcoming phases so
/// navigation never contains fake data or dead buttons.
class ModuleRoadmapView extends StatelessWidget {
  const ModuleRoadmapView({
    super.key,
    required this.icon,
    required this.title,
    required this.phaseLabel,
    required this.description,
    this.onReturn,
  });

  final IconData icon;
  final String title;
  final String phaseLabel;
  final String description;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: icon,
      badgeText: phaseLabel,
      title: title,
      message: description,
      action: onReturn != null
          ? OutlinedButton.icon(
              onPressed: onReturn,
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Back to Dashboard'),
            )
          : null,
    );
  }
}
