import 'package:auto_route/annotations.dart';
import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:legal_mobile/helper/colors.dart';
import 'package:legal_mobile/screens/client_screen.dart';

import '../bloc/sent_checks_cubit.dart';
import '../model/check_record_model.dart';
import '../widget/check_record_card.dart';
import '../widget/sent_checks_filter_dialog.dart';

@RoutePage()
class SentChecksPage extends StatefulWidget {
  const SentChecksPage({super.key});

  @override
  State<SentChecksPage> createState() => _SentChecksPageState();
}

class _SentChecksPageState extends State<SentChecksPage>
    with SingleTickerProviderStateMixin {
  late SentChecksCubit sentChecksCubit;
  late TabController _tabController;
  bool isLoading = false;

  // Tab types mapping
  final List<String> _tabTypes = ['pending', 'approved', 'rejected'];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 3,
      vsync: this,
      animationDuration: const Duration(milliseconds: 250),
    );

    _tabController.addListener(_onTabChanged);

    sentChecksCubit = context.read<SentChecksCubit>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        sentChecksCubit.refresh();
      }
    });
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging || !mounted) return;

    final selectedStatus = _tabTypes[_tabController.index];

    if (sentChecksCubit.currentManagerStatus == selectedStatus) return;

    print("Tab changed to: $selectedStatus");
    sentChecksCubit.updateManagerStatus(selectedStatus);
  }

  void showFilterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SentChecksFilterDialog(
        initialStartDate: sentChecksCubit.currentStartDate,
        initialEndDate: sentChecksCubit.currentEndDate,
        onSearch: (String startDate, String endDate) {
          setState(() {
            isLoading = true;
          });

          print("Search applied with dates: $startDate - $endDate");

          sentChecksCubit
              .updateDateRange(startDate: startDate, endDate: endDate)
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
        onClear: () {
          setState(() {
            isLoading = true;
          });

          sentChecksCubit
              .clearFilters()
              .then((_) {
                setState(() {
                  isLoading = false;
                });
              })
              .catchError((e) {
                setState(() {
                  isLoading = false;
                });
              });
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.mainBackColor,
      centerTitle: true,
      title: Text("sent_checks".tr()),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).pop(),
      ),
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
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48.0),
        child: _buildTabBar(),
      ),
    );
  }

  Widget _buildTabBar() {
    return ButtonsTabBar(
      controller: _tabController,
      unselectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.normal,
        fontSize: 14,
        color: Colors.black,
      ),
      backgroundColor: const Color(0xFF5E4DB2),
      unselectedBackgroundColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      labelStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 14,
        color: Colors.white,
      ),
      borderWidth: 1,
      borderColor: Colors.grey.shade300,
      radius: 5,
      tabs: [
        Tab(text: "check_pending".tr(), height: 40),
        Tab(text: "check_approved".tr(), height: 40),
        Tab(text: "check_rejected".tr(), height: 40),
      ],
    );
  }

  Widget _buildBody() {
    return BlocBuilder<
      SentChecksCubit,
      PagingController<int, CheckRecordModel>
    >(
      builder: (context, controller) {
        return RefreshIndicator(
          onRefresh: () async {
            sentChecksCubit.refresh();
          },
          child: PagedListView<int, CheckRecordModel>(
            pagingController: controller,
            builderDelegate: PagedChildBuilderDelegate<CheckRecordModel>(
              itemBuilder: (context, item, index) => CheckRecordCard(
                item: item,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ClientScreen(clientid: item.clientId),
                  ),
                ),
              ),
              noItemsFoundIndicatorBuilder: (_) => _buildEmptyState(),
              newPageProgressIndicatorBuilder: (_) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              firstPageProgressIndicatorBuilder: (_) =>
                  const Center(child: CircularProgressIndicator()),
              firstPageErrorIndicatorBuilder: (context) => _buildErrorState(),
              newPageErrorIndicatorBuilder: (context) =>
                  _buildErrorRetryWidget(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            "no_checks_found".tr(),
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            _getDateRangeText(),
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getDateRangeText() {
    final startDate = sentChecksCubit.currentStartDate;
    final endDate = sentChecksCubit.currentEndDate;

    if (startDate != null && endDate != null) {
      return "${_formatDisplayDate(startDate)} - ${_formatDisplayDate(endDate)}";
    }
    return '';
  }

  String _formatDisplayDate(String date) {
    try {
      return DateFormat('dd.MM.yyyy').format(DateTime.parse(date));
    } catch (e) {
      return date;
    }
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
          const SizedBox(height: 16),
          Text(
            "f_error".tr(),
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              sentChecksCubit.refresh();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
            ),
            child: Text(
              "pdf_error_button".tr(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorRetryWidget() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("f_error".tr(), style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                sentChecksCubit.state.retryLastFailedRequest();
              },
              child: Text(
                "pdf_error_button".tr(),
                style: const TextStyle(color: AppColors.primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
