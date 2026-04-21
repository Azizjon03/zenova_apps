import 'dart:convert';
import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:legal_mobile/helper/api_helper.dart';
import 'package:legal_mobile/screens/client_screen.dart';
import 'package:legal_mobile/services/storage_service.dart';

enum _WorkStatus { notProcessed, rejected, pending, success }

class WeeklyContractsPage extends StatefulWidget {
  const WeeklyContractsPage({super.key});

  @override
  State<WeeklyContractsPage> createState() => _WeeklyContractsPageState();
}

class _WeeklyContractsPageState extends State<WeeklyContractsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  bool _isSearching = false;
  String? _error;
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _filteredItems = [];

  late String _selectedWeek;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(_applySearch);
    _selectedWeek = _formatWeekStart(DateTime.now());
    _fetch();
  }

  String _formatWeekStart(DateTime d) {
    final monday = d.subtract(Duration(days: d.weekday - 1));
    return DateFormat('yyyy-MM-dd').format(
      DateTime(monday.year, monday.month, monday.day),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await StorageService().getUser();
      final userId = user?['id'];
      if (userId == null) {
        setState(() {
          _error = 'no_data'.tr();
          _isLoading = false;
        });
        return;
      }

      final api = ApiHelper();
      final response = await api.get(
        '/collections/hard/weekly-assignments/my-contracts',
        queryParameters: {
          'user_id': userId.toString(),
          'per_page': '100',
          'start_date': _selectedWeek,
        },
      );

      print('=== WEEKLY CONTRACTS RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('=================================');

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final result = decoded['result'] ?? decoded['data'];
        final List<dynamic> list = (result is Map)
            ? (result['data'] ?? [])
            : [];
        final items = list.cast<Map<String, dynamic>>().toList();

        items.sort((a, b) => _workStatus(a).index.compareTo(_workStatus(b).index));

        setState(() {
          _items = items;
          _filteredItems = items;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'f_error'.tr();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'no_internet_connection'.tr();
        _isLoading = false;
      });
    }
  }

  void _applySearch() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems = _items.where((item) {
        final contract = item['contract'] as Map<String, dynamic>? ?? const {};
        final client = item['client'] as Map<String, dynamic>? ?? const {};
        final number =
            contract['contract_number']?.toString().toLowerCase() ?? '';
        final name = client['full_name']?.toString().toLowerCase() ?? '';
        final address =
            contract['address']?.toString().toLowerCase() ??
            item['address']?.toString().toLowerCase() ??
            '';
        return number.contains(query) ||
            name.contains(query) ||
            address.contains(query);
      }).toList();
    });
  }

  _WorkStatus _workStatus(Map<String, dynamic> item) {
    final worked = item['is_worked'];
    if (worked == true || worked == 1) return _WorkStatus.success;
    if (item['is_pending_review'] == true) return _WorkStatus.pending;
    if (item['worked_at'] != null) return _WorkStatus.rejected;
    return _WorkStatus.notProcessed;
  }

  bool _isWorked(Map<String, dynamic> item) =>
      _workStatus(item) != _WorkStatus.notProcessed;

  bool _isRedItem(Map<String, dynamic> item) =>
      item['is_red'] == true || item['is_not_processed'] == true;

  List<Map<String, dynamic>> _itemsForTab(String type) {
    return _filteredItems.where((item) {
      if (type == 'is_worked') return _isWorked(item);
      if (type == 'is_not_worked') return !_isWorked(item);
      return true;
    }).toList();
  }

  String _weekRangeLabel(String startIso) {
    try {
      final start = DateTime.parse(startIso);
      final end = start.add(const Duration(days: 6));
      final fmt = DateFormat('dd.MM.yyyy');
      return '${fmt.format(start)}-${fmt.format(end)}';
    } catch (_) {
      return startIso;
    }
  }

  Future<void> _pickWeek() async {
    final initial = DateTime.parse(_selectedWeek);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: Locale(context.locale.languageCode),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5E4DB2),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    final week = _formatWeekStart(picked);
    if (week == _selectedWeek) return;
    setState(() => _selectedWeek = week);
    _fetch();
  }

  Widget _buildFilterBadge() {
    return GestureDetector(
      onTap: _pickWeek,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF5E4DB2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF5E4DB2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_today,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              _weekRangeLabel(_selectedWeek),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _filteredItems.length;
    final worked = _filteredItems.where(_isWorked).length;
    final notWorked = total - worked;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 56.0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: '${'search'.tr()}...',
                  border: InputBorder.none,
                ),
              )
            : Text(
                'weekly_contracts'.tr(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _filteredItems = _items;
                }
              });
            },
          ),
          _buildFilterBadge(),
        ],
        bottom: ButtonsTabBar(
          controller: _tabController,
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 14,
            color: Colors.black,
          ),
          backgroundColor: const Color(0xFF5E4DB2),
          unselectedBackgroundColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.white,
          ),
          tabs: [
            Tab(text: '${'all'.tr()} ($total)'),
            Tab(text: '${'processed'.tr()} ($worked)'),
            Tab(text: '${'not_processed'.tr()} ($notWorked)'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5E4DB2)),
              ),
            )
          : _error != null
          ? _buildErrorState()
          : RefreshIndicator(
              onRefresh: _fetch,
              color: const Color(0xFF5E4DB2),
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildList('all'),
                  _buildList('is_worked'),
                  _buildList('is_not_worked'),
                ],
              ),
            ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      children: [
        const SizedBox(height: 200),
        Center(
          child: Column(
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildList(String type) {
    final items = _itemsForTab(type);

    if (items.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 200),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'no_weekly_contracts'.tr(),
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildItem(items[index]),
    );
  }

  Widget _buildItem(Map<String, dynamic> item) {
    final contract = item['contract'] as Map<String, dynamic>? ?? const {};
    final client = item['client'] as Map<String, dynamic>? ?? const {};

    final clientId = client['id'] ?? item['client_id'];
    final int? resolvedClientId = clientId is int
        ? clientId
        : int.tryParse(clientId?.toString() ?? '');

    final contractNumber = contract['contract_number']?.toString() ?? '-';
    final startDate = contract['start_date']?.toString() ?? '';
    final fullName = client['full_name']?.toString() ?? '-';
    final address =
        contract['address']?.toString() ?? item['address']?.toString();
    final contractAmount = contract['contract_amount'];
    final overdueAmount = contract['overdue_amount'];
    final currentBalanceAmount =
        contract['current_balance_amount'] ?? overdueAmount;
    final totalPaidAmount = contract['total_paid_amount'];
    final balanceAmount = contract['balance_amount'];
    final overdueTime = contract['overdue_time'];
    final visitPriority = item['visit_priority'];
    final isRed = _isRedItem(item);
    final isNotProcessed = item['is_not_processed'] == true;
    final holdUntil = item['hold_until']?.toString();
    final workStatus = _workStatus(item);

    return GestureDetector(
      onTap: resolvedClientId == null
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ClientScreen(clientid: resolvedClientId),
                ),
              );
            },
      child: IntrinsicHeight(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isRed)
                Container(
                  width: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF5E4DB2),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _buildContractNumberText(
                                contractNumber,
                                startDate,
                              ),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: contractNumber),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('copy_contract_number'.tr()),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            customBorder: const CircleBorder(),
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(
                                Icons.copy,
                                size: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _statusBadge(workStatus),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      _buildInfoRow(
                        'sum_of_contract'.tr(),
                        '${_formatAmount(contractAmount)} ${'sum'.tr()}',
                      ),
                      _buildInfoRow(
                        'current_overdue'.tr(),
                        '${_formatAmount(currentBalanceAmount)} ${'sum'.tr()}',
                      ),
                      _buildInfoRow(
                        'paid_today_status'.tr(),
                        '${_formatAmount(totalPaidAmount)} ${'sum'.tr()}',
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'need_to_pay'.tr(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              '${_formatAmount(balanceAmount)} ${'sum'.tr()}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildInfoRow(
                        'delay_days'.tr(),
                        '${overdueTime ?? 0} ${'date'.tr()}',
                      ),
                      if (address != null && address.isNotEmpty) ...[
                        Text(
                          'adress'.tr(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            address,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                            softWrap: true,
                          ),
                        ),
                      ],
                      if (_isValidPriority(visitPriority))
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _buildPriorityBadge(visitPriority),
                        ),
                      if (isNotProcessed ||
                          (holdUntil != null && holdUntil.isNotEmpty))
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (isNotProcessed)
                                _chip('not_processed'.tr(), Colors.orange),
                              if (holdUntil != null && holdUntil.isNotEmpty)
                                _chip(
                                  '${'hold_until'.tr()}: ${_formatDate(holdUntil)}',
                                  Colors.blueGrey,
                                ),
                            ],
                          ),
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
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

  String _buildContractNumberText(String contractNumber, String startDate) {
    if (contractNumber.isNotEmpty && startDate.isNotEmpty) {
      final locale = context.locale.languageCode;
      if (locale == 'uz' || locale == 'uk') {
        return '$contractNumber  ${_formatDate(startDate)}   ${'from'.tr()} ';
      }
      return '$contractNumber ${'from'.tr()} ${_formatDate(startDate)}';
    }
    return contractNumber.isNotEmpty ? contractNumber : _formatDate(startDate);
  }

  bool _isValidPriority(dynamic priority) {
    if (priority == null) return false;
    final val = priority is int
        ? priority
        : int.tryParse(priority.toString());
    return val != null && val >= 1 && val <= 4;
  }

  Widget _buildPriorityBadge(dynamic priority) {
    final val = priority is int
        ? priority
        : int.tryParse(priority.toString()) ?? 0;
    final color = _getPriorityColor(val);
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPriorityIcon(val),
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

  Widget _buildPriorityIcon(int priority) {
    switch (priority) {
      case 1:
        return const Icon(
          Icons.keyboard_double_arrow_up,
          size: 18,
          color: Color(0xFFE53935),
        );
      case 2:
        return const Icon(
          Icons.keyboard_arrow_up,
          size: 18,
          color: Color(0xFFE53935),
        );
      case 3:
        return const Icon(
          Icons.keyboard_arrow_down,
          size: 18,
          color: Color(0xFF1976D2),
        );
      case 4:
        return const Icon(
          Icons.keyboard_double_arrow_down,
          size: 18,
          color: Color(0xFF1976D2),
        );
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

  String _formatAmount(dynamic value) {
    if (value == null) return '0';
    final parsed = value is num
        ? value.toDouble()
        : double.tryParse(value.toString()) ?? 0.0;
    return NumberFormat('#,##0.00', 'ru_RU').format(parsed);
  }

  Widget _statusBadge(_WorkStatus status) {
    late final MaterialColor base;
    late final String label;
    switch (status) {
      case _WorkStatus.success:
        base = Colors.green;
        label = 'processed'.tr();
        break;
      case _WorkStatus.pending:
        base = Colors.amber;
        label = 'pending'.tr();
        break;
      case _WorkStatus.rejected:
        base = Colors.red;
        label = 'rejected'.tr();
        break;
      case _WorkStatus.notProcessed:
        base = Colors.orange;
        label = 'not_processed'.tr();
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: base.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: base.shade300),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: base.shade800,
        ),
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatDate(String iso) {
    try {
      return DateFormat('dd.MM.yyyy').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }
}
