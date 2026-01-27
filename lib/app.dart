import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'config/routes.dart';
import 'config/theme.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/providers/locale_provider.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/home/home_page.dart';
import 'presentation/pages/onboarding/onboarding_page.dart';
import 'package:wellness_app/l10n/app_localizations.dart';

class WellnessApp extends ConsumerWidget {
  const WellnessApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeNotifierProvider);
    final locale = ref.watch(localeNotifierProvider);

    return locale.when(
      data: (currentLocale) => MaterialApp(
        title: 'Wellness App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: isDarkMode.when(
          data: (isDark) => isDark ? ThemeMode.dark : ThemeMode.light,
          loading: () => ThemeMode.light,
          error: (_, __) => ThemeMode.light,
        ),
        locale: currentLocale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en', ''),
          Locale('es', ''),
        ],
        debugShowCheckedModeBanner: false,
        home: Consumer(
          builder: (context, ref, _) {
            final authState = ref.watch(authNotifierProvider);
            
            return authState.when(
              data: (state) {
                if (state.isLoading) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (!state.isAuthenticated) {
                  return const LoginPage();
                }
                // Verificar si el usuario completó el onboarding
                final onboardingCompleted = state.userEntity?.onboardingCompleted ?? false;
                return onboardingCompleted ? const HomePage() : const OnboardingPage();
              },
              loading: () => const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stack) => const LoginPage(),
            );
          },
        ),
        onGenerateRoute: AppRoutes.generateRoute,
      ),
      loading: () => MaterialApp(
        title: 'Wellness App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, __) => MaterialApp(
        title: 'Wellness App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const LoginPage(),
      ),
    );
  }
}

