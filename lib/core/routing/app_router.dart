import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/admin/dashboard/admin_dashboard_screen.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/suspended_account_screen.dart';
import '../../features/student/dashboard/student_dashboard_screen.dart';
import '../../features/teacher/dashboard/teacher_dashboard_screen.dart';
import '../../shared/components/module_roadmap_view.dart';
import '../../shared/components/profile_management_view.dart';
import '../../shared/components/role_shell_scaffold.dart';
import '../../shared/models/user_role.dart';
import '../widgets/state_views.dart';

const _studentDestinations = [
  RoleNavDestination(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    route: '/student',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Live Classes',
    icon: Icons.live_tv_outlined,
    selectedIcon: Icons.live_tv_rounded,
    route: '/student/live-classes',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Recordings',
    icon: Icons.play_circle_outline_rounded,
    selectedIcon: Icons.play_circle_rounded,
    route: '/student/recordings',
  ),
  RoleNavDestination(
    label: 'Tests',
    icon: Icons.quiz_outlined,
    selectedIcon: Icons.quiz_rounded,
    route: '/student/tests',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Practice',
    icon: Icons.offline_pin_outlined,
    selectedIcon: Icons.offline_pin_rounded,
    route: '/student/practice',
  ),
  RoleNavDestination(
    label: 'Materials',
    icon: Icons.folder_copy_outlined,
    selectedIcon: Icons.folder_copy_rounded,
    route: '/student/materials',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Results',
    icon: Icons.analytics_outlined,
    selectedIcon: Icons.analytics_rounded,
    route: '/student/results',
  ),
  RoleNavDestination(
    label: 'Profile',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    route: '/student/profile',
    showInBottomNav: true,
  ),
];

const _teacherDestinations = [
  RoleNavDestination(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    route: '/teacher',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Live Classes',
    icon: Icons.live_tv_outlined,
    selectedIcon: Icons.live_tv_rounded,
    route: '/teacher/live-classes',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Recordings',
    icon: Icons.video_library_outlined,
    selectedIcon: Icons.video_library_rounded,
    route: '/teacher/recordings',
  ),
  RoleNavDestination(
    label: 'Tests',
    icon: Icons.assignment_outlined,
    selectedIcon: Icons.assignment_rounded,
    route: '/teacher/tests',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Materials',
    icon: Icons.upload_file_outlined,
    selectedIcon: Icons.upload_file_rounded,
    route: '/teacher/materials',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Students',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups_rounded,
    route: '/teacher/students',
  ),
  RoleNavDestination(
    label: 'Profile',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    route: '/teacher/profile',
    showInBottomNav: true,
  ),
];

const _adminDestinations = [
  RoleNavDestination(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    route: '/admin',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Students',
    icon: Icons.school_outlined,
    selectedIcon: Icons.school_rounded,
    route: '/admin/students',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Teachers',
    icon: Icons.co_present_outlined,
    selectedIcon: Icons.co_present_rounded,
    route: '/admin/teachers',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Courses',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
    route: '/admin/courses',
  ),
  RoleNavDestination(
    label: 'Batches',
    icon: Icons.groups_2_outlined,
    selectedIcon: Icons.groups_2_rounded,
    route: '/admin/batches',
    showInBottomNav: true,
  ),
  RoleNavDestination(
    label: 'Payments',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet_rounded,
    route: '/admin/payments',
  ),
  RoleNavDestination(
    label: 'Reports',
    icon: Icons.analytics_outlined,
    selectedIcon: Icons.analytics_rounded,
    route: '/admin/reports',
  ),
  RoleNavDestination(
    label: 'Profile',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    route: '/admin/profile',
    showInBottomNav: true,
  ),
];

