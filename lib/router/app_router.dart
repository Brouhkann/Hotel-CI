import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/user/home_screen.dart';
import '../screens/user/hotel_detail_screen.dart';
import '../screens/user/map_screen.dart';
import '../screens/user/promos_screen.dart';
import '../screens/user/profile_screen.dart';
import '../screens/hotelier/dashboard_screen.dart';
import '../screens/hotelier/hotel_manage_screen.dart';
import '../screens/hotelier/rooms_manage_screen.dart';
import '../screens/hotelier/boost_screen.dart';
import '../screens/hotelier/promo_create_screen.dart';
import '../screens/hotelier/stats_screen.dart';
import '../screens/hotelier/profile_screen.dart' as hotelier;

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final location = state.matchedLocation;
      final user = authState.valueOrNull;
      final isLoggedIn = user != null;
      final isAuthRoute = location == '/login' || location == '/register';
      final isPublicRoute = location == '/splash' || location == '/onboarding';

      if (isPublicRoute) return null;

      if (!isLoggedIn && !isAuthRoute) return '/login';

      if (isLoggedIn && isAuthRoute) {
        return user.isHotelier ? '/hotelier' : '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // User routes
      ShellRoute(
        builder: (context, state, child) => UserShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/map',
            builder: (context, state) => const MapScreen(),
          ),
          GoRoute(
            path: '/promos',
            builder: (context, state) => const PromosScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/hotel/:id',
        builder: (context, state) => HotelDetailScreen(
          hotelId: state.pathParameters['id']!,
        ),
      ),

      // Hotelier routes
      ShellRoute(
        builder: (context, state, child) => HotelierShell(child: child),
        routes: [
          GoRoute(
            path: '/hotelier',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/hotelier/stats',
            builder: (context, state) => const StatsScreen(),
          ),
          GoRoute(
            path: '/hotelier/profile',
            builder: (context, state) => const hotelier.HotelierProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/hotelier/hotel/new',
        builder: (context, state) => const HotelManageScreen(),
      ),
      GoRoute(
        path: '/hotelier/hotel/:id',
        builder: (context, state) => HotelManageScreen(
          hotelId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: '/hotelier/hotel/:id/rooms',
        builder: (context, state) => RoomsManageScreen(
          hotelId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/hotelier/hotel/:id/boost',
        builder: (context, state) => BoostScreen(
          hotelId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/hotelier/hotel/:id/promo',
        builder: (context, state) => PromoCreateScreen(
          hotelId: state.pathParameters['id']!,
        ),
      ),
    ],
  );
});

class UserShell extends StatelessWidget {
  final Widget child;
  const UserShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _getIndex(GoRouterState.of(context).matchedLocation),
        onDestinationSelected: (index) {
          switch (index) {
            case 0: context.go('/home');
            case 1: context.go('/map');
            case 2: context.go('/promos');
            case 3: context.go('/profile');
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Explorer'),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Carte'),
          NavigationDestination(icon: Icon(Icons.local_fire_department), label: 'Promos'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }

  int _getIndex(String location) {
    if (location.startsWith('/map')) return 1;
    if (location.startsWith('/promos')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }
}

class HotelierShell extends StatelessWidget {
  final Widget child;
  const HotelierShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _getIndex(GoRouterState.of(context).matchedLocation),
        onDestinationSelected: (index) {
          switch (index) {
            case 0: context.go('/hotelier');
            case 1: context.go('/hotelier/stats');
            case 2: context.go('/hotelier/profile');
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Stats'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }

  int _getIndex(String location) {
    if (location == '/hotelier/stats') return 1;
    if (location == '/hotelier/profile') return 2;
    return 0;
  }
}
