import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/user_role.dart';
import 'admin_user_repository.dart';

/// Modal dialog enabling Super Admin to securely provision a Teacher or Student
/// login account via the server-side `create-user` Edge Function.
class CreateUserDialog extends ConsumerStatefulWidget {
  const CreateUserDialog({super.key, required this.role});

  final UserRole role;

  static Future<bool> show(BuildContext context, {required UserRole role}) async {
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CreateUserDialog(role: role),
    );
    return created ?? false;
  }

  @override
  ConsumerState<CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends ConsumerState<CreateUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _qualificationCtrl = TextEditingController();
  final _specializationCtrl = TextEditingController();
  final _guardianNameCtrl = TextEditingController();
  final _guardianPhoneCtrl = TextEditingController();
  final _sessionCtrl = TextEditingController(
    text: '${DateTime.now().year}-${DateTime.now().year + 1}',
  );

  bool _obscurePassword = false;
  bool _submitting = false;
  String? _error;
  CreatedUserResult? _created;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _qualificationCtrl.dispose();
    _specializationCtrl.dispose();
    _guardianNameCtrl.dispose();
    _guardianPhoneCtrl.dispose();
    _sessionCtrl.dispose();
    super.dispose();
  }

  void _generatePassword() {
    const chars =
        'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789@#\$%&*';
    final rand = Random.secure();
    final generated = List.generate(
      12,
      (_) => chars[rand.nextInt(chars.length)],
    ).join();
    setState(() {
      _passwordCtrl.text = generated;
      _obscurePassword = false;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final result = await ref
          .read(adminUserRepositoryProvider)
          .createUser(
            fullName: _nameCtrl.text,
            email: _emailCtrl.text,
            password: _passwordCtrl.text,
            role: widget.role,
            phone: _phoneCtrl.text,
            qualification: widget.role == UserRole.teacher
                ? _qualificationCtrl.text
                : null,
            specialization: widget.role == UserRole.teacher
                ? _specializationCtrl.text
                : null,
            guardianName: widget.role == UserRole.student
                ? _guardianNameCtrl.text
                : null,
            guardianPhone: widget.role == UserRole.student
                ? _guardianPhoneCtrl.text
                : null,
            academicSession: widget.role == UserRole.student
                ? _sessionCtrl.text
                : null,
          );
      if (!mounted) return;
      setState(() => _created = result);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Failed to create account. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = widget.role == UserRole.teacher;
    final label = widget.role.label;

    if (_created != null) {
      final credentialsText =
          'Smart Coaching $label Login\n'
          'ID Code: ${_created!.roleCode ?? '-'}\n'
          'Email: ${_created!.email}\n'
          'Temporary Password: ${_passwordCtrl.text}\n'
          '(Please change password after first login.)';

      return AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success),
            const SizedBox(width: 10),
            Expanded(child: Text('$label Account Created')),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Share these credentials securely with ${_created!.fullName}. '
                'The account is confirmed and ready to sign in right away.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  credentialsText,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
                ),
              ),
            ],
          ),
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: credentialsText));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Login credentials copied.')),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 17),
            label: const Text('Copy Credentials'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Done'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: Row(
        children: [
          Icon(widget.role.icon, color: widget.role.accentColor),
          const SizedBox(width: 10),
          Expanded(child: Text('Create $label Login')),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Any email works (Gmail, Outlook, or institute email). '
                  'Created securely via the server-side create-user Edge Function.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name *',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (v) => (v?.trim().length ?? 0) < 2
                      ? 'Enter full name (min 2 chars).'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Login email (any email) *',
                    hintText: 'name@gmail.com',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(s)) {
                      return 'Enter a valid email address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Temporary password *',
                    helperText: 'Minimum 8 characters',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Generate strong password',
                          onPressed: _generatePassword,
                          icon: const Icon(Icons.auto_fix_high_outlined, size: 19),
                        ),
                        IconButton(
                          tooltip: _obscurePassword ? 'Show' : 'Hide',
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 19,
                          ),
                        ),
                      ],
                    ),
                  ),
                  validator: (v) => (v ?? '').length < 8
                      ? 'Password must be at least 8 characters.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number (optional)',
                    hintText: '+919876543210',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isNotEmpty &&
                        !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(s)) {
                      return 'Enter 7–15 digits (optional + prefix).';
                    }
                    return null;
                  },
                ),
                if (isTeacher) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _qualificationCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Qualification (optional)',
                      hintText: 'M.Sc. Physics / B.Tech',
                      prefixIcon: Icon(Icons.school_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _specializationCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Subject / Specialization (optional)',
                      hintText: 'Physics / Mathematics',
                      prefixIcon: Icon(Icons.science_outlined),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _sessionCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Academic session',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _guardianNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Guardian name (optional)',
                      prefixIcon: Icon(Icons.family_restroom_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _guardianPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Guardian phone (optional)',
                      prefixIcon: Icon(Icons.call_outlined),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: widget.role.accentColor),
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : Text('Create $label'),
        ),
      ],
    );
  }
}
