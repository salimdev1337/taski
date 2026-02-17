import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taski/core/errors/failures.dart';
import 'package:taski/features/auth/domain/entities/user.dart';
import 'package:taski/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:taski/features/auth/domain/usecases/login_usecase.dart';
import 'package:taski/features/auth/domain/usecases/logout_usecase.dart';
import 'package:taski/features/auth/domain/usecases/register_usecase.dart';
import 'package:taski/features/auth/presentation/bloc/auth_bloc.dart';

// ── Mocks ────────────────────────────────────────────────────────────────────
class MockLoginUseCase extends Mock implements LoginUseCase {}
class MockRegisterUseCase extends Mock implements RegisterUseCase {}
class MockGetCurrentUserUseCase extends Mock implements GetCurrentUserUseCase {}
class MockLogoutUseCase extends Mock implements LogoutUseCase {}

// ── Fixtures ──────────────────────────────────────────────────────────────────
final testUser = User(
  id: 'test-id',
  email: 'test@example.com',
  fullName: 'Test User',
  isActive: true,
  createdAt: DateTime(2025, 1, 1),
);

// ── Tests ─────────────────────────────────────────────────────────────────────
void main() {
  late AuthBloc bloc;
  late MockLoginUseCase mockLogin;
  late MockRegisterUseCase mockRegister;
  late MockGetCurrentUserUseCase mockGetCurrentUser;
  late MockLogoutUseCase mockLogout;

  setUp(() {
    mockLogin = MockLoginUseCase();
    mockRegister = MockRegisterUseCase();
    mockGetCurrentUser = MockGetCurrentUserUseCase();
    mockLogout = MockLogoutUseCase();
    bloc = AuthBloc(mockLogin, mockRegister, mockGetCurrentUser, mockLogout);
  });

  tearDown(() => bloc.close());

  test('initial state is AuthInitial', () {
    expect(bloc.state, const AuthInitial());
  });

  group('AuthCheckRequested', () {
    test('emits [Loading, Authenticated] when user exists', () async {
      when(() => mockGetCurrentUser()).thenAnswer(
        (_) async => Right(testUser),
      );

      bloc.add(const AuthCheckRequested());

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthAuthenticated>().having((s) => s.user.email, 'email', testUser.email),
        ]),
      );
    });

    test('emits [Loading, Unauthenticated] when no user', () async {
      when(() => mockGetCurrentUser()).thenAnswer(
        (_) async => const Left(AuthFailure('Not authenticated')),
      );

      bloc.add(const AuthCheckRequested());

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthUnauthenticated>(),
        ]),
      );
    });
  });

  group('AuthLoginRequested', () {
    test('emits [Loading, Authenticated] on success', () async {
      when(() => mockLogin('test@example.com', 'password123')).thenAnswer(
        (_) async => Right(testUser),
      );

      bloc.add(const AuthLoginRequested('test@example.com', 'password123'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthAuthenticated>().having((s) => s.user.id, 'user id', testUser.id),
        ]),
      );
    });

    test('emits [Loading, Error] on failure', () async {
      when(() => mockLogin(any(), any())).thenAnswer(
        (_) async => const Left(AuthFailure('Invalid credentials')),
      );

      bloc.add(const AuthLoginRequested('bad@test.com', 'wrongpass'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthError>().having((s) => s.message, 'message', 'Invalid credentials'),
        ]),
      );
    });
  });

  group('AuthRegisterRequested', () {
    test('emits [Loading, Authenticated] on success', () async {
      when(() => mockRegister('new@example.com', 'password123', 'New User'))
          .thenAnswer((_) async => Right(testUser));

      bloc.add(
          const AuthRegisterRequested('new@example.com', 'password123', 'New User'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthAuthenticated>(),
        ]),
      );
    });
  });

  group('AuthLogoutRequested', () {
    test('emits Unauthenticated after logout', () async {
      when(() => mockLogout()).thenAnswer(
        (_) async => const Right(null),
      );

      bloc.add(const AuthLogoutRequested());

      await expectLater(
        bloc.stream,
        emits(const AuthUnauthenticated()),
      );
    });
  });
}
