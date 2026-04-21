import 'dart:convert';
import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/screens/client_screen.dart';

import '../Common/constant_message/constant_message.dart';
import '../helper/colors.dart';
import 'contract_list_by_company.dart';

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
  int _previousTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchDistrictData(widget.districtid);
    _fetchClients('all');
    print("idiid ${widget.districtid}");
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging &&
          _tabController.index != _previousTabIndex) {
        _previousTabIndex = _tabController.index;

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
      print('Error fetching District : $e');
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
        final address = client['address']?.toLowerCase() ?? '';
        return contractNumber.contains(query) ||
            fullName.contains(query) ||
            address.contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Map<String, Set<String>> selectedColorsPerTab = {
    'all': {},
    'is_accepted': {},
    'is_no_accepted': {},
  };

  Map<String, Set<int>> selectedPrioritiesPerTab = {
    'all': {},
    'is_accepted': {},
    'is_no_accepted': {},
  };
  String getCurrentTabType() {
    switch (_tabController.index) {
      case 1:
        return 'is_accepted';
      case 2:
        return 'is_no_accepted';
      default:
        return 'all';
    }
  }

  void _showFilterMenuForClients() {
    final currentType = getCurrentTabType();

    Set<String> tempSelected = Set<String>.from(
      selectedColorsPerTab[currentType] ?? {},
    );

    Set<int> tempPriorities = Set<int>.from(
      selectedPrioritiesPerTab[currentType] ?? {},
    );

    final allList = filteredClients.where((client) {
      if (currentType == 'is_accepted') return client['is_accepted'] == 1;
      if (currentType == 'is_no_accepted') return client['is_accepted'] == 0;
      return true;
    }).toList();

    final redCount = allList.where((e) => e['is_red'] == true).length;
    final whiteCount = allList.where((e) => e['is_red'] != true).length;

    int priorityCount(int p) => allList.where((e) {
      final val = e['visit_priority'];
      if (val == null) return false;
      final intVal = val is int ? val : int.tryParse(val.toString());
      return intVal == p;
    }).length;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void applyColorFilter(String color, bool? value) {
              setModalState(() {
                if (value == true) {
                  tempSelected.add(color);
                } else {
                  tempSelected.remove(color);
                }
              });

              setState(() {
                selectedColorsPerTab[currentType] = tempSelected;
              });
            }

            void applyPriorityFilter(int priority, bool? value) {
              setModalState(() {
                if (value == true) {
                  tempPriorities.add(priority);
                } else {
                  tempPriorities.remove(priority);
                }
              });

              setState(() {
                selectedPrioritiesPerTab[currentType] = tempPriorities;
              });
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildFilterChip(
                          icon: Icons.circle,
                          iconColor: const Color(0xFFE53935),
                          label: '${"form_filter_one".tr()} ($redCount)',
                          selected: tempSelected.contains('red'),
                          onSelected: (value) => applyColorFilter('red', value),
                        ),
                        _buildFilterChip(
                          icon: Icons.circle_outlined,
                          iconColor: Colors.grey,
                          label: '${"form_filter_two".tr()} ($whiteCount)',
                          selected: tempSelected.contains('white'),
                          onSelected: (value) => applyColorFilter('white', value),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildFilterChip(
                          icon: Icons.keyboard_double_arrow_up,
                          iconColor: const Color(0xFFE53935),
                          label: '${_getPriorityLabel(1)} (${priorityCount(1)})',
                          selected: tempPriorities.contains(1),
                          onSelected: (value) => applyPriorityFilter(1, value),
                        ),
                        _buildFilterChip(
                          icon: Icons.keyboard_arrow_up,
                          iconColor: const Color(0xFFE53935),
                          label: '${_getPriorityLabel(2)} (${priorityCount(2)})',
                          selected: tempPriorities.contains(2),
                          onSelected: (value) => applyPriorityFilter(2, value),
                        ),
                        _buildFilterChip(
                          icon: Icons.keyboard_arrow_down,
                          iconColor: const Color(0xFF1976D2),
                          label: '${_getPriorityLabel(3)} (${priorityCount(3)})',
                          selected: tempPriorities.contains(3),
                          onSelected: (value) => applyPriorityFilter(3, value),
                        ),
                        _buildFilterChip(
                          icon: Icons.keyboard_double_arrow_down,
                          iconColor: const Color(0xFF1976D2),
                          label: '${_getPriorityLabel(4)} (${priorityCount(4)})',
                          selected: tempPriorities.contains(4),
                          onSelected: (value) => applyPriorityFilter(4, value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Map<String, dynamic>> _filteredClientsByColor(String type) {
    final filterSet = selectedColorsPerTab[type] ?? {};
    final prioritySet = selectedPrioritiesPerTab[type] ?? {};

    return filteredClients.where((client) {
      final isRed = client['is_red'] == true;

      if (type == 'is_accepted' && client['is_accepted'] != 1) return false;
      if (type == 'is_no_accepted' && client['is_accepted'] != 0) return false;

      bool passesColorFilter = true;
      if (filterSet.isNotEmpty) {
        passesColorFilter = (isRed && filterSet.contains('red')) ||
            (!isRed && filterSet.contains('white'));
      }

      bool passesPriorityFilter = true;
      if (prioritySet.isNotEmpty) {
        final val = client['visit_priority'];
        final intVal = val is int ? val : int.tryParse(val?.toString() ?? '');
        passesPriorityFilter = intVal != null && prioritySet.contains(intVal);
      }

      return passesColorFilter && passesPriorityFilter;
    }).toList();
  }

  Widget _buildFilterChip({
    required IconData icon,
    required Color iconColor,
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      avatar: Icon(icon, size: 18, color: selected ? Colors.white : iconColor),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: selected ? Colors.white : Colors.black87,
        ),
      ),
      selected: selected,
      onSelected: onSelected,
      selectedColor: const Color(0xFF5E4DB2),
      backgroundColor: Colors.grey[100],
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected ? const Color(0xFF5E4DB2) : Colors.grey[300]!,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  }

  int _activeFilterCount() {
    final currentType = getCurrentTabType();
    final colorCount = (selectedColorsPerTab[currentType] ?? {}).length;
    final priorityCount = (selectedPrioritiesPerTab[currentType] ?? {}).length;
    return colorCount + priorityCount;
  }

  Widget _buildFilterBadge() {
    final count = _activeFilterCount();
    return GestureDetector(
      onTap: _showFilterMenuForClients,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: count > 0 ? const Color(0xFF5E4DB2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: count > 0 ? const Color(0xFF5E4DB2) : Colors.grey,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_list,
              size: 18,
              color: count > 0 ? Colors.white : Colors.grey[700],
            ),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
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
          // if (_tabController.index == 2)
          _buildFilterBadge(),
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
                  '${"processed".tr()} (${districtData['accepted_count'] ?? 0})',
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
    final filteredList = _filteredClientsByColor(type);

    return filteredList.isEmpty
        ? Center(child: Text("child_not_found".tr()))
        : ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: filteredList.length,
            itemBuilder: (context, index) {
              final client = filteredList[index];
              return _buildClientCard(client);
            },
          );
  }

  // Widget _buildClientList(String type) {
  //   return ListView.builder(
  //     padding: const EdgeInsets.all(16.0),
  //     itemCount: filteredClients.length,
  //     itemBuilder: (context, index) {
  //       final client = filteredClients[index];
  //       return _buildClientCard(client);
  //     },
  //   );
  // }
  bool _isValidPriority(dynamic priority) {
    if (priority == null) return false;
    final val = priority is int ? priority : int.tryParse(priority.toString());
    return val != null && val >= 1 && val <= 4;
  }

  Widget _buildPriorityIcon(dynamic priority) {
    final val = priority is int ? priority : int.tryParse(priority.toString()) ?? 0;
    switch (val) {
      case 1:
        return Icon(Icons.keyboard_double_arrow_up, size: 20, color: Color(0xFFE53935));
      case 2:
        return Icon(Icons.keyboard_arrow_up, size: 20, color: Color(0xFFE53935));
      case 3:
        return Icon(Icons.keyboard_arrow_down, size: 20, color: Color(0xFF1976D2));
      case 4:
        return Icon(Icons.keyboard_double_arrow_down, size: 20, color: Color(0xFF1976D2));
      default:
        return const SizedBox.shrink();
    }
  }

  String _getPriorityLabel(int priority) {
    switch (priority) {
      case 1:
        return 'visit_priority_highest'.tr();
      case 2:
        return 'visit_priority_high'.tr();
      case 3:
        return 'visit_priority_medium'.tr();
      case 4:
        return 'visit_priority_low'.tr();
      default:
        return '';
    }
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

  Widget _buildClientCard(Map<String, dynamic> client) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ClientScreen(clientid: client["client_id"]),
          ),
        );
      },
      child: IntrinsicHeight(
        child: Container(
          margin: const EdgeInsets.only(bottom: 16.0),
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch, // Important!
            children: [
              if (client['is_red'] == true)
                CustomPaint(
                  painter: SmoothStrokePainter(
                    color: Color(0xFF5E4DB2),
                    radius: 12,
                    maxStrokeWidth: 6,
                    minStrokeWidth: 3,
                  ),
                  child: const SizedBox(width: 12),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                if (_isValidPriority(client['visit_priority']))
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6.0),
                                    child: _buildPriorityIcon(client['visit_priority']),
                                  ),
                                Flexible(
                                  child: Text(
                                    _buildContractNumberText(client),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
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
                                    ClipboardData(
                                      text: client["contract_number"],
                                    ),
                                  );
                                  SuccessMessage.show(
                                    context,
                                    "copy_contract_number".tr(),
                                  );
                                },
                                customBorder: const CircleBorder(),
                                splashColor: Colors.grey.withOpacity(0.3),
                                highlightColor: Colors.grey.withOpacity(0.1),
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Icon(
                                    Icons.copy,
                                    size: 20,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        client["full_name"]!,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      _buildInfoRow(
                        "sum_of_contract".tr(),
                        "${_formatNumber(client["contract_amount"]!)} ${"sum".tr().tr()}",
                        client['is_red'],
                      ),
                      _buildInfoRow(
                        "current_delay".tr(),
                        "${_formatNumber(client["current_balance_amount"]!)} ${"sum".tr().tr()}",
                        client['is_red'],
                      ),
                      _buildInfoRow(
                        "paid_today_status".tr(),
                        "${_formatNumber(client["total_paid_amount"]!)} ${"sum".tr().tr()}",
                        client['is_red'],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "need_to_pay".tr(),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black54,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                "${_formatNumber(client["balance_amount"]!)} ${"sum".tr()}",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildInfoRow(
                        "delay_days".tr(),
                        "${client["overdue_time"]} ${"day".tr()} ",
                        client['is_red'],
                      ),
                      Text(
                        "adress".tr(),
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      _buildInfoRowFullText(
                        client["address"]!,
                        client['is_red'],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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

  Widget _buildInfoRowFullText(String value, client) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value,
              style: TextStyle(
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

  Widget _buildInfoRow(String title, String value, client) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.black54),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
