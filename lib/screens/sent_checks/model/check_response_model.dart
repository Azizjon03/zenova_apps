import 'check_record_model.dart';

class CheckResponseModel {
  final bool success;
  final int currentPage;
  final List<CheckRecordModel> data;
  final int perPage;
  final int total;

  CheckResponseModel({
    required this.success,
    required this.currentPage,
    required this.data,
    required this.perPage,
    required this.total,
  });

  factory CheckResponseModel.fromJson(Map<String, dynamic> json) {
    final result = json['result'] ?? json;

    List<CheckRecordModel> dataList = [];
    if (result['data'] is List) {
      dataList = (result['data'] as List)
          .map((e) => CheckRecordModel.fromJson(e))
          .toList();
    }

    return CheckResponseModel(
      success: json['success'] ?? true,
      currentPage: result['current_page'] ?? 1,
      data: dataList,
      perPage: result['per_page'] ?? 10,
      total: result['total'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'current_page': currentPage,
      'data': data.map((e) => e.toJson()).toList(),
      'per_page': perPage,
      'total': total,
    };
  }
}
