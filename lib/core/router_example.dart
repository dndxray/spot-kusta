import 'package:go_router/go_router.dart';
import '../pages/auth/welcome_page.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/home/home_page.dart';
import '../pages/history/history_page.dart';
import '../pages/profile/profile_page.dart';
import '../pages/map/map_page.dart';
import '../pages/hospital/hospital_page.dart';
import '../pages/detect/detect_photo_page.dart';
import '../pages/detect/detect_data_page.dart';
import '../models/scan_session.dart';
import '../pages/detect/detect_result_page.dart';
import '../pages/profile/account_info_page.dart';
import '../pages/profile/notification_page.dart';
import '../pages/profile/about_page.dart';
import '../pages/profile/privacy_security_page.dart';
import '../pages/legal/terms_page.dart';
import '../pages/legal/privacy_policy_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const WelcomePage(),
    ),

    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),

    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),

    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),

    GoRoute(
      path: '/map',
      builder: (context, state) => const MapPage(),
    ),

    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryPage(),
    ),

    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfilePage(),
    ),

    GoRoute(
      path: '/hospital',
      builder: (context, state) => const HospitalPage(),
    ),
    GoRoute(
      path: '/profile/account',
      builder: (context, state) => const AccountInfoPage(),
    ),

    GoRoute(
      path: '/profile/notifications',
      builder: (context, state) => const NotificationPage(),
    ),

    GoRoute(
      path: '/profile/about',
      builder: (context, state) => const AboutPage(),
    ),

    GoRoute(
      path: '/profile/privacy',
      builder: (context, state) => const PrivacySecurityPage(),
    ),
    GoRoute(
  path: '/terms',
  builder: (context, state) => const TermsPage(),
),

GoRoute(
  path: '/privacy',
  builder: (context, state) => const PrivacyPolicyPage(),
),
GoRoute(
  path: '/detect/photo',
  builder: (context, state) => const DetectPhotoPage(),
),

GoRoute(
  path: '/detect/data',
  builder: (context, state) {
    final session = state.extra as ScanSession;
    return DetectDataPage(session: session);
  },
),

GoRoute(
  path: '/detect/result',
  builder: (context, state) {
    final session = state.extra as ScanSession;
    return DetectResultPage(
      session: session,
    );
  },
),
  ],

);