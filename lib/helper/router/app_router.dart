import 'package:auto_route/auto_route.dart';
import 'package:legal_mobile/screens/auth/login_page.dart';
import 'package:legal_mobile/screens/by_pass/by_pass.dart';
import 'package:legal_mobile/screens/home_page/promised_payments/page/payments.dart';
import 'package:legal_mobile/screens/profile/profile_page.dart';
import 'package:legal_mobile/screens/region_screen.dart';

import '../../screens/SpecialEvent/page/special_event_page.dart';
import '../../screens/home_page/contract_page/contract_page.dart';
import '../../screens/home_page/dashboard_page/dashboard_page.dart';
import '../../screens/home_page/home_page.dart';
import '../../screens/home_page/info_page/info_page.dart';
import '../../screens/home_page/tools_page/tools_page.dart';
import '../../screens/sent_checks/page/sent_checks_page.dart';
import '../../screens/splash_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    /// Intro
    AutoRoute(page: SplashRoute.page, path: "/splash", initial: true),
    AutoRoute(page: LoginRoute.page, path: "/login"),

    AutoRoute(page: RegionRoute.page, path: "/region"),
    AutoRoute(page: SentChecksRoute.page, path: "/sent_checks"),
    AutoRoute(
      page: HomeRoute.page,
      path: '/home',
      initial: false,
      children: [
        AutoRoute(
          page: MainRoute.page,
          path: 'main',
          keepHistory: false,
          maintainState: false,
        ),
        AutoRoute(
          page: PromisedPaymentsRoute.page,
          path: "promises",
          maintainState: false,
          keepHistory: false,
        ),
        AutoRoute(
          page: InfoRoute.page,
          path: "info",
          maintainState: false,
          keepHistory: false,
        ),
        AutoRoute(
          page: SpecialEventRoute.page,
          path: "special",
          maintainState: false,
        ),
        AutoRoute(page: ByPassRoute.page, path: "bypass", maintainState: false),
        AutoRoute(page: UserRoute.page, path: "user", maintainState: false),
        AutoRoute(
          page: ToolsRoute.page,
          path: "tools",
          maintainState: false,
          keepHistory: false,
        ),
      ],
    ),
  ];
}
