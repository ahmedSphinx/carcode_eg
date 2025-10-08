import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/app/app_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/user/user_bloc.dart';
import '../../blocs/user/user_event.dart';
import '../../blocs/user/user_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigationScheduled = false;

  @override
  void initState() {
    super.initState();
    // Fallback navigation after 10 seconds in case something goes wrong
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted && !_navigationScheduled) {
        context.go('/onboarding');
      }
    });
  }

  void _scheduleNavigation(String route, {extra}) {
    if (_navigationScheduled) return;
    _navigationScheduled = true;

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        context.go(route, extra: extra ?? null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Listen to AuthBloc for authentication state
        BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            if (authState is AuthAuthenticated && authState.user != null) {
              // User is authenticated, load user profile
              context.read<UserBloc>().add(
                UserLoadRequested(
                  authState.user!.uid,
                  firebaseUser: authState.user,
                ),
              );
            } else if (authState is AuthUnauthenticated ||
                authState is AuthFailureState) {
              // User not authenticated or auth failed, check onboarding status
              final appState = context.read<AppBloc>().state;
              if (appState.seenOnboarding) {
                // Onboarding completed, go to loginذ
                _scheduleNavigation('/login');
              } else {
                // Onboarding not completed, show onboarding
                _scheduleNavigation('/onboarding');
              }
            }
          },
        ),
        // Listen to UserBloc for user profile state
        BlocListener<UserBloc, UserState>(
          listener: (context, userState) {
            if (userState is UserLoaded) {
              // User profile loaded, navigate to main app
              _scheduleNavigation('/vin-input', extra: 'VIN Input');
            } else if (userState is UserError) {
              // Error loading user profile, navigate to onboarding
              _scheduleNavigation('/onboarding');
            }
          },
        ),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          return Scaffold(
            backgroundColor: Theme.of(context).colorScheme.primary,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo/Title
                  Text(
                    'CarCode EG',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Splash Lottie Animation
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: Lottie.asset(
                      'assets/lottie/splash.json',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback if Lottie fails
                        return Icon(
                          Icons.directions_car,
                          size: 100,
                          color: Colors.white,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Subtitle
                  Text(
                    'VIN Decoder & Car Information',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Loading indicator based on auth state
                  if (authState is AuthLoading)
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  else if (authState is AuthAuthenticated)
                    BlocBuilder<UserBloc, UserState>(
                      builder: (context, userState) {
                        if (userState is UserLoading) {
                          return const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          );
                        } else if (userState is UserUpdating) {
                          return const Text(
                            'تحديث البيانات...',
                            style: TextStyle(color: Colors.white),
                          );
                        } else if (userState is UserDeleting) {
                          return const Text(
                            'حذف الحساب...',
                            style: TextStyle(color: Colors.white),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
