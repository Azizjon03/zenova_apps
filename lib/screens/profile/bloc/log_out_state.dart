abstract class LogOutState {
}

class LogOutInitial extends LogOutState {}

class LogOutLoading extends LogOutState {}

class LogOutSuccess extends LogOutState {


}

class LogOutError extends LogOutState {
  final String message;

  LogOutError(this.message);

}