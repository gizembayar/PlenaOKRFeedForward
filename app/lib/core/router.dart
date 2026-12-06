import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/admin/admin_course_page.dart';
import '../features/admin/admin_leads_page.dart';
import '../features/guide/guide_page.dart';
import '../features/legal/kvkk_page.dart';
import '../features/team/team_section.dart';
import '../features/admin/admin_page.dart';
import '../features/auth/auth_page.dart';
import '../features/lms/catalog_page.dart';
import '../features/lms/course_page.dart';
import '../features/lms/lesson_page.dart';
import '../features/content/content_page.dart';
import '../features/discover/discover_page.dart';
import '../features/landing/landing_page.dart';
import '../features/me/me_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/plan/plan_page.dart';
import '../features/pricing/membership_page.dart';
import '../features/pricing/pricing_page.dart';
import '../features/profile/profile_page.dart';
import '../features/shell/app_shell.dart';
import '../features/today/today_page.dart';
import '../services/session.dart';

/// URL haritası
///
/// Kamusal (web vitrini):   /  ·  /uyelik  ·  /giris  ·  /kayit
/// Kişisel alan (giriş):    /app/bugun · /app/kesfet · /app/kendim
///                          /app/planim · /app/profil
///                          /app/hayatim (onboarding) · /app/uyelik
///                          /app/icerik/:id
GoRouter buildRouter(Session session) {
  const shellPaths = [
    '/app/bugun',
    '/app/kesfet',
    '/app/kendim',
    '/app/planim',
    '/app/profil',
  ];

  return GoRouter(
    initialLocation: '/',
    refreshListenable: session,
    redirect: (context, state) {
      final path = state.uri.path;
      final q = state.uri.queryParameters;
      final isAuth = path == '/giris' || path == '/kayit';

      if ((path.startsWith('/app') || path.startsWith('/admin')) &&
          !session.signedIn) {
        return '/giris?sonra=${Uri.encodeComponent(state.uri.toString())}';
      }
      if (path.startsWith('/admin') && !session.isAdmin) return '/app/bugun';
      if (isAuth && session.signedIn) {
        // Girişten sonra gelinen sayfaya dön (yalnızca site içi yollar).
        final next = q['sonra'];
        if (next != null && next.startsWith('/') && !next.startsWith('//')) {
          return next;
        }
        final plan = q['plan'];
        if (plan != null && plan != 'free') {
          return '/app/uyelik?plan=$plan&donem=${q['donem'] ?? 'yearly'}';
        }
        return '/app/bugun';
      }
      // Mobil uygulamada giriş yapmış kullanıcı vitrini değil "Bugün"ü görür.
      if (!kIsWeb && path == '/' && session.signedIn) return '/app/bugun';
      if (session.needsOnboarding && shellPaths.contains(path)) {
        return '/app/hayatim';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const LandingPage()),
      GoRoute(
        path: '/uyelik',
        builder: (_, s) =>
            PricingPage(cancelled: s.uri.queryParameters['durum'] == 'iptal'),
      ),
      GoRoute(
        path: '/giris',
        builder: (_, s) => AuthPage(
          signUp: false,
          plan: s.uri.queryParameters['plan'],
          period: s.uri.queryParameters['donem'],
          next: s.uri.queryParameters['sonra'],
        ),
      ),
      GoRoute(
        path: '/kayit',
        builder: (_, s) => AuthPage(
          signUp: true,
          plan: s.uri.queryParameters['plan'],
          period: s.uri.queryParameters['donem'],
          next: s.uri.queryParameters['sonra'],
        ),
      ),
      GoRoute(path: '/app', redirect: (_, _) => '/app/bugun'),
      // ── Eğitim platformu ──
      GoRoute(path: '/egitimler', builder: (_, _) => const CatalogPage()),
      GoRoute(
        path: '/egitim/:slug',
        builder: (_, s) => CoursePage(
          slug: s.pathParameters['slug']!,
          status: s.uri.queryParameters['durum'],
        ),
        routes: [
          GoRoute(
            path: 'ders/:lessonId',
            builder: (_, s) => LessonPage(
              slug: s.pathParameters['slug']!,
              lessonId: s.pathParameters['lessonId']!,
            ),
          ),
        ],
      ),
      GoRoute(path: '/biz-kimiz', builder: (_, _) => const TeamPage()),
      GoRoute(path: '/kvkk', builder: (_, _) => const KvkkPage()),
      GoRoute(
        path: '/rehber',
        redirect: (_, _) => '/rehber/kendime-bir-hayat-borcluyum',
      ),
      GoRoute(
        path: '/rehber/:slug',
        builder: (_, s) => GuidePage(slug: s.pathParameters['slug']!),
      ),
      GoRoute(path: '/admin', builder: (_, _) => const AdminPage()),
      GoRoute(
        path: '/admin/talepler',
        builder: (_, _) => const AdminLeadsPage(),
      ),
      GoRoute(
        path: '/admin/egitim/:id',
        builder: (_, s) => AdminCoursePage(courseId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/app/hayatim', builder: (_, _) => const OnboardingPage()),
      GoRoute(
        path: '/app/uyelik',
        builder: (_, s) => MembershipPage(
          plan: s.uri.queryParameters['plan'],
          period: s.uri.queryParameters['donem'],
          status: s.uri.queryParameters['durum'],
        ),
      ),
      GoRoute(
        path: '/app/icerik/:id',
        builder: (_, s) => ContentPage(id: s.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          for (final (path, page) in <(String, Widget)>[
            ('/app/bugun', const TodayPage()),
            ('/app/kesfet', const DiscoverPage()),
            ('/app/kendim', const MePage()),
            ('/app/planim', const PlanPage()),
            ('/app/profil', const ProfilePage()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => page)],
            ),
        ],
      ),
    ],
  );
}