class _AuthRouterRefresh extends ChangeNotifier {
  _AuthRouterRefresh(Ref ref) {
    ref.listen<AppAuthState>(authControllerProvider, (_, _) {
      notifyListeners();
    });
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = _AuthRouterRefresh(ref);
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final location = state.matchedLocation;

      const publicAuthRoutes = {'/login', '/register', '/forgot-password'};
      final isPublicRoute = publicAuthRoutes.contains(location);

      // 1. Loading / bootstrapping session
      if (authState is AuthInitial || authState is AuthLoading) {
        return location == '/splash' ? null : '/splash';
      }

      // 2. Password recovery flow
      if (authState is AuthPasswordRecovery) {
        return location == '/reset-password' ? null : '/reset-password';
      }

      // 3. Suspended account
      if (authState is AuthSuspended) {
        return location == '/suspended' ? null : '/suspended';
      }

      // 4. Profile fetch failure
      if (authState is AuthFailure) {
        return location == '/auth-error' ? null : '/auth-error';
      }

      // 5. Unauthenticated
      if (authState is AuthUnauthenticated) {
        return isPublicRoute ? null : '/login';
      }

      // 6. Authenticated with strict role-prefix enforcement
      if (authState is AuthAuthenticated) {
        final role = authState.profile.role;
        final home = role.homeRoute;

        if (isPublicRoute ||
            location == '/splash' ||
            location == '/suspended' ||
            location == '/auth-error' ||
            location == '/reset-password' ||
            location == '/') {
          return home;
        }

        // Prevent cross-role route access (UI guard complementing server RLS).
        if (location.startsWith('/admin') && role != UserRole.admin) {
          return home;
        }
        if (location.startsWith('/teacher') && role != UserRole.teacher) {
          return home;
        }
        if (location.startsWith('/student') && role != UserRole.student) {
          return home;
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/suspended',
        builder: (context, _) {
          final auth = ref.read(authControllerProvider);
          if (auth is AuthSuspended) {
            return SuspendedAccountScreen(profile: auth.profile);
          }
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: '/auth-error',
        builder: (context, _) {
          final auth = ref.read(authControllerProvider);
          final message = auth is AuthFailure
              ? auth.message
              : 'Unable to verify your account status.';
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ErrorStateView(
                    title: 'Could Not Load Account',
                    message: message,
                    onRetry: () => ref
                        .read(authControllerProvider.notifier)
                        .refreshProfile(),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        ref.read(authControllerProvider.notifier).signOut(),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Sign Out & Switch Account'),
                  ),
                ],
              ),
            ),
          );
        },
      ),

      // ---------------- Student Shell ----------------
      ShellRoute(
        builder: (context, state, child) {
          final auth = ref.watch(authControllerProvider);
          if (auth is! AuthAuthenticated) return const SplashScreen();
          return RoleShellScaffold(
            role: UserRole.student,
            profile: auth.profile,
            avatarUrl: auth.avatarSignedUrl,
            destinations: _studentDestinations,
            currentLocation: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/student',
            builder: (_, _) => const StudentDashboardScreen(),
          ),
          GoRoute(
            path: '/student/live-classes',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.live_tv_rounded,
              title: 'Live Classes',
              phaseLabel: 'Scheduled for Phase 3',
              description:
                  'Live classes with secure Edge Function tokens (100ms/Agora) '
                  'and attendance tracking will be implemented in Phase 3.',
              onReturn: () => ctx.go('/student'),
            ),
          ),
          GoRoute(
            path: '/student/recordings',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.play_circle_outline_rounded,
              title: 'Recorded Classes',
              phaseLabel: 'Scheduled for Phase 3',
              description:
                  'Streaming lecture playback with short-lived tokens and watch '
                  'progress tracking will be implemented in Phase 3.',
              onReturn: () => ctx.go('/student'),
            ),
          ),
          GoRoute(
            path: '/student/tests',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.quiz_outlined,
              title: 'Tests & Examinations',
              phaseLabel: 'Scheduled for Phase 5',
              description:
                  'Live tests, offline question papers, and previous year '
                  'papers will be implemented in Phase 5.',
              onReturn: () => ctx.go('/student'),
            ),
          ),
          GoRoute(
            path: '/student/practice',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.offline_pin_outlined,
              title: 'Offline Practice',
              phaseLabel: 'Scheduled for Phase 6',
              description:
                  'Drift/SQLite offline question banks and idempotent sync '
                  'queues will be implemented in Phase 6.',
              onReturn: () => ctx.go('/student'),
            ),
          ),
          GoRoute(
            path: '/student/materials',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.folder_copy_outlined,
              title: 'Study Materials',
              phaseLabel: 'Scheduled for Phase 4',
              description:
                  'Private storage PDF/JPG delivery with dynamic student '
                  'watermarks and access logging will be implemented in Phase 4.',
              onReturn: () => ctx.go('/student'),
            ),
          ),
          GoRoute(
            path: '/student/results',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.analytics_outlined,
              title: 'Results & Analytics',
              phaseLabel: 'Scheduled for Phase 5',
              description:
                  'Batch rank, weak-topic analytics, and score trends will be '
                  'implemented in Phase 5.',
              onReturn: () => ctx.go('/student'),
            ),
          ),
          GoRoute(
            path: '/student/profile',
            builder: (_, _) => const ProfileManagementView(),
          ),
        ],
      ),

      // ---------------- Teacher Shell ----------------
      ShellRoute(
        builder: (context, state, child) {
          final auth = ref.watch(authControllerProvider);
          if (auth is! AuthAuthenticated) return const SplashScreen();
          return RoleShellScaffold(
            role: UserRole.teacher,
            profile: auth.profile,
            avatarUrl: auth.avatarSignedUrl,
            destinations: _teacherDestinations,
            currentLocation: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/teacher',
            builder: (_, _) => const TeacherDashboardScreen(),
          ),
          GoRoute(
            path: '/teacher/live-classes',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.live_tv_rounded,
              title: 'Live Class Management',
              phaseLabel: 'Scheduled for Phase 3',
              description:
                  'Schedule, host, record, and manage attendance for assigned '
                  'batches in Phase 3.',
              onReturn: () => ctx.go('/teacher'),
            ),
          ),
          GoRoute(
            path: '/teacher/recordings',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.video_library_outlined,
              title: 'Recorded Class Management',
              phaseLabel: 'Scheduled for Phase 3',
              description:
                  'Upload and organize recorded lectures with watch analytics '
                  'in Phase 3.',
              onReturn: () => ctx.go('/teacher'),
            ),
          ),
          GoRoute(
            path: '/teacher/tests',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.assignment_outlined,
              title: 'Test & Assignment Builder',
              phaseLabel: 'Scheduled for Phase 5',
              description:
                  'Create live tests, offline papers, PYQs, and evaluate '
                  'submissions in Phase 5.',
              onReturn: () => ctx.go('/teacher'),
            ),
          ),
          GoRoute(
            path: '/teacher/materials',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.upload_file_outlined,
              title: 'Protected PDF/JPG Uploads',
              phaseLabel: 'Scheduled for Phase 4',
              description:
                  'Upload private notes, papers, and images with secure viewer '
                  'protections and access logs in Phase 4.',
              onReturn: () => ctx.go('/teacher'),
            ),
          ),
          GoRoute(
            path: '/teacher/students',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.groups_outlined,
              title: 'Assigned Students',
              phaseLabel: 'Scheduled for Phase 2',
              description:
                  'View students assigned exclusively to your batches once '
                  'courses and batches are provisioned in Phase 2.',
              onReturn: () => ctx.go('/teacher'),
            ),
          ),
          GoRoute(
            path: '/teacher/profile',
            builder: (_, _) => const ProfileManagementView(),
          ),
        ],
      ),

      // ---------------- Admin Shell ----------------
      ShellRoute(
        builder: (context, state, child) {
          final auth = ref.watch(authControllerProvider);
          if (auth is! AuthAuthenticated) return const SplashScreen();
          return RoleShellScaffold(
            role: UserRole.admin,
            profile: auth.profile,
            avatarUrl: auth.avatarSignedUrl,
            destinations: _adminDestinations,
            currentLocation: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/admin',
            builder: (_, _) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/students',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.school_outlined,
              title: 'Student Management',
              phaseLabel: 'Scheduled for Phase 2',
              description:
                  'Create, import (CSV/Excel), assign batches, and manage '
                  'student accounts in Phase 2.',
              onReturn: () => ctx.go('/admin'),
            ),
          ),
          GoRoute(
            path: '/admin/teachers',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.co_present_outlined,
              title: 'Teacher Management',
              phaseLabel: 'Scheduled for Phase 2',
              description:
                  'Provision faculty via the create-user Edge Function and '
                  'assign subjects and batches in Phase 2.',
              onReturn: () => ctx.go('/admin'),
            ),
          ),
          GoRoute(
            path: '/admin/courses',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.menu_book_outlined,
              title: 'Courses, Subjects & Chapters',
              phaseLabel: 'Scheduled for Phase 2',
              description:
                  'Manage institute courses, syllabus hierarchy, fees, and '
                  'validity in Phase 2.',
              onReturn: () => ctx.go('/admin'),
            ),
          ),
          GoRoute(
            path: '/admin/batches',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.groups_2_outlined,
              title: 'Batch Management',
              phaseLabel: 'Scheduled for Phase 2',
              description:
                  'Create batches, assign students and teachers, and configure '
                  'schedules in Phase 2.',
              onReturn: () => ctx.go('/admin'),
            ),
          ),
          GoRoute(
            path: '/admin/payments',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Financial Management',
              phaseLabel: 'Scheduled for Phase 7',
              description:
                  'Fee plans, server-verified Razorpay webhooks, discounts, '
                  'and PDF receipts will be implemented in Phase 7.',
              onReturn: () => ctx.go('/admin'),
            ),
          ),
          GoRoute(
            path: '/admin/reports',
            builder: (ctx, _) => ModuleRoadmapView(
              icon: Icons.analytics_outlined,
              title: 'Reports & Audit Logs',
              phaseLabel: 'Scheduled for Phase 7',
              description:
                  'Institute analytics, exports, and audit log viewer will be '
                  'implemented in Phase 7.',
              onReturn: () => ctx.go('/admin'),
            ),
          ),
          GoRoute(
            path: '/admin/profile',
            builder: (_, _) => const ProfileManagementView(),
          ),
        ],
      ),
    ],
  );
});
