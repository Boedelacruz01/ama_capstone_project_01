import 'package:ama_capstone_project_01/features/auth/presentation/splash_screen.dart';
import 'package:ama_capstone_project_01/features/feed/cubit/feed_cubit.dart';
import 'package:ama_capstone_project_01/features/schedule/cubit/schedule_state.dart';
import 'package:ama_capstone_project_01/local_ai/cubit/local_ai_cubit.dart';
import 'package:ama_capstone_project_01/navigation/cubit/main_navigation_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
// import 'package:flutter_edge_ai/flutter_edge_ai.dart';
// import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/chats/cubit/chat_cubit.dart';
import 'features/registrar/cubit/registrar_cubit.dart';
import 'navigation/cubit/nav_cubit.dart';
import 'navigation/cubit/role_cubit.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

try {
    await FlutterEdgeAi.initialize(
      inferenceEngines: const [LiteRtLmEngine()],
    );
  } catch (_) {
    // Fallback to LocalAiService rule/context engine when edge engine is unavailable.
  }

  runApp(const AMAUConnectApp());
}

class AMAUConnectApp extends StatelessWidget {
  const AMAUConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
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
          : BlocConsumer<AuthCubit, AuthState>(
              key: const ValueKey('auth_gate'),
              listener: (context, authState) {
                if (authState is Authenticated) {
                  context.read<RoleCubit>().switchRole(authState.user.role);
                  context.read<NavCubit>().setTab(0);
                }
              },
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