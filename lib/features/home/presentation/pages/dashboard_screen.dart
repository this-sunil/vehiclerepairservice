import 'package:circle_nav_bar/circle_nav_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heroicons/heroicons.dart';

import 'package:vehicle_repair_service/features/location/presentation/state/location_bloc.dart';
import 'package:vehicle_repair_service/core/routes/app_routes.dart';
import 'package:vehicle_repair_service/shared/widgets/custom_helper.dart';
import 'package:vehicle_repair_service/shared/widgets/rotate_animation.dart';
import 'package:vehicle_repair_service/shared/widgets/translate_text.dart';
import 'package:vehicle_repair_service/features/booking/presentation/pages/history_page.dart';
import 'package:vehicle_repair_service/features/home/presentation/pages/home_page.dart';
import 'package:vehicle_repair_service/features/service/presentation/pages/service_page.dart';
import 'package:vehicle_repair_service/features/settings/presentation/pages/setting_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with CustomHelperMixin {
  int currentIndex = 0;
  late Widget currentPage;
  List<Widget> pages = [];
  HomePage homePage = HomePage();
  HistoryPage historyPage = HistoryPage();
  ServicePage servicePage = ServicePage();
  SettingScreen settingScreen = SettingScreen(flag: false);

  @override
  void initState() {
    // TODO: implement initState
    pages = [homePage, servicePage, historyPage, settingScreen];
    currentPage = pages[currentIndex];
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 800;
        return Scaffold(
          appBar: AppBar(
            centerTitle: false,
            leading: Padding(
              padding: const EdgeInsets.all(3.0),
              child: Card(
                elevation: 5,
                shape: CircleBorder(),
                child: RotateAnimation(),
              ),
            ),
            title: Column(
              crossAxisAlignment: .start,
              children: [
                TranslateText(
                  currentIndex == 0
                      ? "Vehicle Repair Service"
                      : currentIndex == 1
                      ? "Nearby Service Center"
                      : currentIndex == 2
                      ? "Slot Book History"
                      : "My Account",
                  style: TextStyle(fontWeight: .w600, fontSize: 18),
                ),
                BlocBuilder<LocationBloc, LocationState>(
                  builder: (context, state) {
                    final locality =
                        state.model?.currentAddress?.firstOrNull?.locality;
                    if (state.status != LocationStatus.completed ||
                        locality == null ||
                        locality.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return TranslateText(
                      locality,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    );
                  },
                ),
              ],
            ),

            actions: [
              IconButton(
                tooltip: 'AI Assistant',
                onPressed: () {
                  context.push(AppRoute.aiAssistant);
                },
                icon: const Icon(Icons.auto_awesome),
              ),
              IconButton(
                onPressed: () {
                  context.push(AppRoute.notification);
                },
                icon: HeroIcon(HeroIcons.bell),
              ),
              IconButton(
                onPressed: () {
                  context.push(AppRoute.settings);
                },
                icon: HeroIcon(HeroIcons.cog6Tooth),
              ),
            ],
          ),
          body: isWide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: currentIndex,
                      onDestinationSelected: (index) {
                        setState(() {
                          currentIndex = index;
                          currentPage = pages[currentIndex];
                        });
                      },
                      labelType: NavigationRailLabelType.all,
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home),
                          label: Text('Home'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.build_outlined),
                          selectedIcon: Icon(Icons.build),
                          label: Text('Services'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.archive_outlined),
                          selectedIcon: Icon(Icons.archive),
                          label: Text('History'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.menu),
                          selectedIcon: Icon(Icons.menu),
                          label: Text('Account'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: currentPage),
                  ],
                )
              : currentPage,

          bottomNavigationBar: isWide
              ? null
              : CircleNavBar(
                  height: 90,
                  gradient: LinearGradient(
                    begin: AlignmentGeometry.topLeft,
                    end: AlignmentGeometry.bottomRight,
                    colors: [Colors.orangeAccent, Colors.redAccent],
                  ),
                  onTap: (index) {
                    setState(() {
                      currentIndex = index;
                      currentPage = pages[currentIndex];
                    });
                  },
                  cornerRadius: BorderRadius.circular(10),
                  tabCurve: Curves.fastOutSlowIn,
                  activeIndex: currentIndex,
                  activeIcons: [
                    HeroIcon(HeroIcons.home, color: Colors.white),
                    HeroIcon(HeroIcons.square3Stack3d, color: Colors.white),
                    HeroIcon(HeroIcons.archiveBox, color: Colors.white),
                    Icon(Icons.menu, color: Colors.white),
                  ],
                  inactiveIcons: [
                    HeroIcon(HeroIcons.home, color: Colors.grey.shade300),
                    HeroIcon(
                      HeroIcons.square3Stack3d,
                      color: Colors.grey.shade300,
                    ),
                    HeroIcon(HeroIcons.archiveBox, color: Colors.grey.shade300),
                    Icon(Icons.menu, color: Colors.grey.shade300),
                  ],
                  color: Colors.deepOrangeAccent,
                ),
          // floatingActionButton: FloatingActionButton.extended(
          //   onPressed: () {
          //     // context.push(AppRoute.player);
          //     FirebaseSetup.sendNotification(
          //       RemoteMessage(
          //         notification: RemoteNotification(
          //           title: appName,
          //           body:
          //               "Welcome to start the journey vehicle repair services",
          //         ),
          //       ),
          //     );
          //   },
          //   label: Icon(Icons.notifications),
          // ),
        );
      },
    );
  }
}
