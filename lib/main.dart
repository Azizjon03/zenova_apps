import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:legal_mobile/screens/home_page/info_page/bloc/info_bloc.dart';
import 'package:legal_mobile/services/FireBaseApi.dart';
import 'package:legal_mobile/services/SyncService.dart';
import 'package:legal_mobile/services/check_sync_service.dart';
import 'package:legal_mobile/services/tree_actions_sync_service.dart';
import 'package:legal_mobile/services/fireBaseNotification.dart';
import 'package:legal_mobile/services/environment_manager.dart';
import 'block/SentryBlocObserver.dart';
import 'helper/api_helper.dart';
import 'helper/db_helper.dart';
import 'helper/router/app_router.dart';
import 'firebase_options.dart';
import 'package:legal_mobile/screens/SpecialEvent/bloc/special_event_bloc.dart';
import 'package:legal_mobile/screens/SpecialEvent/features/bloc/form_bloc.dart';
import 'package:legal_mobile/screens/internet_check/internet_bloc.dart';
import 'package:legal_mobile/screens/internet_check/internet_state.dart';
import 'package:legal_mobile/screens/pdf/bloc/pdf_bloc.dart';
import 'package:legal_mobile/screens/profile/bloc/log_out_bloc.dart';
import 'package:legal_mobile/screens/home_page/promised_payments/bloc/promised_payments_cubit.dart';
import 'package:legal_mobile/screens/home_page/promised_payments/repository/promised_payments_repository.dart';
import 'package:legal_mobile/screens/sent_checks/bloc/sent_checks_cubit.dart';
import 'package:legal_mobile/screens/sent_checks/repository/sent_checks_repository.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await DatabaseHelperThree.instance.database;
  await EasyLocalization.ensureInitialized();
  await FirebaseApi().initNotification();
  await setupFirebaseMessaging();
  await EnvironmentManager().initialize();
  Bloc.observer = SentryBlocObserver();
  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://a1aaeee21a0aaf1cfe6b39e59097df5d@sentry.variant-retail.uz/10';
      options.sendDefaultPii = true;
      options.debug = false;
      options.diagnosticLevel = SentryLevel.error;
    },
    appRunner: () => runApp(
      SentryWidget(
        child: EasyLocalization(
          useOnlyLangCode: true,
          ignorePluralRules: false,
          supportedLocales: const [
            Locale('uz'),
            Locale('ru'),
            Locale('uk'),
            Locale('en'),
          ],
          fallbackLocale: const Locale('ru'),
          path: 'assets/lang',
          child: MyApp(),
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  MyApp({super.key});
  final _appRouter = AppRouter();
  final firebaseApi = FirebaseApi();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => InternetCubit()),
        BlocProvider(
          create: (context) => SpecialEventBloc(
            internetCubit: context.read<InternetCubit>(),
            apiHelper: ApiHelper(),
            databaseHelper: DatabaseHelperTwo.instance,
          ),
        ),
        BlocProvider(create: (_) => PdfBloc()),
        BlocProvider(create: (_) => FormBloc()),
        BlocProvider(create: (_) => LogOutBloc()),
        BlocProvider(create: (_) => InternetCubit()),
        BlocProvider(create: (_) => InfoBloc()),
        BlocProvider(
          create: (_) => PromisedPaymentsCubit(PromisedPaymentsRepository()),
        ),
        BlocProvider(
          create: (_) => SentChecksCubit(SentChecksRepository()),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        locale: context.locale,
        routerConfig: _appRouter.config(),
        builder: (context, child) => _buildWithInternetListener(context, child),
      ),
    );
  }

  Widget _buildWithInternetListener(BuildContext context, Widget? child) {
    final internetCubit = context.read<InternetCubit>();
    SyncServiceThree().init(cubit: internetCubit);
    CheckSyncService().init(cubit: internetCubit);
    TreeActionsSyncService().init(cubit: internetCubit);

    return ScaffoldMessenger(
      child: Scaffold(
        body: SafeArea(
          top: false, // AppBar bor, yuqorida kerak emas
          left: false,
          right: false,
          child: BlocListener<InternetCubit, InternetState>(
            listener: (context, state) => _handleInternetState(context, state),
            child: Stack(
              children: [
                child ?? const SizedBox.shrink(),
                if (EnvironmentManager().isTestMode)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Material(
                      color: Colors.orange,
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Text(
                          'TEST MODE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleInternetState(BuildContext context, InternetState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (state is InternetDisconnected) {
      messenger.showSnackBar(
        SnackBar(
          content: Text("no_internet_connection".tr()),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    } else if (state is InternetConnected) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text("connected_to_internet".tr()),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
