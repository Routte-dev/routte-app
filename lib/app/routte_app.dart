import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../features/active_trip/active_trip_screen.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/auth_screen.dart';
import '../features/explore/explore_screen.dart';
import '../features/generating/generating_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/route_detail/route_detail_screen.dart';
import '../features/routes/application/route_controller.dart';
import '../features/trips/trips_screen.dart';
import '../shared/widgets/routte_scaffold.dart';

class RoutteApp extends StatelessWidget {
  const RoutteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ROUTTE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Consumer<RouteController>(
        builder: (context, controller, _) {
          final auth = context.watch<AuthController>();
          if (!auth.isSignedIn) return const AuthScreen();
          if (!controller.hasCompletedOnboarding) {
            return const OnboardingScreen();
          }

          return const RoutteShell();
        },
      ),
      routes: {
        GeneratingScreen.routeName: (_) => const GeneratingScreen(),
        RouteDetailScreen.routeName: (_) => const RouteDetailScreen(),
        ActiveTripScreen.routeName: (_) => const ActiveTripScreen(),
      },
    );
  }
}

class RoutteShell extends StatefulWidget {
  const RoutteShell({super.key});

  @override
  State<RoutteShell> createState() => _RoutteShellState();
}

class _RoutteShellState extends State<RoutteShell> {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    ExploreScreen(),
    TripsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return RoutteScaffold(
      currentIndex: _index,
      onTabChanged: (index) => setState(() => _index = index),
      child: IndexedStack(
        index: _index,
        children: _screens,
      ),
    );
  }
}
