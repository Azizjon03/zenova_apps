import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Common/constant_message/constant_message.dart';
import '../helper/api_helper.dart';
import '../helper/colors.dart';
import 'client_screen.dart';

class ContractScreen extends StatefulWidget {
  final Map<String, dynamic> company;
  const ContractScreen({super.key, required this.company});

  @override
  State<ContractScreen> createState() => _ContractScreenState();
}

class _ContractScreenState extends State<ContractScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> contracts = [];
  List<Map<String, dynamic>> filteredContracts = [];
  String byPass = '';
  bool isLoading = false;
  bool isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  int _previousTabIndex = 0;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);
    print("hello");
    print(widget.company['id']);

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging &&
          _tabController.index != _previousTabIndex) {
        _previousTabIndex = _tabController.index;

        switch (_tabController.index) {
          case 0:
            _fetchCompanyData('all');
            break;
          case 1:
            _fetchCompanyData('is_accepted');
            break;
          case 2:
            _fetchCompanyData('is_no_accepted');
            break;
        }
      }
    });

    _fetchCompanyData('all');

    _searchController.addListener(_filterContracts);
  }

  void _filterContracts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredContracts = contracts.where((contract) {
        final contractNumber = contract['contract_number']?.toLowerCase() ?? '';
        final fullName = contract['full_name']?.toLowerCase() ?? '';
        final address = contract["address"]?.toLowerCase() ?? '';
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

  void _showFilterMenu() {
    late String currentType;

    switch (_tabController.index) {
      case 0:
        currentType = 'all';
        break;
      case 1:
        currentType = 'is_accepted';
        break;
      case 2:
        currentType = 'is_no_accepted';
        break;
      default:
        currentType = 'all';
    }

    Set<String> tempSelected = Set<String>.from(
      selectedColorsPerTab[currentType] ?? {},
    );

    Set<int> tempPriorities = Set<int>.from(
      selectedPrioritiesPerTab[currentType] ?? {},
    );

    List<Map<String, dynamic>> contractsForTab = filteredContracts;
    if (currentType == 'is_accepted') {
      contractsForTab = contractsForTab
          .where((e) => e['is_accepted'] == 1)
          .toList();
    } else if (currentType == 'is_no_accepted') {
      contractsForTab = contractsForTab
          .where((e) => e['is_accepted'] == 0)
          .toList();
    }

    final redCount = contractsForTab.where((e) => e['is_red'] == true).length;
    final whiteCount = contractsForTab.where((e) => e['is_red'] != true).length;

    int priorityCount(int p) => contractsForTab.where((e) {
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
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 12,
                bottom: 50,
              ),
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

  String _getCurrentTabType() {
    switch (_tabController.index) {
      case 1:
        return 'is_accepted';
      case 2:
        return 'is_no_accepted';
      default:
        return 'all';
    }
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
    final currentType = _getCurrentTabType();
    final colorCount = (selectedColorsPerTab[currentType] ?? {}).length;
    final priorityCount = (selectedPrioritiesPerTab[currentType] ?? {}).length;
    return colorCount + priorityCount;
  }

  Widget _buildFilterBadge() {
    final count = _activeFilterCount();
    return GestureDetector(
      onTap: _showFilterMenu,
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
                widget.company['name'],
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
                  filteredContracts = contracts;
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
            Tab(text: "${"all".tr()} (${widget.company['client']})"),
            Tab(
              text:
                  ' ${"processed".tr()} (${widget.company['accepted_client']})',
            ),
            Tab(
              text:
                  '${"not_processed".tr()} (${widget.company['client'] - widget.company['accepted_client']})',
            ),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildContractList('all'),
                _buildContractList('is_accepted'),
                _buildContractList('is_no_accepted'),
              ],
            ),
    );
  }

  Widget _buildContractList(String type) {
    final filteredList = _filteredContractsByColor(type);

    return filteredList.isEmpty
        ? Center(child: Text("child_not_found".tr()))
        : ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: filteredList.length,
            itemBuilder: (context, index) {
              final contract = filteredList[index];
              return _buildContractCard(contract);
            },
          );
  }

  List<Map<String, dynamic>> _filteredContractsByColor(String type) {
    final filterSet = selectedColorsPerTab[type];
    final prioritySet = selectedPrioritiesPerTab[type] ?? {};

    return filteredContracts.where((contract) {
      final isRed = contract['is_red'] == true;

      if (type == 'is_accepted' && contract['is_accepted'] != 1) return false;
      if (type == 'is_no_accepted' && contract['is_accepted'] != 0) {
        return false;
      }

      bool passesColor = true;
      if (filterSet != null && filterSet.isNotEmpty) {
        passesColor = (isRed && filterSet.contains('red')) ||
            (!isRed && filterSet.contains('white'));
      }

      bool passesPriority = true;
      if (prioritySet.isNotEmpty) {
        final val = contract['visit_priority'];
        final intVal = val is int ? val : int.tryParse(val?.toString() ?? '');
        passesPriority = intVal != null && prioritySet.contains(intVal);
      }

      return passesColor && passesPriority;
    }).toList();
  }

  Future<void> _fetchCompanyData(String type) async {
    setState(() {
      isLoading = true;
      contracts = [];
      filteredContracts = [];
    });

    try {
      final api = ApiHelper();
      final response = await api.get(
        '/agents/client/list_by_company/${widget.company['id']}/$type',
      );

      if (response.statusCode == 200) {
        final rawData = json.decode(response.body);
        final result = rawData['result'];

        final List<Map<String, dynamic>> loadedContracts = [];

        if (result is Map) {
          result.forEach((_, items) {
            for (var item in items) {
              loadedContracts.add(Map<String, dynamic>.from(item));
            }
          });
        } else if (result is List) {
          loadedContracts.addAll(
            result.map((item) => Map<String, dynamic>.from(item)),
          );
        } else {
          print("Unknown result format");
        }

        // TODO: Test uchun - keyinchalik olib tashlash kerak
        for (int i = 0; i < loadedContracts.length; i++) {
          loadedContracts[i]['visit_priority'] = (i % 4) + 1;
        }

        setState(() {
          contracts = loadedContracts;
          filteredContracts = loadedContracts;
        });
      } else {
        String errorMessage = "Nomaʼlum xatolik: ${response.statusCode}";
        try {
          final decoded = json.decode(response.body);
          if (decoded is Map && decoded.containsKey("message")) {
            errorMessage = decoded["message"];
          } else if (decoded is Map && decoded.containsKey("errors")) {
            final errors = decoded["errors"];
            if (errors is List && errors.isNotEmpty) {
              errorMessage = errors[0]["message"] ?? errorMessage;
            }
          }
        } catch (_) {}
        ErrorMessage.show(context, errorMessage);
      }
    } on TimeoutException {
      ErrorMessage.show(
        context,
        "So'rov vaqti tugadi. Internet aloqangizni tekshiring.",
      );
    } catch (e) {
      ErrorMessage.show(context, "Xatolik yuz berdi: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> sendStatusToApi(
    String status,
    int contractId,
    String regionId,
    String districtId,
  ) async {
    setState(() {
      isLoading = true;
    });

    try {
      final api = ApiHelper();
      final response = await api.post('/agents/unassign-request/create', {
        "reason_by_agent": status,
        "contract_id": contractId,
        "region_id": regionId,
        "district_id": districtId,
      });

      setState(() {
        print(status);
        print(contractId);
        print(regionId);
        print(districtId);
        isLoading = false;
      });

      if (response.statusCode == 200) {
        Navigator.of(context).pop(); // Yopish
        SuccessMessage.show(context, "status_submitted".tr());
      }
    } catch (e) {
      final errorStr = e.toString();
      String message = '';
      if (e.toString().contains('400')) {
        final jsonStart = errorStr.indexOf('{');
        if (jsonStart != -1) {
          final jsonPart = errorStr.substring(jsonStart);
          final data = jsonDecode(jsonPart);
          message = data['errors'][0]['message'];
        }
      } else {
        message = "Xatolik yuz berdi: $errorStr";
      }
      setState(() {
        isLoading = false;
      });
      ErrorMessage.show(context, message);
    }
  }

  Widget _buildContractCard(Map<String, dynamic> contract) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ClientScreen(clientid: contract["client_id"]!),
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
              if (contract['is_red'] == true)
                CustomPaint(
                  painter: SmoothStrokePainter(
                    color: Color(0xFF5E4DB2),
                    radius: 12,
                    maxStrokeWidth: 6,
                    minStrokeWidth: 3,
                  ),
                  child: const SizedBox(width: 12),
                ),

              //   Container(
              //     width: 4,
              //     decoration: BoxDecoration(
              //       color: Color(0xFF6A1B9A),
              //       borderRadius: const BorderRadius.only(
              //         topLeft: Radius.circular(12),
              //         bottomLeft: Radius.circular(12),
              //       ),
              //     ),
              //   ),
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
                                Flexible(
                                  child: Text(
                                    _buildContractNumberText(contract),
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
                              padding: const EdgeInsets.only(right: 3.0),
                              child: InkWell(
                                onTap: () {
                                  Clipboard.setData(
                                    ClipboardData(
                                      text: contract["contract_number"],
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
                                  padding: const EdgeInsets.all(8.0),
                                  child: Icon(
                                    Icons.copy,
                                    size: 20,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Ink(
                            decoration: const ShapeDecoration(
                              color: Colors.transparent,
                              shape: CircleBorder(),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(right: 0.0),
                              child: InkWell(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: true,
                                    builder: (context) {
                                      bool isLoading = false;

                                      return StatefulBuilder(
                                        builder: (context, setState) {
                                          Future<void> sendStatusToApi(
                                            String status,
                                            String contractId,
                                            String regionId,
                                            String districtId,
                                          ) async {
                                            setState(() {
                                              isLoading = true;
                                            });

                                            try {
                                              final api = ApiHelper();
                                              final response = await api.post(
                                                '/agents/unassign-request/create',
                                                {
                                                  "reason_by_agent": status,
                                                  "contract_id": contractId,
                                                  "region_id": regionId,
                                                  "district_id": districtId,
                                                },
                                              );

                                              setState(() {
                                                isLoading = false;
                                              });

                                              if (response.statusCode == 200) {
                                                Navigator.of(context).pop();
                                                SuccessMessage.show(
                                                  context,
                                                  "status_condition_text".tr(),
                                                );
                                              } else {
                                                String message =
                                                    "Nomaʼlum xatolik: ${response.statusCode}";

                                                try {
                                                  final decoded = jsonDecode(
                                                    response.body,
                                                  );
                                                  if (decoded is Map &&
                                                      decoded.containsKey(
                                                        "message",
                                                      )) {
                                                    message =
                                                        decoded["message"];
                                                  }
                                                } catch (_) {}

                                                ErrorMessage.show(
                                                  context,
                                                  message,
                                                );
                                              }
                                            } catch (e) {
                                              setState(() {
                                                isLoading = false;
                                              });
                                              ErrorMessage.show(
                                                context,
                                                "Xatolik yuz berdi: $e",
                                              );
                                            }
                                          }

                                          return Stack(
                                            children: [
                                              AlertDialog(
                                                backgroundColor: Colors.white,
                                                title: Text(
                                                  "status_condition_title".tr(),
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                content: SingleChildScrollView(
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      ListTile(
                                                        leading: const Icon(
                                                          Icons.location_off,
                                                          color: Colors.red,
                                                        ),
                                                        title: Text(
                                                          "status_condition_address"
                                                              .tr(),
                                                        ),
                                                        onTap: () {
                                                          sendStatusToApi(
                                                            "wrong_address",
                                                            contract["contract_id"]
                                                                .toString(),
                                                            contract["region_id"]
                                                                .toString(),
                                                            contract["district_id"]
                                                                .toString(),
                                                          );
                                                        },
                                                      ),
                                                      const Divider(),
                                                      ListTile(
                                                        leading: const Icon(
                                                          Icons.link_off,
                                                          color: Colors.orange,
                                                        ),
                                                        title: Text(
                                                          "status_condition_attech"
                                                              .tr(),
                                                        ),
                                                        onTap: () {
                                                          sendStatusToApi(
                                                            "contract_is_ended",
                                                            contract["contract_id"]
                                                                .toString(),
                                                            contract["region_id"]
                                                                .toString(),
                                                            contract["district_id"]
                                                                .toString(),
                                                          );
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              if (isLoading)
                                                Positioned.fill(
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.black
                                                          .withOpacity(0.3),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: const Center(
                                                      child:
                                                          CircularProgressIndicator(),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                  );
                                },
                                customBorder: const CircleBorder(),
                                splashColor: Colors.grey.withOpacity(0.3),
                                highlightColor: Colors.grey.withOpacity(0.1),
                                child: const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Icon(
                                    Icons.error_outline_sharp,
                                    size: 22,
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
                        contract["full_name"]!,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      _buildInfoRow(
                        "sum_of_contract",
                        "${_formatNumber(contract["contract_amount"]!)} ${"sum".tr()}",
                        false,
                      ),
                      _buildInfoRow(
                        "current_overdue",
                        "${_formatNumber(contract["current_balance_amount"]!)} ${"sum".tr()}",
                        false,
                      ),
                      _buildInfoRow(
                        "paid_today_status",
                        "${_formatNumber(contract["total_paid_amount"]!)} ${"sum".tr()}",
                        false,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "need_to_pay".tr(),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              "${_formatNumber(contract["balance_amount"]!)} ${"sum".tr()}",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildInfoRow(
                        "delay_days",
                        "${contract["overdue_time"]} дней",
                        false,
                      ),
                      Text(
                        "adress".tr(),
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      _buildInfoRowFullText(contract["address"]!, false),
                      if (_isValidPriority(contract['visit_priority']))
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: _buildPriorityBadge(contract['visit_priority']),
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

  Widget _buildInfoRowFullText(String value, contract) {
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
                color: contract == true ? Colors.white : Colors.black,
              ),
              softWrap: true,
              maxLines: null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, contract) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label.tr(),
            style: TextStyle(
              fontSize: 12,
              color: contract == true ? Colors.white : Colors.grey,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: contract == true ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityBadge(dynamic priority) {
    final val = priority is int ? priority : int.tryParse(priority.toString()) ?? 0;
    final color = _getPriorityColor(val);
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPriorityIcon(priority),
            const SizedBox(width: 4),
            Text(
              _getPriorityLabel(val),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 1:
      case 2:
        return const Color(0xFFE53935);
      case 3:
      case 4:
        return const Color(0xFF1976D2);
      default:
        return Colors.grey;
    }
  }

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
}

class SmoothStrokePainter extends CustomPainter {
  final Color color;
  final double radius;
  final double maxStrokeWidth;
  final double minStrokeWidth;

  SmoothStrokePainter({
    required this.color,
    this.radius = 12,
    this.maxStrokeWidth = 4,
    this.minStrokeWidth = 2, // Bu yerda 2 yoki 3 bo'lishi mumkin
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();

    path.moveTo(radius, 0);
    path.arcToPoint(
      Offset(0, radius),
      radius: Radius.circular(radius),
      clockwise: false,
    );

    path.lineTo(0, size.height - radius);

    path.arcToPoint(
      Offset(radius, size.height),
      radius: Radius.circular(radius),
      clockwise: false,
    );

    final pathMetrics = path.computeMetrics();

    for (final metric in pathMetrics) {
      final length = metric.length;
      const int steps = 100;

      for (int i = 0; i < steps; i++) {
        final start = i / steps * length;
        final end = (i + 1) / steps * length;
        final t = start / length;
        final currentWidth = _calculateStrokeWidth(t);

        final segment = metric.extractPath(start, end);
        final paint = Paint()
          ..color = color
          ..strokeWidth = currentWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

        canvas.drawPath(segment, paint);
      }
    }
  }

  /// `t` 0.0 (top), 1.0 (bottom)
  double _calculateStrokeWidth(double t) {
    if (t < 0.15) {
      return lerpDouble(minStrokeWidth, maxStrokeWidth, t / 0.15)!;
    } else if (t > 0.85) {
      return lerpDouble(maxStrokeWidth, minStrokeWidth, (t - 0.85) / 0.15)!;
    } else {
      return maxStrokeWidth;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
