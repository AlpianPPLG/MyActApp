import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:page_transition/page_transition.dart';
import 'config/theme.dart';
import 'providers/theme_provider.dart';
import 'components/splash_screen.dart';
import 'components/auth_wrapper.dart';
import 'components/main_bottom_nav.dart';
import 'components/not_found_page.dart';
import 'pages/auth/login_page.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    
    return MaterialApp(
      title: 'ActivityFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeState.themeMode,
      initialRoute: '/splash',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/splash':
            return PageTransition(
              type: PageTransitionType.fade,
              child: const SplashScreen(),
              duration: const Duration(milliseconds: 300),
            );
          
          case '/auth-wrapper':
            return PageTransition(
              type: PageTransitionType.rightToLeftWithFade,
              child: const AuthWrapper(),
              duration: const Duration(milliseconds: 400),
            );
          
          case '/home':
            return PageTransition(
              type: PageTransitionType.bottomToTop,
              child: const MainBottomNav(),
              duration: const Duration(milliseconds: 300),
            );
          
          case '/login':
            return PageTransition(
              type: PageTransitionType.rightToLeft,
              child: const LoginPage(),
              duration: const Duration(milliseconds: 300),
            );
          
          default:
            return PageTransition(
              type: PageTransitionType.fade,
              child: const NotFoundPage(),
              duration: const Duration(milliseconds: 300),
            );
        }
      },
    );
  }
}
