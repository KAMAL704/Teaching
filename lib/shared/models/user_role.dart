import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/theme/app_colors.dart';

@JsonEnum(valueField: 'value')
enum UserRole {
  student('student', 'Student', '/student'),
  teacher('teacher', 'Teacher', '/teacher'),
  admin('admin', 'Super Admin', '/admin');

  const UserRole(this.value, this.label, this.homeRoute);

  final String value;
  final String label;
  final String homeRoute;

  Color get accentColor {
    switch (this) {
      case UserRole.student:
        return AppColors.studentAccent;
      case UserRole.teacher:
        return AppColors.teacherAccent;
      case UserRole.admin:
        return AppColors.adminAccent;
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.student:
        return Icons.menu_book_rounded;
      case UserRole.teacher:
        return Icons.co_present_rounded;
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
    }
  }

  static UserRole fromValue(String? raw) {
    return UserRole.values.firstWhere(
      (r) => r.value == raw?.toLowerCase().trim(),
      orElse: () => UserRole.student,
    );
  }
}

