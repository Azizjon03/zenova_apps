import 'dart:convert';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:legal_mobile/helper/api_helper.dart';

import '../../Common/app_asset/app_asset.dart';

class AppColors {
  static const Color primaryColor = Color(0xFF5E4DB2);
  static const Color secondaryColor = Color(0xFFE8F2FF);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color errorColor = Color(0xFFF44336);
  static const Color cardBackground = Color(0xFFFAFBFF);
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color dividerColor = Color(0xFFE0E6ED);
}

@RoutePage()
class ByPassPage extends StatefulWidget {
  const ByPassPage({super.key});

  @override
  State<ByPassPage> createState() => _ByPassPageState();
}

class _ByPassPageState extends State<ByPassPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;

  List<Map<String, dynamic>> _bypassList = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isFilterApplied = false; // Filter state

  static const List<String> _statuses = ['new', 'approved', 'rejected'];

  List<String> get _tabTitles => [
    'progress'.tr(),
    'accepted'.tr(),
    'rejected'.tr(),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statuses.length, vsync: this);
    _startDateController = TextEditingController();
    _endDateController = TextEditingController();
    _tabController.addListener(_onTabChanged);
    _fetchContractsByStatus(_statuses[0]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      _fetchContractsByStatus(_statuses[_tabController.index]);
    }
  }

  String _formatApiDate(String inputDate) {
    try {
      final parts = inputDate.split('/');
      if (parts.length != 3) return '';
      final day = parts[0].trim();
      final month = parts[1].trim();
      final year = parts[2].trim();
      return '$year-$month-$day';
    } catch (_) {
      return '';
    }
  }

  Future<void> _fetchContractsByStatus(String status) async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final startDate = _formatApiDate(_startDateController.text);
    final endDate = _formatApiDate(_endDateController.text);

    final queryParams = {
      'status': status,
      if (startDate.isNotEmpty) 'start_date': startDate,
      if (endDate.isNotEmpty) 'end_date': endDate,
    };

    try {
      final api = ApiHelper();

      final res = await api.get(
        '/by_pass/list?${Uri(queryParameters: queryParams).query}',
      );

      if (!mounted) return;

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          _bypassList = List<Map<String, dynamic>>.from(data['result'] ?? []);
          _isLoading = false;
        });
      } else {
        setState(() {
          _bypassList = [];
          _isLoading = false;
          _errorMessage = 'Server error: ${res.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _bypassList = [];
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _showDatePicker(BuildContext context, TextEditingController controller) {
    DateTime selectedDate = DateTime.now();
    Locale currentLocale = context.locale;
    String languageCode = currentLocale.languageCode;

    // Map language code to supported CupertinoDatePicker locales
    String pickerLanguageCode = languageCode == 'uk' ? 'ru' : languageCode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Localizations.override(
        context: context,
        locale: Locale(pickerLanguageCode),
        child: Builder(
          builder: (context) {
            return SizedBox(
              height: 350,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Text(
                    'write_date'.tr(),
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
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton(
                      onPressed: () {
                        final formattedDate = DateFormat(
                          'dd / MM / yyyy',
                        ).format(selectedDate);
                        setState(() => controller.text = formattedDate);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5E4DB2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        minimumSize: const Size(double.infinity, 40),
                      ),
                      child: Text(
                        'language_button'.tr(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDateField(TextEditingController controller) {
    return GestureDetector(
      onTap: () => _showDatePicker(context, controller),
      child: AbsorbPointer(
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'data_picker_placeholder'.tr(),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(),
            ),
          ),
        ),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    final formatter = DateFormat('dd/MM/yyyy');

    _startDateController.text = formatter.format(firstDayOfMonth);
    _endDateController.text = formatter.format(lastDayOfMonth);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'filter'.tr(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              /// Start date
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'start_date'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 8),
              _buildDateField(_startDateController),
              const SizedBox(height: 16),

              /// End date
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'end_date'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 8),
              _buildDateField(_endDateController),
              const SizedBox(height: 24),

              /// Action buttons
              Row(
                children: [
                  // Clear button
                  Expanded(
                    child: Container(
                      height: 48,
                      margin: const EdgeInsets.only(right: 8),
                      child: ElevatedButton(
                        onPressed: () {
                          _startDateController.clear();
                          _endDateController.clear();
                          setState(() {
                            _isFilterApplied = false;
                          });
                          _fetchContractsByStatus(
                            _statuses[_tabController.index],
                          );
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF5E4DB2),
                          side: const BorderSide(color: Color(0xFF5E4DB2)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'info_filter'.tr(),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  // Apply button
                  Expanded(
                    child: Container(
                      height: 48,
                      margin: const EdgeInsets.only(left: 8),
                      child: ElevatedButton(
                        onPressed: () {
                          final selectedStatus =
                              _statuses[_tabController.index];

                          // Filter applied state ni yangilash
                          setState(() {
                            _isFilterApplied =
                                _startDateController.text.isNotEmpty ||
                                _endDateController.text.isNotEmpty;
                          });

                          _fetchContractsByStatus(selectedStatus);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5E4DB2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'language_button'.tr(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        title: Text(
          'obhod'.tr(),
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: SvgPicture.asset(
              Assets.Icon_filter,
              color: _isFilterApplied
                  ? AppColors.primaryColor
                  : Colors.grey[600],
            ),
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSimpleTabBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(child: Text(_errorMessage!))
                : _bypassList.isEmpty
                ? Center(child: Text('no_data'.tr()))
                : _buildSimpleContractsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleTabBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: _tabTitles.asMap().entries.map((entry) {
              int index = entry.key;
              String title = entry.value;
              bool isSelected = _tabController.index == index;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 4,
                    right: index == _tabTitles.length - 1 ? 0 : 4,
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      _tabController.animateTo(index);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSelected
                          ? AppColors.primaryColor
                          : Colors.grey[100],
                      foregroundColor: isSelected
                          ? Colors.white
                          : Colors.grey[700],
                      elevation: isSelected ? 2 : 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primaryColor
                              : Colors.grey[300]!,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Container(height: 1, color: Colors.grey[200]),
        ],
      ),
    );
  }

  Widget _buildSimpleContractsList() {
    return ListView.builder(
      itemCount: _bypassList.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final item = _bypassList[index];
        return _buildSimpleContractCard(item);
      },
    );
  }

  Widget _buildSimpleContractCard(Map<String, dynamic> item) {
    final client = item['client'] ?? {};
    final manager = item['manager'] ?? {};

    // Shartnomalarni olish
    List<String> getContractNumbers() {
      final contracts = client['contracts'] as List<dynamic>?;
      if (contracts != null && contracts.isNotEmpty) {
        return contracts
            .map((contract) => contract['contract_number'] as String? ?? '---')
            .where((number) => number != '---')
            .toList();
      }
      return [];
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    client['full_name'] ?? '---',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildSimpleInfoRow(
                  'Pasport',
                  client['passport_seria'] ?? '---',
                ),
                _buildSimpleInfoRow('pinfl'.tr(), client['pinfl'] ?? '---'),
                _buildSimpleInfoRow('adress'.tr(), client['address'] ?? '---'),
                if ((item['manager_comment'] ?? '').isNotEmpty)
                  _buildSimpleInfoRow('comment'.tr(), item['manager_comment']),
                _buildSimpleInfoRow('employee'.tr(), manager['name'] ?? '---'),

                // Shartnomalarni hashtag shaklida ko'rsatish
                if (getContractNumbers().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: getContractNumbers()
                          .map(
                            (contractNumber) => GestureDetector(
                              onTap: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: contractNumber),
                                );
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${'copy_contract_number'.tr()}: $contractNumber',
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                      backgroundColor: AppColors.primaryColor,
                                      duration: const Duration(seconds: 2),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor.withOpacity(
                                    0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primaryColor.withOpacity(
                                      0.3,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  '#$contractNumber',
                                  style: TextStyle(
                                    color: AppColors.primaryColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],

                // Yaratilgan vaqtni pastga qo'yish
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      _formatDateTime(item['created_at']),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return '---';
    }

    try {
      final DateTime dateTime = DateTime.parse(dateTimeString);
      return DateFormat('dd.MM.yyyy HH:mm').format(dateTime);
    } catch (e) {
      return '---';
    }
  }

  Widget _buildSimpleInfoRow(String label, String value) {
    if (value.isEmpty || value == '---') return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
