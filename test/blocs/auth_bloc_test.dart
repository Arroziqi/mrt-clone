import 'package:flutter_test/flutter_test.dart';
import 'package:mrt_clone/core/network/api_client.dart';
import 'package:mrt_clone/core/network/token_storage.dart';
import 'package:mrt_clone/demo/demo_backend.dart';
import 'package:mrt_clone/features/auth/data/repository/auth_repository_impl.dart';
import 'package:mrt_clone/features/auth/domain/models/user_model.dart';
import 'package:mrt_clone/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mrt_clone/features/auth/presentation/bloc/auth_event.dart';
import 'package:mrt_clone/features/auth/presentation/bloc/auth_state.dart';

import '../support/fakes.dart';

AuthBloc blocFor(ApiClient client, TokenStorage tokens) => AuthBloc(
      authRepository: AuthRepositoryImpl(apiClient: client, tokenStorage: tokens),
      tokenStorage: tokens,
    );

void main() {
  late InMemoryTokenStorage tokens;
  setUp(() => tokens = InMemoryTokenStorage());

  test('starts signed out without a token', () async {
    final bloc = blocFor(demoClient(demoBackend(), tokens: tokens), tokens);
    final states = expectLater(bloc.stream, emitsInOrder([AuthLoading(), Unauthenticated()]));
    bloc.add(AppStarted());
    await states;
  });

  test('restores the session from a stored token', () async {
    await tokens.saveToken(DemoBackend.sessionToken);
    final bloc = blocFor(demoClient(demoBackend(), tokens: tokens), tokens);
    final states = expectLater(
      bloc.stream,
      emitsInOrder([
        AuthLoading(),
        isA<Authenticated>().having((s) => s.user.fullName, 'name', 'Demo Traveller'),
      ]),
    );
    bloc.add(AppStarted());
    await states;
  });

  test('drops a token the server rejects', () async {
    await tokens.saveToken('stale');
    final bloc = blocFor(demoClient(demoBackend(), tokens: tokens), tokens);
    final states = expectLater(bloc.stream, emitsInOrder([AuthLoading(), Unauthenticated()]));
    bloc.add(AppStarted());
    await states;
    expect(await tokens.getToken(), isNull);
  });

  test('login stores the token and logout removes it', () async {
    final bloc = blocFor(demoClient(demoBackend(), tokens: tokens), tokens);
    final states = expectLater(
      bloc.stream,
      emitsInOrder([AuthLoading(), isA<Authenticated>(), AuthLoading(), Unauthenticated()]),
    );
    bloc.add(const LoggedIn(phoneNumber: DemoBackend.demoPhone, password: ''));
    await bloc.stream.firstWhere((s) => s is Authenticated);
    expect(await tokens.getToken(), DemoBackend.sessionToken);
    bloc.add(LoggedOut());
    await states;
    expect(await tokens.getToken(), isNull);
  });

  test('a failed login reports the server message', () async {
    final bloc = blocFor(failingClient('Invalid credentials', status: 401, tokens: tokens), tokens);
    final states = expectLater(
      bloc.stream,
      emitsInOrder([
        AuthLoading(),
        isA<AuthError>().having((s) => s.message, 'message', contains('Invalid credentials')),
      ]),
    );
    bloc.add(const LoggedIn(phoneNumber: '1', password: '000000'));
    await states;
  });

  test('a failed profile update keeps the user signed in', () async {
    const user = UserModel(id: '1', fullName: 'A', email: 'a@example.com', phoneNumber: '1');
    await tokens.saveToken('token');
    final client = ApiClient(
      tokenStorage: tokens,
      httpClientAdapter: RecordingAdapter(
        (options) => options.method == 'GET'
            ? (200, {'success': true, 'data': user.toJson()})
            : (400, {'success': false, 'message': 'Invalid email format'}),
      ),
    );
    final bloc = blocFor(client, tokens)..add(AppStarted());
    await bloc.stream.firstWhere((s) => s is Authenticated);
    final states = expectLater(
      bloc.stream,
      emitsInOrder([isA<AuthError>(), const Authenticated(user: user)]),
    );
    bloc.add(ProfileUpdated(user: user.copyWith(email: 'broken')));
    await states;
  });
}
