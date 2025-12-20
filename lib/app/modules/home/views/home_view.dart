import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:titoo_live/app/modules/home/controllers/home_controller.dart';
import 'package:titoo_live/app/modules/home/views/tabs/live_tab_view.dart';
import 'package:titoo_live/app/modules/home/views/tabs/party_tab_view.dart';
import 'package:titoo_live/app/modules/home/views/tabs/pk_tab_view.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../widgets/home_banner.dart';
import '../widgets/top_nav_bar.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const TopNavBar(),
            const HomeBanner(),
            Expanded(
              child: PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                children: const [
                  LiveTabView(),   // Index 0
                  PartyTabView(),  // Index 1
                  PKTabView(),     // Index 2
                  // Add NearbyTabView and GameTabView here when created
                  Center(child: Text('Nearby', style: TextStyle(color: Colors.white))), 
                  Center(child: Text('Game', style: TextStyle(color: Colors.white))),
                ],
              ),

            ),

          ],
        ),
      ),
    );
  }
}
