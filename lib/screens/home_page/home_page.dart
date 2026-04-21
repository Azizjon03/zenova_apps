import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:legal_mobile/helper/router/app_router.dart';

import '../../Common/app_asset/app_asset.dart';
import '../../helper/colors.dart';
import '../../helper/db_helper.dart';

@RoutePage()
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const activeColor = AppColors.bottomActivColor;
  int _unsentTasksCount = 0;
  int _unsentAudiosCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUnsentCounts();
  }

  Future<void> _loadUnsentCounts() async {
    try {
      // Get unsent tasks count
      final dbHelperThree = DatabaseHelperThree.instance;
      final unsentTasks = await dbHelperThree.queryNotSentFormsLocal();

      // Get unsent audios count
      final dbHelperFour = DatabaseHelperFour.instance;
      final unsentAudios = await dbHelperFour.getUnuploadedAudios();

      if (mounted) {
        setState(() {
          _unsentTasksCount = unsentTasks.length;
          _unsentAudiosCount = unsentAudios.length;
        });
      }
    } catch (e) {
      debugPrint('Error loading unsent counts: $e');
    }
  }

  int get _totalUnsentCount => _unsentTasksCount + _unsentAudiosCount;

  BottomNavigationBarItem _buildBottomNavItem(
    String assetPath,
    String activeColorAsset,
    String icnName, {
    int badgeCount = 0,
  }) {
    return BottomNavigationBarItem(
      label: icnName,
      icon: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Badge(
          isLabelVisible: badgeCount > 0,
          label: Text(badgeCount.toString()),
          backgroundColor: Colors.red,
          child: SvgPicture.asset(assetPath),
        ),
      ),
      activeIcon: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Badge(
          isLabelVisible: badgeCount > 0,
          label: Text(badgeCount.toString()),
          backgroundColor: Colors.red,
          child: SvgPicture.asset(activeColorAsset, color: activeColor),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AutoTabsRouter(
      routes: [
        MainRoute(),
        PromisedPaymentsRoute(),
        ByPassRoute(),
        InfoRoute(),
        ToolsRoute(),
      ],
      transitionBuilder: (context, child, animation) =>
          FadeTransition(opacity: animation, child: child),
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);

        return Scaffold(
          body: child,
          bottomNavigationBar: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Divider(color: Color(0xFFDCDFE4), thickness: 1, height: 1),
                BottomNavigationBar(
                  backgroundColor: AppColors.textColor,
                  type: BottomNavigationBarType.fixed,
                  currentIndex: tabsRouter.activeIndex,
                  onTap: (index) {
                    tabsRouter.setActiveIndex(index);
                  },
                  unselectedLabelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  selectedLabelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  items: [
                    _buildBottomNavItem(
                      Assets.bottomIcondashbord,
                      Assets.bottomIcondashbord,
                      "bottom_menu_text_one".tr(),
                    ),
                    _buildBottomNavItem(
                      Assets.bottomIconUser,
                      Assets.bottomIconUser,
                      "bottom_menu_text_two".tr(),
                    ),
                    _buildBottomNavItem(
                      Assets.bottomIconHistory,
                      Assets.bottomIconHistory,
                      "obhod".tr(),
                    ),
                    _buildBottomNavItem(
                      Assets.Icon_info,
                      Assets.Icon_info,
                      "bottom_menu_text_three".tr(),
                    ),
                    BottomNavigationBarItem(
                      label: "tools_title".tr(),
                      icon: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Badge(
                          isLabelVisible: _totalUnsentCount > 0,
                          label: Text(_totalUnsentCount.toString()),
                          backgroundColor: Colors.red,
                          child: Icon(Icons.widgets, color: Colors.grey),
                        ),
                      ),
                      activeIcon: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Badge(
                          isLabelVisible: _totalUnsentCount > 0,
                          label: Text(_totalUnsentCount.toString()),
                          backgroundColor: Colors.red,
                          child: Icon(Icons.widgets, color: activeColor),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
