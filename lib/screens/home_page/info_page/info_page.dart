import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Common/constant_message/constant_message.dart';
import 'bloc/info_bloc.dart';
import 'bloc/info_event.dart';
import 'bloc/info_state.dart';

@RoutePage()
class InfoPage extends StatefulWidget {
  const InfoPage({super.key});

  @override
  _InfoPageState createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late InfoBloc _bloc;
  String _formatDate(String date) {
    final dateFormatter = DateFormat('dd.MM.yyyy');
    return dateFormatter.format(DateTime.parse(date));
  }

  String? _selectedStatusTab0;
  String? _selectedStatusTab1;
  String? get _currentSelectedStatus =>
      _tabController.index == 0 ? _selectedStatusTab0 : _selectedStatusTab1;

  @override
  void initState() {
    super.initState();
    _bloc = InfoBloc();
    _tabController = TabController(length: 2, vsync: this);

    _bloc.add(FetchInfo('wrong_address', 1, _currentSelectedStatus ?? ""));

    _tabController.addListener(() {
      setState(() {});
      if (_tabController.indexIsChanging) {
        final reason = _tabController.index == 0
            ? 'wrong_address'
            : 'contract_is_ended';
        _bloc.add(FetchInfo(reason, 1, _currentSelectedStatus ?? ""));
      }
    });
  }

