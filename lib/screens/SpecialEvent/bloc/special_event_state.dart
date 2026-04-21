

import '../model/special_event.dart';

abstract class SpecialEventState {}

class SpecialEventInitial extends SpecialEventState {}

class SpecialEventLoading extends SpecialEventState {}

class SpecialEventSuccess extends SpecialEventState {
  final SpecialEventModel profiles;

  SpecialEventSuccess({required this.profiles});
}

class SpecialEventFailure extends SpecialEventState {
  final String error;

  SpecialEventFailure({required this.error});
}
