import '../model/filter_model.dart';

abstract class InfoState {}

class InfoInitial extends InfoState {}

class InfoLoading extends InfoState {}

class InfoLoaded extends InfoState {
  final List<Data> items;
  final bool hasMore;
  final int currentPage;

  InfoLoaded({
    required this.items,
    required this.hasMore,
    required this.currentPage,

  });
}

class InfoError extends InfoState {
  final String message;

  InfoError(this.message);
}
