import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SentChecksFilterDialog extends StatefulWidget {
  final Function(String startDate, String endDate) onSearch;
  final Function() onClear;
  final String? initialStartDate;
  final String? initialEndDate;

  const SentChecksFilterDialog({
    required this.onSearch,
    required this.onClear,
    this.initialStartDate,
    this.initialEndDate,
    super.key,
  });

  @override
  State<SentChecksFilterDialog> createState() => _SentChecksFilterDialogState();
}

class _SentChecksFilterDialogState extends State<SentChecksFilterDialog> {
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;

  @override
  void initState() {
    super.initState();
    _startDateController = TextEditingController(
      text: widget.initialStartDate != null
          ? _convertToDisplayFormat(widget.initialStartDate!)
          : '',
    );
    _endDateController = TextEditingController(
      text: widget.initialEndDate != null
          ? _convertToDisplayFormat(widget.initialEndDate!)
          : '',
    );
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  String _convertToDisplayFormat(String apiFormat) {
    // Convert from YYYY-MM-DD to DD / MM / YYYY
    try {
      final parts = apiFormat.split('-');
      if (parts.length == 3) {
        return '${parts[2]} / ${parts[1]} / ${parts[0]}';
      }
    } catch (e) {
      // Return empty if conversion fails
    }
    return '';
  }

  String _convertToApiFormat(String displayFormat) {
    // Convert from DD / MM / YYYY to YYYY-MM-DD
    if (displayFormat.isEmpty) return '';

    final parts = displayFormat.split(' / ');
    if (parts.length == 3) {
      final day = parts[0];
      final month = parts[1];
      final year = parts[2];
      return '$year-$month-$day';
    }
    return displayFormat;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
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

              // Start date picker
              _buildDatePickerField(
                label: "start_date".tr(),
                controller: _startDateController,
              ),
              const SizedBox(height: 16),

              // End date picker
              _buildDatePickerField(
                label: "end_date".tr(),
                controller: _endDateController,
              ),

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
                          _startDateController.clear();
                          _endDateController.clear();
                          widget.onClear();
                          Navigator.pop(context);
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
                          final startDate =
                              _convertToApiFormat(_startDateController.text);
                          final endDate =
                              _convertToApiFormat(_endDateController.text);

                          widget.onSearch(startDate, endDate);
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

  Widget _buildDatePickerField({
    required String label,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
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
                suffixIcon: const Icon(Icons.calendar_today, size: 20),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    width: 1,
                    color: Color(0xFF5E4DB2),
                  ),
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showDatePicker(BuildContext context, TextEditingController controller) {
    DateTime selectedDate = DateTime.now();

    // Try to parse existing date from controller
    if (controller.text.isNotEmpty) {
      try {
        final parts = controller.text.split(' / ');
        if (parts.length == 3) {
          selectedDate = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        }
      } catch (e) {
        // Use current date if parsing fails
      }
    }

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
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