  final Map<String, String> statusLabels = {
    'all': 'application_status_one'.tr(),
    'approved': 'application_status_two'.tr(),
    'rejected': 'application_status_three'.tr(),
    'pending': 'application_status_four'.tr(),
  };
  final Map<String, String> statusFilter = {
    'approved': 'application_status_two'.tr(),
    'rejected': 'application_status_three'.tr(),
    'pending': 'application_status_four'.tr(),
  };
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
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          backgroundColor: Colors.grey.shade100,
          centerTitle: true,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: Icon(Icons.filter_list, color: Colors.black),
              onPressed: () => _showFilterBottomSheet(context),
            ),
          ],
          title: Text('bottom_menu_text_three'.tr()),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _tabController.animateTo(0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _tabController.index == 0
                              ? const Color(0xFF5E4DB2)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            "application_tabbar_wrong".tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _tabController.index == 0
                                  ? Colors.white
                                  : const Color(0xFF5E4DB2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _tabController.animateTo(1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _tabController.index == 1
                              ? const Color(0xFF5E4DB2)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            "application_tabbar_ended".tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 12,

                              fontWeight: FontWeight.bold,
                              color: _tabController.index == 1
                                  ? Colors.white
                                  : const Color(0xFF5E4DB2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: BlocProvider(
          create: (_) => _bloc,
          child: BlocBuilder<InfoBloc, InfoState>(
            builder: (context, state) {
              if (state is InfoLoading) {
                return Center(child: CircularProgressIndicator());
              } else if (state is InfoLoaded) {
                return ListView.builder(
                  itemCount: state.items.length + 1,
                  itemBuilder: (context, index) {
                    if (index < state.items.length) {
                      final item = state.items[index];
                      return IntrinsicHeight(
                        child: Container(
                          margin: const EdgeInsets.all(16.0),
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
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch, // Important!
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _buildContractNumberText(
                                                item.contract?.toJson() ?? {},
                                              ),
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Ink(
                                            decoration: const ShapeDecoration(
                                              color: Colors.transparent,
                                              shape: CircleBorder(),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                right: 10.0,
                                              ),
                                              child: InkWell(
                                                onTap: () {
                                                  Clipboard.setData(
                                                    ClipboardData(
                                                      text:
                                                          "${item.contract?.contract_number}",
                                                    ),
                                                  );
                                                  SuccessMessage.show(
                                                    context,
                                                    "copy_contract_number".tr(),
                                                  );
                                                },
                                                customBorder:
                                                    const CircleBorder(),
                                                splashColor: Colors.grey
                                                    .withOpacity(0.3),
                                                highlightColor: Colors.grey
                                                    .withOpacity(0.1),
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
                                        "${item.contract?.underwriter}",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (item.comment_by_approver != null &&
                                          item.comment_by_approver!
                                              .trim()
                                              .isNotEmpty)
                                        _buildInfoRow(
                                          "application_comment".tr(),
                                          item
                                                      .comment_by_approver
                                                      ?.isNotEmpty ==
                                                  true
                                              ? item.comment_by_approver!
                                              : "",
                                        ),
                                      if (item.status != null &&
                                          item.status!.trim().isNotEmpty)
                                        _buildInfoRowStatus(
                                          "application_status".tr(),
                                          statusLabels[item.status!] ??
                                              item.status!,
                                          item.status ?? "",
                                        ),

                                      _buildInfoRow(
                                        "sum_of_contract".tr(),
                                        "${_formatNumber("${item.contract?.contract_amount}")} ${"sum".tr().tr()}",
                                      ),
                                      _buildInfoRow(
                                        "current_delay".tr(),
                                        "${_formatNumber(item.contract?.current_balance_bmount ?? "0")} ${"sum".tr()}",
                                      ),
                                      _buildInfoRow(
                                        "paid_today_status".tr(),
                                        "${_formatNumber("${item.contract?.total_paid_amount}")} ${"sum".tr().tr()}",
                                      ),
                                      _buildInfoRow(
                                        "need_to_pay".tr(),
                                        "${_formatNumber("${item.contract?.balance_amount}")} ${"sum".tr().tr()}",
                                      ),
                                      _buildInfoRow(
                                        "delay_days".tr(),
                                        "${item.contract?.overdue_time} ${"day".tr()} ",
                                      ),
                                      Text(
                                        "adress".tr(),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      _buildInfoRowFullText(
                                        "${item.region?.name} ${item.district?.name}",
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );

                      ListTile(
                        title: Text(item.id.toString()),
                        subtitle: Text(
                          item.contract_id.toString() ?? 'No region',
                        ),
                      );
                    } else if (state.hasMore) {
                      // Load next page
                      final reason = _tabController.index == 0
                          ? 'wrong_address'
                          : 'contract_is_ended';
                      _bloc.add(
                        FetchInfo(
                          reason,
                          state.currentPage + 1,
                          _currentSelectedStatus ?? "",
                        ),
                      );
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  },
                );
              } else if (state is InfoError) {
                print(state.message);
                return Center(child: Text(state.message));
              } else {
                return const SizedBox();
              }
            },
          ),
        ),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                'info_filter'.tr(),
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              leading: Icon(Icons.clear, color: Colors.red),
              onTap: () {
                Navigator.pop(context);

                setState(() {
                  if (_tabController.index == 0) {
                    _selectedStatusTab0 = null;
                  } else {
                    _selectedStatusTab1 = null;
                  }
                });

                final reason = _tabController.index == 0
                    ? 'wrong_address'
                    : 'contract_is_ended';
                _bloc.add(FetchInfo(reason, 1, ""));
              },
            ),
            Divider(),
            ...statusFilter.entries.map((entry) {
              final key = entry.key;
              final label = entry.value;
              final isSelected = _currentSelectedStatus == key;

              return ListTile(
                title: Text(label),
                trailing: isSelected
                    ? Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  Navigator.pop(context);

                  setState(() {
                    if (_tabController.index == 0) {
                      _selectedStatusTab0 = key;
                    } else {
                      _selectedStatusTab1 = key;
                    }
                  });

                  final reason = _tabController.index == 0
                      ? 'wrong_address'
                      : 'contract_is_ended';
                  _bloc.add(FetchInfo(reason, 1, key));
                },
              );
            }),
          ],
        );
      },
    );
  }

  String _formatNumber(String number) {
    final formatter = NumberFormat('#,##0.00', 'ru_RU');
    return formatter.format(double.parse(number));
  }

  Widget _buildInfoRowFullText(String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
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

  Widget _buildInfoRowStatus(String title, String value, String rawStatus) {
    Color getStatusColor(String status) {
      switch (status.toLowerCase()) {
        case 'approved':
          return Colors.green;
        case 'rejected':
          return Colors.red;
        case 'pending':
          return Colors.orange;
        default:
          return Colors.black;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value, // shown to user (translated)
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: getStatusColor(
                  rawStatus,
                ), // colored by actual status key
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bloc.close();
    super.dispose();
  }
}
