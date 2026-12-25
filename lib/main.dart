import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'config/app_config.dart';
import 'config/routes/app_router.dart';
import 'config/theme/app_theme.dart';
import 'core/network/api_client.dart';
import 'core/network/token_storage.dart';
import 'demo/demo_backend.dart';
import 'demo/demo_frame.dart';
import 'features/auth/data/repository/auth_repository_impl.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/profile/bloc/activity_cubit.dart';
import 'features/profile/bloc/language_cubit.dart';
import 'features/ticket/data/repositories/payment_repository.dart';
import 'features/ticket/data/repositories/schedule_repository.dart';
import 'features/ticket/data/repositories/ticket_repository.dart';
import 'features/ticket/data/repositories/transaction_repository.dart';
import 'features/ticket/data/repositories/voucher_repository.dart';
import 'features/ticket/presentation/bloc/payment/payment_cubit.dart';
import 'features/ticket/presentation/bloc/schedule/schedule_bloc.dart';
import 'features/ticket/presentation/bloc/ticket/ticket_cubit.dart';
import 'features/ticket/presentation/bloc/voucher/voucher_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.demoMode) {
    // The web demo paints to a canvas; this exposes it to assistive technology.
    if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
    runApp(MyApp.demo(DemoBackend()));
  } else {
    runApp(MyApp(tokenStorage: TokenStorage()));
  }
}

class MyApp extends StatelessWidget {
  final TokenStorage tokenStorage;
  final ApiClient apiClient;

  /// Set in the demo only. Everything above the HTTP client is shared.
  final DemoBackend? demoBackend;

  MyApp({super.key, required this.tokenStorage, ApiClient? apiClient, this.demoBackend})
      : apiClient = apiClient ?? ApiClient(tokenStorage: tokenStorage);

  /// The app on sample data, already signed in to the sample account.
  factory MyApp.demo(DemoBackend backend) {
    final tokenStorage = InMemoryTokenStorage(DemoBackend.sessionToken);
    return MyApp(
      tokenStorage: tokenStorage,
      apiClient: ApiClient(tokenStorage: tokenStorage, httpClientAdapter: backend),
      demoBackend: backend,
    );
  }

  @override
  Widget build(BuildContext context) {
    final demoBackend = this.demoBackend;
    final app = MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(
            authRepository: AuthRepositoryImpl(apiClient: apiClient, tokenStorage: tokenStorage),
            tokenStorage: tokenStorage,
          )..add(AppStarted()),
        ),
        BlocProvider<LanguageCubit>(create: (_) => LanguageCubit()),
        BlocProvider<ScheduleBloc>(
          create: (_) => ScheduleBloc(repository: ScheduleRepository(apiClient: apiClient)),
        ),
        BlocProvider<PaymentCubit>(
          create: (_) => PaymentCubit(repository: PaymentRepository(apiClient: apiClient)),
        ),
        BlocProvider<VoucherCubit>(
          create: (_) => VoucherCubit(repository: VoucherRepository(apiClient: apiClient)),
        ),
        BlocProvider<TicketCubit>(
          create: (_) => TicketCubit(
            ticketRepository: TicketRepository(apiClient: apiClient),
            transactionRepository: TransactionRepository(apiClient: apiClient),
          ),
        ),
        BlocProvider<ActivityCubit>(
          create: (_) => ActivityCubit(
            transactionRepository: TransactionRepository(apiClient: apiClient),
          ),
        ),
      ],
      child: MaterialApp.router(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
        builder: demoBackend == null ? null : (_, child) => DemoFrame(child: child!),
      ),
    );
    if (demoBackend == null) return app;
    return RepositoryProvider<DemoBackend>.value(value: demoBackend, child: app);
  }
}
