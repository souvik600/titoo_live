import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../../../widgets/custom_bottom_nav_bar.dart';
import 'tabs/home_tab_view.dart';
import 'tabs/explore_tab_view.dart';
import 'tabs/live_tab_view.dart';
import 'tabs/message_tab_view.dart'; // Renamed or created if not exists
import 'tabs/profile_tab_view.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      const HomeTabView(),    // Index 0
      const ExploreTabView(), // Index 1
      const LiveTabView(),    // Index 2 (Center Button / Live)
      const MessageTabView(), // Index 3 (Messages)
      const ProfileTabView(), // Index 4 (Profile)
    ];

    return Scaffold(
      extendBody: true, // Make body extend behind the transparent nav bar
      bottomNavigationBar: Obx(() => CustomBottomNavBar(
        selectedIndex: controller.selectedIndex.value,
        onItemTapped: controller.changeTabIndex,
      )),
      body: Obx(() => IndexedStack(
        index: controller.selectedIndex.value,
        children: _pages,
      )),
    );
  }
}
