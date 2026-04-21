
abstract class FormAddState {}

class FormInitial extends FormAddState {}

class FormLoading extends FormAddState {}

  class FormSuccess extends FormAddState {}

  class FormFailure extends FormAddState {
  final String error;

  FormFailure({required this.error});
}
