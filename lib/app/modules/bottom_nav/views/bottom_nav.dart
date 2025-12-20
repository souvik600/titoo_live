import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:titoo_live/app/modules/bottom_nav/controllers/bottom_nav_controller.dart';
import 'package:titoo_live/app/modules/chat/views/chat_view.dart';
import 'package:titoo_live/app/modules/explore/views/explore_view.dart';
import 'package:titoo_live/app/modules/home/views/home_view.dart';
import 'package:titoo_live/app/modules/live/views/live_view.dart';
import 'package:titoo_live/app/modules/profile/views/profile_view.dart';
import '../../../../widgets/custom_bottom_nav_bar.dart';


class BottomNavView extends GetView<BottomNavController> {
  const BottomNavView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const HomeView(),        // Index 0
      const ExploreView(),     // Index 1
      const LiveView(),        // Index 2 (Center Button / Live)
      const ChatView(),        // Index 3 (chat)
      const ProfileView(),     // Index 4 (Profile)
    ];

    return WillPopScope(
      onWillPop: controller.onWillPop, // Connect the back button logic
      child: Scaffold(
        extendBody: true, // Make body extend behind the transparent nav bar
        bottomNavigationBar: const CustomBottomNavBar(),
        body: Obx(() => IndexedStack(
          index: controller.selectedIndex.value,
          children: pages,
        )),
      ),
    );
  }
}
