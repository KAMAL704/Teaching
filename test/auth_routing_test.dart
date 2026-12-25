import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coaching/app.dart';
import 'package:smart_coaching/core/routing/app_router.dart';
import 'package:smart_coaching/features/auth/domain/auth_state.dart';
import 'package:smart_coaching/features/auth/presentation/controllers/auth_controller.dart';
import 'package:smart_coaching/shared/models/user_profile.dart';
import 'package:smart_coaching/shared/models/user_role.dart';

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initial);
  final AppAuthState _initial;

  @override
  AppAuthState build() => _initial;
}

UserProfile _makeProfile({required UserRole role, bool isActive = true}) {
  final now = DateTime.utc(2026, 12, 25);
  return UserProfile(
    id: 'user-${role.value}',
    fullName: 'Test ${role.label}',
    email: '${role.value}@smartcoaching.dev',
    role: role,
    isActive: isActive,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('Role-based GoRouter guards', () {
    testWidgets('unauthenticated user is redirected to login screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => _FakeAuthController(const AuthUnauthenticated()),
            ),
          ],
          child: const SmartCoachingApp(supabaseReady: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Student Login'), findsOneWidget);
      expect(find.text('Sign In as Student'), findsOneWidget);

      await tester.tap(find.text('Teacher'));
      await tester.pumpAndSettle();

      expect(find.text('Teacher Login'), findsOneWidget);
      expect(find.text('Sign In as Teacher'), findsOneWidget);
    });

    testWidgets('student cannot navigate to /admin and stays on /student', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              AuthAuthenticated(profile: _makeProfile(role: UserRole.student)),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SmartCoachingApp(supabaseReady: true),
        ),
      );
      await tester.pumpAndSettle();

      final router = container.read(appRouterProvider);
      expect(router.state.matchedLocation, '/student');

      router.go('/admin');
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, '/student');
      expect(find.text('Welcome back, Test Student'), findsOneWidget);
    });

    testWidgets('teacher cannot navigate to /admin and stays on /teacher', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              AuthAuthenticated(profile: _makeProfile(role: UserRole.teacher)),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SmartCoachingApp(supabaseReady: true),
        ),
      );
      await tester.pumpAndSettle();

      final router = container.read(appRouterProvider);
      expect(router.state.matchedLocation, '/teacher');

      router.go('/admin');
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, '/teacher');
      expect(find.text('Welcome, Test Teacher'), findsOneWidget);
    });

    testWidgets('suspended user is locked to SuspendedAccountScreen', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              AuthSuspended(
                profile: _makeProfile(role: UserRole.student, isActive: false),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SmartCoachingApp(supabaseReady: true),
        ),
      );
      await tester.pumpAndSettle();

      final router = container.read(appRouterProvider);
      expect(router.state.matchedLocation, '/suspended');
      expect(find.text('Account Suspended'), findsOneWidget);

      router.go('/student');
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, '/suspended');
      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}

