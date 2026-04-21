import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:legal_mobile/screens/pdf/bloc/pdf_event.dart';
import 'package:legal_mobile/screens/pdf/bloc/pdf_state.dart';
import '../../../helper/api_helper.dart';
import '../model/pdf_model.dart';

class PdfBloc extends Bloc<PdfEvent, PdfState> {
  final ApiHelper _apiHelper = ApiHelper();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  PdfBloc() : super(PdfInitial()) {
    on<PdfButton>(_onPdfButton);
    on<PdfNotDataButton>(_onPdfNotDataButton);
  }

  Future<void> _onPdfButton(PdfButton event, Emitter<PdfState> emit) async {
    emit(PdfLoading());
    try {
      final response = await _apiHelper.get('/curator/my_attorneys');

      print("hello 123 response");
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<PdfModel> pdfList = (data['result']["data"] as List)
            .map((item) => PdfModel.fromJson(item))
            .toList();

        emit(PdfSuccess(pdfmodel: pdfList));
      } else {
        emit(PdfFailure(
            error: 'Failed to load profiles. Status: ${response.statusCode}'));
      }
    } catch (error) {
      emit(PdfFailure(error: 'An error occurred: $error'));
    }
  }

  Future<void> _onPdfNotDataButton(
      PdfNotDataButton event, Emitter<PdfState> emit) async {
    // Show loading while creating attorney
    emit(PdfLoading());

    try {
      final token = await getToken();
      final api = ApiHelper();
      final response = await api.post('/agents/attorney/create_from_mobile', {});

      if (response.statusCode == 400) {
        final data = jsonDecode(response.body);
        if (data['errors'] != null && data['errors'].isNotEmpty) {
          final errorMessage = data['errors'][0]['message']['message'];
          // Show error message and let the listener handle reload
          emit(PdfSuccesTwo(message: errorMessage));
        } else {
          emit(PdfSuccesTwo(
            message:
                'Failed to create attorney. Status: ${response.statusCode}',
          ));
        }
      } else if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] != null) {
          // Show success message and let the listener handle reload
          emit(PdfSuccesTwo(message: data['success']));
        } else {
          emit(PdfFailureTwo(error: 'Unexpected response format'));
        }
      } else {
        emit(
            PdfFailureTwo(error: "Failed with status: ${response.statusCode}"));
      }
    } catch (error) {
      print("An error occurred: $error");
      emit(PdfFailureTwo(error: 'An error occurred: $error'));
    }
  }
}
