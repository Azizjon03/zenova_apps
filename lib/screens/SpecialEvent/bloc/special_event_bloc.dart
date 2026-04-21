import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/screens/SpecialEvent/bloc/special_event_event.dart';
import 'package:legal_mobile/screens/SpecialEvent/bloc/special_event_state.dart';

import '../../../helper/db_helper.dart';

import '../../internet_check/internet_bloc.dart';
import '../../internet_check/internet_state.dart';
import '../model/special_event.dart';

class SpecialEventBloc extends Bloc<SpecialEventEvent, SpecialEventState> {
  final ApiHelper _apiHelper;
  final DatabaseHelperTwo _databaseHelper;
  final InternetCubit internetCubit; // InternetCubit qo‘shildi

  SpecialEventBloc({
    required this.internetCubit, // Constructor orqali qabul qilish
    required ApiHelper apiHelper,
    required DatabaseHelperTwo databaseHelper,
  }) : _apiHelper = apiHelper,
       _databaseHelper = databaseHelper,
       super(SpecialEventInitial()) {
    on<SpecialEventProfiles>(_onSpecialEventProfiles);
  }

  Future<void> _onSpecialEventProfiles(
    SpecialEventProfiles event,
    Emitter<SpecialEventState> emit,
  ) async {
    emit(SpecialEventLoading());

    try {
      if (internetCubit.state is InternetConnected) {
        await _databaseHelper.clearDataModels(event.type);

        final response = await _apiHelper.get(
          '/agents/client/events/agents/${event.type}',
        );
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          for (var item in data['result']) {
            await _databaseHelper.insertDataModel(
              DataModel.fromJson(item),
              event.type,
            );
          }

          final specialEventModel = SpecialEventModel(
            acceptedCount: data['accepted_count'] ?? 0,
            rejectedCount: data['rejected_count'] ?? 0,
            allCount: data['all'] ?? 0,
            items: (data['result'] as List)
                .map((item) => DataModel.fromJson(item))
                .toList(),
          );

          emit(SpecialEventSuccess(profiles: specialEventModel));
        } else {
          emit(
            SpecialEventFailure(
              error:
                  'API orqali ma\'lumot olishda xatolik. Status: ${response.statusCode}',
            ),
          );
        }
      } else {
        final localData = await _databaseHelper.fetchDataModels(event.type);
        if (localData.isNotEmpty) {
          final specialEventModel = SpecialEventModel(
            acceptedCount: localData
                .where((item) => item.isAccepted == 1)
                .length,
            rejectedCount: localData
                .where((item) => item.isAccepted == 0)
                .length,
            allCount: localData.length,
            items: localData,
          );
          emit(SpecialEventSuccess(profiles: specialEventModel));
        } else {
          emit(SpecialEventFailure(error: 'Lokal ma\'lumotlar mavjud emas.'));
        }
      }
    } catch (error) {
      emit(SpecialEventFailure(error: 'Ma\'lumot olishda xatolik: $error'));
    }
  }
}
