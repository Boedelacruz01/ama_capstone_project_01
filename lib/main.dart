import 'dart:async';

import 'package:ama_capstone_project_01/features/auth/presentation/splash_screen.dart';
import 'package:ama_capstone_project_01/features/feed/cubit/feed_cubit.dart';
import 'package:ama_capstone_project_01/features/schedule/cubit/schedule_cubit.dart';
import 'package:ama_capstone_project_01/local_ai/cubit/local_ai_cubit.dart';
import 'package:ama_capstone_project_01/navigation/cubit/main_navigation_shell.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'core/theme/app_theme.dart';
import 'core/firebase/push_notification_service.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/chats/cubit/chat_cubit.dart';
import 'features/registrar/cubit/registrar_cubit.dart';
import 'navigation/cubit/nav_cubit.dart';
import 'navigation/cubit/role_cubit.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  if (defaultTargetPlatform != TargetPlatform.android) {
    throw UnsupportedError(
      'Firebase is configured for Android only. Add the iOS Firebase '
      'configuration before running on another platform.',
    );
  }
  await Firebase.initializeApp();
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
  );
  final pushNotificationService = PushNotificationService();
  await pushNotificationService.initialize();

  runApp(
    AMAUConnectApp(
      authRepository: AuthRepository(),
      pushNotificationService: pushNotificationService,
    ),
  );
}

class AMAUConnectApp extends StatelessWidget {
  const AMAUConnectApp({
    super.key,
    required this.authRepository,
    required this.pushNotificationService,
  });

  final AuthRepository authRepository;
  final PushNotificationService pushNotificationService;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        RepositoryProvider<PushNotificationService>.value(
          value: pushNotificationService,
        ),
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit(authRepository)..restoreSession(),
        ),
        BlocProvider<RoleCubit>(create: (_) => RoleCubit()),
        BlocProvider<NavCubit>(create: (_) => NavCubit()),
        BlocProvider<ScheduleCubit>(create: (_) => ScheduleCubit()),
        BlocProvider<ChatCubit>(create: (_) => ChatCubit()),
        BlocProvider<RegistrarCubit>(create: (_) => RegistrarCubit()),
        BlocProvider<FeedCubit>(create: (_) => FeedCubit()),
        BlocProvider<LocalAiCubit>(create: (_) => LocalAiCubit()),
      ],
      child: MaterialApp(
        title: 'AMAU Connect',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _SplashGate(),
      ),
    );
  }
}

class _SplashGate extends StatefulWidget {
  const _SplashGate();

  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate> {
  bool _showSplash = true;
  StreamSubscription<AuthState>? _authSubscription;
  String? _connectedUid;

  @override
  void initState() {
    super.initState();
    final authCubit = context.read<AuthCubit>();
    _authSubscription = authCubit.stream.listen(_synchronizeSession);
    unawaited(_synchronizeSession(authCubit.state));
  }

  Future<void> _synchronizeSession(AuthState authState) async {
    if (authState is Authenticated) {
      if (_connectedUid == authState.user.uid) return;
      _connectedUid = authState.user.uid;
      context.read<RoleCubit>().switchRole(authState.user.role);
      context.read<NavCubit>().setTab(0);
      context.read<ScheduleCubit>().connectToFirestore(authState.user);
      context.read<FeedCubit>().connectToFirestore();
      context.read<RegistrarCubit>().connectToFirestore(authState.user);
      context.read<ChatCubit>().connectToFirestore();
      try {
        await context.read<PushNotificationService>().registerUser(
          authState.user.uid,
        );
      } on FirebaseException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              error.message ??
                  'Could not register this device for notifications.',
            ),
          ),
        );
      }
    } else if (authState is AuthInitial && _connectedUid != null) {
      _connectedUid = null;
      context.read<ScheduleCubit>().disconnectFromFirestore();
      context.read<FeedCubit>().disconnectFromFirestore();
      context.read<RegistrarCubit>().disconnectFromFirestore();
      context.read<ChatCubit>().disconnectFromFirestore();
      try {
        await context.read<PushNotificationService>().unregisterCurrentUser();
      } on FirebaseException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(error.message ?? 'Could not unregister this device.'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _showSplash
          ? SplashScreen(
              key: const ValueKey('splash'),
              onFinished: () {
                if (mounted) {
                  setState(() => _showSplash = false);
                }
              },
            )
          : BlocBuilder<AuthCubit, AuthState>(
              key: const ValueKey('auth_gate'),
              builder: (context, authState) {
                if (authState is Authenticated) {
                  return const MainNavigationShell();
                }
                return const LoginScreen();
              },
            ),
    );
  }
}
