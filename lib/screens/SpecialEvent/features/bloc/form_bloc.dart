import 'package:bloc/bloc.dart';
import 'package:legal_mobile/screens/SpecialEvent/features/bloc/form_event.dart';
import 'package:legal_mobile/screens/SpecialEvent/features/bloc/form_state.dart';

import '../../../../helper/api_helper.dart';

class FormBloc extends Bloc<FormEvent, FormAddState> {
  final ApiHelper _apiHelper = ApiHelper();

  FormBloc() : super(FormInitial()) {
    on<FormButtonProfiles>((event, emit) async {
      emit(FormLoading());
      print('Event Data: ${event.toString()}');
      try {
        final List<String> images = event.images ?? [];
        final List<String> status = [
          "promise_pay",
          "in_prison",
          "not_at_home",
          "address_not_found",
        ];

        final response = await _apiHelper
            .post('/agents/client/store_all/${event.id}', {
              'comment': event.commentary,
              'time': event.eventDate,
              'created_at': event.submittedAt,
              'latitude': event.latitude,
              'longitude': event.longitude.toString(),
              'files': images,
              'phone_name': event.user_name,
              'phone_number': event.phone,
              'status': event.name,
            });
        print(event.commentary);
        print(event.eventDate);
        print(event.submittedAt);
        print(event.latitude);
        print(event.longitude);
        print("form response");
        print(response.statusCode);
        print(response.body);

        if (response.statusCode == 200) {
          emit(FormSuccess());
        } else {
          emit(
            FormFailure(
              error: 'Failed to post data. Status: ${response.statusCode}',
            ),
          );
        }
      } catch (error) {
        emit(FormFailure(error: 'An error occurred: $error'));
      }
    });
  }
}
