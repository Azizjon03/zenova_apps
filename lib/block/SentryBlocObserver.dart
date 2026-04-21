import 'package:bloc/bloc.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class SentryBlocObserver extends BlocObserver {
  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);

    Sentry.captureException(error, stackTrace: stackTrace);
  }
}
