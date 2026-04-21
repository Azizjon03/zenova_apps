import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../Common/constant_message/constant_message.dart';
import '../../../Common/widgets/full_screen_image_viewer.dart';
import '../model/check_record_model.dart';

class CheckRecordCard extends StatelessWidget {
  final CheckRecordModel item;
  final VoidCallback? onTap;

  const CheckRecordCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Check image
            if (item.checkImageUrl.isNotEmpty)
              GestureDetector(
                onTap: () => FullScreenImageViewer.showAsDialog(
                  context,
                  imageUrl: item.checkImageUrl,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    color: Colors.grey[200],
                    child: Image.network(
                      item.checkImageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                            strokeWidth: 2,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image,
                                color: Colors.grey[400],
                                size: 40,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "image_error".tr(),
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            if (item.checkImageUrl.isNotEmpty) const SizedBox(height: 12),

            // Contract number with copy button
            Row(
              children: [
                Expanded(
                  child: Text(
                    _buildContractNumberText(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildCopyButton(context),
              ],
            ),
            const SizedBox(height: 8),

            // Client name
            _buildInfoRow("client_name".tr(), item.clientFullName),

            // Payment type
            if (item.paymentType != null && item.paymentType!.isNotEmpty)
              _buildInfoRow(
                "payment_type".tr(),
                _getPaymentTypeText(item.paymentType!),
              ),

            // Payment date
            if (item.paymentAt != null && item.paymentAt!.isNotEmpty)
              _buildInfoRow("payment_date".tr(), _formatDate(item.paymentAt!)),

            // Contract amount
            if (item.contractAmount.isNotEmpty)
              _buildInfoRow(
                "sum_of_contract".tr(),
                _formatCurrency(item.contractAmount),
              ),

            // Total debt
            if (item.contractTotalDebt.isNotEmpty)
              _buildInfoRow(
                "total_debt".tr(),
                _formatCurrency(item.contractTotalDebt),
              ),

            // Current delay
            if (item.contractCurrentDelay.isNotEmpty)
              _buildInfoRow(
                "current_delay".tr(),
                _formatCurrency(item.contractCurrentDelay),
              ),

            // Delay days
            if (item.contractDelayDays.isNotEmpty &&
                item.contractDelayDays != '0')
              _buildInfoRow(
                "delay_days".tr(),
                "${item.contractDelayDays} ${"date".tr()}",
              ),

            // Manager status with color indicator
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "application_status".tr(),
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(
                        item.managerStatus,
                      ).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getStatusColor(item.managerStatus),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _getStatusText(item.managerStatus),
                      style: TextStyle(
                        color: _getStatusColor(item.managerStatus),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Created date
            _buildInfoRow("created_at".tr(), _formatDateTime(item.createdAt)),

            // Manager name
            if (item.manager != null && item.manager!.isNotEmpty)
              _buildInfoRow("employee".tr(), item.manager),

            // Manager comment (colored based on status)
            if (item.managerComment != null && item.managerComment!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  item.managerComment!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _getStatusColor(item.managerStatus),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCopyButton(BuildContext context) {
    return Ink(
      decoration: const ShapeDecoration(
        color: Colors.transparent,
        shape: CircleBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.only(right: 10.0),
        child: InkWell(
          onTap: () {
            Clipboard.setData(
              ClipboardData(text: item.contract?.contractNumber ?? ''),
            );
            SuccessMessage.show(context, "copy_contract_number".tr());
          },
          customBorder: const CircleBorder(),
          splashColor: Colors.grey.withOpacity(0.3),
          highlightColor: Colors.grey.withOpacity(0.1),
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(Icons.copy, size: 20, color: Colors.black),
          ),
        ),
      ),
    );
  }

  String _buildContractNumberText() {
    final contractNumber = item.contract?.contractNumber ?? '';
    final startDate = item.contract?.startDate ?? '';

    if (contractNumber.isNotEmpty && startDate.isNotEmpty) {
      return "$contractNumber ${'from'.tr()} ${_formatDate(startDate)}";
    } else if (contractNumber.isNotEmpty) {
      return contractNumber;
    } else if (startDate.isNotEmpty) {
      return _formatDate(startDate);
    } else {
      return "${"contracts".tr()}: ${item.contractId}";
    }
  }

  Widget _buildInfoRow(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 2,
            child: Text(title, style: TextStyle(color: Colors.grey[700])),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 3,
            child: Text(
              value?.toString() ?? "-",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return "check_pending".tr();
      case 'approved':
        return "check_approved".tr();
      case 'rejected':
        return "check_rejected".tr();
      default:
        return status;
    }
  }

  String _formatDate(String date) {
    try {
      return DateFormat('dd.MM.yyyy').format(DateTime.parse(date));
    } catch (e) {
      return date;
    }
  }

  String _formatDateTime(String dateTime) {
    try {
      return DateFormat('dd.MM.yyyy HH:mm').format(DateTime.parse(dateTime));
    } catch (e) {
      return dateTime;
    }
  }

  String _formatCurrency(String amount) {
    try {
      final value = double.tryParse(amount) ?? 0;
      final formatter = NumberFormat('#,##0', 'ru_RU');
      return formatter.format(value);
    } catch (e) {
      return amount;
    }
  }

  String _getPaymentTypeText(String paymentType) {
    switch (paymentType.toLowerCase()) {
      case 'online_payment':
        return "online_payment".tr();
      case 'bank_transfer':
        return "bank_transfer".tr();
      default:
        return paymentType;
    }
  }
}
