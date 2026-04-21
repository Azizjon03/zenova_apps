import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:legal_mobile/Common/constant_message/constant_message.dart';
import 'package:legal_mobile/helper/colors.dart';
import 'package:legal_mobile/screens/client_screen.dart';

import '../bloc/promised_payments_cubit.dart';
import '../model/promised_payment_model.dart';

@RoutePage()
class PromisedPaymentsPage extends StatefulWidget {
  const PromisedPaymentsPage({super.key});

  @override
  State<PromisedPaymentsPage> createState() => _PromisedPaymentsPageState();
}

class _PromisedPaymentsPageState extends State<PromisedPaymentsPage> {
  late PromisedPaymentsCubit promisedPaymentsCubit;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    promisedPaymentsCubit = context.read<PromisedPaymentsCubit>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        promisedPaymentsCubit.refresh();
      }
    });
  }

  void showFilterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PromisedPaymentsFilterDialog(
        onSearch: (String? paymentDate) {
          setState(() {
            isLoading = true;
          });

          String convertDate(String input) {
            if (input.isEmpty) return "";

            // Input: 25 / 02 / 2025
            // Output: 2025-02-25
            final parts = input.split(' / ');
            if (parts.length == 3) {
              final day = parts[0];
              final month = parts[1];
              final year = parts[2];
              return '$year-$month-$day';
            }
            return input;
          }

          final formattedDate = convertDate(paymentDate ?? "");
          print("Search applied with date: $formattedDate");

          promisedPaymentsCubit
              .updateSearchParams(paymentDate: formattedDate)
              .then((_) {
                print("Filter applied successfully");
                setState(() {
                  isLoading = false;
                });
              })
              .catchError((e) {
                setState(() {
                  isLoading = false;
                });
                print("Error applying filter: $e");
              });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.mainBackColor,
        appBar: AppBar(
          backgroundColor: AppColors.mainBackColor,
          centerTitle: true,
          title: Text("promised_payments".tr()),
          automaticallyImplyLeading: false,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: InkWell(
                onTap: () {
                  showFilterDialog(context);
                },
                customBorder: const CircleBorder(),
                splashColor: Colors.grey.withOpacity(0.3),
                highlightColor: Colors.grey.withOpacity(0.1),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(Icons.filter_list, color: Colors.black, size: 24),
                ),
              ),
            ),
          ],
        ),
        body:
            BlocBuilder<
              PromisedPaymentsCubit,
              PagingController<int, PromisedPaymentModel>
            >(
              builder: (context, controller) {
                return PagedListView<int, PromisedPaymentModel>(
                  pagingController: controller,
                  builderDelegate:
                      PagedChildBuilderDelegate<PromisedPaymentModel>(
                        itemBuilder: (context, item, index) =>
                            _buildPromisedPaymentItem(item),
                        noItemsFoundIndicatorBuilder: (_) =>
                            Center(child: Text("no_data_found".tr())),
                        newPageProgressIndicatorBuilder: (_) =>
                            const Center(child: CircularProgressIndicator()),
                        firstPageProgressIndicatorBuilder: (_) =>
                            const Center(child: CircularProgressIndicator()),
                        firstPageErrorIndicatorBuilder: (_) =>
                            Center(child: Text("f_error".tr())),
                        newPageErrorIndicatorBuilder: (_) =>
                            Center(child: Text("f_error".tr())),
                      ),
                );
              },
            ),
      ),
    );
  }

  String _buildContractNumberText(Map<String, dynamic> contract) {
    final contractNumber = contract["contract_number"] ?? '';
    final startDate = contract["start_date"] ?? '';

    if (contractNumber.isNotEmpty && startDate.isNotEmpty) {
      // Tilni aniqlash
      final currentLocale = context.locale.languageCode;

      if (currentLocale == 'uz' || currentLocale == 'uk') {
        // O'zbek tillarida (lotin va kirill) - oxirida
        return "$contractNumber  ${_formatDate(startDate)}   ${'from'.tr()} ";
      } else {
        // Rus va ingliz tillarida - o'rtada
        return "$contractNumber ${'from'.tr()} ${_formatDate(startDate)}";
      }
    } else if (contractNumber.isNotEmpty) {
      return contractNumber;
    } else if (startDate.isNotEmpty) {
      return _formatDate(startDate);
    } else {
      return '';
    }
  }

  Widget _buildPromisedPaymentItem(
    PromisedPaymentModel item,
  ) => GestureDetector(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClientScreen(clientid: item.clientId ?? 0),
      ),
    ),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  _buildContractNumberText(item.toJson()),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Ink(
                decoration: const ShapeDecoration(
                  color: Colors.transparent,
                  shape: CircleBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: InkWell(
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: item.contractNumber ?? ""),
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
              ),
            ],
          ),
          const SizedBox(height: 4),
          _buildInfoRow(
            "sum_of_contract".tr(),
            "${_formatNumber(item.contractAmount ?? "")} ${"som".tr()}",
          ),
          _buildInfoRow(
            "payment".tr(),
            "${_formatNumber(item.totalPaidAmount ?? "")} ${"som".tr()}",
          ),
          _buildInfoRow(
            "user_Promised_payment_date".tr(),
            _formatDate(item.dateTimes ?? ""),
          ),
        ],
      ),
    ),
  );

  Widget _buildInfoRow(String title, dynamic value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(color: Colors.grey[700])),
        Text(
          value?.toString() ?? "-",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ],
    ),
  );

  String _formatNumber(String number) {
    try {
      return NumberFormat('#,##0.00', 'ru_RU').format(double.parse(number));
    } catch (e) {
      return number;
    }
  }

  String _formatDate(String date) {
    try {
      return DateFormat('dd.MM.yyyy').format(DateTime.parse(date));
    } catch (e) {
      return date;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}

class PromisedPaymentsFilterDialog extends StatefulWidget {
  final Function(String? paymentDate) onSearch;

  const PromisedPaymentsFilterDialog({required this.onSearch, super.key});

  @override
  State<PromisedPaymentsFilterDialog> createState() =>
      _PromisedPaymentsFilterDialogState();
}

class _PromisedPaymentsFilterDialogState
    extends State<PromisedPaymentsFilterDialog> {
  bool isLoading = false;
  final _paymentDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _paymentDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.4,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "filters".tr(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      fontFamily: "Inter",
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.clear),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Date picker section
              _buildDatePicker(_paymentDateController),

              // Spacer to push button to bottom
              const Spacer(),

              // Action buttons
              Row(
                children: [
                  // Clear button
                  Expanded(
                    child: Container(
                      height: 50,
                      margin: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          _paymentDateController.clear();
                          widget.onSearch("");
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF5E4DB2)),
                            color: Colors.white,
                          ),
                          child: Center(
                            child: Text(
                              "info_filter".tr(),
                              style: const TextStyle(
                                fontFamily: "Inter",
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                color: Color(0xFF5E4DB2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Apply button
                  Expanded(
                    child: Container(
                      height: 50,
                      margin: const EdgeInsets.only(left: 8),
                      child: InkWell(
                        onTap: () {
                          widget.onSearch(_paymentDateController.text);
                          Navigator.pop(context);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: const Color(0xFF5E4DB2),
                          ),
                          child: Center(
                            child: Text(
                              "searching".tr(),
                              style: const TextStyle(
                                fontFamily: "Inter",
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker(TextEditingController controller) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "payment_time".tr(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              _buildDateField(controller),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(TextEditingController controller) {
    return GestureDetector(
      onTap: () => _showDatePicker(context, controller),
      child: AbsorbPointer(
        child: TextField(
          controller: controller,
          readOnly: true,
          decoration: InputDecoration(
            hintText: "date_format_placeholder".tr(),
            hintStyle: const TextStyle(
              fontFamily: "Inter",
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(width: 1),
            ),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context, TextEditingController controller) {
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: 350,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Text(
                "select_date".tr(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: selectedDate,
                  onDateTimeChanged: (DateTime newDate) {
                    selectedDate = newDate;
                  },
                ),
              ),
              InkWell(
                onTap: () {
                  String formattedDate =
                      "${selectedDate.day.toString().padLeft(2, '0')} / ${selectedDate.month.toString().padLeft(2, '0')} / ${selectedDate.year}";
                  controller.text = formattedDate;
                  Navigator.pop(context);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    height: 40,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xFF5E4DB2),
                    ),
                    child: Center(
                      child: Text(
                        "save".tr(),
                        style: const TextStyle(
                          fontSize: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
