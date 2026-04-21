import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legal_mobile/screens/home_page/info_page/model/filter_model.dart';

import '../../../../helper/api_helper.dart';
import 'info_event.dart';
import 'info_state.dart';

class InfoBloc extends Bloc<InfoEvent, InfoState> {
  InfoBloc() : super(InfoInitial()) {
    on<FetchInfo>(_onFetchInfo);
  }

  Future<void> _onFetchInfo(FetchInfo event, Emitter<InfoState> emit) async {
    try {
      if (event.page == 1) emit(InfoLoading());

      final api = ApiHelper();
      final response = await api.get(
        "/agents/unassign-request/list?reason_by_agent=${event.reason}&type=me&page=${event.page}&&status=${event.status}",
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        final result = data['result'];

        final List<dynamic> listData = result?['data'] ?? [];
        final List<Data> items = listData.map((e) => Data.fromJson(e)).toList();

        final int currentPage = result?['current_page'] ?? 1;
        final int lastPage = result?['last_page'] ?? 1;
        final bool hasMore = currentPage < lastPage;

        emit(InfoLoaded(
          items: items,
          hasMore: hasMore,
          currentPage: currentPage,
        ));
      } else {
        emit(InfoError('Server error: ${response.statusCode}'));
      }
    } catch (e) {
      emit(InfoError('Exception: ${e.toString()}'));
    }
  }
}
