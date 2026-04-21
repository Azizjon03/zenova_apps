import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ContractInfo extends StatelessWidget {
  final Map<String, dynamic> contract;

  const ContractInfo({super.key, required this.contract});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    final dateFormatter = DateFormat('dd/MM/yyyy');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ДОГОВОР #${contract['contract_number'] ?? 'N/A'}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        _buildInfoRow(
          'Сумма договора',
          '${formatter.format(double.tryParse(contract['contract_amount']?.toString() ?? '0') ?? 0.0)} UZS',
        ),
        _buildInfoRow(
          'Остаток',
          '${formatter.format(double.tryParse(contract['current_balance_amount']?.toString() ?? '0') ?? 0.0)} UZS',
        ),
        _buildInfoRow(
          'Дата начала',
          contract['start_date'] != null
              ? dateFormatter.format(DateTime.parse(contract['start_date']))
              : 'N/A',
        ),
        _buildInfoRow(
          'Дата окончания',
          contract['end_date'] != null
              ? dateFormatter.format(DateTime.parse(contract['end_date']))
              : 'N/A',
        ),
        _buildInfoRow(
          'Всего выплачено',
          '${formatter.format(double.tryParse(contract['total_paid_amount']?.toString() ?? '0') ?? 0.0)} UZS',
        ),
      ],
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}