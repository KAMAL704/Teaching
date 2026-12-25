import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/errors/app_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/state_views.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';

class ProfileManagementView extends ConsumerStatefulWidget {
  const ProfileManagementView({super.key});

  @override
  ConsumerState<ProfileManagementView> createState() =>
      _ProfileManagementViewState();
}

class _ProfileManagementViewState extends ConsumerState<ProfileManagementView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _guardianNameCtrl = TextEditingController();
  final _guardianPhoneCtrl = TextEditingController();
  final _qualificationCtrl = TextEditingController();
  final _specializationCtrl = TextEditingController();

  String? _hydratedUserId;
  bool _saving = false;
  bool _uploadingAvatar = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _guardianNameCtrl.dispose();
    _guardianPhoneCtrl.dispose();
    _qualificationCtrl.dispose();
    _specializationCtrl.dispose();
    super.dispose();
  }

  void _hydrateFromState(AuthAuthenticated auth) {
    if (_hydratedUserId == auth.profile.id) return;
    _hydratedUserId = auth.profile.id;
    _nameCtrl.text = auth.profile.fullName;
    _phoneCtrl.text = auth.profile.phone ?? '';
    _guardianNameCtrl.text = auth.studentProfile?.guardianName ?? '';
    _guardianPhoneCtrl.text = auth.studentProfile?.guardianPhone ?? '';
    _qualificationCtrl.text = auth.teacherProfile?.qualification ?? '';
    _specializationCtrl.text = auth.teacherProfile?.specialization ?? '';
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(
            fullName: _nameCtrl.text,
            phone: _phoneCtrl.text,
            guardianName: _guardianNameCtrl.text,
            guardianPhone: _guardianPhoneCtrl.text,
            qualification: _qualificationCtrl.text,
            specialization: _specializationCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved to database.')),
      );
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final nameParts = file.name.split('.');
    final ext = nameParts.length > 1 ? nameParts.last : 'jpg';

    setState(() => _uploadingAvatar = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .uploadAvatar(bytes: bytes, fileExtension: ext);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated securely.')),
      );
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    if (authState is! AuthAuthenticated) {
      return const LoadingStateView(message: 'Loading profile...');
    }

    _hydrateFromState(authState);
    final profile = authState.profile;
    final sp = authState.studentProfile;
    final tp = authState.teacherProfile;
    final dateFmt = DateFormat.yMMMd();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 44,
                            backgroundColor: profile.role.accentColor
                                .withValues(alpha: 0.16),
                            backgroundImage:
                                (authState.avatarSignedUrl != null &&
                                    authState.avatarSignedUrl!.isNotEmpty)
                                ? NetworkImage(authState.avatarSignedUrl!)
                                : null,
                            child:
                                (authState.avatarSignedUrl == null ||
                                    authState.avatarSignedUrl!.isEmpty)
                                ? Text(
                                    profile.initials,
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: profile.role.accentColor,
                                    ),
                                  )
                                : null,
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Material(
                              color: profile.role.accentColor,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _uploadingAvatar
                                    ? null
                                    : _pickAndUploadAvatar,
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: _uploadingAvatar
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.camera_alt_outlined,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.fullName,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profile.email,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _InfoChip(
                                icon: profile.role.icon,
                                label: profile.role.label,
                                color: profile.role.accentColor,
                              ),
                              _InfoChip(
                                icon: Icons.check_circle_outline_rounded,
                                label: profile.isActive ? 'Active' : 'Suspended',
                                color: profile.isActive
                                    ? AppColors.success
                                    : AppColors.danger,
                              ),
                              if (sp != null)
                                _InfoChip(
                                  icon: Icons.badge_outlined,
                                  label: sp.studentCode,
                                  color: AppColors.navy,
                                ),
                              if (tp != null)
                                _InfoChip(
                                  icon: Icons.badge_outlined,
                                  label: tp.employeeCode,
                                  color: AppColors.navy,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Personal Details',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Role, email, and institute codes are protected server-side '
                          'and can only be modified by authorized workflows.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) => (v?.trim().length ?? 0) < 2
                              ? 'Enter at least 2 characters.'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone number',
                            hintText: '+919876543210',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (v) {
                            final s = v?.trim() ?? '';
                            if (s.isNotEmpty &&
                                !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(s)) {
                              return 'Enter a valid phone number (7–15 digits).';
                            }
                            return null;
                          },
                        ),
                        if (sp != null) ...[
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 20),
                          Text(
                            'Student & Guardian Details',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Academic Session: ${sp.academicSession ?? 'Not assigned'}  •  '
                            'Enrolled: ${dateFmt.format(sp.enrollmentDate)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _guardianNameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Guardian name',
                              prefixIcon: Icon(Icons.family_restroom_outlined),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _guardianPhoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Guardian phone',
                              prefixIcon: Icon(Icons.call_outlined),
                            ),
                            validator: (v) {
                              final s = v?.trim() ?? '';
                              if (s.isNotEmpty &&
                                  !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(s)) {
                                return 'Enter a valid phone number (7–15 digits).';
                              }
                              return null;
                            },
                          ),
                        ],
                        if (tp != null) ...[
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 20),
                          Text(
                            'Faculty Details',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Employee Code: ${tp.employeeCode}  •  '
                            'Joined: ${dateFmt.format(tp.joiningDate)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _qualificationCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Qualification',
                              prefixIcon: Icon(Icons.school_outlined),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _specializationCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Specialization',
                              prefixIcon: Icon(Icons.science_outlined),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined, size: 18),
                            label: Text(_saving ? 'Saving...' : 'Save Changes'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

