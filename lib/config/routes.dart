import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';

import '../presentation/pages/auth/login_page.dart';
import '../presentation/pages/auth/register_page.dart';
import '../presentation/pages/home/home_page.dart';
import '../presentation/pages/check_in/daily_check_in_page.dart';
import '../presentation/pages/insights/insights_page.dart';
import '../presentation/pages/insights/chat_page.dart';
import '../presentation/pages/profile/profile_page.dart';
import '../presentation/pages/settings/settings_page.dart';
import '../presentation/pages/goals/goals_page.dart';
import '../presentation/pages/routines/routines_page.dart';
import '../presentation/pages/routines/routine_detail_page.dart';
import '../presentation/pages/routines/exercise_player_page.dart';
import '../presentation/pages/community/community_page.dart';
import '../presentation/pages/community/group_detail_page.dart';
import '../presentation/pages/community/challenge_detail_page.dart';
import '../presentation/pages/emergency/emergency_page.dart';
import '../presentation/pages/notifications/notifications_page.dart';
import '../presentation/pages/lock_screen/lock_screen_page.dart';
import '../models/routine.dart';
import '../models/support_group.dart';
import '../models/weekly_challenge.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String checkIn = '/check-in';
  static const String insights = '/insights';
  static const String chat = '/chat';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String goals = '/goals';
  static const String routines = '/routines';
  static const String routineDetail = '/routine-detail';
  static const String exercisePlayer = '/exercise-player';
  static const String community = '/community';
  static const String groupDetail = '/group-detail';
  static const String challengeDetail = '/challenge-detail';
  static const String emergency = '/emergency';
  static const String notifications = '/notifications';
  static const String lockScreen = '/lock-screen';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case checkIn:
        return MaterialPageRoute(builder: (_) => const DailyCheckInPage());
      case insights:
        return MaterialPageRoute(builder: (_) => const InsightsPage());
      case chat:
        return MaterialPageRoute(builder: (_) => const ChatPage());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsPage());
      case goals:
        return MaterialPageRoute(builder: (_) => const GoalsPage());
      case routines:
        return MaterialPageRoute(builder: (_) => const RoutinesPage());
      case routineDetail:
        final routine = routeSettings.arguments as Routine?;
        if (routine == null) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(
                child: Text(
                  AppLocalizations.of(_)!.routeNotFound(routeSettings.name ?? ''),
                ),
              ),
            ),
          );
        }
        return MaterialPageRoute(builder: (_) => RoutineDetailPage(routine: routine));
      case exercisePlayer:
        final routine = routeSettings.arguments as Routine?;
        if (routine == null) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(
                child: Text(
                  AppLocalizations.of(_)!.routeNotFound(routeSettings.name ?? ''),
                ),
              ),
            ),
          );
        }
        return MaterialPageRoute(builder: (_) => ExercisePlayerPage(routine: routine));
      case community:
        return MaterialPageRoute(builder: (_) => const CommunityPage());
      case groupDetail:
        final group = routeSettings.arguments as SupportGroup?;
        if (group == null) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(
                child: Text(
                  AppLocalizations.of(_)!.routeNotFound(routeSettings.name ?? ''),
                ),
              ),
            ),
          );
        }
        return MaterialPageRoute(builder: (_) => GroupDetailPage(group: group));
      case challengeDetail:
        final challenge = routeSettings.arguments as WeeklyChallenge?;
        if (challenge == null) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(
                child: Text(
                  AppLocalizations.of(_)!.routeNotFound(routeSettings.name ?? ''),
                ),
              ),
            ),
          );
        }
        return MaterialPageRoute(builder: (_) => ChallengeDetailPage(challenge: challenge));
      case emergency:
        return MaterialPageRoute(builder: (_) => const EmergencyPage());
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsPage());
      case lockScreen:
        return MaterialPageRoute(builder: (_) => const LockScreenPage());
      default:
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            body: Center(
              child: Text(
                AppLocalizations.of(context)!.routeNotFound(routeSettings.name ?? ''),
              ),
            ),
          ),
        );
    }
  }
}

