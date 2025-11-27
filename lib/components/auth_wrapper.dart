import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/auth_provider.dart';
import '../components/main_bottom_nav.dart';
import '../pages/auth/login_page.dart';
import '../components/loading_components.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    // Show loading during authentication check
    if (authState.isLoading) {
      return const Scaffold(
        body: Center(
          child: CustomLoadingIndicator(
            type: LoadingType.pulse,
            message: 'Checking authentication...',
          ),
        ),
      );
    }

    // Animated transition between auth states
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 800),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          ),
        );
      },
      child: authState.isAuthenticated
          ? FadeInUp(
              key: const ValueKey('authenticated'),
              child: const MainBottomNav(),
            )
          : FadeInDown(
              key: const ValueKey('unauthenticated'),
              child: const LoginPage(),
            ),
    );
  }
}