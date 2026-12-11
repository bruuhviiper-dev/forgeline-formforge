import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/common/app_state.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/form_viewer/form_viewer_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/paywall/paywall_screen.dart';
import '../shared/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  redirect: (ctx, state) {
    final appState = ctx.read<AppState>();
    if (!appState.onboardingDone && state.matchedLocation != '/onboarding') {
      return '/onboarding';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (_, _) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/fill',
      builder: (_, state) {
        final pdfPath = state.extra as String;
        return FormViewerScreen(pdfPath: pdfPath);
      },
    ),
    GoRoute(
      path: '/paywall',
      builder: (_, _) => const PaywallScreen(),
    ),
    ShellRoute(
      builder: (_, _, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/home',     builder: (_, _) => const HomeScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      ],
    ),
  ],
);
