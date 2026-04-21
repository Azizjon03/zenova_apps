import 'dart:convert';
import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/screens/client_screen.dart';

import '../helper/colors.dart';

class DistrictScreen extends StatefulWidget {
  final String districtid;
  final String districtname = '';

  const DistrictScreen({super.key, required this.districtid});

  @override
  _DistrictScreenState createState() => _DistrictScreenState();
}

class _DistrictScreenState extends State<DistrictScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> clients = [];
  List<Map<String, dynamic>> filteredClients = [];
  Map<String, dynamic> districtData = {};
  bool isLoading = false;
  bool isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDistrictData(widget.districtid);
    _fetchClients('all');
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        switch (_tabController.index) {
          case 0:
            _fetchClients('all');
            break;
          case 1:
            _fetchClients('is_accepted');
            break;
          case 2:
            _fetchClients('is_no_accepted');
            break;
        }
      }
    });
    _searchController.addListener(_filterClients);
  }

  Future<void> _fetchDistrictData(String code) async {
    try {
      final api = ApiHelper();
      final response = await api.get('/agents/get_district_info/$code');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          districtData = data;
        });
      }
    } catch (e) {
      print('Error fetching clients: $e');
    }
  }

  Future<void> _fetchClients(String type) async {
    setState(() {
      isLoading = true;
    });
    try {
      final api = ApiHelper();
      final response = await api.get(
        '/agents/list_by_district/${widget.districtid}/$type',
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          clients = List<Map<String, dynamic>>.from(
            data.map((client) => client as Map<String, dynamic>),
          );
          filteredClients = clients;
        });
      }
    } catch (e) {
      print('Error fetching clients: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _filterClients() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredClients = clients.where((client) {
        final contractNumber = client['contract_number']?.toLowerCase() ?? '';
        final fullName = client['full_name']?.toLowerCase() ?? '';
        return contractNumber.contains(query) || fullName.contains(query);
      }).toList();
    });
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
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 56.0,
        title: isSearching
            ? TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Поиск...',
                  border: InputBorder.none,
                ),
                style: const TextStyle(color: AppColors.textColorBlack),
              )
            : Text(
                districtData['district_name'] ?? "N/A",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                isSearching = !isSearching;
                if (!isSearching) {
                  _searchController.clear();
                  filteredClients = clients;
                }
              });
            },
          ),
        ],
        bottom: ButtonsTabBar(
          controller: _tabController,
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 14,
            color: Colors.black,
          ),
          backgroundColor: Color(0xFF5E4DB2),
          unselectedBackgroundColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.white,
          ),
          tabs: [
            Tab(text: "${"all".tr()} (${districtData['total'] ?? 0})"),
            Tab(
              text:
                  ' ${"processed".tr()} (${districtData['accepted_count'] ?? 0})',
            ),
            Tab(
              text:
                  '${"not_processed".tr()} (${(districtData['no_accepted_count'] ?? 0) - (districtData['accepted_client'] ?? 0)})',
            ),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildClientList('all'),
                _buildClientList('is_accepted'),
                _buildClientList('is_no_accepted'),
              ],
            ),
    );
  }

  Widget _buildClientList(String type) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: filteredClients.length,
      itemBuilder: (context, index) {
        final client = filteredClients[index];
        return _buildClientCard(client);
      },
    );
  }

  Widget _buildClientCard(Map<String, dynamic> client) {
    return GestureDetector(
      onTap: () {
        print('clint${client["client_id"]}');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ClientScreen(clientid: client["client_id"]),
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
              _buildContractNumberText(client),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              client["full_name"]!,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            _buildInfoRow(
              "sum_of_contract",
              "${_formatNumber(client["contract_amount"]!)} ${"sum".tr()}",
            ),
            _buildInfoRow(
              "current_overdue",
              "${_formatNumber(client["current_balance_amount"]!)} ${"sum".tr()}",
            ),
            _buildInfoRow(
              "paid_today_status",
              "${_formatNumber(client["total_paid_amount"]!)} ${"sum".tr()}",
            ),
            _buildInfoRow(
              "need_to_pay",
              "${_formatNumber(client["balance_amount"]!)} ${"sum".tr()}",
            ),
            _buildInfoRow("delay_days", "${client["overdue_time"]} дней"),
            Text(
              "adress".tr(),
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            _buildInfoRowFullText(client["address"]!),
          ],
        ),
      ),
    );
  }

  String _formatNumber(String number) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    return formatter.format(double.parse(number));
  }

  String _formatDate(String date) {
    final dateFormatter = DateFormat('dd.MM.yyyy');
    return dateFormatter.format(DateTime.parse(date));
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

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
