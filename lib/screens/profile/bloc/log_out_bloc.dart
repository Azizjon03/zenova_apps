import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/api_helper.dart';
import 'log_out_event.dart';
import 'log_out_state.dart';

class LogOutBloc extends Bloc<LogOutEvent, LogOutState> {
  final ApiHelper _apiHelper = ApiHelper();

  LogOutBloc() : super(LogOutInitial()) {
    on<LogoutButton>(_onFetchFirstApi);
  }

  Future<void> _onFetchFirstApi(
    LogoutButton event,
    Emitter<LogOutState> emit,
  ) async {
    try {
      emit(LogOutLoading());

      // ApiHelper POST method'ini platform header bilan ishlatamiz
      final response = await _apiHelper.post(
        '/logout',
        {},
        customHeaders: {'platform': 'android'},
      );

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        emit(LogOutSuccess());
      } else {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        String errorMessage = 'An unknown error occurred.';

        if (responseData['errors'] != null &&
            responseData['errors'] is List &&
            responseData['errors'].isNotEmpty) {
          errorMessage = responseData['errors'][0]['message'] ?? errorMessage;
        }
        emit(LogOutError(errorMessage));
      }
    } catch (e) {
      emit(LogOutError("Xatolik: $e"));
    }
  }
}
