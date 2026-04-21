import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:convert';
import '../../../services/storage_service.dart';
import '../../../helper/api_helper.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final ApiHelper _apiHelper = ApiHelper();

  LoginBloc() : super(LoginInitial()) {
    on<LoginButtonPressed>((event, emit) async {
      emit(LoginLoading());

      try {
        print('=== LOGIN DEBUG ===');
        print('Phone: ${event.phoneNumber}');
        print('Password length: ${event.password.length}');

        final response = await _apiHelper.post('/login', {
          'phone': event.phoneNumber,
          'password': event.password,
          'remember_me': true,
        }, skipErrorHandling: true);

        print('Response status code: ${response.statusCode}');
        print('Response body: ${response.body}');

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          print('Login successful, token received');

          var token = data["result"]['access_token'];
          await StorageService().saveToken(token);
          emit(LoginSuccess());
        } else {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          print('Login failed - Response data: $responseData');

          String errorMessage = 'error_login'.tr();

          if (responseData['errors'] != null &&
              responseData['errors'] is List &&
              responseData['errors'].isNotEmpty) {
            errorMessage = responseData['errors'][0]['message'] ?? errorMessage;
          }
          print('Error message: $errorMessage');
          emit(LoginFailure(error: errorMessage));
        }
      } catch (error, stackTrace) {
        print('=== LOGIN EXCEPTION ===');
        print('Error type: ${error.runtimeType}');
        print('Error: $error');
        print('Stack trace: $stackTrace');

        // Check for specific network errors
        String errorMessage;
        if (error.toString().contains('SocketException') ||
            error.toString().contains('HandshakeException') ||
            error.toString().contains('Connection')) {
          errorMessage = 'network_error'.tr();
        } else if (error.toString().contains('TimeoutException')) {
          errorMessage = 'network_timeout_error'.tr();
        } else {
          errorMessage = 'error_occurred'.tr();
        }
        print('Final error message: $errorMessage');
        emit(LoginFailure(error: errorMessage));
      }
    });
  }
}
