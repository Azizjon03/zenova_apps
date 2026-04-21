import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'internet_state.dart';

class InternetCubit extends Cubit<InternetState> {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  InternetCubit() : super(InternetLoading()) {
    _monitorInternet();
  }

  void _monitorInternet() {
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> result) {
          if (result.isNotEmpty && result.any((element) => element != ConnectivityResult.none)) {
            emit(InternetConnected(result)); // Internet bor
          } else {
            emit(InternetDisconnected()); // Internet yo‘q
          }
        });
  }

  @override
  Future<void> close() {
    _connectivitySubscription.cancel();
    return super.close();
  }
}
