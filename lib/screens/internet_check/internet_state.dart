
import 'package:connectivity_plus/connectivity_plus.dart';

abstract class InternetState {}

class InternetLoading extends InternetState {}

class InternetConnected extends InternetState {
  final List<ConnectivityResult> connectionTypes;
  InternetConnected(this.connectionTypes);

  @override
  List<Object> get props => [connectionTypes];
}

class InternetDisconnected extends InternetState {}

