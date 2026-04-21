import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:legal_mobile/helper/api_helper.dart';

// Dummy ApiHelper

// Dummy Response
class Response {
  final String body;
  final int statusCode;
  Response(this.body, this.statusCode);
}

class UserAmountPage extends StatefulWidget {
  final num agentId;
  const UserAmountPage({super.key, required this.agentId});

  @override
  State<UserAmountPage> createState() => _UserAmountPageState();
}

class _UserAmountPageState extends State<UserAmountPage> {
  String _overdue = '';
  String _total = '';
  bool _isLoading = true;

  Future<void> _getUserAmount(num id) async {
    final api = ApiHelper();

    try {
      final response = await api.get(
        '/report/bypass/agents/get_incoming_money_by_agent?agent_id=$id',
      );
      final data = json.decode(response.body);
      print(data);
      print('Response status code: ${response.statusCode}');

      if (data['result'] != null && data['result'].isNotEmpty) {
        final result = data['result'][0];
        print(result);
        final String overdueAmount = result['overdue_amount'];
        final String totalPayment = result['total_payment'];

        setState(() {
          _overdue = overdueAmount;
          _total = totalPayment;
          _isLoading = false;
        });
      } else {
        print("Natija topilmadi");
        setState(() {
          _overdue = '0';
          _total = '0';
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Xatolik yuz berdi: $e");
    }
  }

  String _formatNumber(String number) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    return formatter.format(double.parse(number));
  }

  @override
  void initState() {
    super.initState();

    _getUserAmount(widget.agentId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("revenues".tr()), centerTitle: true),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: _buildInfoRow(
                          "${'overdueAmount'.tr()}:",
                          _overdue,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Flexible(
                        child: _buildInfoRow("${'totalPayment'.tr()}:", _total),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Flexible(
          child: Text(
            '${_formatNumber(value)} UZS',
            style: const TextStyle(fontSize: 16),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
