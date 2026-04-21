import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'client_screen.dart';
import 'package:legal_mobile/services/TextStyle.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> searchTypes = [
    {'name': 'search_fio', 'value': 'full_name', 'icon': Icons.person},
    {'name': 'search_pinfl', 'value': 'pinfl', 'icon': Icons.fingerprint},
    {'name': 'search_phone', 'value': 'phone_number', 'icon': Icons.phone},
    {
      'name': 'search_contract',
      'value': 'contract_number',
      'icon': Icons.document_scanner,
    },
    {'name': 'search_birth_date', 'value': 'birth_date', 'icon': Icons.cake},
  ];

  String _selectedSearchType = 'full_name';
  IconData _selectedIcon = Icons.person;
  DateTime _selectedDate = DateTime.now();
  bool _isDateTypeSelected = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_searchController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    String formattedDate = '';
    if (_isDateTypeSelected) {
      formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
    }
    final formatter = NumberFormat('#,##0.00', 'ru_RU');

    try {
      final api = ApiHelper();
      final String fieldType = _selectedSearchType;
      final String searchQuery = _searchController.text;

      String formattedSearchQuery = searchQuery;

      if (fieldType == 'full_name') {
        formattedSearchQuery = '$searchQuery%';
      }

      final response = await api.post('/clients/search_collector', {
        "field_type": fieldType,
        "search": formattedSearchQuery,
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _searchResults = data['result']; // Ma'lumotlarni yangilash
        });
      } else {
        throw Exception('Failed to load data');
      }
    } catch (error) {
      print('Error: $error');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _scrollListener() {
    // Scroll listener olib tashlangan, chunki endi ko'proq sahifa yuklanmaydi
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _searchController.text = DateFormat('dd.MM.yyyy').format(_selectedDate);
      });
    }
  }

  void _showBottomSheetForSearchType() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: searchTypes.map<Widget>((Map<String, dynamic> type) {
              return ListTile(
                leading: Icon(type['icon']),
                title: Text('${type['name']!}'.tr()),
                onTap: () {
                  setState(() {
                    _selectedSearchType = type['value']!;
                    _selectedIcon = type['icon'];
                    _isDateTypeSelected = _selectedSearchType == 'birth_date';
                    _searchController.clear();
                  });
                  Navigator.pop(context);
                  _search(); // Qidiruvni faqat bir marta ishlatamiz
                },
              );
            }).toList(),
          ),
        );
      },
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            children: [
              IconButton(
                icon: Icon(_selectedIcon, color: Colors.black),
                onPressed: _showBottomSheetForSearchType,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  child: Row(
                    children: [
                      Expanded(
                        child: _isDateTypeSelected
                            ? TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: 'select_date'.tr(),
                                  border: InputBorder.none,
                                ),
                                readOnly: true,
                                onTap: () => _selectDate(context),
                              )
                            : TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: 'search'.tr(),
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (_) {
                                  _search();
                                },
                              ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          if (_searchController.text.isNotEmpty) {
                            setState(() {
                              _searchController.clear();
                            });
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _isLoading && _searchResults.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _searchResults.isEmpty
            ? Center(child: Text('no_data'.tr()))
            : ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  var item = _searchResults[index];
                  return _buildContractCard(item);
                },
              ),
      ),
    );
  }

  Widget _buildContractCard(Map<String, dynamic> contract) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ClientScreen(clientid: contract["client_id"]),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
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
            Text(
              _buildContractNumberText(contract),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              contract["full_name"]!,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            _buildInfoRow(
              "sum_of_contract",
              "${_formatNumber(contract["contract_amount"]!)} ${"sum".tr()}",
            ),
            _buildInfoRow(
              "remainder",
              "${_formatNumber(contract["current_balance_amount"]!)} ${"sum".tr()}",
            ),
            _buildInfoRow(
              "paid_today_status",
              "${_formatNumber(contract["total_paid_amount"]!)} ${"sum".tr()}",
            ),
            _buildInfoRow("delay_days", "${contract["overdue_time"]} дней"),
            Text(
              "addres".tr(),
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            _buildInfoRowFullText(contract["address"]!),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label.tr(),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowFullText(String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              softWrap: true,
              maxLines: null,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String date) {
    final dateFormatter = DateFormat('dd.MM.yyyy');
    return dateFormatter.format(DateTime.parse(date));
  }

  String _formatNumber(String number) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    return formatter.format(double.parse(number));
  }
}
