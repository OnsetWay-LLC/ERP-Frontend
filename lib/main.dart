import 'dart:io';
import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/features/activation/cubit/activation_cubit.dart';
import 'package:erp_system/features/activation/data/activation_repository.dart';
import 'package:erp_system/features/admins/cubit/admins_cubit.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';
import 'package:erp_system/features/auth/cubit/auth_cubit.dart';
import 'package:erp_system/features/auth/cubit/auth_state.dart';
import 'package:erp_system/features/auth/data/auth_repository.dart';
import 'package:erp_system/features/auth/ui/login_screen.dart';
import 'package:erp_system/features/client_requests/cubit/client_request_cubit.dart';
import 'package:erp_system/features/client_requests/data/client_request_repository.dart';
import 'package:erp_system/features/dashboard/ui/dashboard_shell.dart';
import 'package:erp_system/features/license_logs/cubit/license_log_cubit.dart';
import 'package:erp_system/features/license_logs/data/license_log_repository.dart';
import 'package:erp_system/features/setup/cubit/setup_cubit.dart';
import 'package:erp_system/features/setup/data/setup_repository.dart';
import 'package:erp_system/features/splash/splach_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ── Global HTTP client (shared, single instance) ──────────────────────────────
final _http = HttpClient();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Color(0xFF000C18),
    ),
  );
  runApp(const OnsetWayApp());
}

class OnsetWayApp extends StatelessWidget {
  const OnsetWayApp({super.key});

 @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository(_http)),
        RepositoryProvider(create: (_) => AdminsRepository(_http)),
        RepositoryProvider(create: (_) => ActivationRepository(_http)),
        RepositoryProvider(create: (_) => SetupRepository(_http)),
        RepositoryProvider(create: (_) => ClientRequestRepository(_http)),
        RepositoryProvider(create: (_) => LicenseLogRepository(_http)),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (ctx) => AuthCubit(ctx.read<AuthRepository>())),
          BlocProvider(create: (ctx) => AdminsCubit(ctx.read<AdminsRepository>())),
          BlocProvider(create: (ctx) => ActivationCubit(ctx.read<ActivationRepository>())),
          BlocProvider(create: (ctx) => SetupCubit(ctx.read<SetupRepository>())),
          BlocProvider(create: (ctx) => ClientRequestCubit(ctx.read<ClientRequestRepository>())),
          BlocProvider(create: (ctx) => LicenseLogCubit(ctx.read<LicenseLogRepository>())),
        ],
        child: MaterialApp(
          title: 'OnsetWay Smart ERP',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF0D3D6B),
            fontFamily: 'Cairo',
          ),
          initialRoute: '/',
          routes: {
            '/':          (_) => const _SplashRouter(),
            '/login':     (_) => const LoginScreen(),
            '/dashboard': (_) => const _DashboardGuard(),
          },
        ),
      ),
    );
  }
}

// ── Splash → Login/Dashboard router ──────────────────────────────────────────

class _SplashRouter extends StatefulWidget {
  const _SplashRouter();
  @override
  State<_SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<_SplashRouter> {
  bool _animDone = false;
  bool _authDone = false;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _animDone = true);
      _maybeNavigate();
    });
  }

  Future<void> _checkAuth() async {
    final cubit = context.read<AuthCubit>();
    await cubit.checkSession();
    final state = cubit.state;
    _loggedIn = state is AuthSuccess;
    _authDone = true;
    _maybeNavigate();
  }

  void _maybeNavigate() {
    if (!_animDone || !_authDone) return;
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      _loggedIn ? '/dashboard' : '/login',
    );
  }

  @override
  Widget build(BuildContext context) => const OnsetWaySmartLogo();
}

// ── Dashboard guard (redirect to login if not authenticated) ──────────────────

class _DashboardGuard extends StatelessWidget {
  const _DashboardGuard();
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (ctx, state) {
        if (state is AuthLoggedOut)
          Navigator.pushReplacementNamed(ctx, '/login');
      },
      child: const DashboardShell(),
    );
  }
}
